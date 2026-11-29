import 'package:material_ui/material_ui.dart';

import '../models/category.dart';
import '../models/category_budget.dart';
import '../services/pocket_plan_controller.dart';
import '../utils/date_utils.dart';
import '../utils/money_utils.dart';
import '../utils/validators.dart';
import '../widgets/category_icon_badge.dart';

/// Form screen to set a month's base income and per-category budget limits.
///
/// Uses [SingleChildScrollView] + [Column] so offscreen category fields remain
/// mounted and validate reliably on save.
class MonthlyBudgetSetupScreen extends StatefulWidget {
  const MonthlyBudgetSetupScreen({
    super.key,
    required this.controller,
  });

  final PocketPlanController controller;

  @override
  State<MonthlyBudgetSetupScreen> createState() =>
      _MonthlyBudgetSetupScreenState();
}

class _MonthlyBudgetSetupScreenState extends State<MonthlyBudgetSetupScreen> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  late final TextEditingController _incomeController;
  final Map<int, TextEditingController> _limitControllers =
      <int, TextEditingController>{};
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    final int baseIncome = widget.controller.monthIncome?.baseIncomeCents ?? 0;
    _incomeController = TextEditingController(
      text: baseIncome > 0 ? MoneyUtils.centsToEditableString(baseIncome) : '',
    );
    _syncLimitControllersFromController();
  }

  void _syncLimitControllersFromController() {
    final Map<int, int> existingLimits = <int, int>{
      for (final CategoryBudget b in widget.controller.monthBudgets)
        b.categoryId: b.limitCents,
    };

    for (final BudgetCategory cat in widget.controller.categories) {
      final int? id = cat.id;
      if (id == null) {
        continue;
      }
      final int? limit = existingLimits[id];
      final String text =
          (limit != null && limit > 0)
              ? MoneyUtils.centsToEditableString(limit)
              : '';
      if (_limitControllers.containsKey(id)) {
        _limitControllers[id]!.text = text;
      } else {
        _limitControllers[id] = TextEditingController(text: text);
      }
    }
  }

  @override
  void dispose() {
    _incomeController.dispose();
    for (final TextEditingController ctrl in _limitControllers.values) {
      ctrl.dispose();
    }
    super.dispose();
  }

  Future<void> _copyFromPreviousMonth() async {
    final bool copied = await widget.controller.copyBudgetsFromPreviousMonth();
    if (!mounted) {
      return;
    }
    final ScaffoldMessengerState messenger = ScaffoldMessenger.of(context);
    messenger.clearSnackBars();
    if (copied) {
      final int baseIncome =
          widget.controller.monthIncome?.baseIncomeCents ?? 0;
      setState(() {
        _incomeController.text = baseIncome > 0
            ? MoneyUtils.centsToEditableString(baseIncome)
            : '';
        _syncLimitControllersFromController();
      });
      messenger.showSnackBar(
        const SnackBar(content: Text('Copied budgets from previous month')),
      );
    } else {
      messenger.showSnackBar(
        const SnackBar(
          content: Text('No budgets found in the previous month'),
        ),
      );
    }
  }

  Future<void> _save() async {
    if (_isSaving) {
      return;
    }
    if (!(_formKey.currentState?.validate() ?? false)) {
      return;
    }

    final int baseIncomeCents = _incomeController.text.trim().isEmpty
        ? 0
        : (MoneyUtils.tryParseCents(_incomeController.text) ?? 0);

    final Map<int, int?> categoryLimits = <int, int?>{};
    for (final MapEntry<int, TextEditingController> entry
        in _limitControllers.entries) {
      final String raw = entry.value.text.trim();
      if (raw.isEmpty) {
        categoryLimits[entry.key] = null;
      } else {
        final int cents = MoneyUtils.tryParseCents(raw) ?? 0;
        categoryLimits[entry.key] = cents > 0 ? cents : null;
      }
    }

    setState(() => _isSaving = true);
    try {
      await widget.controller.saveMonthSetup(
        baseIncomeCents: baseIncomeCents,
        categoryLimits: categoryLimits,
      );
      if (mounted) {
        Navigator.of(context).pop(true);
      }
    } finally {
      if (mounted) {
        setState(() => _isSaving = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme colors = theme.colorScheme;
    final String currency = widget.controller.settings.currencySymbol;
    final String monthTitle = MonthDateUtils.formatMonthLabel(
      widget.controller.selectedMonthKey,
    );

    return Scaffold(
      appBar: AppBar(
        title: Text('Budget • $monthTitle'),
        actions: <Widget>[
          TextButton.icon(
            key: const Key('copy_previous_month_button'),
            onPressed: _copyFromPreviousMonth,
            icon: const Icon(Icons.content_copy_outlined, size: 18),
            label: const Text('Copy prev'),
          ),
        ],
      ),
      body: Form(
        key: _formKey,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        'Monthly Income',
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Set your base salary or allowance for $monthTitle. Any income transactions you log are added on top.',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: colors.onSurfaceVariant,
                        ),
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        key: const Key('budget_base_income_field'),
                        controller: _incomeController,
                        keyboardType: const TextInputType.numberWithOptions(
                          decimal: true,
                        ),
                        decoration: InputDecoration(
                          labelText: 'Base Monthly Income',
                          prefixText: '$currency ',
                          hintText: '0.00',
                        ),
                        validator: Validators.nonNegativeOptionalAmount,
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 20),
              Builder(
                builder: (BuildContext innerContext) {
                  int allocatedCents = 0;
                  for (final TextEditingController ctrl
                      in _limitControllers.values) {
                    allocatedCents += MoneyUtils.parseOrZero(ctrl.text);
                  }
                  return Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: <Widget>[
                      Expanded(
                        child: Text(
                          'Category Budget Limits',
                          style: theme.textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        'Total: ${MoneyUtils.formatCents(allocatedCents, symbol: currency)}',
                        key: const Key('budget_allocated_total'),
                        style: theme.textTheme.labelLarge?.copyWith(
                          color: colors.primary,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  );
                },
              ),
              const SizedBox(height: 4),
              Text(
                'Leave a category blank for unlimited spending (no bar cap or alerts).',
                style: theme.textTheme.bodySmall?.copyWith(
                  color: colors.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 12),
              ...widget.controller.categories.map((BudgetCategory category) {
                final int? id = category.id;
                if (id == null) {
                  return const SizedBox.shrink();
                }
                final TextEditingController ctrl = _limitControllers[id]!;
                return Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: Row(
                    children: <Widget>[
                      CategoryIconBadge(
                        icon: category.icon,
                        color: category.color,
                        size: 40,
                        iconSize: 20,
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: TextFormField(
                          key: Key('budget_limit_field_$id'),
                          controller: ctrl,
                          keyboardType: const TextInputType.numberWithOptions(
                            decimal: true,
                          ),
                          onChanged: (_) => setState(() {}),
                          decoration: InputDecoration(
                            labelText: category.name,
                            prefixText: '$currency ',
                            hintText: 'Unlimited',
                            suffixIcon: ctrl.text.isEmpty
                                ? null
                                : IconButton(
                                    key: Key('clear_budget_limit_$id'),
                                    tooltip: 'Set unlimited',
                                    onPressed: () {
                                      setState(() => ctrl.clear());
                                    },
                                    icon: const Icon(Icons.close, size: 18),
                                  ),
                          ),
                          validator: Validators.nonNegativeOptionalAmount,
                        ),
                      ),
                    ],
                  ),
                );
              }),
              const SizedBox(height: 16),
              FilledButton.icon(
                key: const Key('budget_setup_save_button'),
                onPressed: _isSaving ? null : _save,
                icon: const Icon(Icons.check_rounded),
                label: const Text('Save Monthly Budget'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
