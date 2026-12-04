import 'package:chrysotile_app/core/l10n/l10n.dart';
import 'dart:io';

import 'package:chrysotile_app/core/notifications/push_service.dart';
import 'package:chrysotile_app/core/storage/offline_store.dart';
import 'package:chrysotile_app/features/feed/feed_providers.dart';
import 'package:chrysotile_app/core/storage/text_scale_store.dart';
import 'package:chrysotile_app/core/theme/appearance_provider.dart';
import 'package:chrysotile_app/core/theme/text_scale_provider.dart';
import 'package:chrysotile_app/features/profile/more_screen.dart';
import 'package:chrysotile_app/features/profile/notifications_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path_provider/path_provider.dart';
import 'package:chrysotile_app/shared/widgets/readable_width.dart';

Map<ThemeMode, String> _themeLabels(AppLocalizations l) => {
      ThemeMode.system: l.themeAuto,
      ThemeMode.light: l.themeLight,
      ThemeMode.dark: l.themeDark,
    };

Map<bool, String> _bodyFontLabels(AppLocalizations l) => {
      false: l.bodyFontApp,
      true: l.bodyFontSerif,
    };

/// '' stands for "same as the phone".
Map<String, String> _languageLabels(AppLocalizations l) => {
      '': l.languageSystem,
      ...appLanguageNames,
    };

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final p = MorePalette.of(context);
    final appearance = ref.watch(appearanceProvider);
    final textScale = ref.watch(textScaleProvider);
    final pushEnabled = ref.watch(pushEnabledProvider);
    final locale = ref.watch(appLocaleProvider);
    final l = context.l10n;

    Widget divider() => Divider(height: 1, color: p.border);

    return Scaffold(
      appBar: AppBar(
        title: Text(
          l.settingsTitle,
          style: const TextStyle(fontWeight: FontWeight.w800),
        ),
      ),
      body: ReadableWidth(child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
        children: [
          _ChoiceRow<double>(
            label: l.settingTextSize,
            value: textScale,
            options: TextScaleStore.labels(l),
            onSave: (v) => ref.read(textScaleProvider.notifier).setScale(v),
          ),
          divider(),
          _ChoiceRow<String>(
            label: l.settingFont,
            value: appearance.font,
            options: {for (final f in AppFonts.uiFonts) f: f},
            optionFont: (f) => f,
            onSave: (v) => ref.read(appearanceProvider.notifier).setFont(v),
          ),
          divider(),
          _ChoiceRow<bool>(
            label: l.settingBodyFont,
            value: appearance.serifBody,
            options: _bodyFontLabels(l),
            optionFont: (v) => v ? AppFonts.serif : appearance.font,
            onSave: (v) =>
                ref.read(appearanceProvider.notifier).setSerifBody(v),
          ),
          divider(),
          _ChoiceRow<ThemeMode>(
            label: l.settingTheme,
            value: appearance.themeMode,
            options: _themeLabels(l),
            onSave: (v) =>
                ref.read(appearanceProvider.notifier).setThemeMode(v),
          ),
          divider(),
          _ChoiceRow<String>(
            label: l.settingLanguage,
            value: locale?.languageCode ?? '',
            options: _languageLabels(l),
            onSave: (v) => ref
                .read(appLocaleProvider.notifier)
                .setLanguage(v.isEmpty ? null : v),
          ),
          divider(),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: Text(
              l.settingPush,
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
            value: pushEnabled.valueOrNull ?? false,
            onChanged: pushEnabled.isLoading
                ? null
                : (on) => _togglePush(context, ref, on),
          ),
          if (pushEnabled.valueOrNull == true) ...[
            Padding(
              padding: const EdgeInsets.only(top: 4, bottom: 4),
              child: Text(
                l.settingPushTopics,
                style: TextStyle(fontSize: 13, color: p.soft),
              ),
            ),
            const _TopicChecklist(),
          ],
          divider(),
          const SizedBox(height: 24),
          const _ClearCacheButton(),
        ],
      )),
    );
  }

  Future<void> _togglePush(
    BuildContext context,
    WidgetRef ref,
    bool on,
  ) async {
    final service = ref.read(pushServiceProvider);
    final messenger = ScaffoldMessenger.of(context);
    final l = context.l10n;
    if (on) {
      final result = await service.enable();
      if (result == PushRegistrationResult.denied) {
        messenger.showSnackBar(
          SnackBar(content: Text(l.pushDeniedSystem)),
        );
      } else if (result != PushRegistrationResult.registered) {
        messenger.showSnackBar(
          SnackBar(content: Text(l.pushEnableFailed)),
        );
      }
    } else {
      await service.disable();
    }
    ref.invalidate(pushEnabledProvider);
  }
}

