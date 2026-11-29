import 'package:essay_trainer/core/database/preset_repository.dart';
import 'package:essay_trainer/core/theme/app_theme.dart';
import 'package:essay_trainer/features/presets/preset_library_page.dart';
import 'package:essay_trainer/models/enums.dart';
import 'package:essay_trainer/models/prompt_preset.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('empty presets offers a create action', (tester) async {
    await tester.binding.setSurfaceSize(const Size(420, 1000));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.themeFor(AppTheme.fallbackScheme(Brightness.light)),
        home: PresetLibraryPage(presets: _EmptyPresetRepository()),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('新建预设'), findsOneWidget);
  });

  testWidgets('swipe deletes the preset after the repository confirms', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(420, 1000));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    final presets = _PresetRepo([_preset('p1')]);
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.themeFor(AppTheme.fallbackScheme(Brightness.light)),
        home: PresetLibraryPage(presets: presets),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('A Simple Prompt'), findsOneWidget);
    await tester.drag(find.text('A Simple Prompt'), const Offset(-600, 0));
    await tester.pumpAndSettle();

    expect(find.text('删除这道预设？'), findsOneWidget);
    await tester.tap(find.widgetWithText(FilledButton, '删除'));
    await tester.pumpAndSettle();

    expect(presets.deleted, ['p1']);
    expect(find.text('A Simple Prompt'), findsNothing);
  });

  testWidgets('a failed delete keeps the preset in the list', (tester) async {
    await tester.binding.setSurfaceSize(const Size(420, 1000));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    final presets = _PresetRepo([_preset('p1')], failDelete: true);
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.themeFor(AppTheme.fallbackScheme(Brightness.light)),
        home: PresetLibraryPage(presets: presets),
      ),
    );
    await tester.pumpAndSettle();

    await tester.drag(find.text('A Simple Prompt'), const Offset(-600, 0));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, '删除'));
    await tester.pumpAndSettle();

    expect(find.text('删除失败，请稍后重试。'), findsOneWidget);
    expect(find.text('A Simple Prompt'), findsOneWidget);
  });
}

class _EmptyPresetRepository implements PresetRepository {
  @override
  Future<List<PromptPreset>> all() async => const [];

  @override
  Future<void> save(PromptPreset preset) async {}

  @override
  Future<void> delete(String id) async {}
}

class _PresetRepo implements PresetRepository {
  _PresetRepo(this.items, {this.failDelete = false});

  final List<PromptPreset> items;
  final bool failDelete;
  final List<String> deleted = [];

  @override
  Future<List<PromptPreset>> all() async => List.unmodifiable(items);

  @override
  Future<void> save(PromptPreset preset) async => items.add(preset);

  @override
  Future<void> delete(String id) async {
    if (failDelete) throw StateError('delete failed');
    deleted.add(id);
    items.removeWhere((preset) => preset.id == id);
  }
}

PromptPreset _preset(String id) {
  return PromptPreset(
    id: id,
    name: 'A Simple Prompt',
    language: EssayLanguage.english,
    genre: EssayGenre.other,
    promptText: 'Write about a small decision. At least 120 words.',
    rubricText: '',
    maxScore: 25,
    createdAt: DateTime.utc(2026, 1, 1),
  );
}
