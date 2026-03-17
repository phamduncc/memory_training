import 'dart:async';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/game_provider.dart';
import '../../utils/constants.dart';
import '../game_result_screen.dart';

// ─── Level Selection Screen ─────────────────────────────────────────────────

class MemoryCardsGame extends StatelessWidget {
  const MemoryCardsGame({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F6FA),
      appBar: AppBar(
        title: const Text(
          'Memory Cards',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
        backgroundColor: Colors.transparent,
        elevation: 0,
        foregroundColor: const Color(0xFF2D3436),
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header
          Container(
            width: double.infinity,
            margin: const EdgeInsets.symmetric(horizontal: 20),
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFF667EEA), Color(0xFF764BA2)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(20),
              boxShadow: [
                BoxShadow(
                  color: const Color(0xFF667EEA).withOpacity(0.4),
                  blurRadius: 16,
                  offset: const Offset(0, 8),
                ),
              ],
            ),
            child: const Column(
              children: [
                Text('🧠', style: TextStyle(fontSize: 48)),
                SizedBox(height: 8),
                Text(
                  'Choose a Level',
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
                SizedBox(height: 4),
                Text(
                  '10 levels from easy to master',
                  style: TextStyle(fontSize: 14, color: Colors.white70),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 24),
            child: Text(
              'Select Level',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Color(0xFF2D3436),
              ),
            ),
          ),
          const SizedBox(height: 12),
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              itemCount: AppConstants.memoryCardsMaxLevel,
              itemBuilder: (context, index) {
                final level = index + 1;
                final config = AppConstants.memoryCardsLevels[level]!;
                return _buildLevelTile(context, level, config);
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLevelTile(
      BuildContext context, int level, Map<String, dynamic> config) {
    final difficulty = config['difficulty'] as String;
    final diffColor = _difficultyColor(difficulty);

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      child: Material(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        elevation: 1,
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: () {
            Provider.of<GameProvider>(context, listen: false).resetGameScore();
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => _MemoryCardsPlayScreen(level: level),
              ),
            );
          },
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            child: Row(
              children: [
                // Level number badge
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [
                        diffColor,
                        diffColor.withOpacity(0.7),
                      ],
                    ),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Center(
                    child: Text(
                      '$level',
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 14),
                // Info
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        config['name'] as String,
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF2D3436),
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        '${config['rows']}x${config['cols']} grid  •  ${config['pairs']} pairs',
                        style: TextStyle(fontSize: 13, color: Colors.grey[500]),
                      ),
                    ],
                  ),
                ),
                // Difficulty chip
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: diffColor.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    difficulty,
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.bold,
                      color: diffColor,
                    ),
                  ),
                ),
                const SizedBox(width: 6),
                Icon(Icons.arrow_forward_ios_rounded,
                    size: 16, color: Colors.grey[400]),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Color _difficultyColor(String difficulty) {
    switch (difficulty) {
      case 'Very Easy':
        return const Color(0xFF43A047);
      case 'Easy':
        return const Color(0xFF66BB6A);
      case 'Medium':
        return const Color(0xFFFFA726);
      case 'Hard':
        return const Color(0xFFEF5350);
      case 'Very Hard':
        return const Color(0xFFE53935);
      case 'Expert':
        return const Color(0xFF8E24AA);
      case 'Master':
        return const Color(0xFF4A148C);
      default:
        return Colors.grey;
    }
  }
}

// ─── Gameplay Screen ────────────────────────────────────────────────────────

class _MemoryCardsPlayScreen extends StatefulWidget {
  final int level;
  const _MemoryCardsPlayScreen({required this.level});

  @override
  State<_MemoryCardsPlayScreen> createState() => _MemoryCardsPlayScreenState();
}

class _MemoryCardsPlayScreenState extends State<_MemoryCardsPlayScreen> {
  late int _rows;
  late int _cols;
  late int _totalPairs;
  late int _showTime;

  List<String> _cards = [];
  List<bool> _revealed = [];
  List<bool> _matched = [];
  int? _firstIndex;
  int? _secondIndex;
  bool _isChecking = false;
  int _moves = 0;
  int _matchesFound = 0;
  late Stopwatch _stopwatch;
  bool _gameStarted = false;
  bool _showingAll = true;

