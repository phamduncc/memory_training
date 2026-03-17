import 'package:flutter/material.dart';

class AppConstants {
  static const Map<int, String> ranks = {
    1: 'Beginner',
    5: 'Focused',
    10: 'Brain Master',
    20: 'Memory Expert',
  };

  static String getRank(int level) {
    String rank = 'Beginner';
    for (var entry in ranks.entries) {
      if (level >= entry.key) rank = entry.value;
    }
    return rank;
  }

  static String getRankEmoji(int level) {
    if (level >= 20) return '👑';
    if (level >= 10) return '🧠';
    if (level >= 5) return '🎯';
    return '🌱';
  }

  static const List<String> cardEmojis = [
    '🐶', '🐱', '🐭', '🐹', '🐰', '🦊', '🐻', '🐼',
    '🐨', '🐯', '🦁', '🐮', '🐷', '🐸', '🍎', '🍌',
    '🍓', '🚗', '⭐', '🎈', '🌈', '🎸', '🎯', '🏀',
    '🎹', '🎲', '🌺', '🦋', '🍕', '🎂', '🎁', '🔔',
    '🌙', '☀️', '🍉', '🥑', '🦄', '🐝', '🐳', '🦀',
    '🍩', '🎵', '🚀', '💎', '🌻', '🍄', '🦜', '🐧',
    '🎪', '🏰',
  ];

  static const int memoryCardsMaxLevel = 10;

  static Map<int, Map<String, dynamic>> memoryCardsLevels = {
    1:  {'rows': 2, 'cols': 2, 'pairs': 2,  'showTime': 3, 'name': 'Tiny',        'difficulty': 'Very Easy'},
    2:  {'rows': 2, 'cols': 3, 'pairs': 3,  'showTime': 3, 'name': 'Small',       'difficulty': 'Easy'},
    3:  {'rows': 2, 'cols': 4, 'pairs': 4,  'showTime': 4, 'name': 'Short',       'difficulty': 'Easy'},
    4:  {'rows': 3, 'cols': 4, 'pairs': 6,  'showTime': 4, 'name': 'Medium',      'difficulty': 'Medium'},
    5:  {'rows': 4, 'cols': 4, 'pairs': 8,  'showTime': 5, 'name': 'Standard',    'difficulty': 'Medium'},
    6:  {'rows': 4, 'cols': 5, 'pairs': 10, 'showTime': 5, 'name': 'Large',       'difficulty': 'Hard'},
    7:  {'rows': 5, 'cols': 4, 'pairs': 10, 'showTime': 5, 'name': 'Wide',        'difficulty': 'Hard'},
    8:  {'rows': 5, 'cols': 6, 'pairs': 15, 'showTime': 6, 'name': 'Big',         'difficulty': 'Very Hard'},
    9:  {'rows': 6, 'cols': 6, 'pairs': 18, 'showTime': 7, 'name': 'Huge',        'difficulty': 'Expert'},
    10: {'rows': 6, 'cols': 7, 'pairs': 21, 'showTime': 8, 'name': 'Insane',      'difficulty': 'Master'},
  };

  static const List<Color> gameColors = [
    Color(0xFFE53935), // Red
    Color(0xFF43A047), // Green
    Color(0xFF1E88E5), // Blue
    Color(0xFFFDD835), // Yellow
    Color(0xFFFF9800), // Orange
    Color(0xFF8E24AA), // Purple
    Color(0xFFE91E63), // Pink
    Color(0xFF00897B), // Teal
    Color(0xFF00ACC1), // Cyan
    Color(0xFFFFB300), // Amber
  ];

  static const List<String> colorNames = [
    'Red', 'Green', 'Blue', 'Yellow', 'Orange',
    'Purple', 'Pink', 'Teal', 'Cyan', 'Amber',
  ];

  static const List<String> patternEmojis = [
    '🍎', '🍌', '🍓', '🚗', '⭐', '🎈', '🌈', '🎸',
    '🎯', '🏀', '🎹', '🎲', '🌺', '🦋', '🍕', '🎂',
  ];

  static const int pointsCorrect = 10;
  static const int pointsWrong = -5;
  static const int pointsCombo = 5;
  static const int xpPerLevel = 100;

  static const Color primaryColor = Color(0xFF6C63FF);
  static const Color secondaryColor = Color(0xFF3F3D56);
  static const Color accentColor = Color(0xFFFF6584);

  static const LinearGradient primaryGradient = LinearGradient(
    colors: [Color(0xFF6C63FF), Color(0xFF3F8CFF)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient cardGradient = LinearGradient(
    colors: [Color(0xFF667EEA), Color(0xFF764BA2)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );
}
