import 'package:material_ui/material_ui.dart';

import '../models/budget_summary.dart';
import '../models/category.dart';
import '../services/pocket_plan_controller.dart';
import '../theme/app_colors.dart';
import '../utils/date_utils.dart';
import '../utils/money_utils.dart';
import '../widgets/category_breakdown_bar.dart';
import '../widgets/category_icon_badge.dart';
import '../widgets/empty_state_card.dart';
import '../widgets/month_switcher_bar.dart';
import 'category_form_dialog.dart';
import 'category_transactions_screen.dart';
import 'monthly_budget_setup_screen.dart';

enum _CategoriesTab { breakdown, manage }

/// Spending breakdown by category and category budget/management screen.
class CategoriesScreen extends StatefulWidget {
  const CategoriesScreen({
    super.key,
    required this.controller,
  });

  final PocketPlanController controller;

  @override
  State<CategoriesScreen> createState() => _CategoriesScreenState();
}

class _CategoriesScreenState extends State<CategoriesScreen> {
  _CategoriesTab _activeTab = _CategoriesTab.breakdown;

  Future<void> _openBudgetSetup() async {
    await Navigator.of(context).push<bool>(
      MaterialPageRoute<bool>(
        builder: (_) => MonthlyBudgetSetupScreen(controller: widget.controller),
      ),
    );
  }

  Future<void> _openCategoryDialog({BudgetCategory? existing}) async {
    await showDialog<bool>(
      context: context,
      builder: (_) => CategoryFormDialog(
        controller: widget.controller,
        existing: existing,
      ),
    );
  }

