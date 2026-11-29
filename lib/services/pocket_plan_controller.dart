import 'package:material_ui/material_ui.dart';

import '../models/app_settings.dart';
import '../models/budget_summary.dart';
import '../models/budget_transaction.dart';
import '../models/category.dart';
import '../models/category_budget.dart';
import '../models/month_income.dart';
import '../models/transaction_type.dart';
import '../utils/budget_calculator.dart';
import '../utils/date_utils.dart';
import 'budget_service.dart';
import 'category_service.dart';
import 'database_helper.dart';
import 'notification_service.dart';
import 'settings_service.dart';
import 'transaction_service.dart';

/// Central reactive state coordinator for PocketPlan.
class PocketPlanController extends ChangeNotifier {
  PocketPlanController({
    DatabaseHelper? dbHelper,
    CategoryService? categoryService,
    TransactionService? transactionService,
    BudgetService? budgetService,
    SettingsService? settingsService,
    ReminderScheduler? reminderScheduler,
    DateTime Function()? nowProvider,
  }) : _nowProvider = nowProvider ?? DateTime.now,
       _reminderScheduler = reminderScheduler ?? LocalNotificationService() {
    final DatabaseHelper helper = dbHelper ?? DatabaseHelper();
    _dbHelper = helper;
    _categoryService = categoryService ?? CategoryService(helper);
    _transactionService = transactionService ?? TransactionService(helper);
    _budgetService = budgetService ?? BudgetService(helper);
    _settingsService = settingsService ?? SettingsService(helper);
    _selectedMonthKey = MonthDateUtils.toCalendarMonthKey(_nowProvider());
    _monthSummary = MonthSummary(
      monthKey: _selectedMonthKey,
      baseIncomeCents: 0,
      incomeEntriesCents: 0,
      totalSpentCents: 0,
      totalBudgetLimitCents: 0,
      categoryStatuses: const <CategorySpendStatus>[],
      alerts: const <BudgetAlert>[],
      recentTransactions: const <BudgetTransaction>[],
    );
    _statsOverview = const StatsOverview(
      sixMonthTrend: <MonthlyTrendPoint>[],
      topCategoriesOverall: <CategorySpendStatus>[],
      averageDailySpendCents: 0,
      savingsRate: null,
      biggestExpense: null,
      monthlyHistory: <MonthlyHistoryEntry>[],
      totalOverallSpentCents: 0,
    );
  }

  late final DatabaseHelper _dbHelper;
  late final CategoryService _categoryService;
  late final TransactionService _transactionService;
  late final BudgetService _budgetService;
  late final SettingsService _settingsService;
  final ReminderScheduler _reminderScheduler;
  final DateTime Function() _nowProvider;

  AppSettings _settings = const AppSettings();
  late String _selectedMonthKey;
  List<BudgetCategory> _categories = const <BudgetCategory>[];
  List<BudgetTransaction> _monthTransactions = const <BudgetTransaction>[];
  List<CategoryBudget> _monthBudgets = const <CategoryBudget>[];
  MonthIncome? _monthIncome;
  late MonthSummary _monthSummary;
  late StatsOverview _statsOverview;
  bool _isLoading = true;
  bool _initialized = false;

  AppSettings get settings => _settings;
  String get selectedMonthKey => _selectedMonthKey;
  List<BudgetCategory> get categories => _categories;
  List<BudgetTransaction> get monthTransactions => _monthTransactions;
  List<CategoryBudget> get monthBudgets => _monthBudgets;
  MonthIncome? get monthIncome => _monthIncome;
  MonthSummary get monthSummary => _monthSummary;
  StatsOverview get statsOverview => _statsOverview;
  bool get isLoading => _isLoading;
  bool get isInitialized => _initialized;

  /// Loads initial settings, categories, and selected month data.
  Future<void> initialize() async {
    _isLoading = true;
    notifyListeners();

    _settings = await _settingsService.loadSettings();
    _selectedMonthKey = MonthDateUtils.monthKeyForDate(
      _nowProvider(),
      monthStartDay: _settings.monthStartDay,
    );
    await _reminderScheduler.initialize();
    await _refreshAll();

    _initialized = true;
    _isLoading = false;
    notifyListeners();
  }

  /// Refreshes all data from SQLite for the current [selectedMonthKey].
  Future<void> reload() async {
    await _refreshAll();
    notifyListeners();
  }

  /// Navigates to [monthKey] (`yyyy-MM`) and refreshes month summary & stats.
  Future<void> selectMonth(String monthKey) async {
    if (monthKey == _selectedMonthKey) {
      return;
    }
    await _refreshAll(monthKey: monthKey);
    notifyListeners();
  }

