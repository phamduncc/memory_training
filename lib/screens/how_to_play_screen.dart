import 'package:flutter/material.dart';

class HowToPlayScreen extends StatelessWidget {
  const HowToPlayScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F6FA),
      appBar: AppBar(
        title: const Text(
          'How to Play',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
        backgroundColor: Colors.transparent,
        elevation: 0,
        foregroundColor: const Color(0xFF2D3436),
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          // Header
          Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFF6C63FF), Color(0xFF3F8CFF)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(20),
              boxShadow: [
                BoxShadow(
                  color: const Color(0xFF6C63FF).withOpacity(0.4),
                  blurRadius: 16,
                  offset: const Offset(0, 8),
                ),
              ],
            ),
            child: Column(
              children: [
                const Text('📖', style: TextStyle(fontSize: 48)),
                const SizedBox(height: 8),
                const Text(
                  'Game Guide',
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Learn how to play each mini game',
                  style: TextStyle(
                    fontSize: 14,
                    color: Colors.white.withOpacity(0.85),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),

          // Scoring section
          _buildSectionTitle('Scoring System'),
          const SizedBox(height: 8),
          _buildInfoCard(
            icon: Icons.star_rounded,
            color: const Color(0xFFFFB300),
            children: [
              _buildBullet('Correct match: +10 points'),
              _buildBullet('Wrong match: -5 points'),
              _buildBullet('Combo bonus (2+ correct in a row): +5 points'),
              _buildBullet('Points convert to XP after each game'),
              _buildBullet('Level up every 100 XP × current level'),
            ],
          ),
          const SizedBox(height: 20),

          // Ranks section
          _buildSectionTitle('Rank System'),
          const SizedBox(height: 8),
          _buildInfoCard(
            icon: Icons.military_tech_rounded,
            color: const Color(0xFF8E24AA),
            children: [
              _buildRankRow('🌱', 'Beginner', 'Level 1+'),
              _buildRankRow('🎯', 'Focused', 'Level 5+'),
              _buildRankRow('🧠', 'Brain Master', 'Level 10+'),
              _buildRankRow('👑', 'Memory Expert', 'Level 20+'),
            ],
          ),
          const SizedBox(height: 24),

          // Game 1: Memory Cards
          _buildGameGuide(
            emoji: '🧠',
            title: 'Memory Cards',
            gradientColors: const [Color(0xFF667EEA), Color(0xFF764BA2)],
            steps: [
              _GuideStep(
                icon: Icons.visibility_rounded,
                title: 'Observe',
                desc: 'All cards are revealed briefly at the start. Memorize their positions!',
              ),
              _GuideStep(
                icon: Icons.touch_app_rounded,
                title: 'Flip',
                desc: 'Tap on any face-down card to flip it over.',
              ),
              _GuideStep(
                icon: Icons.compare_rounded,
                title: 'Match',
                desc: 'Flip two cards. If they match, they stay revealed. If not, both flip back.',
              ),
              _GuideStep(
                icon: Icons.emoji_events_rounded,
                title: 'Complete',
                desc: 'Find all pairs to complete the level. Fewer moves = better score!',
              ),
            ],
            tips: [
              '10 levels from 2×2 (2 pairs) up to 6×7 (21 pairs).',
              'Higher levels show cards longer to help you memorize.',
              'After completing a level, you can continue to the next one.',
              'Try to remember positions in groups or patterns.',
            ],
            example: '🟦 🟦 🟦 🟦\n🟦 🟦 🟦 🟦\n\nFlip to reveal:\n🐶 🍎 🍌 🐶\n🍎 🍌 🚗 🚗',
          ),
          const SizedBox(height: 16),

          // Game 2: Number Memory
          _buildGameGuide(
            emoji: '🔢',
            title: 'Number Memory',
            gradientColors: const [Color(0xFFf093fb), Color(0xFFf5576c)],
            steps: [
              _GuideStep(
                icon: Icons.visibility_rounded,
                title: 'See the numbers',
                desc: 'A sequence of digits appears for 3 seconds.',
              ),
              _GuideStep(
                icon: Icons.keyboard_rounded,
                title: 'Enter them',
                desc: 'Use the number pad to type the digits in the correct order.',
              ),
              _GuideStep(
                icon: Icons.check_circle_rounded,
                title: 'Submit',
                desc: 'Press Submit to check your answer.',
              ),
              _GuideStep(
                icon: Icons.trending_up_rounded,
                title: 'Progress',
                desc: '5 rounds per game. Difficulty increases as you get correct answers.',
              ),
            ],
            tips: [
              'Starts with 3 digits, adds more as you level up.',
              'Try chunking numbers into groups (e.g., 739 → "seven-three-nine").',
              'Create a visual image for the number sequence.',
              'Say the numbers out loud to reinforce memory.',
            ],
            example: 'Display: 7  3  9  1\n(3 seconds)\n\nYou enter: 7 3 9 1 ✅',
          ),
          const SizedBox(height: 16),

          // Game 3: Color Memory
          _buildGameGuide(
            emoji: '🎨',
            title: 'Color Memory',
            gradientColors: const [Color(0xFF4facfe), Color(0xFF00f2fe)],
            steps: [
              _GuideStep(
                icon: Icons.palette_rounded,
                title: 'Watch the sequence',
                desc: 'Colors light up one by one in a specific order.',
              ),
              _GuideStep(
                icon: Icons.touch_app_rounded,
                title: 'Repeat it',
                desc: 'Tap the color buttons in the exact same order.',
              ),
              _GuideStep(
                icon: Icons.check_circle_rounded,
                title: 'Auto-check',
                desc: 'Once you select all colors, the answer is checked automatically.',
              ),
              _GuideStep(
                icon: Icons.trending_up_rounded,
                title: 'Level up',
                desc: '5 rounds. Each correct answer increases the sequence length.',
              ),
            ],
            tips: [
              'Starts with 3 colors, adds more each correct round.',
              'Associate colors with positions (e.g., "red-left, blue-right").',
              'Focus on the rhythm of the color sequence.',
              'Don\'t rush — take a moment to recall before tapping.',
            ],
            example: 'Shown: 🔴 → 🟢 → 🔵 → 🟡\n\nYou tap: 🔴 🟢 🔵 🟡 ✅',
          ),
          const SizedBox(height: 16),

          // Game 4: Pattern Memory
          _buildGameGuide(
            emoji: '🧩',
            title: 'Pattern Memory',
            gradientColors: const [Color(0xFF43e97b), Color(0xFF38f9d7)],
            steps: [
              _GuideStep(
                icon: Icons.visibility_rounded,
                title: 'Memorize the order',
                desc: 'A sequence of emojis appears in a specific order for 3 seconds.',
              ),
              _GuideStep(
                icon: Icons.shuffle_rounded,
                title: 'Items shuffle',
                desc: 'The items are shuffled into a random order.',
              ),
              _GuideStep(
                icon: Icons.sort_rounded,
                title: 'Rearrange',
                desc: 'Tap items one by one to place them back in the original order.',
              ),
              _GuideStep(
                icon: Icons.undo_rounded,
                title: 'Undo',
                desc: 'Made a mistake? Use the Undo button to remove the last item.',
              ),
            ],
            tips: [
              'Starts with 4 items, adds more as you level up.',
              'Create a story linking the items in order.',
              'Focus on the first and last items — they\'re easiest to recall.',
              'Use undo freely — there\'s no penalty for it.',
            ],
            example: 'Shown: 🍎 🍌 🍓 🚗\n\nShuffled: 🍓 🍎 🚗 🍌\n\nYou tap: 🍎 → 🍌 → 🍓 → 🚗 ✅',
          ),
          const SizedBox(height: 16),

          // Daily Challenge
          _buildGameGuide(
            emoji: '🏆',
            title: 'Daily Challenge',
            gradientColors: const [Color(0xFFFF9800), Color(0xFFFF5722)],
            steps: [
              _GuideStep(
                icon: Icons.today_rounded,
                title: 'One per day',
                desc: 'A new challenge is available every day.',
              ),
              _GuideStep(
                icon: Icons.visibility_rounded,
                title: 'Memorize 8 digits',
                desc: 'You have 5 seconds to remember 8 random numbers.',
              ),
              _GuideStep(
                icon: Icons.keyboard_rounded,
                title: 'Enter them',
                desc: 'Type the digits correctly to complete the challenge.',
              ),
              _GuideStep(
                icon: Icons.card_giftcard_rounded,
                title: 'Earn 50 XP',
                desc: 'Successfully completing the challenge earns 50 bonus XP.',
              ),
            ],
            tips: [
              'Try the challenge every day to build consistency.',
              'The 8-digit challenge is roughly Level 6 difficulty.',
              'If you fail, come back tomorrow — practice makes perfect!',
            ],
            example: 'Display: 4  7  2  9  1  6  3  8\n(5 seconds)\n\nReward: 50 XP 🎁',
          ),
          const SizedBox(height: 32),
        ],
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Text(
      title,
      style: const TextStyle(
        fontSize: 20,
        fontWeight: FontWeight.bold,
        color: Color(0xFF2D3436),
      ),
    );
  }

  Widget _buildInfoCard({
    required IconData icon,
    required Color color,
    required List<Widget> children,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 8,
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: children,
      ),
    );
  }

  Widget _buildBullet(String text) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('• ', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
          Expanded(
            child: Text(text, style: const TextStyle(fontSize: 14, height: 1.4)),
          ),
        ],
      ),
    );
  }

  Widget _buildRankRow(String emoji, String rank, String requirement) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          Text(emoji, style: const TextStyle(fontSize: 24)),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              rank,
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: const Color(0xFFF3E5F5),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Text(
              requirement,
              style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.bold,
                color: Color(0xFF8E24AA),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildGameGuide({
    required String emoji,
    required String title,
    required List<Color> gradientColors,
    required List<_GuideStep> steps,
    required List<String> tips,
    required String example,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Game header
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              gradient: LinearGradient(colors: gradientColors),
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(20),
                topRight: Radius.circular(20),
              ),
            ),
            child: Row(
              children: [
                Text(emoji, style: const TextStyle(fontSize: 36)),
                const SizedBox(width: 16),
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
              ],
            ),
          ),

          // Steps
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'How to play',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF2D3436),
                  ),
                ),
                const SizedBox(height: 12),
                ...steps.asMap().entries.map((entry) {
                  final i = entry.key;
                  final step = entry.value;
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          width: 36,
                          height: 36,
                          decoration: BoxDecoration(
                            color: gradientColors.first.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Center(
                            child: Text(
                              '${i + 1}',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                                color: gradientColors.first,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                step.title,
                                style: const TextStyle(
                                  fontSize: 15,
                                  fontWeight: FontWeight.bold,
                                  color: Color(0xFF2D3436),
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                step.desc,
                                style: TextStyle(
                                  fontSize: 13,
                                  color: Colors.grey[600],
                                  height: 1.3,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  );
                }),
              ],
            ),
          ),

          // Example
          Container(
            width: double.infinity,
            margin: const EdgeInsets.symmetric(horizontal: 20),
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.grey[50],
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: Colors.grey[200]!),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(Icons.lightbulb_rounded,
                        size: 18, color: Colors.amber[700]),
                    const SizedBox(width: 6),
                    Text(
                      'Example',
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.bold,
                        color: Colors.amber[800],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  example,
                  style: const TextStyle(
                    fontSize: 14,
                    fontFamily: 'monospace',
                    height: 1.5,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),

          // Tips
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Row(
                  children: [
                    Text('💡', style: TextStyle(fontSize: 18)),
                    SizedBox(width: 6),
                    Text(
                      'Tips',
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF2D3436),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                ...tips.map((tip) => Padding(
                      padding: const EdgeInsets.only(bottom: 4),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('• ',
                              style: TextStyle(
                                  fontSize: 14, color: Colors.grey[600])),
                          Expanded(
                            child: Text(
                              tip,
                              style: TextStyle(
                                fontSize: 13,
                                color: Colors.grey[600],
                                height: 1.4,
                              ),
                            ),
                          ),
                        ],
                      ),
                    )),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _GuideStep {
  final IconData icon;
  final String title;
  final String desc;

  _GuideStep({required this.icon, required this.title, required this.desc});
}