class _TopicChecklist extends ConsumerWidget {
  const _TopicChecklist();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final topics = ref.watch(pushTopicsProvider).valueOrNull ?? const [];
    return Column(
      children: [
        for (final entry in notificationTopicOptions)
          CheckboxListTile(
            contentPadding: EdgeInsets.zero,
            dense: true,
            controlAffinity: ListTileControlAffinity.leading,
            title: Text(
              notificationTopicLabel(context.l10n, entry.key),
              style: const TextStyle(fontSize: 15),
            ),
            value: topics.contains(entry.key),
            onChanged: (v) => ref
                .read(pushTopicsProvider.notifier)
                .toggle(entry.key, v ?? false),
          ),
      ],
    );
  }
}

/// Row with the current value; tapping opens a bottom sheet with
/// radio options and «Сохранить» / «Отменить», as in the approved mockup.
class _ChoiceRow<T> extends StatelessWidget {
  const _ChoiceRow({
    required this.label,
    required this.value,
    required this.options,
    required this.onSave,
    this.optionFont,
  });

  final String label;
  final T value;
  final Map<T, String> options;
  final ValueChanged<T> onSave;
  final String Function(T)? optionFont;

  @override
  Widget build(BuildContext context) {
    final p = MorePalette.of(context);
    return InkWell(
      onTap: () => _open(context),
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 56),
        child: Row(
          children: [
            Expanded(
              child: Text(
                label,
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: p.text,
                ),
              ),
            ),
            Text(
              options[value] ?? '',
              style: TextStyle(fontSize: 15, color: p.soft),
            ),
            const SizedBox(width: 4),
            Icon(Icons.expand_more, color: p.soft),
          ],
        ),
      ),
    );
  }

  Future<void> _open(BuildContext context) async {
    final p = MorePalette.of(context);
    var picked = value;
    final result = await showModalBottomSheet<T>(
      context: context,
      showDragHandle: true,
      useSafeArea: true,
      backgroundColor: p.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      builder: (sheetContext) => StatefulBuilder(
        builder: (context, setState) => Padding(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 12),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                label,
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w800,
                  color: p.text,
                ),
              ),
              const SizedBox(height: 8),
              RadioGroup<T>(
                groupValue: picked,
                onChanged: (v) {
                  if (v != null) {
                    setState(() => picked = v);
                  }
                },
                child: Column(
                  children: [
                    for (final e in options.entries)
                      RadioListTile<T>(
                        contentPadding: EdgeInsets.zero,
                        value: e.key,
                        title: Text(
                          e.value,
                          style: TextStyle(
                            fontSize: 17,
                            fontFamily: optionFont?.call(e.key),
                            color: p.text,
                          ),
                        ),
                      ),
                  ],
                ),
              ),
              const SizedBox(height: 10),
              FilledButton(
                style: FilledButton.styleFrom(
                  backgroundColor: p.accent,
                  foregroundColor: p.onAccent,
                  minimumSize: const Size.fromHeight(52),
                ),
                onPressed: () => Navigator.of(sheetContext).pop(picked),
                child: Text(
                  context.l10n.save,
                  style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w800),
                ),
              ),
              TextButton(
                style: TextButton.styleFrom(
                  minimumSize: const Size.fromHeight(48),
                ),
                onPressed: () => Navigator.of(sheetContext).pop(),
                child: Text(
                  context.l10n.discard,
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: p.text,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
    if (result != null && result != value) {
      HapticFeedback.selectionClick();
      onSave(result);
    }
  }
}

final _cacheSizeProvider = FutureProvider.autoDispose<int>((ref) async {
  final dir = await getTemporaryDirectory();
  return _dirSize(dir);
});

Future<int> _dirSize(Directory dir) async {
  var total = 0;
  if (!await dir.exists()) {
    return 0;
  }
  await for (final entity in dir.list(recursive: true, followLinks: false)) {
    if (entity is File) {
      try {
        total += await entity.length();
      } catch (_) {}
    }
  }
  return total;
}

class _ClearCacheButton extends ConsumerWidget {
  const _ClearCacheButton();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final p = MorePalette.of(context);
    final size = ref.watch(_cacheSizeProvider).valueOrNull;
    final mb = size == null
        ? ''
        : ' · ${context.l10n.cacheSizeMb((size / (1024 * 1024)).ceil())}';
    return Center(
      child: TextButton(
        style: TextButton.styleFrom(minimumSize: const Size(44, 44)),
        onPressed: () async {
          final dir = await getTemporaryDirectory();
          if (await dir.exists()) {
            await for (final e in dir.list(followLinks: false)) {
              try {
                await e.delete(recursive: true);
              } catch (_) {}
            }
          }
          PaintingBinding.instance.imageCache.clear();
          await AppImageCache.instance.emptyCache();
          ref.invalidate(_cacheSizeProvider);
          // Pictures of saved articles are downloaded again in background.
          ref.read(offlineSyncProvider).resync();
          if (context.mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text(context.l10n.cacheCleared)),
            );
          }
        },
        child: Text(
          '${context.l10n.clearCache}$mb',
          style: TextStyle(fontSize: 14, color: p.soft),
        ),
      ),
    );
  }
}
