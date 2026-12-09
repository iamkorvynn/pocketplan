import 'package:material_ui/material_ui.dart';

import '../models/app_settings.dart';
import '../services/pocket_plan_controller.dart';
import '../theme/app_colors.dart';

/// Preferences screen: currency, month start day, daily reminder, theme, reset.
class SettingsScreen extends StatelessWidget {
  const SettingsScreen({
    super.key,
    required this.controller,
  });

  final PocketPlanController controller;

  Future<void> _pickCurrency(BuildContext context) async {
    final String current = controller.settings.currencySymbol;
    final TextEditingController customController = TextEditingController(
      text: current,
    );
    final String? chosen = await showDialog<String>(
      context: context,
      builder: (BuildContext dialogContext) => AlertDialog(
        title: const Text('Currency Symbol'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              ...AppSettings.currencyPresets.map(
                (({String symbol, String name}) preset) => ListTile(
                  key: Key('currency_preset_${preset.symbol}'),
                  title: Text(preset.name),
                  trailing: preset.symbol == current
                      ? const Icon(Icons.check)
                      : null,
                  onTap: () => Navigator.of(dialogContext).pop(preset.symbol),
                ),
              ),
              const Divider(),
              const SizedBox(height: 8),
              TextField(
                key: const Key('custom_currency_field'),
                controller: customController,
                maxLength: 5,
                decoration: const InputDecoration(
                  labelText: 'Custom symbol',
                  hintText: 'e.g., AED, CHF, ₩',
                  counterText: '',
                ),
              ),
            ],
          ),
        ),
        actions: <Widget>[
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: const Text('Cancel'),
          ),
          FilledButton(
            key: const Key('custom_currency_save'),
            onPressed: () => Navigator.of(dialogContext).pop(
              customController.text.trim(),
            ),
            child: const Text('Apply'),
          ),
        ],
      ),
    );
    customController.dispose();
    if (chosen != null && chosen.isNotEmpty) {
      await controller.updateCurrencySymbol(chosen);
    }
  }

  Future<void> _pickMonthStartDay(BuildContext context) async {
    int selectedDay = controller.settings.monthStartDay;
    final int? chosen = await showDialog<int>(
      context: context,
      builder: (BuildContext dialogContext) => StatefulBuilder(
        builder: (BuildContext innerContext, StateSetter setState) =>
            AlertDialog(
              title: const Text('Month Start Day'),
              content: SizedBox(
                width: double.maxFinite,
                child: SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: <Widget>[
                      Text(
                        selectedDay == 1
                            ? '1st of every calendar month (default)'
                            : 'Starts on day $selectedDay of each month',
                        style: Theme.of(innerContext).textTheme.bodyMedium,
                      ),
                      const SizedBox(height: 12),
                      Wrap(
                        spacing: 6,
                        runSpacing: 6,
                        children: List<Widget>.generate(28, (int i) {
                          final int day = i + 1;
                          return ChoiceChip(
                            key: Key('month_start_day_chip_$day'),
                            label: Text('$day'),
                            selected: selectedDay == day,
                            onSelected: (_) {
                              setState(() => selectedDay = day);
                            },
                          );
                        }),
                      ),
                    ],
                  ),
                ),
              ),
              actions: <Widget>[
                TextButton(
                  onPressed: () => Navigator.of(dialogContext).pop(),
                  child: const Text('Cancel'),
                ),
                FilledButton(
                  key: const Key('month_start_day_save'),
                  onPressed: () => Navigator.of(dialogContext).pop(selectedDay),
                  child: const Text('Save'),
                ),
              ],
            ),
      ),
    );
    if (chosen != null) {
      await controller.updateMonthStartDay(chosen);
    }
  }

  Future<void> _toggleReminder(BuildContext context, bool enabled) async {
    final bool ok = await controller.setReminder(enabled: enabled);
    if (!context.mounted) {
      return;
    }
    if (enabled && !ok) {
      final ScaffoldMessengerState messenger = ScaffoldMessenger.of(context);
      messenger.clearSnackBars();
      messenger.showSnackBar(
        const SnackBar(
          content: Text('Notification permission is required for reminders.'),
        ),
      );
    }
  }

  Future<void> _pickReminderTime(BuildContext context) async {
    final TimeOfDay? picked = await showTimePicker(
      context: context,
      initialTime: controller.settings.reminderTime,
    );
    if (picked == null) {
      return;
    }
    await controller.setReminder(
      enabled: controller.settings.reminderEnabled,
      hour: picked.hour,
      minute: picked.minute,
    );
  }

  Future<void> _confirmClearAll(BuildContext context) async {
    final bool? confirmed = await showDialog<bool>(
      context: context,
      builder: (BuildContext dialogContext) => AlertDialog(
        title: const Text('Clear all data?'),
        content: const Text(
          'This will permanently delete all transactions, monthly incomes, category budgets, custom categories, and preferences.',
        ),
        actions: <Widget>[
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            key: const Key('confirm_clear_all_button'),
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('Clear Everything'),
          ),
        ],
      ),
    );
    if (confirmed == true && context.mounted) {
      await controller.clearAllData();
      if (context.mounted) {
        final ScaffoldMessengerState messenger = ScaffoldMessenger.of(context);
        messenger.clearSnackBars();
        messenger.showSnackBar(
          const SnackBar(content: Text('All local data cleared')),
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
      listenable: controller,
      builder: (BuildContext context, _) {
        final AppSettings settings = controller.settings;

        return Scaffold(
          appBar: AppBar(
            title: const Text(
              'Settings',
              style: TextStyle(fontWeight: FontWeight.w800),
            ),
          ),
          body: ListView(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
            children: <Widget>[
              Text(
                'Preferences',
                style: theme.textTheme.labelLarge?.copyWith(
                  color: colors.primary,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 8),
              Card(
                child: Column(
                  children: <Widget>[
                    ListTile(
                      key: const Key('settings_currency_tile'),
                      leading: _SettingsIconBox(
                        icon: Icons.payments_outlined,
                        brightness: brightness,
                      ),
                      title: const Text(
                        'Currency symbol',
                        style: TextStyle(fontWeight: FontWeight.w600),
                      ),
                      subtitle: Text('Currently "${settings.currencySymbol}"'),
                      trailing: const Icon(Icons.chevron_right_rounded),
                      onTap: () => _pickCurrency(context),
                    ),
                    const Divider(height: 1),
                    ListTile(
                      key: const Key('settings_start_day_tile'),
                      leading: _SettingsIconBox(
                        icon: Icons.event_repeat_outlined,
                        brightness: brightness,
                      ),
                      title: const Text(
                        'Month start day',
                        style: TextStyle(fontWeight: FontWeight.w600),
                      ),
                      subtitle: Text(
                        settings.monthStartDay == 1
                            ? '1st of month'
                            : 'Day ${settings.monthStartDay} of month',
                      ),
                      trailing: const Icon(Icons.chevron_right_rounded),
                      onTap: () => _pickMonthStartDay(context),
                    ),
                    const Divider(height: 1),
                    SwitchListTile(
                      key: const Key('settings_reminder_switch'),
                      secondary: _SettingsIconBox(
                        icon: Icons.notifications_active_outlined,
                        brightness: brightness,
                      ),
                      title: const Text(
                        'Daily spending reminder',
                        style: TextStyle(fontWeight: FontWeight.w600),
                      ),
                      subtitle: const Text(
                        'Local notification to log today\'s expenses',
                      ),
                      value: settings.reminderEnabled,
                      onChanged: (bool val) => _toggleReminder(context, val),
                    ),
                    const Divider(height: 1),
                    ListTile(
                      key: const Key('settings_reminder_time_tile'),
                      leading: _SettingsIconBox(
                        icon: Icons.schedule_rounded,
                        brightness: brightness,
                      ),
                      title: const Text(
                        'Reminder time',
                        style: TextStyle(fontWeight: FontWeight.w600),
                      ),
                      subtitle: Text(settings.formattedReminderTime),
                      trailing: const Icon(Icons.chevron_right_rounded),
                      onTap: () => _pickReminderTime(context),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 18),
              Text(
                'Appearance',
                style: theme.textTheme.labelLarge?.copyWith(
                  color: colors.primary,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 8),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Row(
                        children: <Widget>[
                          _SettingsIconBox(
                            icon: Icons.palette_outlined,
                            brightness: brightness,
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: <Widget>[
                                Text(
                                  'Theme',
                                  style: theme.textTheme.titleSmall?.copyWith(
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                                Text(
                                  'Choose light, dark, or system default',
                                  style: theme.textTheme.bodySmall?.copyWith(
                                    color: colors.onSurfaceVariant,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      SegmentedButton<ThemeMode>(
                        segments: const <ButtonSegment<ThemeMode>>[
                          ButtonSegment<ThemeMode>(
                            value: ThemeMode.system,
                            label: Text('System'),
                          ),
                          ButtonSegment<ThemeMode>(
                            value: ThemeMode.light,
                            label: Text('Light'),
                          ),
                          ButtonSegment<ThemeMode>(
                            value: ThemeMode.dark,
                            label: Text('Dark'),
                          ),
                        ],
                        selected: <ThemeMode>{settings.themeMode},
                        onSelectionChanged: (Set<ThemeMode> selected) {
                          controller.updateThemeMode(selected.first);
                        },
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 18),
              Text(
                'Data Management',
                style: theme.textTheme.labelLarge?.copyWith(
                  color: colors.primary,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 8),
              Card(
                color: AppColors.dangerContainerColor(brightness).withValues(
                  alpha: brightness == Brightness.dark ? 0.3 : 0.35,
                ),
                child: ListTile(
                  key: const Key('settings_clear_all_tile'),
                  leading: Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: AppColors.dangerContainerColor(brightness),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(
                      Icons.delete_forever_outlined,
                      color: AppColors.overBudgetColor(brightness),
                    ),
                  ),
                  title: Text(
                    'Clear all data',
                    style: TextStyle(
                      color: AppColors.overBudgetColor(brightness),
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  subtitle: Text(
                    'Reset transactions, budgets, and categories',
                    style: TextStyle(color: colors.onSurfaceVariant),
                  ),
                  trailing: Icon(
                    Icons.chevron_right_rounded,
                    color: AppColors.overBudgetColor(brightness),
                  ),
                  onTap: () => _confirmClearAll(context),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _SettingsIconBox extends StatelessWidget {
  const _SettingsIconBox({
    required this.icon,
    required this.brightness,
  });

  final IconData icon;
  final Brightness brightness;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 40,
      height: 40,
      decoration: BoxDecoration(
        color: AppColors.primaryPillBg(brightness),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Icon(
        icon,
        size: 20,
        color: AppColors.primaryPillFg(brightness),
      ),
    );
  }
}
