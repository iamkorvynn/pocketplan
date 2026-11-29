# PocketPlan

A local-only monthly budget planner built with Flutter, Material 3, and SQLite. Track monthly income, category budget limits, spending progress, and multi-month history with zero accounts, zero network calls, and an empty initial state.

## Features

- **Monthly Budget Setup:** Configure base monthly income (salary/allowance) and per-category budget limits per month, or copy limits from the previous month.
- **Income & Expense Tracking:** Log income and expense entries with integer-cents precision (`int`), dates, optional notes, and optional payment methods (`Cash`, `Card`, `UPI`, `Other`).
- **Dashboard:** Monthly overview showing total income vs spending, money left, a `CustomPaint` month progress ring, per-category progress bars with over-budget highlighting, recent transactions, and spending alert banners at 80% and 100%+ for limited categories.
- **Category Breakdown & Management:** View spending amounts and percentage shares by category, drill into category transactions for the month with edit/delete, and add, rename, recolor, or delete categories (deleting moves existing transactions to `Other`).
- **Month Navigation & History:** Tap or swipe between months, customize the month start day (`1..28`), and browse monthly income, spent, and saved history.
- **Stats & Trends:** 6-month spending bar chart, top spending categories overall, payment method totals, average daily spend, savings rate, and biggest single expense.
- **Daily Reminders & Settings:** Optional daily local notification via `flutter_local_notifications` (off by default), customizable currency symbol, light/dark/system theme, and full data reset with confirmation.

## Architecture

- `lib/theme/` — Money-green / deep-teal Material 3 light & dark theme tokens.
- `lib/models/` — Immutable models (`BudgetCategory`, `BudgetTransaction`, `CategoryBudget`, `MonthIncome`, `AppSettings`, `MonthSummary`, `StatsOverview`) using integer cents/paise.
- `lib/utils/` — Integer-cents parsing/formatting (`intl`), `yyyy-MM` date/cycle utilities, form validators, and pure `BudgetCalculator`.
- `lib/services/` — SQLite schema (`DatabaseHelper`), CRUD services, `LocalNotificationService`, and reactive `PocketPlanController`.
- `lib/widgets/` — Progress ring, 6-month trend chart, alert banners, breakdown bars, and selectors.
- `lib/screens/` — `HomeShell`, `DashboardScreen`, `TransactionsScreen`, `CategoriesScreen`, `StatsHistoryScreen`, `SettingsScreen`, `TransactionFormScreen`, `MonthlyBudgetSetupScreen`, and `CategoryTransactionsScreen`.

## Build & Verification

```bash
flutter pub get
flutter analyze
flutter test
JAVA_TOOL_OPTIONS="-Djava.net.preferIPv4Stack=true" flutter build apk --release
```