  /// Moves to the previous month cycle.
  Future<void> goToPreviousMonth() =>
      selectMonth(MonthDateUtils.previousMonthKey(_selectedMonthKey));

  /// Moves to the next month cycle.
  Future<void> goToNextMonth() =>
      selectMonth(MonthDateUtils.nextMonthKey(_selectedMonthKey));

  /// Returns `true` when [selectedMonthKey] matches the active current cycle.
  bool get isSelectedMonthCurrent => MonthDateUtils.isCurrentCycle(
    _selectedMonthKey,
    monthStartDay: _settings.monthStartDay,
    now: _nowProvider(),
  );

  /// Jumps back to the active current month cycle.
  Future<void> jumpToCurrentMonth() {
    final String currentKey = MonthDateUtils.monthKeyForDate(
      _nowProvider(),
      monthStartDay: _settings.monthStartDay,
    );
    return selectMonth(currentKey);
  }

  /// Returns the matching [BudgetCategory] for [id], or `null` if not found.
  BudgetCategory? categoryById(int? id) {
    if (id == null) {
      return null;
    }
    for (final BudgetCategory category in _categories) {
      if (category.id == id) {
        return category;
      }
    }
    return null;
  }

  /// Returns the fallback `Other` category if available.
  BudgetCategory? get fallbackCategory {
    for (final BudgetCategory category in _categories) {
      if (category.isFallback) {
        return category;
      }
    }
    return _categories.isNotEmpty ? _categories.last : null;
  }

  /// Returns expense transactions for [categoryId] in the selected month cycle.
  List<BudgetTransaction> transactionsForCategoryInSelectedMonth(
    int categoryId,
  ) {
    final int? fallbackId = fallbackCategory?.id;
    final Set<int> validIds = <int>{
      for (final BudgetCategory c in _categories)
        if (c.id != null) c.id!,
    };
    return _monthTransactions
        .where((BudgetTransaction tx) {
          if (tx.type != TransactionType.expense) {
            return false;
          }
          final int? resolvedId =
              (tx.categoryId != null && validIds.contains(tx.categoryId))
                  ? tx.categoryId
                  : fallbackId;
          return resolvedId == categoryId;
        })
        .toList(growable: false);
  }

  /// Adds a new transaction and refreshes summaries.
  Future<BudgetTransaction> addTransaction(BudgetTransaction tx) async {
    final BudgetTransaction saved = await _transactionService.addTransaction(
      tx,
    );
    await _refreshAll();
    notifyListeners();
    return saved;
  }

  /// Updates an existing transaction and refreshes summaries.
  Future<BudgetTransaction> updateTransaction(BudgetTransaction tx) async {
    final BudgetTransaction updated =
        await _transactionService.updateTransaction(tx);
    await _refreshAll();
    notifyListeners();
    return updated;
  }

  /// Deletes the transaction with [id] and refreshes summaries.
  Future<void> deleteTransaction(int id) async {
    await _transactionService.deleteTransaction(id);
    await _refreshAll();
    notifyListeners();
  }

  /// Creates a new custom category and refreshes summaries.
  Future<BudgetCategory> createCategory({
    required String name,
    required int colorValue,
    required int iconCodePoint,
  }) async {
    final BudgetCategory created = await _categoryService.createCategory(
      name: name,
      colorValue: colorValue,
      iconCodePoint: iconCodePoint,
    );
    await _refreshAll();
    notifyListeners();
    return created;
  }

  /// Updates an existing category's name, color, or icon.
  Future<BudgetCategory> updateCategory(BudgetCategory category) async {
    final BudgetCategory updated = await _categoryService.updateCategory(
      category,
    );
    await _refreshAll();
    notifyListeners();
    return updated;
  }

  /// Deletes [categoryId], reassigning its transactions to `Other`.
  Future<int> deleteCategory(int categoryId) async {
    final int moved = await _categoryService.deleteCategory(categoryId);
    await _refreshAll();
    notifyListeners();
    return moved;
  }

  /// Saves base monthly income and category limits for [selectedMonthKey].
  Future<void> saveMonthSetup({
    required int baseIncomeCents,
    required Map<int, int?> categoryLimits,
  }) async {
    await _budgetService.saveMonthSetup(
      monthKey: _selectedMonthKey,
      baseIncomeCents: baseIncomeCents,
      categoryLimits: categoryLimits,
    );
    await _refreshAll();
    notifyListeners();
  }

  /// Copies budget setup from the previous month into [selectedMonthKey].
  Future<bool> copyBudgetsFromPreviousMonth() async {
    final bool copied = await _budgetService.copyFromPreviousMonth(
      _selectedMonthKey,
    );
    if (copied) {
      await _refreshAll();
      notifyListeners();
    }
    return copied;
  }

