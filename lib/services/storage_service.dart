import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/note.dart';

class StorageService {
  static const String _notesKey = 'sticky_notes';
  static const String _themeKey = 'selected_theme';

  late SharedPreferences _prefs;

  Future<void> init() async {
    _prefs = await SharedPreferences.getInstance();
  }

  Future<List<Note>> loadNotes() async {
    final String? notesJson = _prefs.getString(_notesKey);
    if (notesJson == null || notesJson.isEmpty) {
      return [];
    }
    try {
      final List<dynamic> notesList = jsonDecode(notesJson) as List<dynamic>;
      return notesList
          .map((json) => Note.fromJson(json as Map<String, dynamic>))
          .toList();
    } catch (e) {
      return [];
    }
  }

  Future<void> saveNotes(List<Note> notes) async {
    final String notesJson =
        jsonEncode(notes.map((note) => note.toJson()).toList());
    await _prefs.setString(_notesKey, notesJson);
  }

  Future<String> loadTheme() async {
    return _prefs.getString(_themeKey) ?? 'chalkboard';
  }

  Future<void> saveTheme(String themeId) async {
    await _prefs.setString(_themeKey, themeId);
  }
}
