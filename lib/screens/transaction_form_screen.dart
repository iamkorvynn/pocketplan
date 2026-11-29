import 'package:material_ui/material_ui.dart';

import '../models/budget_transaction.dart';
import '../models/category.dart';
import '../models/payment_method.dart';
import '../models/transaction_type.dart';
import '../services/pocket_plan_controller.dart';
import '../utils/date_utils.dart';
import '../utils/money_utils.dart';
import '../utils/validators.dart';
import '../widgets/category_selector.dart';
import '../widgets/payment_method_selector.dart';

/// Add/Edit screen for income and expense transactions.
///
/// Uses [SingleChildScrollView] + [Column] so every [FormField] stays mounted
/// and participates in validation regardless of scroll offset.
class TransactionFormScreen extends StatefulWidget {
  const TransactionFormScreen({
    super.key,
    required this.controller,
    this.existing,
    this.initialType = TransactionType.expense,
    this.initialCategoryId,
  });

  final PocketPlanController controller;
  final BudgetTransaction? existing;
  final TransactionType initialType;
  final int? initialCategoryId;

  @override
  State<TransactionFormScreen> createState() => _TransactionFormScreenState();
}

class _TransactionFormScreenState extends State<TransactionFormScreen> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  late TransactionType _type;
  late TextEditingController _amountController;
  late TextEditingController _noteController;
  late DateTime _selectedDate;
  int? _selectedCategoryId;
  PaymentMethod? _paymentMethod;
  bool _isSaving = false;

  bool get _isEditing => widget.existing != null;

  @override
  void initState() {
    super.initState();
    final BudgetTransaction? existing = widget.existing;
    _type = existing?.type ?? widget.initialType;
    _amountController = TextEditingController(
      text: existing != null
          ? MoneyUtils.centsToEditableString(existing.amountCents)
          : '',
    );
    _noteController = TextEditingController(text: existing?.note ?? '');
    _selectedDate = existing?.date ?? _defaultDateForSelectedMonth();
    _paymentMethod = existing?.paymentMethod;

    final List<BudgetCategory> categories = widget.controller.categories;
    _selectedCategoryId =
        existing?.categoryId ??
        widget.initialCategoryId ??
        (categories.isNotEmpty ? categories.first.id : null);
  }

  DateTime _defaultDateForSelectedMonth() {
    final DateTime now = DateTime.now();
    final ({DateTime start, DateTime end}) range =
        MonthDateUtils.cycleRangeForMonth(
          widget.controller.selectedMonthKey,
          monthStartDay: widget.controller.settings.monthStartDay,
        );
    final DateTime today = DateTime(now.year, now.month, now.day);
    if (!today.isBefore(range.start) && !today.isAfter(range.end)) {
      return today;
    }
    return range.start;
  }

  @override
  void dispose() {
    _amountController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(2000, 1, 1),
      lastDate: DateTime(2100, 12, 31),
    );
    if (picked != null && mounted) {
      setState(() {
        _selectedDate = DateTime(picked.year, picked.month, picked.day);
      });
    }
  }

  Future<void> _save() async {
    if (_isSaving) {
      return;
    }
    if (!(_formKey.currentState?.validate() ?? false)) {
      return;
    }
    final int? amountCents = MoneyUtils.tryParseCents(_amountController.text);
    if (amountCents == null || amountCents <= 0) {
      return;
    }

    if (_type == TransactionType.expense && _selectedCategoryId == null) {
      return;
    }

    setState(() => _isSaving = true);
    try {
      final BudgetTransaction? existing = widget.existing;
      final String trimmedNote = _noteController.text.trim();
      final BudgetTransaction tx = BudgetTransaction(
        id: existing?.id,
        type: _type,
        amountCents: amountCents,
        categoryId: _type == TransactionType.expense
            ? _selectedCategoryId
            : null,
        date: _selectedDate,
        note: trimmedNote.isEmpty ? null : trimmedNote,
        paymentMethod: _paymentMethod,
        createdAtMs:
            existing?.createdAtMs ?? DateTime.now().millisecondsSinceEpoch,
      );

      if (_isEditing) {
        await widget.controller.updateTransaction(tx);
      } else {
        await widget.controller.addTransaction(tx);
      }
      if (mounted) {
        Navigator.of(context).pop(true);
      }
    } finally {
      if (mounted) {
        setState(() => _isSaving = false);
      }
    }
  }

  Future<void> _confirmDelete() async {
    final int? id = widget.existing?.id;
    if (id == null) {
      return;
    }
    final bool? confirmed = await showDialog<bool>(
      context: context,
      builder: (BuildContext dialogContext) => AlertDialog(
        title: const Text('Delete transaction?'),
        content: const Text('This entry will be permanently removed.'),
        actions: <Widget>[
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (confirmed == true && mounted) {
      await widget.controller.deleteTransaction(id);
      if (mounted) {
        Navigator.of(context).pop(true);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final String currency = widget.controller.settings.currencySymbol;
    final List<BudgetCategory> categories = widget.controller.categories;

    return Scaffold(
      appBar: AppBar(
        title: Text(_isEditing ? 'Edit Transaction' : 'Add Transaction'),
        actions: <Widget>[
          if (_isEditing)
            IconButton(
              key: const Key('tx_form_delete_button'),
              tooltip: 'Delete transaction',
              onPressed: _confirmDelete,
              icon: const Icon(Icons.delete_outline),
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
              SegmentedButton<TransactionType>(
                segments: const <ButtonSegment<TransactionType>>[
                  ButtonSegment<TransactionType>(
                    value: TransactionType.expense,
                    label: Text('Expense'),
                    icon: Icon(Icons.north_east_rounded),
                  ),
                  ButtonSegment<TransactionType>(
                    value: TransactionType.income,
                    label: Text('Income'),
                    icon: Icon(Icons.south_west_rounded),
                  ),
                ],
                selected: <TransactionType>{_type},
                onSelectionChanged: (Set<TransactionType> selected) {
                  setState(() => _type = selected.first);
                },
              ),
              const SizedBox(height: 20),
              TextFormField(
                key: const Key('tx_amount_field'),
                controller: _amountController,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                decoration: InputDecoration(
                  labelText: 'Amount',
                  prefixText: '$currency ',
                  hintText: '0.00',
                ),
                validator: Validators.positiveAmount,
                autofocus: !_isEditing,
              ),
              const SizedBox(height: 16),
              if (_type == TransactionType.expense) ...<Widget>[
                Text(
                  'Category',
                  style: theme.textTheme.labelLarge,
                ),
                const SizedBox(height: 8),
                CategorySelector(
                  categories: categories,
                  selectedCategoryId: _selectedCategoryId,
                  onChanged: (int id) {
                    setState(() => _selectedCategoryId = id);
                  },
                ),
                const SizedBox(height: 16),
              ],
              InkWell(
                key: const Key('tx_date_picker_tile'),
                borderRadius: BorderRadius.circular(12),
                onTap: _pickDate,
                child: InputDecorator(
                  decoration: const InputDecoration(
                    labelText: 'Date',
                    suffixIcon: Icon(Icons.calendar_today_outlined),
                  ),
                  child: Text(MonthDateUtils.formatDisplayDate(_selectedDate)),
                ),
              ),
              const SizedBox(height: 16),
              TextFormField(
                key: const Key('tx_note_field'),
                controller: _noteController,
                textCapitalization: TextCapitalization.sentences,
                maxLength: 80,
                decoration: const InputDecoration(
                  labelText: 'Note (optional)',
                  hintText: 'e.g., Groceries, Monthly salary',
                  counterText: '',
                ),
              ),
              const SizedBox(height: 16),
              Text(
                'Payment method (optional)',
                style: theme.textTheme.labelLarge,
              ),
              const SizedBox(height: 8),
              PaymentMethodSelector(
                selected: _paymentMethod,
                onChanged: (PaymentMethod? next) {
                  setState(() => _paymentMethod = next);
                },
              ),
              const SizedBox(height: 28),
              FilledButton.icon(
                key: const Key('tx_save_button'),
                onPressed: _isSaving ? null : _save,
                icon: const Icon(Icons.check_rounded),
                label: Text(_isEditing ? 'Save Changes' : 'Add Entry'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