  @override
  void initState() {
    super.initState();
    final config = AppConstants.memoryCardsLevels[widget.level]!;
    _rows = config['rows'] as int;
    _cols = config['cols'] as int;
    _totalPairs = config['pairs'] as int;
    _showTime = config['showTime'] as int;
    _stopwatch = Stopwatch();
    _initGame();
  }

  void _initGame() {
    final emojis = List<String>.from(AppConstants.cardEmojis)..shuffle();
    final selected = emojis.take(_totalPairs).toList();
    _cards = [...selected, ...selected]..shuffle();

    final totalSlots = _rows * _cols;
    while (_cards.length < totalSlots) {
      _cards.add('');
    }

    _revealed = List.filled(_cards.length, true);
    _matched = List.filled(_cards.length, false);
    _firstIndex = null;
    _secondIndex = null;
    _isChecking = false;
    _matchesFound = 0;
    _moves = 0;
    _showingAll = true;
    _gameStarted = false;

    Future.delayed(Duration(seconds: _showTime), () {
      if (mounted) {
        setState(() {
          _revealed = List.filled(_cards.length, false);
          _showingAll = false;
          _gameStarted = true;
          _stopwatch.start();
        });
      }
    });
  }

  void _onCardTap(int index) {
    if (!_gameStarted || _isChecking) return;
    if (_revealed[index] || _matched[index]) return;
    if (_cards[index].isEmpty) return;

    setState(() {
      _revealed[index] = true;

      if (_firstIndex == null) {
        _firstIndex = index;
      } else {
        _secondIndex = index;
        _moves++;
        _isChecking = true;
        _checkMatch();
      }
    });
  }

  void _checkMatch() {
    final provider = Provider.of<GameProvider>(context, listen: false);

    Future.delayed(const Duration(milliseconds: 600), () {
      if (!mounted) return;
      setState(() {
        if (_cards[_firstIndex!] == _cards[_secondIndex!]) {
          _matched[_firstIndex!] = true;
          _matched[_secondIndex!] = true;
          _matchesFound++;
          provider.addCorrect();

          if (_matchesFound == _totalPairs) {
            _onGameComplete();
          }
        } else {
          _revealed[_firstIndex!] = false;
          _revealed[_secondIndex!] = false;
          provider.addWrong();
        }
        _firstIndex = null;
        _secondIndex = null;
        _isChecking = false;
      });
    });
  }

