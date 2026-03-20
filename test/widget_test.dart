import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sticky_notes/models/note.dart';
import 'package:sticky_notes/themes/app_themes.dart';

void main() {
  testWidgets('Note model serialization test', (WidgetTester tester) async {
    final note = Note(
      id: 'test-123',
      title: 'Test Note',
      content: 'This is a test note content',
      color: '#fec330',
    );

    expect(note.id, 'test-123');
    expect(note.title, 'Test Note');
    expect(note.content, 'This is a test note content');
    expect(note.color, '#fec330');
    expect(note.isCompleted, false);
  });

  test('Note JSON serialization', () {
    final note = Note(
      id: 'test-456',
      title: 'JSON Test',
      content: 'Testing serialization',
      color: '#f7a48b',
    );

    final json = note.toJson();
    final restored = Note.fromJson(json);

    expect(restored.id, note.id);
    expect(restored.title, note.title);
    expect(restored.content, note.content);
    expect(restored.color, note.color);
  });

  test('AppThemes returns correct theme', () {
    final theme = AppThemes.getTheme('chalkboard');
    expect(theme.id, AppThemeId.chalkboard);
    expect(theme.displayName, 'ChalkBoard');
  });

  test('All themes are available', () {
    expect(AppThemes.allThemes.length, 6);
    expect(AppThemes.getTheme('chalkboard').name, 'chalkboard');
    expect(AppThemes.getTheme('fridgeBoard').name, 'fridgeBoard');
    expect(AppThemes.getTheme('corkboard').name, 'corkboard');
    expect(AppThemes.getTheme('woodenDesk').name, 'woodenDesk');
    expect(AppThemes.getTheme('minimalistTech').name, 'minimalistTech');
    expect(AppThemes.getTheme('paperCork').name, 'paperCork');
  });
}
