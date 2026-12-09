import 'package:material_ui/material_ui.dart';

import '../models/budget_transaction.dart';
import '../models/category.dart';
import '../models/transaction_type.dart';
import '../services/pocket_plan_controller.dart';
import '../theme/app_colors.dart';
import '../utils/date_utils.dart';
import '../utils/money_utils.dart';
import '../widgets/empty_state_card.dart';
import '../widgets/month_switcher_bar.dart';
import '../widgets/transaction_tile.dart';
import 'transaction_form_screen.dart';

enum _TransactionFilter { all, expenses, income }

/// Full transaction ledger for the selected month with search and filters.
class TransactionsScreen extends StatefulWidget {
  const TransactionsScreen({
    super.key,
    required this.controller,
  });

  final PocketPlanController controller;

  @override
  State<TransactionsScreen> createState() => _TransactionsScreenState();
}

class _TransactionsScreenState extends State<TransactionsScreen> {
  final TextEditingController _searchController = TextEditingController();
  _TransactionFilter _typeFilter = _TransactionFilter.all;
  int? _categoryFilterId;
  String _searchQuery = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _openForm({BudgetTransaction? existing}) async {
    await Navigator.of(context).push<bool>(
      MaterialPageRoute<bool>(
        builder: (_) => TransactionFormScreen(
          controller: widget.controller,
          existing: existing,
        ),
      ),
    );
  }

  Future<void> _confirmDelete(BudgetTransaction tx) async {
    final int? id = tx.id;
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
    if (confirmed == true) {
      await widget.controller.deleteTransaction(id);
    }
  }

