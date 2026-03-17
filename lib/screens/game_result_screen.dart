import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/game_provider.dart';


class GameResultScreen extends StatelessWidget {
  final String gameType;
  final int correct;
  final int total;
  final int score;
  final int duration;

  const GameResultScreen({
    super.key,
    required this.gameType,
    required this.correct,
    required this.total,
    required this.score,
    required this.duration,
  });

  String get _gameTitle {
    switch (gameType) {
      case 'memory_cards':
        return 'Memory Cards';
      case 'number_memory':
        return 'Number Memory';
      case 'color_memory':
        return 'Color Memory';
      case 'pattern_memory':
        return 'Pattern Memory';
      case 'daily_challenge':
        return 'Daily Challenge';
      default:
        return 'Game';
    }
  }

  String get _gameEmoji {
    switch (gameType) {
      case 'memory_cards':
        return '🧠';
      case 'number_memory':
        return '🔢';
      case 'color_memory':
        return '🎨';
      case 'pattern_memory':
        return '🧩';
      case 'daily_challenge':
        return '🏆';
      default:
        return '🎮';
    }
  }

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<GameProvider>(context, listen: false);
    final accuracy = total > 0 ? (correct / total * 100).round() : 0;
    final isGood = accuracy >= 70;

    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: isGood
                ? [const Color(0xFF43e97b), const Color(0xFF38f9d7)]
                : [const Color(0xFFf093fb), const Color(0xFFf5576c)],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(32),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    isGood ? '🎉' : '💪',
                    style: const TextStyle(fontSize: 72),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    isGood ? 'Great Job!' : 'Keep Trying!',
                    style: const TextStyle(
                      fontSize: 32,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    '$_gameEmoji $_gameTitle',
                    style: TextStyle(
                      fontSize: 18,
                      color: Colors.white.withOpacity(0.9),
                    ),
                  ),
                  const SizedBox(height: 40),

                  // Stats Card
                  Container(
                    padding: const EdgeInsets.all(24),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(24),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.1),
                          blurRadius: 20,
                          offset: const Offset(0, 10),
                        ),
                      ],
                    ),
                    child: Column(
                      children: [
                        _buildStatRow('Score', '$score', Icons.star_rounded,
                            const Color(0xFFFFB300)),
                        const Divider(height: 24),
                        _buildStatRow(
                            'Correct',
                            '$correct / $total',
                            Icons.check_circle_rounded,
                            const Color(0xFF43A047)),
                        const Divider(height: 24),
                        _buildStatRow('Accuracy', '$accuracy%',
                            Icons.percent_rounded, const Color(0xFF1E88E5)),
                        const Divider(height: 24),
                        _buildStatRow('Duration', '${duration}s',
                            Icons.timer_rounded, const Color(0xFF8E24AA)),
                        const Divider(height: 24),
                        _buildStatRow(
                            'Level',
                            '${provider.userLevel}',
                            Icons.trending_up_rounded,
                            const Color(0xFFE53935)),
                        const SizedBox(height: 8),
                        // XP earned
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 16, vertical: 8),
                          decoration: BoxDecoration(
                            color: const Color(0xFFFFF3E0),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              const Text('⚡',
                                  style: TextStyle(fontSize: 20)),
                              const SizedBox(width: 8),
                              Text(
                                '+$score XP earned',
                                style: const TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                  color: Color(0xFFE65100),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 32),

                  // Buttons
                  SizedBox(
                    width: double.infinity,
                    height: 56,
                    child: ElevatedButton(
                      onPressed: () {
                        Navigator.of(context).popUntil((route) => route.isFirst);
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.white,
                        foregroundColor: const Color(0xFF6C63FF),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                        elevation: 0,
                      ),
                      child: const Text(
                        'Back to Home',
                        style: TextStyle(
                            fontSize: 18, fontWeight: FontWeight.bold),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildStatRow(
      String label, String value, IconData icon, Color color) {
    return Row(
      children: [
        Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            color: color.withOpacity(0.1),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(icon, color: color, size: 22),
        ),
        const SizedBox(width: 16),
        Text(
          label,
          style: TextStyle(
            fontSize: 16,
            color: Colors.grey[600],
          ),
        ),
        const Spacer(),
        Text(
          value,
          style: const TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: Color(0xFF2D3436),
          ),
        ),
      ],
    );
  }
}
