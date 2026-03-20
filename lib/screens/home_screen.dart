import 'package:flutter/material.dart';
import '../models/note.dart';
import '../themes/app_themes.dart';
import '../widgets/sidebar.dart';
import 'chalkboard_screen.dart';
import 'fridgeboard_screen.dart';
import 'corkboard_screen.dart';
import 'woodendeskscreen.dart';
import 'minimalisttech_screen.dart';
import 'papercork_screen.dart';

class HomeScreen extends StatelessWidget {
  final AppTheme theme;
  final List<Note> notes;
  final Function(Note) onSaveNote;
  final Function(String) onDeleteNote;
  final Function(String)? onArchiveNote;
  final Function(String)? onRestoreNote;
  final Function(bool, Note) onToggleComplete;
  final Function(String) onThemeSelected;
  final NavigationTab currentTab;
  final Function(NavigationTab)? onTabChanged;

  const HomeScreen({
    super.key,
    required this.theme,
    required this.notes,
    required this.onSaveNote,
    required this.onDeleteNote,
    this.onArchiveNote,
    this.onRestoreNote,
    required this.onToggleComplete,
    required this.onThemeSelected,
    this.currentTab = NavigationTab.board,
    this.onTabChanged,
  });

  @override
  Widget build(BuildContext context) {
    switch (theme.id) {
      case AppThemeId.chalkboard:
        return ChalkboardScreen(
          theme: theme,
          notes: notes,
          onSaveNote: onSaveNote,
          onDeleteNote: onDeleteNote,
          onArchiveNote: onArchiveNote,
          onRestoreNote: onRestoreNote,
          onToggleComplete: onToggleComplete,
          onThemeSelected: onThemeSelected,
          currentTab: currentTab,
          onTabChanged: onTabChanged,
        );
      case AppThemeId.fridgeBoard:
        return FridgeBoardScreen(
          theme: theme,
          notes: notes,
          onSaveNote: onSaveNote,
          onDeleteNote: onDeleteNote,
          onArchiveNote: onArchiveNote,
          onRestoreNote: onRestoreNote,
          onToggleComplete: onToggleComplete,
          onThemeSelected: onThemeSelected,
          currentTab: currentTab,
          onTabChanged: onTabChanged,
        );
      case AppThemeId.corkboard:
        return CorkboardScreen(
          theme: theme,
          notes: notes,
          onSaveNote: onSaveNote,
          onDeleteNote: onDeleteNote,
          onArchiveNote: onArchiveNote,
          onRestoreNote: onRestoreNote,
          onToggleComplete: onToggleComplete,
          onThemeSelected: onThemeSelected,
          currentTab: currentTab,
          onTabChanged: onTabChanged,
        );
      case AppThemeId.woodenDesk:
        return WoodenDeskScreen(
          theme: theme,
          notes: notes,
          onSaveNote: onSaveNote,
          onDeleteNote: onDeleteNote,
          onArchiveNote: onArchiveNote,
          onRestoreNote: onRestoreNote,
          onToggleComplete: onToggleComplete,
          onThemeSelected: onThemeSelected,
          currentTab: currentTab,
          onTabChanged: onTabChanged,
        );
      case AppThemeId.minimalistTech:
        return MinimalistTechScreen(
          theme: theme,
          notes: notes,
          onSaveNote: onSaveNote,
          onDeleteNote: onDeleteNote,
          onArchiveNote: onArchiveNote,
          onRestoreNote: onRestoreNote,
          onToggleComplete: onToggleComplete,
          onThemeSelected: onThemeSelected,
          currentTab: currentTab,
          onTabChanged: onTabChanged,
        );
      case AppThemeId.paperCork:
        return PaperCorkScreen(
          theme: theme,
          notes: notes,
          onSaveNote: onSaveNote,
          onDeleteNote: onDeleteNote,
          onArchiveNote: onArchiveNote,
          onRestoreNote: onRestoreNote,
          onToggleComplete: onToggleComplete,
          onThemeSelected: onThemeSelected,
          currentTab: currentTab,
          onTabChanged: onTabChanged,
        );
    }
  }
}