  void _onGameComplete() {
    _stopwatch.stop();
    final provider = Provider.of<GameProvider>(context, listen: false);
    final duration = _stopwatch.elapsed.inSeconds;

    provider
        .finishGame('memory_cards', _matchesFound, _totalPairs, duration)
        .then((_) {
      if (mounted) {
        final nextLevel = widget.level + 1;
        final hasNext = nextLevel <= AppConstants.memoryCardsMaxLevel;

        showDialog(
          context: context,
          barrierDismissible: false,
          builder: (ctx) => AlertDialog(
            shape:
                RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
            title: const Column(
              children: [
                Text('🎉', style: TextStyle(fontSize: 48)),
                SizedBox(height: 8),
                Text('Level Complete!',
                    style: TextStyle(fontWeight: FontWeight.bold)),
              ],
            ),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                _buildResultRow('Score', '${provider.currentScore}'),
                _buildResultRow('Moves', '$_moves'),
                _buildResultRow('Pairs', '$_matchesFound/$_totalPairs'),
                _buildResultRow('Time', '${duration}s'),
              ],
            ),
            actions: [
              if (hasNext)
                TextButton(
                  onPressed: () {
                    Navigator.pop(ctx);
                    provider.resetGameScore();
                    Navigator.pushReplacement(
                      context,
                      MaterialPageRoute(
                        builder: (_) =>
                            _MemoryCardsPlayScreen(level: nextLevel),
                      ),
                    );
                  },
                  child: const Text('Next Level ▶',
                      style: TextStyle(fontWeight: FontWeight.bold)),
                ),
              TextButton(
                onPressed: () {
                  Navigator.pop(ctx);
                  Navigator.pushReplacement(
                    context,
                    MaterialPageRoute(
                      builder: (_) => GameResultScreen(
                        gameType: 'memory_cards',
                        correct: _matchesFound,
                        total: _totalPairs,
                        score: provider.currentScore,
                        duration: duration,
                      ),
                    ),
                  );
                },
                child: const Text('Finish'),
              ),
            ],
          ),
        );
      }
    });
  }

  Widget _buildResultRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: TextStyle(color: Colors.grey[600])),
          Text(value,
              style: const TextStyle(
                  fontWeight: FontWeight.bold, fontSize: 16)),
        ],
      ),
    );
  }

  @override
  void dispose() {
    _stopwatch.stop();
    super.dispose();
  }

  double get _emojiFontSize {
    if (_cols <= 2) return 36;
    if (_cols <= 3) return 32;
    if (_cols <= 4) return 26;
    if (_cols <= 5) return 22;
    return 18;
  }

  double get _iconSize {
    if (_cols <= 3) return 28;
    if (_cols <= 5) return 22;
    return 18;
  }

  @override
  Widget build(BuildContext context) {
    final config = AppConstants.memoryCardsLevels[widget.level]!;

    return Scaffold(
      backgroundColor: const Color(0xFFF5F6FA),
      appBar: AppBar(
        title: Text(
          'Level ${widget.level} – ${config['name']}',
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
        backgroundColor: Colors.transparent,
        elevation: 0,
        foregroundColor: const Color(0xFF2D3436),
      ),
      body: Column(
        children: [
          // Score bar
          Container(
            margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.05),
                  blurRadius: 10,
                ),
              ],
            ),
            child: Consumer<GameProvider>(
              builder: (context, provider, _) => Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  _buildStat('Moves', '$_moves', Icons.touch_app_rounded),
                  _buildStat('Score', '${provider.currentScore}',
                      Icons.star_rounded),
                  _buildStat('Pairs', '$_matchesFound/$_totalPairs',
                      Icons.check_circle_rounded),
                  _buildStat('Level', '${widget.level}',
                      Icons.signal_cellular_alt_rounded),
                ],
              ),
            ),
          ),

          if (_showingAll)
            Padding(
              padding: const EdgeInsets.all(12),
              child: Text(
                'Memorize the cards! (${_showTime}s)',
                style: const TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF6C63FF),
                ),
              ),
            ),

          // Card Grid
          Expanded(
            child: Center(
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: GridView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: _cols,
                    mainAxisSpacing: 6,
                    crossAxisSpacing: 6,
                    childAspectRatio: _cols > 5 ? 0.9 : 1.0,
                  ),
                  itemCount: _rows * _cols,
                  itemBuilder: (context, index) {
                    if (index >= _cards.length || _cards[index].isEmpty) {
                      return const SizedBox();
                    }
                    return _buildCard(index);
                  },
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCard(int index) {
    final isRevealed = _revealed[index] || _matched[index];

    return GestureDetector(
      onTap: () => _onCardTap(index),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        decoration: BoxDecoration(
          color: _matched[index]
              ? const Color(0xFF43e97b).withOpacity(0.3)
              : isRevealed
                  ? Colors.white
                  : const Color(0xFF6C63FF),
          borderRadius: BorderRadius.circular(10),
          boxShadow: [
            BoxShadow(
              color: (_matched[index]
                      ? const Color(0xFF43e97b)
                      : isRevealed
                          ? Colors.grey
                          : const Color(0xFF6C63FF))
                  .withOpacity(0.3),
              blurRadius: 6,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: Center(
          child: AnimatedSwitcher(
            duration: const Duration(milliseconds: 200),
            child: isRevealed
                ? Text(
                    _cards[index],
                    key: ValueKey('emoji_$index'),
                    style: TextStyle(fontSize: _emojiFontSize),
                  )
                : Icon(
                    Icons.question_mark_rounded,
                    key: ValueKey('hidden_$index'),
                    color: Colors.white.withOpacity(0.5),
                    size: _iconSize,
                  ),
          ),
        ),
      ),
    );
  }

  Widget _buildStat(String label, String value, IconData icon) {
    return Column(
      children: [
        Icon(icon, color: const Color(0xFF6C63FF), size: 18),
        const SizedBox(height: 3),
        Text(
          value,
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
            color: Color(0xFF2D3436),
          ),
        ),
        Text(
          label,
          style: TextStyle(fontSize: 11, color: Colors.grey[500]),
        ),
      ],
    );
  }
}
