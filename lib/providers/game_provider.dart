import 'package:flutter/material.dart';
import '../database/database_helper.dart';
import '../utils/constants.dart';

class GameProvider extends ChangeNotifier {
  Map<String, dynamic> _user = {};
  int _combo = 0;
  int _currentScore = 0;
  Map<String, dynamic> _statistics = {};
  List<Map<String, dynamic>> _leaderboard = [];
  bool _isLoading = true;

  Map<String, dynamic> get user => _user;
  int get combo => _combo;
  int get currentScore => _currentScore;
  int get userLevel => _user['level'] ?? 1;
  int get userXP => _user['xp'] ?? 0;
  int get bestScore => _user['best_score'] ?? 0;
  String get userName => _user['name'] ?? 'Player';
  bool get isLoading => _isLoading;
  Map<String, dynamic> get statistics => _statistics;
  List<Map<String, dynamic>> get leaderboard => _leaderboard;

  String get rank => AppConstants.getRank(userLevel);
  String get rankEmoji => AppConstants.getRankEmoji(userLevel);

  double get xpProgress {
    final needed = AppConstants.xpPerLevel * userLevel;
    return needed > 0 ? userXP / needed : 0;
  }

  Future<void> loadUser() async {
    _isLoading = true;
    notifyListeners();
    _user = Map.from(await DatabaseHelper.instance.getUser());
    _isLoading = false;
    notifyListeners();
  }

  Future<void> loadStatistics() async {
    final userId = _user['id'];
    if (userId != null) {
      _statistics = await DatabaseHelper.instance.getStatistics(userId);
      notifyListeners();
    }
  }

  Future<void> loadLeaderboard() async {
    _leaderboard = await DatabaseHelper.instance.getLeaderboard();
    notifyListeners();
  }

  Future<bool> hasDailyChallengeToday() async {
    final userId = _user['id'];
    if (userId == null) return false;
    return await DatabaseHelper.instance.hasDailyChallengeToday(userId);
  }

  void resetGameScore() {
    _currentScore = 0;
    _combo = 0;
    notifyListeners();
  }

  void addCorrect() {
    _combo++;
    _currentScore += AppConstants.pointsCorrect;
    if (_combo > 1) _currentScore += AppConstants.pointsCombo;
    notifyListeners();
  }

  void addWrong() {
    _combo = 0;
    _currentScore += AppConstants.pointsWrong;
    if (_currentScore < 0) _currentScore = 0;
    notifyListeners();
  }

  Future<void> updateUserName(String name) async {
    _user['name'] = name;
    await DatabaseHelper.instance.updateUser(_user);
    notifyListeners();
  }

  Future<void> finishGame(
      String type, int correct, int total, int duration) async {
    final userId = _user['id'];

    await DatabaseHelper.instance.insertGame({
      'user_id': userId,
      'type': type,
      'score': _currentScore,
      'date': DateTime.now().toIso8601String(),
      'duration': duration,
      'correct': correct,
      'total': total,
    });

    // Update XP and level
    int newXP = userXP + _currentScore;
    int newLevel = userLevel;
    while (newXP >= AppConstants.xpPerLevel * newLevel) {
      newXP -= AppConstants.xpPerLevel * newLevel;
      newLevel++;
    }

    int newBest = _currentScore > bestScore ? _currentScore : bestScore;

    _user['xp'] = newXP;
    _user['level'] = newLevel;
    _user['best_score'] = newBest;

    await DatabaseHelper.instance.updateUser(_user);
    await DatabaseHelper.instance.updateLeaderboard(userName, newBest, rank);

    notifyListeners();
  }
}
