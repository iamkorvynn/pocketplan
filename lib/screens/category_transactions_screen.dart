import 'package:material_ui/material_ui.dart';

import '../models/budget_summary.dart';
import '../models/budget_transaction.dart';
import '../models/category.dart';
import '../models/transaction_type.dart';
import '../services/pocket_plan_controller.dart';
import '../utils/date_utils.dart';
import '../utils/money_utils.dart';
import '../widgets/category_budget_progress_tile.dart';
import '../widgets/empty_state_card.dart';
import '../widgets/transaction_tile.dart';
import 'transaction_form_screen.dart';

/// Drill-down screen displaying all transactions for one category in a month.
class CategoryTransactionsScreen extends StatelessWidget {
  const CategoryTransactionsScreen({
    super.key,
    required this.controller,
    required this.categoryId,
  });

  final PocketPlanController controller;
  final int categoryId;

  Future<void> _openForm(
    BuildContext context, {
    BudgetTransaction? existing,
  }) async {
    await Navigator.of(context).push<bool>(
      MaterialPageRoute<bool>(
        builder: (_) => TransactionFormScreen(
          controller: controller,
          existing: existing,
          initialType: TransactionType.expense,
          initialCategoryId: categoryId,
        ),
      ),
    );
  }

  Future<void> _deleteTransaction(
    BuildContext context,
    BudgetTransaction tx,
  ) async {
    final int? id = tx.id;
    if (id == null) {
      return;
    }
    final bool? confirmed = await showDialog<bool>(
      context: context,
      builder: (BuildContext dialogContext) => AlertDialog(
        title: const Text('Delete transaction?'),
        content: const Text('This expense will be permanently removed.'),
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
      await controller.deleteTransaction(id);
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: controller,
      builder: (BuildContext context, _) {
        final BudgetCategory? category = controller.categoryById(categoryId);
        final String currency = controller.settings.currencySymbol;
        final String monthLabel = MonthDateUtils.formatMonthLabel(
          controller.selectedMonthKey,
        );

        if (category == null) {
          return Scaffold(
            appBar: AppBar(title: const Text('Category')),
            body: const Center(child: Text('Category no longer exists.')),
          );
        }

        final CategorySpendStatus status = controller.monthSummary
            .categoryStatuses
            .firstWhere(
              (CategorySpendStatus s) => s.category.id == categoryId,
              orElse: () => CategorySpendStatus(
                category: category,
                spentCents: 0,
                limitCents: null,
                transactionCount: 0,
              ),
            );
        final List<BudgetTransaction> transactions = controller
            .transactionsForCategoryInSelectedMonth(categoryId);

        return Scaffold(
          appBar: AppBar(
            title: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(category.name),
                Text(
                  monthLabel,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
          floatingActionButton: FloatingActionButton.extended(
            heroTag: 'category_transactions_add_fab',
            onPressed: () => _openForm(context),
            icon: const Icon(Icons.add),
            label: Text('Add ${category.name}'),
          ),
          body: ListView(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 96),
            children: <Widget>[
              CategoryBudgetProgressTile(
                status: status,
                currencySymbol: currency,
              ),
              const SizedBox(height: 16),
              Text(
                '${transactions.length} ${transactions.length == 1 ? 'transaction' : 'transactions'} • ${MoneyUtils.formatCents(status.spentCents, symbol: currency)}',
                style: Theme.of(context).textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 10),
              if (transactions.isEmpty)
                EmptyStateCard(
                  icon: category.icon,
                  title: 'No ${category.name} expenses',
                  subtitle: 'No expenses recorded in $monthLabel yet.',
                )
              else
                ...transactions.map(
                  (BudgetTransaction tx) => Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: TransactionTile(
                      transaction: tx,
                      category: category,
                      currencySymbol: currency,
                      onTap: () => _openForm(context, existing: tx),
                      onDelete: () => _deleteTransaction(context, tx),
                    ),
                  ),
                ),
            ],
          ),
        );
      },
    );
  }
}