  /// Updates the display currency symbol.
  Future<void> updateCurrencySymbol(String symbol) async {
    final String trimmed = symbol.trim();
    if (trimmed.isEmpty) {
      return;
    }
    final AppSettings next = _settings.copyWith(currencySymbol: trimmed);
    await _settingsService.saveSettings(next);
    _settings = next;
    notifyListeners();
  }

  /// Updates the month cycle start day (`1..28`) and recalculates current month.
  Future<void> updateMonthStartDay(int day) async {
    final AppSettings next = _settings.copyWith(monthStartDay: day.clamp(1, 28));
    await _settingsService.saveSettings(next);
    await _refreshAll(monthStartDayOverride: next.monthStartDay);
    _settings = next;
    notifyListeners();
  }

  /// Updates the light/dark/system theme preference.
  Future<void> updateThemeMode(ThemeMode mode) async {
    final AppSettings next = _settings.copyWith(themeMode: mode);
    await _settingsService.saveSettings(next);
    _settings = next;
    notifyListeners();
  }

  /// Enables/disables the daily reminder and schedules/cancels the notification.
  ///
  /// Returns `false` if notification permission was denied when enabling.
  Future<bool> setReminder({
    required bool enabled,
    int? hour,
    int? minute,
  }) async {
    final int targetHour = (hour ?? _settings.reminderHour).clamp(0, 23);
    final int targetMinute = (minute ?? _settings.reminderMinute).clamp(0, 59);

    if (enabled) {
      final bool granted = await _reminderScheduler.requestPermission();
      if (!granted) {
        final AppSettings next = _settings.copyWith(
          reminderEnabled: false,
          reminderHour: targetHour,
          reminderMinute: targetMinute,
        );
        await _settingsService.saveSettings(next);
        _settings = next;
        notifyListeners();
        return false;
      }
      await _reminderScheduler.scheduleDailyReminder(
        hour: targetHour,
        minute: targetMinute,
      );
    } else {
      await _reminderScheduler.cancelDailyReminder();
    }

    final AppSettings next = _settings.copyWith(
      reminderEnabled: enabled,
      reminderHour: targetHour,
      reminderMinute: targetMinute,
    );
    await _settingsService.saveSettings(next);
    _settings = next;
    notifyListeners();
    return true;
  }

  /// Wipes all local data, cancels notifications, and restores defaults.
  Future<void> clearAllData() async {
    await _reminderScheduler.cancelDailyReminder();
    _settings = await _settingsService.clearAllData();
    _selectedMonthKey = MonthDateUtils.monthKeyForDate(
      _nowProvider(),
      monthStartDay: _settings.monthStartDay,
    );
    await _refreshAll();
    notifyListeners();
  }

  /// Closes the underlying SQLite connection.
  Future<void> disposeDatabase() => _dbHelper.close();

  Future<void> _refreshAll({
    String? monthKey,
    int? monthStartDayOverride,
  }) async {
    final String targetMonthKey = monthKey ?? _selectedMonthKey;
    final int targetStartDay = monthStartDayOverride ?? _settings.monthStartDay;
    final List<BudgetCategory> loadedCategories =
        await _categoryService.getCategories();
    final List<BudgetTransaction> cycleTransactions =
        await _transactionService.getTransactionsForCycle(
          targetMonthKey,
          monthStartDay: targetStartDay,
        );
    final List<CategoryBudget> cycleBudgets =
        await _budgetService.getBudgetsForMonth(targetMonthKey);
    final MonthIncome? cycleIncome =
        await _budgetService.getMonthIncome(targetMonthKey);

    final List<BudgetTransaction> allTransactions =
        await _transactionService.getAllTransactions();
    final List<MonthIncome> allMonthIncomes =
        await _budgetService.getAllMonthIncomes();
    final List<CategoryBudget> allBudgets =
        await _budgetService.getAllBudgets();

    _selectedMonthKey = targetMonthKey;
    _categories = loadedCategories;
    _monthTransactions = cycleTransactions;
    _monthBudgets = cycleBudgets;
    _monthIncome = cycleIncome;

    _monthSummary = BudgetCalculator.buildMonthSummary(
      monthKey: targetMonthKey,
      categories: loadedCategories,
      transactions: cycleTransactions,
      budgets: cycleBudgets,
      baseIncome: cycleIncome,
    );

    _statsOverview = BudgetCalculator.buildStatsOverview(
      selectedMonthKey: targetMonthKey,
      categories: loadedCategories,
      allTransactions: allTransactions,
      allMonthIncomes: allMonthIncomes,
      allBudgets: allBudgets,
      monthStartDay: targetStartDay,
      now: _nowProvider(),
    );
  }
}
