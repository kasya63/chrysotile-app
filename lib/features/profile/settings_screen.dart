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

final _textScaleLabels = TextScaleStore.labels;

const _themeLabels = {
  ThemeMode.system: 'Авто',
  ThemeMode.light: 'Светлая',
  ThemeMode.dark: 'Тёмная',
};

const _bodyFontLabels = {
  false: 'Как в приложении',
  true: 'PT Serif (с засечками)',
};

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final p = MorePalette.of(context);
    final appearance = ref.watch(appearanceProvider);
    final textScale = ref.watch(textScaleProvider);
    final pushEnabled = ref.watch(pushEnabledProvider);

    Widget divider() => Divider(height: 1, color: p.border);

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Настройки',
          style: TextStyle(fontWeight: FontWeight.w800),
        ),
      ),
      body: ReadableWidth(child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
        children: [
          _ChoiceRow<double>(
            label: 'Размер текста в новостях',
            value: textScale,
            options: _textScaleLabels,
            onSave: (v) => ref.read(textScaleProvider.notifier).setScale(v),
          ),
          divider(),
          _ChoiceRow<String>(
            label: 'Шрифт',
            value: appearance.font,
            options: {for (final f in AppFonts.uiFonts) f: f},
            optionFont: (f) => f,
            onSave: (v) => ref.read(appearanceProvider.notifier).setFont(v),
          ),
          divider(),
          _ChoiceRow<bool>(
            label: 'Шрифт текста статей',
            value: appearance.serifBody,
            options: _bodyFontLabels,
            optionFont: (v) => v ? AppFonts.serif : appearance.font,
            onSave: (v) =>
                ref.read(appearanceProvider.notifier).setSerifBody(v),
          ),
          divider(),
          _ChoiceRow<ThemeMode>(
            label: 'Тема',
            value: appearance.themeMode,
            options: _themeLabels,
            onSave: (v) =>
                ref.read(appearanceProvider.notifier).setThemeMode(v),
          ),
          divider(),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: const Text(
              'Push-уведомления',
              style: TextStyle(fontWeight: FontWeight.w600),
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
                'Рубрики, о которых присылать уведомления',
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
    if (on) {
      final result = await service.enable();
      if (result == PushRegistrationResult.denied) {
        messenger.showSnackBar(
          const SnackBar(
            content: Text(
              'Уведомления запрещены в настройках телефона. '
              'Разрешите их для Chrysotile News.',
            ),
          ),
        );
      } else if (result != PushRegistrationResult.registered) {
        messenger.showSnackBar(
          const SnackBar(
            content: Text('Не удалось включить уведомления. Попробуйте ещё раз.'),
          ),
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
            title: Text(entry.value, style: const TextStyle(fontSize: 15)),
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
                child: const Text(
                  'Сохранить',
                  style: TextStyle(fontSize: 17, fontWeight: FontWeight.w800),
                ),
              ),
              TextButton(
                style: TextButton.styleFrom(
                  minimumSize: const Size.fromHeight(48),
                ),
                onPressed: () => Navigator.of(sheetContext).pop(),
                child: Text(
                  'Отменить',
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
    final mb = size == null ? '' : ' · ~${(size / (1024 * 1024)).ceil()} МБ';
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
              const SnackBar(content: Text('Кэш очищен')),
            );
          }
        },
        child: Text(
          'Очистить кэш приложения$mb',
          style: TextStyle(fontSize: 14, color: p.soft),
        ),
      ),
    );
  }
}
