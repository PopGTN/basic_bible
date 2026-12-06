import 'package:basic_bible/l10n/app_localizations.dart';
import 'package:basic_bible/src/features/prayer/application/prayer_reminder.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// The reminder's text in the app's current language.
PrayerReminderText prayerReminderText(AppLocalizations t) => (
  title: t.prayerReminderNotificationTitle,
  body: t.prayerReminderNotificationBody,
  channelName: t.prayerReminderTitle,
  openAction: t.openAction,
);

/// The same, for code with no BuildContext (app start).
PrayerReminderText prayerReminderTextFor(String languageCode) {
  final locale = Locale(languageCode);
  return prayerReminderText(
    lookupAppLocalizations(
      AppLocalizations.delegate.isSupported(locale)
          ? locale
          : const Locale('en'),
    ),
  );
}

Future<void> showPrayerReminderSheet(BuildContext context) =>
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (context) => const _PrayerReminderSheet(),
    );

class _PrayerReminderSheet extends ConsumerStatefulWidget {
  const _PrayerReminderSheet();

  @override
  ConsumerState<_PrayerReminderSheet> createState() =>
      _PrayerReminderSheetState();
}

class _PrayerReminderSheetState extends ConsumerState<_PrayerReminderSheet> {
  bool _busy = false;
  bool _denied = false;

  Future<void> _enable({TimeOfDay? time}) async {
    final t = AppLocalizations.of(context)!;
    setState(() {
      _busy = true;
      _denied = false;
    });
    final ok = await ref
        .read(prayerReminderProvider.notifier)
        .enable(prayerReminderText(t), time: time);
    if (mounted) {
      setState(() {
        _busy = false;
        _denied = !ok;
      });
    }
  }

  Future<void> _pickTime(TimeOfDay current) async {
    final time = await showTimePicker(context: context, initialTime: current);
    if (time != null && mounted) await _enable(time: time);
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    final settings = ref.watch(prayerReminderProvider);
    final theme = Theme.of(context);

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.only(bottom: 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            SwitchListTile(
              secondary: const Icon(Icons.notifications_outlined),
              title: Text(t.prayerReminderTitle),
              subtitle: Text(t.prayerReminderSubtitle),
              value: settings.enabled,
              onChanged: _busy
                  ? null
                  : (on) => on
                        ? _enable()
                        : ref.read(prayerReminderProvider.notifier).disable(),
            ),
            ListTile(
              leading: const Icon(Icons.schedule),
              title: Text(t.prayerReminderTime),
              trailing: Text(
                settings.time.format(context),
                style: theme.textTheme.titleMedium,
              ),
              onTap: _busy ? null : () => _pickTime(settings.time),
            ),
            if (_denied)
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
                child: Text(
                  t.prayerReminderDenied,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.error,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
