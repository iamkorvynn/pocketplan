import 'package:material_ui/material_ui.dart';

import '../models/budget_summary.dart';
import '../models/budget_transaction.dart';
import '../services/pocket_plan_controller.dart';
import '../theme/app_colors.dart';
import '../widgets/category_budget_progress_tile.dart';
import '../widgets/empty_state_card.dart';
import '../widgets/month_switcher_bar.dart';
import '../widgets/spending_alert_banner.dart';
import '../widgets/summary_overview_card.dart';
import '../widgets/transaction_tile.dart';
import 'category_transactions_screen.dart';
import 'monthly_budget_setup_screen.dart';
import 'transaction_form_screen.dart';

/// Main monthly overview screen: summary, progress ring, alerts, budgets, and recent entries.
class DashboardScreen extends StatelessWidget {
  const DashboardScreen({
    super.key,
    required this.controller,
    this.onViewAllTransactions,
    this.onOpenStatsHistory,
  });

  final PocketPlanController controller;
  final VoidCallback? onViewAllTransactions;
  final VoidCallback? onOpenStatsHistory;

  Future<void> _openQuickAdd(BuildContext context) async {
    await Navigator.of(context).push<bool>(
      MaterialPageRoute<bool>(
        builder: (_) => TransactionFormScreen(controller: controller),
      ),
    );
  }

  Future<void> _openBudgetSetup(BuildContext context) async {
    await Navigator.of(context).push<bool>(
      MaterialPageRoute<bool>(
        builder: (_) => MonthlyBudgetSetupScreen(controller: controller),
      ),
    );
  }

  Future<void> _openEditTransaction(
    BuildContext context,
    BudgetTransaction tx,
  ) async {
    await Navigator.of(context).push<bool>(
      MaterialPageRoute<bool>(
        builder: (_) => TransactionFormScreen(
          controller: controller,
          existing: tx,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme colors = theme.colorScheme;
    final Brightness brightness = theme.brightness;

    return ListenableBuilder(
      listenable: controller,
      builder: (BuildContext context, _) {
        final MonthSummary summary = controller.monthSummary;
        final String currency = controller.settings.currencySymbol;
        final List<CategorySpendStatus> activeCategories = summary
            .categoryStatuses
            .where(
              (CategorySpendStatus s) => s.hasLimit || s.spentCents > 0,
            )
            .toList(growable: false);

        return Scaffold(
          appBar: AppBar(
            title: Row(
              children: <Widget>[
                Container(
                  width: 34,
                  height: 34,
                  decoration: BoxDecoration(
                    color: AppColors.primaryPillBg(brightness),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(
                    Icons.account_balance_wallet_rounded,
                    size: 19,
                    color: AppColors.primaryPillFg(brightness),
                  ),
                ),
                const SizedBox(width: 10),
                Text(
                  'PocketPlan',
                  style: TextStyle(
                    fontWeight: FontWeight.w800,
                    color: colors.primary,
                  ),
                ),
              ],
            ),
            actions: <Widget>[
              IconButton(
                key: const Key('dashboard_budget_setup_button'),
                tooltip: 'Monthly budget setup',
                onPressed: () => _openBudgetSetup(context),
                icon: const Icon(Icons.tune_rounded),
              ),
            ],
          ),
          floatingActionButton: FloatingActionButton.extended(
            key: const Key('dashboard_quick_add_fab'),
            heroTag: 'dashboard_quick_add_fab',
            onPressed: () => _openQuickAdd(context),
            icon: const Icon(Icons.add_rounded),
            label: const Text('Quick Add'),
          ),
          body: ListView(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 96),
            children: <Widget>[
              MonthSwitcherBar(
                monthKey: controller.selectedMonthKey,
                monthStartDay: controller.settings.monthStartDay,
                onPrevious: controller.goToPreviousMonth,
                onNext: controller.goToNextMonth,
                onTapMonth: onOpenStatsHistory,
                onToday: controller.isSelectedMonthCurrent
                    ? null
                    : controller.jumpToCurrentMonth,
              ),
              const SizedBox(height: 14),
              SummaryOverviewCard(
                summary: summary,
                currencySymbol: currency,
                onSetupBudget: () => _openBudgetSetup(context),
              ),
              if (summary.alerts.isNotEmpty) ...<Widget>[
                const SizedBox(height: 14),
                SpendingAlertBanner(
                  alerts: summary.alerts,
                  currencySymbol: currency,
                ),
              ],
              const SizedBox(height: 22),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: <Widget>[
                  Expanded(
                    child: Text(
                      'Category Budgets',
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                  TextButton(
                    onPressed: () => _openBudgetSetup(context),
                    child: const Text('Set limits'),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              if (activeCategories.isEmpty)
                EmptyStateCard(
                  icon: Icons.pie_chart_outline_rounded,
                  title: 'No category spending or limits yet',
                  subtitle:
                      'Set monthly budget limits or log an expense to track category progress.',
                  actionLabel: 'Set Monthly Budget',
                  onAction: () => _openBudgetSetup(context),
                )
              else
                ...activeCategories.map(
                  (CategorySpendStatus status) => Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: CategoryBudgetProgressTile(
                      status: status,
                      currencySymbol: currency,
                      onTap: status.category.id == null
                          ? null
                          : () {
                              Navigator.of(context).push<void>(
                                MaterialPageRoute<void>(
                                  builder: (_) => CategoryTransactionsScreen(
                                    controller: controller,
                                    categoryId: status.category.id!,
                                  ),
                                ),
                              );
                            },
                    ),
                  ),
                ),
              const SizedBox(height: 18),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: <Widget>[
                  Expanded(
                    child: Text(
                      'Recent Transactions',
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                  if (onViewAllTransactions != null &&
                      controller.monthTransactions.isNotEmpty)
                    TextButton(
                      onPressed: onViewAllTransactions,
                      child: const Text('View all'),
                    ),
                ],
              ),
              const SizedBox(height: 8),
              if (summary.recentTransactions.isEmpty)
                EmptyStateCard(
                  icon: Icons.receipt_long_outlined,
                  title: 'Nothing logged this month',
                  subtitle:
                      'Tap Quick Add to record your first income or expense.',
                  actionLabel: 'Add Transaction',
                  onAction: () => _openQuickAdd(context),
                )
              else
                ...summary.recentTransactions.map(
                  (BudgetTransaction tx) => Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: TransactionTile(
                      transaction: tx,
                      category: controller.categoryById(tx.categoryId),
                      currencySymbol: currency,
                      onTap: () => _openEditTransaction(context, tx),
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
