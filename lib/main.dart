import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'models/note.dart';
import 'services/storage_service.dart';
import 'themes/app_themes.dart';
import 'screens/home_screen.dart';
import 'widgets/sidebar.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final storageService = StorageService();
  await storageService.init();
  runApp(StickyNotesApp(storageService: storageService));
}

class StickyNotesApp extends StatelessWidget {
  final StorageService storageService;

  const StickyNotesApp({super.key, required this.storageService});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'The Tactile Planner',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFFfec330),
          brightness: Brightness.light,
        ),
        textTheme: GoogleFonts.beVietnamProTextTheme(),
      ),
      darkTheme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFFfec330),
          brightness: Brightness.dark,
        ),
        textTheme: GoogleFonts.beVietnamProTextTheme(ThemeData.dark().textTheme),
      ),
      themeMode: ThemeMode.light,
      home: MainScreen(storageService: storageService),
    );
  }
}

class MainScreen extends StatefulWidget {
  final StorageService storageService;

  const MainScreen({super.key, required this.storageService});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  List<Note> _notes = [];
  late AppTheme _currentTheme;
  bool _isLoading = true;
  NavigationTab _currentTab = NavigationTab.board;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    final notes = await widget.storageService.loadNotes();
    final themeName = await widget.storageService.loadTheme();
    setState(() {
      _notes = notes;
      _currentTheme = AppThemes.getTheme(themeName);
      _isLoading = false;
    });
  }

  List<Note> _getFilteredNotes() {
    switch (_currentTab) {
      case NavigationTab.board:
        return _notes.where((n) => !n.isArchived && !n.isDeleted).toList();
      case NavigationTab.archive:
        return _notes.where((n) => n.isArchived && !n.isDeleted).toList();
      case NavigationTab.templates:
        return _notes.where((n) => n.isArchived && !n.isDeleted).toList();
      case NavigationTab.trash:
        return _notes.where((n) => n.isDeleted).toList();
    }
  }

  Future<void> _saveNote(Note note) async {
    final existingIndex = _notes.indexWhere((n) => n.id == note.id);
    if (existingIndex >= 0) {
      setState(() {
        _notes[existingIndex] = note;
      });
    } else {
      setState(() {
        _notes.add(note);
      });
    }
    await widget.storageService.saveNotes(_notes);
  }

  Future<void> _deleteNote(String id) async {
    final index = _notes.indexWhere((n) => n.id == id);
    if (index >= 0) {
      final updatedNote = _notes[index].copyWith(
        isDeleted: true,
        updatedAt: DateTime.now(),
      );
      await _saveNote(updatedNote);
    }
  }

  Future<void> _archiveNote(String id) async {
    final index = _notes.indexWhere((n) => n.id == id);
    if (index >= 0) {
      final updatedNote = _notes[index].copyWith(
        isArchived: true,
        updatedAt: DateTime.now(),
      );
      await _saveNote(updatedNote);
    }
  }

  Future<void> _restoreNote(String id) async {
    final index = _notes.indexWhere((n) => n.id == id);
    if (index >= 0) {
      final updatedNote = _notes[index].copyWith(
        isArchived: false,
        isDeleted: false,
        updatedAt: DateTime.now(),
      );
      await _saveNote(updatedNote);
    }
  }

  Future<void> _permanentlyDeleteNote(String id) async {
    setState(() {
      _notes.removeWhere((n) => n.id == id);
    });
    await widget.storageService.saveNotes(_notes);
  }

  Future<void> _toggleComplete(bool value, Note note) async {
    final updatedNote = note.copyWith(
      isCompleted: value,
      updatedAt: DateTime.now(),
    );
    await _saveNote(updatedNote);
  }

  Future<void> _changeTheme(String themeId) async {
    final newTheme = AppThemes.getTheme(themeId);
    await widget.storageService.saveTheme(themeId);
    setState(() {
      _currentTheme = newTheme;
    });
  }

  void _onTabChanged(NavigationTab tab) {
    setState(() {
      _currentTab = tab;
    });
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return Scaffold(
        backgroundColor: const Color(0xFFfdf8f6),
        body: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.sticky_note_2,
                size: 64,
                color: Color(0xFFfec330),
              ),
              const SizedBox(height: 24),
              Text(
                'Loading...',
                style: GoogleFonts.epilogue(
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                  color: const Color(0xFF393836),
                ),
              ),
            ],
          ),
        ),
      );
    }

    return Theme(
      data: _currentTheme.themeData,
      child: HomeScreen(
        theme: _currentTheme,
        notes: _getFilteredNotes(),
        onSaveNote: _saveNote,
        onDeleteNote: _currentTab == NavigationTab.trash ? _permanentlyDeleteNote : _deleteNote,
        onArchiveNote: _archiveNote,
        onRestoreNote: _restoreNote,
        onToggleComplete: _toggleComplete,
        onThemeSelected: _changeTheme,
        currentTab: _currentTab,
        onTabChanged: _onTabChanged,
      ),
    );
  }
}