  Future<void> _confirmDeleteCategory(BudgetCategory category) async {
    final int? id = category.id;
    if (id == null || category.isFallback) {
      return;
    }
    final bool? confirmed = await showDialog<bool>(
      context: context,
      builder: (BuildContext dialogContext) => AlertDialog(
        title: Text('Delete "${category.name}"?'),
        content: Text(
          'Any transactions in ${category.name} will be moved to Other. Category budget limits for ${category.name} will be removed.',
        ),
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
      final int moved = await widget.controller.deleteCategory(id);
      if (mounted) {
        final ScaffoldMessengerState messenger = ScaffoldMessenger.of(context);
        messenger.clearSnackBars();
        messenger.showSnackBar(
          SnackBar(
            content: Text(
              moved == 0
                  ? 'Deleted ${category.name}'
                  : 'Deleted ${category.name} ($moved moved to Other)',
            ),
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme colors = theme.colorScheme;
    final Brightness brightness = theme.brightness;

    return ListenableBuilder(
      listenable: widget.controller,
      builder: (BuildContext context, _) {
        final MonthSummary summary = widget.controller.monthSummary;
        final String currency = widget.controller.settings.currencySymbol;
        final String monthLabel = MonthDateUtils.formatMonthLabel(
          widget.controller.selectedMonthKey,
        );

        final List<CategorySpendStatus> spendingCategories = summary
            .categoryStatuses
            .where((CategorySpendStatus s) => s.spentCents > 0)
            .toList(growable: false);

        final List<CategorySpendStatus> limitedCategories = summary
            .categoryStatuses
            .where((CategorySpendStatus s) => s.hasLimit)
            .toList(growable: false);

        final int onTrackCount = limitedCategories
            .where(
              (CategorySpendStatus s) => !s.isWarning && !s.isAtOrOverLimit,
            )
            .length;
        final int nearLimitCount = limitedCategories
            .where((CategorySpendStatus s) => s.isWarning)
            .length;
        final int overBudgetCount = limitedCategories
            .where((CategorySpendStatus s) => s.isAtOrOverLimit)
            .length;

        return Scaffold(
          appBar: AppBar(
            title: const Text(
              'Categories',
              style: TextStyle(fontWeight: FontWeight.w800),
            ),
            actions: <Widget>[
              IconButton(
                key: const Key('categories_add_button'),
                tooltip: 'Add category',
                onPressed: () => _openCategoryDialog(),
                icon: const Icon(Icons.add_rounded),
              ),
              IconButton(
                key: const Key('categories_budget_setup_button'),
                tooltip: 'Monthly budget setup',
                onPressed: _openBudgetSetup,
                icon: const Icon(Icons.tune_rounded),
              ),
            ],
          ),
          body: ListView(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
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
              SegmentedButton<_CategoriesTab>(
                segments: const <ButtonSegment<_CategoriesTab>>[
                  ButtonSegment<_CategoriesTab>(
                    value: _CategoriesTab.breakdown,
                    label: Text('Breakdown'),
                    icon: Icon(Icons.pie_chart_outline_rounded),
                  ),
                  ButtonSegment<_CategoriesTab>(
                    value: _CategoriesTab.manage,
                    label: Text('Budgets & Manage'),
                    icon: Icon(Icons.edit_note_rounded),
                  ),
                ],
                selected: <_CategoriesTab>{_activeTab},
                onSelectionChanged: (Set<_CategoriesTab> selected) {
                  setState(() => _activeTab = selected.first);
                },
              ),
              const SizedBox(height: 16),
              if (_activeTab == _CategoriesTab.breakdown) ...<Widget>[
                if (spendingCategories.isEmpty)
                  EmptyStateCard(
                    icon: Icons.bar_chart_rounded,
                    title: 'No spending in $monthLabel',
                    subtitle:
                        'Log expenses to see your category spending breakdown.',
                  )
                else ...<Widget>[
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(14),
                      child: Row(
                        children: <Widget>[
                          Expanded(
                            child: Text(
                              'Total Spent: ${MoneyUtils.formatCents(summary.totalSpentCents, symbol: currency)}',
                              style: AppColors.tabular(
                                theme.textTheme.titleSmall?.copyWith(
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                            ),
                          ),
                          Text(
                            '${spendingCategories.length} active',
                            style: theme.textTheme.labelMedium?.copyWith(
                              color: colors.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  ...spendingCategories.map(
                    (CategorySpendStatus status) => Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: CategoryBreakdownBar(
                        status: status,
                        totalSpentCents: summary.totalSpentCents,
                        currencySymbol: currency,
                        onTap: status.category.id == null
                            ? null
                            : () {
                                Navigator.of(context).push<void>(
                                  MaterialPageRoute<void>(
                                    builder: (_) => CategoryTransactionsScreen(
                                      controller: widget.controller,
                                      categoryId: status.category.id!,
                                    ),
                                  ),
                                );
                              },
                      ),
                    ),
                  ),
                ],
              ] else ...<Widget>[
                if (limitedCategories.isNotEmpty) ...<Widget>[
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: <Widget>[
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: <Widget>[
                              Text(
                                'Monthly Budgets',
                                style: theme.textTheme.titleMedium?.copyWith(
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                              Text(
                                '${limitedCategories.length} active limits',
                                style: theme.textTheme.labelSmall?.copyWith(
                                  color: colors.onSurfaceVariant,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 12),
                          Row(
                            children: <Widget>[
                              Expanded(
                                child: _StatusCountTile(
                                  label: 'On track',
                                  count: onTrackCount,
                                  color: colors.primary,
                                ),
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: _StatusCountTile(
                                  label: 'Near limit',
                                  count: nearLimitCount,
                                  color: AppColors.warningColor(brightness),
                                ),
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: _StatusCountTile(
                                  label: 'Over budget',
                                  count: overBudgetCount,
                                  color: AppColors.overBudgetColor(brightness),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                ],
                Row(
                  children: <Widget>[
                    Expanded(
                      child: FilledButton.tonalIcon(
                        onPressed: _openBudgetSetup,
                        icon: const Icon(Icons.tune_rounded),
                        label: const Text('Edit Limits & Income'),
                      ),
                    ),
                    const SizedBox(width: 10),
                    FilledButton.icon(
                      onPressed: () => _openCategoryDialog(),
                      icon: const Icon(Icons.add_rounded),
                      label: const Text('New'),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                ...widget.controller.categories.map((BudgetCategory category) {
                  final CategorySpendStatus status = summary.categoryStatuses
                      .firstWhere(
                        (CategorySpendStatus s) =>
                            s.category.id == category.id,
                        orElse: () => CategorySpendStatus(
                          category: category,
                          spentCents: 0,
                          limitCents: null,
                          transactionCount: 0,
                        ),
                      );
                  final String limitLabel = status.hasLimit
                      ? 'Limit: ${MoneyUtils.formatCents(status.limitCents!, symbol: currency)}'
                      : 'Unlimited';

                  final Color? barColor;
                  if (!status.hasLimit) {
                    barColor = null;
                  } else if (status.isAtOrOverLimit) {
                    barColor = AppColors.overBudgetColor(brightness);
                  } else if (status.isWarning) {
                    barColor = AppColors.warningColor(brightness);
                  } else {
                    barColor = colors.primary;
                  }

                  return Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: Card(
                      child: InkWell(
                        borderRadius: BorderRadius.circular(16),
                        onTap: category.id == null
                            ? null
                            : () {
                                Navigator.of(context).push<void>(
                                  MaterialPageRoute<void>(
                                    builder: (_) => CategoryTransactionsScreen(
                                      controller: widget.controller,
                                      categoryId: category.id!,
                                    ),
                                  ),
                                );
                              },
                        child: Padding(
                          padding: const EdgeInsets.all(14),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: <Widget>[
                              Row(
                                children: <Widget>[
                                  CategoryIconBadge(
                                    icon: category.icon,
                                    color: category.color,
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: <Widget>[
                                        Text(
                                          category.name,
                                          style: theme.textTheme.titleSmall
                                              ?.copyWith(
                                                fontWeight: FontWeight.w700,
                                              ),
                                        ),
                                        const SizedBox(height: 2),
                                        Text(
                                          '$limitLabel • Spent ${MoneyUtils.formatCents(status.spentCents, symbol: currency)}',
                                          style: AppColors.tabular(
                                            theme.textTheme.bodySmall?.copyWith(
                                              color: colors.onSurfaceVariant,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  IconButton(
                                    key: Key('edit_category_${category.id}'),
                                    tooltip: 'Edit ${category.name}',
                                    onPressed: () =>
                                        _openCategoryDialog(existing: category),
                                    icon: const Icon(
                                      Icons.edit_outlined,
                                      size: 20,
                                    ),
                                  ),
                                  if (!category.isFallback)
                                    IconButton(
                                      key: Key('delete_category_${category.id}'),
                                      tooltip: 'Delete ${category.name}',
                                      onPressed: () =>
                                          _confirmDeleteCategory(category),
                                      icon: const Icon(
                                        Icons.delete_outline,
                                        size: 20,
                                      ),
                                    ),
                                ],
                              ),
                              if (status.hasLimit && barColor != null) ...<Widget>[
                                const SizedBox(height: 10),
                                ClipRRect(
                                  borderRadius: BorderRadius.circular(999),
                                  child: LinearProgressIndicator(
                                    value: status.usageRatio!.clamp(0.0, 1.0),
                                    minHeight: 7,
                                    backgroundColor:
                                        colors.surfaceContainerHighest,
                                    valueColor:
                                        AlwaysStoppedAnimation<Color>(barColor),
                                  ),
                                ),
                              ],
                            ],
                          ),
                        ),
                      ),
                    ),
                  );
                }),
              ],
            ],
          ),
        );
      },
    );
  }
}

class _StatusCountTile extends StatelessWidget {
  const _StatusCountTile({
    required this.label,
    required this.count,
    required this.color,
  });

  final String label;
  final int count;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 6),
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Column(
        children: <Widget>[
          Text(
            label,
            style: theme.textTheme.labelSmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 2),
          Text(
            '$count',
            style: AppColors.tabular(
              theme.textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.w800,
                color: color,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
