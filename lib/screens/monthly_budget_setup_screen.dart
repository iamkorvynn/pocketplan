import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../models/category.dart';
import '../models/category_budget.dart';
import '../services/pocket_plan_controller.dart';
import '../theme/app_colors.dart';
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
  static const int _stepperStepCents = 10000; // 100 units per tap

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
      final String text = (limit != null && limit > 0)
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

  void _stepLimit(TextEditingController ctrl, int deltaCents) {
    final int current = MoneyUtils.parseOrZero(ctrl.text);
    final int next = math.max(0, current + deltaCents);
    setState(() {
      ctrl.text = next > 0 ? MoneyUtils.centsToEditableString(next) : '';
    });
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
    final Brightness brightness = theme.brightness;
    final String currency = widget.controller.settings.currencySymbol;
    final String monthTitle = MonthDateUtils.formatMonthLabel(
      widget.controller.selectedMonthKey,
    );

    final int incomeCents = MoneyUtils.parseOrZero(_incomeController.text);
    int allocatedCents = 0;
    for (final TextEditingController ctrl in _limitControllers.values) {
      allocatedCents += MoneyUtils.parseOrZero(ctrl.text);
    }
    final int unallocatedCents = incomeCents - allocatedCents;
    final double? allocRatio =
        incomeCents > 0 ? allocatedCents / incomeCents : null;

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
          padding: const EdgeInsets.fromLTRB(16, 10, 16, 28),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: <Widget>[
                          Expanded(
                            child: Text(
                              'Monthly Income',
                              style: theme.textTheme.titleMedium?.copyWith(
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 9,
                              vertical: 3,
                            ),
                            decoration: BoxDecoration(
                              color: AppColors.incomeContainerColor(brightness),
                              borderRadius: BorderRadius.circular(999),
                            ),
                            child: Text(
                              'Net Pay',
                              style: theme.textTheme.labelSmall?.copyWith(
                                color: AppColors.incomeColor(brightness),
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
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
                        onChanged: (_) => setState(() {}),
                        keyboardType: const TextInputType.numberWithOptions(
                          decimal: true,
                        ),
                        style: AppColors.tabular(
                          theme.textTheme.titleLarge?.copyWith(
                            fontWeight: FontWeight.w800,
                          ),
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
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: <Widget>[
                  Expanded(
                    child: Text(
                      'Category Budget Limits',
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                  Text(
                    '${widget.controller.categories.length} categories',
                    style: theme.textTheme.labelMedium?.copyWith(
                      color: colors.onSurfaceVariant,
                    ),
                  ),
                ],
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
                  padding: const EdgeInsets.only(bottom: 10),
                  child: Card(
                    child: Padding(
                      padding: const EdgeInsets.all(12),
                      child: Row(
                        children: <Widget>[
                          CategoryIconBadge(
                            icon: category.icon,
                            color: category.color,
                            size: 40,
                            iconSize: 20,
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: TextFormField(
                              key: Key('budget_limit_field_$id'),
                              controller: ctrl,
                              keyboardType:
                                  const TextInputType.numberWithOptions(
                                    decimal: true,
                                  ),
                              onChanged: (_) => setState(() {}),
                              style: AppColors.tabular(
                                theme.textTheme.bodyLarge?.copyWith(
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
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
                                        icon: const Icon(
                                          Icons.close_rounded,
                                          size: 18,
                                        ),
                                      ),
                              ),
                              validator: Validators.nonNegativeOptionalAmount,
                            ),
                          ),
                          const SizedBox(width: 6),
                          IconButton.filledTonal(
                            key: Key('dec_budget_limit_$id'),
                            tooltip: 'Decrease ${category.name} limit',
                            onPressed: () =>
                                _stepLimit(ctrl, -_stepperStepCents),
                            visualDensity: VisualDensity.compact,
                            icon: const Icon(Icons.remove_rounded, size: 18),
                          ),
                          const SizedBox(width: 4),
                          IconButton.filledTonal(
                            key: Key('inc_budget_limit_$id'),
                            tooltip: 'Increase ${category.name} limit',
                            onPressed: () =>
                                _stepLimit(ctrl, _stepperStepCents),
                            visualDensity: VisualDensity.compact,
                            icon: const Icon(Icons.add_rounded, size: 18),
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              }),
              const SizedBox(height: 12),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: <Widget>[
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: <Widget>[
                          Expanded(
                            child: Text(
                              'Total Budget Summary',
                              style: theme.textTheme.titleSmall?.copyWith(
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Flexible(
                            child: FittedBox(
                              fit: BoxFit.scaleDown,
                              alignment: Alignment.centerRight,
                              child: Text(
                                'Total: ${MoneyUtils.formatCents(allocatedCents, symbol: currency)}',
                                key: const Key('budget_allocated_total'),
                                style: AppColors.tabular(
                                  theme.textTheme.labelLarge?.copyWith(
                                    color: colors.primary,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                      if (allocRatio != null) ...<Widget>[
                        const SizedBox(height: 10),
                        ClipRRect(
                          borderRadius: BorderRadius.circular(999),
                          child: LinearProgressIndicator(
                            value: allocRatio.clamp(0.0, 1.0),
                            minHeight: 8,
                            backgroundColor: colors.surfaceContainerHighest,
                            valueColor: AlwaysStoppedAnimation<Color>(
                              allocRatio > 1.0
                                  ? AppColors.overBudgetColor(brightness)
                                  : colors.primary,
                            ),
                          ),
                        ),
                        const SizedBox(height: 10),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: <Widget>[
                            Expanded(
                              child: Text(
                                'Remaining Unallocated',
                                style: theme.textTheme.bodySmall?.copyWith(
                                  color: colors.onSurfaceVariant,
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Flexible(
                              child: FittedBox(
                                fit: BoxFit.scaleDown,
                                alignment: Alignment.centerRight,
                                child: Text(
                                  MoneyUtils.formatCents(
                                    unallocatedCents,
                                    symbol: currency,
                                  ),
                                  style: AppColors.tabular(
                                    theme.textTheme.titleSmall?.copyWith(
                                      fontWeight: FontWeight.w800,
                                      color: unallocatedCents < 0
                                          ? AppColors.overBudgetColor(
                                              brightness,
                                            )
                                          : AppColors.incomeColor(brightness),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 18),
              FilledButton.icon(
                key: const Key('budget_setup_save_button'),
                onPressed: _isSaving ? null : _save,
                icon: const Icon(Icons.check_circle_outline_rounded),
                label: const Text('Save Monthly Budget'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