  List<BudgetTransaction> _filteredTransactions() {
    final String query = _searchQuery.trim().toLowerCase();
    return widget.controller.monthTransactions
        .where((BudgetTransaction tx) {
          if (_typeFilter == _TransactionFilter.expenses && !tx.isExpense) {
            return false;
          }
          if (_typeFilter == _TransactionFilter.income && !tx.isIncome) {
            return false;
          }
          if (_categoryFilterId != null &&
              (tx.isIncome || tx.categoryId != _categoryFilterId)) {
            return false;
          }
          if (query.isNotEmpty) {
            final String note = (tx.note ?? '').toLowerCase();
            final String catName = tx.isIncome
                ? 'income'
                : (widget.controller.categoryById(tx.categoryId)?.name ?? '')
                    .toLowerCase();
            final String method = (tx.paymentMethod?.label ?? '').toLowerCase();
            if (!note.contains(query) &&
                !catName.contains(query) &&
                !method.contains(query)) {
              return false;
            }
          }
          return true;
        })
        .toList(growable: false);
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme colors = theme.colorScheme;

    return ListenableBuilder(
      listenable: widget.controller,
      builder: (BuildContext context, _) {
        final String currency = widget.controller.settings.currencySymbol;
        final List<BudgetTransaction> filtered = _filteredTransactions();
        final String monthLabel = MonthDateUtils.formatMonthLabel(
          widget.controller.selectedMonthKey,
        );

        int filteredExpenseCents = 0;
        int filteredIncomeCents = 0;
        for (final BudgetTransaction tx in filtered) {
          if (tx.type == TransactionType.expense) {
            filteredExpenseCents += tx.amountCents;
          } else {
            filteredIncomeCents += tx.amountCents;
          }
        }

        return Scaffold(
          appBar: AppBar(
            title: const Text(
              'Transactions',
              style: TextStyle(fontWeight: FontWeight.w800),
            ),
          ),
          floatingActionButton: FloatingActionButton(
            key: const Key('transactions_add_fab'),
            heroTag: 'transactions_add_fab',
            tooltip: 'Add transaction',
            onPressed: () => _openForm(),
            child: const Icon(Icons.add_rounded),
          ),
          body: ListView(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 96),
            children: <Widget>[
              MonthSwitcherBar(
                monthKey: widget.controller.selectedMonthKey,
                monthStartDay: widget.controller.settings.monthStartDay,
                onPrevious: widget.controller.goToPreviousMonth,
                onNext: widget.controller.goToNextMonth,
                onToday: widget.controller.isSelectedMonthCurrent
                    ? null
                    : widget.controller.jumpToCurrentMonth,
              ),
              const SizedBox(height: 12),
              TextField(
                key: const Key('transactions_search_field'),
                controller: _searchController,
                onChanged: (String value) {
                  setState(() => _searchQuery = value);
                },
                decoration: InputDecoration(
                  hintText: 'Search notes, categories, or payment method',
                  prefixIcon: const Icon(Icons.search_rounded),
                  fillColor: theme.cardTheme.color,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(999),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(999),
                    borderSide: BorderSide(
                      color: colors.outlineVariant.withValues(alpha: 0.65),
                    ),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(999),
                    borderSide: BorderSide(color: colors.primary, width: 1.6),
                  ),
                  suffixIcon: _searchQuery.isEmpty
                      ? null
                      : IconButton(
                          tooltip: 'Clear search',
                          onPressed: () {
                            _searchController.clear();
                            setState(() => _searchQuery = '');
                          },
                          icon: const Icon(Icons.close_rounded),
                        ),
                ),
              ),
              const SizedBox(height: 12),
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: <Widget>[
                    ChoiceChip(
                      label: const Text('All'),
                      selected: _typeFilter == _TransactionFilter.all,
                      onSelected: (_) {
                        setState(() => _typeFilter = _TransactionFilter.all);
                      },
                    ),
                    const SizedBox(width: 8),
                    ChoiceChip(
                      label: const Text('Expenses'),
                      selected: _typeFilter == _TransactionFilter.expenses,
                      onSelected: (_) {
                        setState(
                          () => _typeFilter = _TransactionFilter.expenses,
                        );
                      },
                    ),
                    const SizedBox(width: 8),
                    ChoiceChip(
                      label: const Text('Income'),
                      selected: _typeFilter == _TransactionFilter.income,
                      onSelected: (_) {
                        setState(() {
                          _typeFilter = _TransactionFilter.income;
                          _categoryFilterId = null;
                        });
                      },
                    ),
                    if (_typeFilter != _TransactionFilter.income) ...<Widget>[
                      const SizedBox(width: 8),
                      ...widget.controller.categories.map((BudgetCategory cat) {
                        final bool selected = _categoryFilterId == cat.id;
                        return Padding(
                          padding: const EdgeInsets.only(right: 8),
                          child: FilterChip(
                            label: Text(cat.name),
                            selected: selected,
                            onSelected: (bool next) {
                              setState(
                                () => _categoryFilterId = next ? cat.id : null,
                              );
                            },
                          ),
                        );
                      }),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: 12),
              if (widget.controller.monthTransactions.isNotEmpty)
                Container(
                  margin: const EdgeInsets.only(bottom: 10),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 8,
                  ),
                  decoration: BoxDecoration(
                    color: colors.surfaceContainerLow,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    '${filtered.length} ${filtered.length == 1 ? 'entry' : 'entries'} • In: ${MoneyUtils.formatCents(filteredIncomeCents, symbol: currency)} • Out: ${MoneyUtils.formatCents(filteredExpenseCents, symbol: currency)}',
                    style: AppColors.tabular(
                      theme.textTheme.bodySmall?.copyWith(
                        color: colors.onSurfaceVariant,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
              if (widget.controller.monthTransactions.isEmpty)
                EmptyStateCard(
                  icon: Icons.receipt_long_outlined,
                  title: 'No transactions in $monthLabel',
                  subtitle: 'Tap + to add an income or expense entry.',
                  actionLabel: 'Add Transaction',
                  onAction: () => _openForm(),
                )
              else if (filtered.isEmpty)
                EmptyStateCard(
                  icon: Icons.filter_list_off_outlined,
                  title: 'No matching entries',
                  subtitle: 'Try clearing your search or filter chips.',
                  actionLabel: 'Clear filters',
                  onAction: () {
                    _searchController.clear();
                    setState(() {
                      _searchQuery = '';
                      _typeFilter = _TransactionFilter.all;
                      _categoryFilterId = null;
                    });
                  },
                )
              else
                ..._buildGroupedTransactionWidgets(
                  filtered: filtered,
                  currency: currency,
                  theme: theme,
                  colors: colors,
                ),
            ],
          ),
        );
      },
    );
  }

  List<Widget> _buildGroupedTransactionWidgets({
    required List<BudgetTransaction> filtered,
    required String currency,
    required ThemeData theme,
    required ColorScheme colors,
  }) {
    final List<Widget> items = <Widget>[];
    String? currentDateKey;
    for (final BudgetTransaction tx in filtered) {
      final String dateKey = MonthDateUtils.toIsoDate(tx.date);
      if (dateKey != currentDateKey) {
        currentDateKey = dateKey;
        items.add(
          Padding(
            padding: const EdgeInsets.only(top: 8, bottom: 6, left: 2),
            child: Text(
              MonthDateUtils.formatShortDay(tx.date),
              style: theme.textTheme.labelMedium?.copyWith(
                fontWeight: FontWeight.w700,
                color: colors.onSurfaceVariant,
              ),
            ),
          ),
        );
      }
      items.add(
        Padding(
          padding: const EdgeInsets.only(bottom: 10),
          child: TransactionTile(
            transaction: tx,
            category: widget.controller.categoryById(tx.categoryId),
            currencySymbol: currency,
            onTap: () => _openForm(existing: tx),
            onDelete: () => _confirmDelete(tx),
          ),
        ),
      );
    }
    return items;
  }
}
