# PocketPlan

A local-only monthly budget planner built with Flutter and SQLite. Track monthly income, category budget limits, spending progress, and multi-month history without accounts, network calls, or pre-seeded demo data.

## Features

- **Monthly Budget Setup:** Configure base monthly income and per-category budget limits per month.
- **Income & Expense Tracking:** Log income and expense entries with integer-cents precision, dates, optional notes, and optional payment methods (`Cash`, `Card`, `UPI`, `Other`).
- **Dashboard:** At-a-glance monthly income vs spending, money left, progress ring, per-category progress bars, and spending alert banners at 80% and 100% of category limits.
- **Category Breakdown & Management:** View spending share by category, drill into category transactions, and add, rename, recolor, or delete categories (moving deleted category transactions to `Other`).
- **Month Navigation & History:** Swipe or tap across months, customize month start day, and review monthly income, spent, and saved totals.
- **Stats & Trends:** 6-month spending bar chart, top spending categories overall, average daily spend, savings rate, and biggest single expense.
- **Daily Reminders & Settings:** Optional daily local notification reminder, customizable currency symbol, light/dark theme, and full data reset.

## Architecture

- `lib/models/` — Immutable data models and summary structures using integer paise/cents (`int`).
- `lib/utils/` — Money math, `yyyy-MM` date/cycle utilities, validators, and pure budget calculators.
- `lib/services/` — SQLite persistence (`sqflite`), category/transaction/budget/settings services, local notifications, and reactive `PocketPlanController`.
- `lib/widgets/` — Material 3 charts, progress rings, alert banners, and reusable cards.
- `lib/screens/` — Dashboard, Transactions, Categories, Stats & History, Settings, and forms.

## Development

```bash
flutter pub get
flutter analyze
flutter test
JAVA_TOOL_OPTIONS="-Djava.net.preferIPv4Stack=true" flutter build apk --release
```
