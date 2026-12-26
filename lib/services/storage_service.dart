import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../logic/game_controller.dart';

class StorageService {
  static const String _gameKey = 'saved_sudoku_game';
  static const String _settingsKey = 'sudoku_settings';

  static Future<void> saveGame({
    required GameController controller,
    required int elapsedSeconds,
    required int mistakes,
  }) async {
    final prefs = await SharedPreferences.getInstance();

    final data = {
      'difficulty': controller.difficulty,
      'solution': controller.solution,
      'board': controller.board.map((row) {
        return row.map((cell) {
          return {
            'value': cell.value,
            'isFixed': cell.isFixed,
            'notes': cell.notes.toList(),
          };
        }).toList();
      }).toList(),
      'selectedRow': controller.selectedRow,
      'selectedCol': controller.selectedCol,
      'notesMode': controller.notesMode,
      'elapsedSeconds': elapsedSeconds,
      'mistakes': mistakes,
    };

    await prefs.setString(_gameKey, jsonEncode(data));
  }

  static Future<Map<String, dynamic>?> loadGame() async {
    final prefs = await SharedPreferences.getInstance();

    final savedData = prefs.getString(_gameKey);

    if (savedData == null) return null;

    return jsonDecode(savedData) as Map<String, dynamic>;
  }

  static Future<void> deleteSavedGame() async {
    final prefs = await SharedPreferences.getInstance();

    await prefs.remove(_gameKey);
  }

  static Future<void> saveSettings({
    required bool soundEffects,
    required bool showTimer,
    required bool showMistakes,
    required bool confirmRestart,
  }) async {
    final prefs = await SharedPreferences.getInstance();

    final settings = {
      'soundEffects': soundEffects,
      'showTimer': showTimer,
      'showMistakes': showMistakes,
      'confirmRestart': confirmRestart,
    };

    await prefs.setString(_settingsKey, jsonEncode(settings));
  }

  static Future<Map<String, dynamic>> loadSettings() async {
    final prefs = await SharedPreferences.getInstance();

    final savedSettings = prefs.getString(_settingsKey);

    if (savedSettings == null) {
      return {'soundEffects': true, 'showTimer': true, 'showMistakes': true, 'confirmRestart': true};
    }

    return jsonDecode(savedSettings) as Map<String, dynamic>;
  }
}
