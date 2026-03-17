import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/game_provider.dart';
import '../../utils/constants.dart';
import '../game_result_screen.dart';

class PatternMemoryGame extends StatefulWidget {
  const PatternMemoryGame({super.key});

  @override
  State<PatternMemoryGame> createState() => _PatternMemoryGameState();
}

class _PatternMemoryGameState extends State<PatternMemoryGame> {
  int _level = 1;
  int _round = 1;
  static const int _totalRounds = 5;
  List<String> _originalOrder = [];
  List<String> _shuffledOrder = [];
  List<String> _userOrder = [];
  List<String> _remainingItems = [];
  bool _showingPattern = true;
  bool _inputPhase = false;
  bool _showResult = false;
  bool _isCorrect = false;
  int _correctCount = 0;
  int _totalAttempts = 0;
  late Stopwatch _stopwatch;

  int get _itemCount => 3 + _level; // Level 1 = 4 items

  @override
  void initState() {
    super.initState();
    _stopwatch = Stopwatch()..start();
    _generatePattern();
  }

  void _generatePattern() {
    final random = Random();
    final emojis = List<String>.from(AppConstants.patternEmojis)..shuffle(random);
    _originalOrder = emojis.take(_itemCount).toList();
    _shuffledOrder = List.from(_originalOrder)..shuffle(random);
    // Make sure shuffled is actually different
    while (_shuffledOrder.join() == _originalOrder.join() && _itemCount > 2) {
      _shuffledOrder.shuffle(random);
    }
    _userOrder = [];
    _remainingItems = List.from(_shuffledOrder);
    _showingPattern = true;
    _inputPhase = false;
    _showResult = false;

    setState(() {});

    // Show original pattern for 3 seconds
    Future.delayed(const Duration(seconds: 3), () {
      if (mounted) {
        setState(() {
          _showingPattern = false;
          _inputPhase = true;
        });
      }
    });
  }

  void _onItemTap(String emoji) {
    if (!_inputPhase) return;

    setState(() {
      _userOrder.add(emoji);
      _remainingItems.remove(emoji);
    });

    if (_userOrder.length == _originalOrder.length) {
      _checkAnswer();
    }
  }

  void _undoLast() {
    if (_userOrder.isEmpty) return;
    setState(() {
      final removed = _userOrder.removeLast();
      _remainingItems.add(removed);
    });
  }

  void _checkAnswer() {
    final provider = Provider.of<GameProvider>(context, listen: false);
    _totalAttempts++;

    bool correct = true;
    for (int i = 0; i < _originalOrder.length; i++) {
      if (_userOrder[i] != _originalOrder[i]) {
        correct = false;
        break;
      }
    }

    if (correct) {
      _correctCount++;
      provider.addCorrect();
    } else {
      provider.addWrong();
    }

    setState(() {
      _isCorrect = correct;
      _showResult = true;
      _inputPhase = false;
    });

    Future.delayed(const Duration(seconds: 2), () {
      if (!mounted) return;
      if (_round >= _totalRounds) {
        _finishGame();
      } else {
        setState(() {
          _round++;
          if (correct) _level++;
        });
        _generatePattern();
      }
    });
  }

  void _finishGame() {
    _stopwatch.stop();
    final provider = Provider.of<GameProvider>(context, listen: false);
    final duration = _stopwatch.elapsed.inSeconds;

    provider
        .finishGame('pattern_memory', _correctCount, _totalAttempts, duration)
        .then((_) {
      if (mounted) {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (_) => GameResultScreen(
              gameType: 'pattern_memory',
              correct: _correctCount,
              total: _totalAttempts,
              score: provider.currentScore,
              duration: duration,
            ),
          ),
        );
      }
    });
  }

  @override
  void dispose() {
    _stopwatch.stop();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F6FA),
      appBar: AppBar(
        title: Text(
          'Pattern Memory - Level $_level',
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
        backgroundColor: Colors.transparent,
        elevation: 0,
        foregroundColor: const Color(0xFF2D3436),
      ),
      body: SafeArea(
        child: Column(
          children: [
            // Score bar
            Container(
              margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
              padding:
                  const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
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
                    _buildStat('Round', '$_round/$_totalRounds',
                        Icons.repeat_rounded),
                    _buildStat('Score', '${provider.currentScore}',
                        Icons.star_rounded),
                    _buildStat('Correct', '$_correctCount',
                        Icons.check_circle_rounded),
                  ],
                ),
              ),
            ),

            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(24),
                child: _showingPattern
                    ? _buildShowingPhase()
                    : _showResult
                        ? _buildResultPhase()
                        : _buildInputPhase(),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildShowingPhase() {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        const SizedBox(height: 40),
        const Text(
          'Remember this order!',
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: Color(0xFF43e97b),
          ),
        ),
        const SizedBox(height: 32),
        Wrap(
          alignment: WrapAlignment.center,
          spacing: 12,
          runSpacing: 12,
          children: List.generate(_originalOrder.length, (i) {
            return Container(
              width: 72,
              height: 72,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                boxShadow: [
                  BoxShadow(
                    color: const Color(0xFF43e97b).withOpacity(0.3),
                    blurRadius: 8,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    _originalOrder[i],
                    style: const TextStyle(fontSize: 32),
                  ),
                  Text(
                    '${i + 1}',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      color: Colors.grey[500],
                    ),
                  ),
                ],
              ),
            );
          }),
        ),
        const SizedBox(height: 32),
        const Text(
          'Items will be shuffled...',
          style: TextStyle(fontSize: 14, color: Colors.grey),
        ),
      ],
    );
  }

  Widget _buildInputPhase() {
    return Column(
      children: [
        const Text(
          'Arrange in the original order',
          style: TextStyle(fontSize: 18, color: Colors.grey),
        ),
        const SizedBox(height: 20),

        // User's current arrangement
        const Text(
          'Your order:',
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.bold,
            color: Color(0xFF2D3436),
          ),
        ),
        const SizedBox(height: 8),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: const Color(0xFF43e97b), width: 2),
          ),
          constraints: const BoxConstraints(minHeight: 80),
          child: _userOrder.isEmpty
              ? Center(
                  child: Text(
                    'Tap items below to arrange',
                    style: TextStyle(color: Colors.grey[400]),
                  ),
                )
              : Wrap(
                  alignment: WrapAlignment.center,
                  spacing: 8,
                  runSpacing: 8,
                  children: List.generate(_userOrder.length, (i) {
                    return Container(
                      width: 56,
                      height: 56,
                      decoration: BoxDecoration(
                        color: const Color(0xFFE8F5E9),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(_userOrder[i],
                              style: const TextStyle(fontSize: 24)),
                          Text(
                            '${i + 1}',
                            style: TextStyle(
                                fontSize: 10, color: Colors.grey[600]),
                          ),
                        ],
                      ),
                    );
                  }),
                ),
        ),
        const SizedBox(height: 16),

        // Undo button
        if (_userOrder.isNotEmpty)
          TextButton.icon(
            onPressed: _undoLast,
            icon: const Icon(Icons.undo_rounded),
            label: const Text('Undo'),
            style: TextButton.styleFrom(
              foregroundColor: const Color(0xFFE53935),
            ),
          ),
        const SizedBox(height: 16),

        // Available items
        const Text(
          'Tap to select:',
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.bold,
            color: Color(0xFF2D3436),
          ),
        ),
        const SizedBox(height: 8),
        Wrap(
          alignment: WrapAlignment.center,
          spacing: 12,
          runSpacing: 12,
          children: _remainingItems.map((emoji) {
            return GestureDetector(
              onTap: () => _onItemTap(emoji),
              child: Container(
                width: 72,
                height: 72,
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [Color(0xFF43e97b), Color(0xFF38f9d7)],
                  ),
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: [
                    BoxShadow(
                      color: const Color(0xFF43e97b).withOpacity(0.3),
                      blurRadius: 8,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Center(
                  child: Text(emoji, style: const TextStyle(fontSize: 36)),
                ),
              ),
            );
          }).toList(),
        ),
      ],
    );
  }

  Widget _buildResultPhase() {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        const SizedBox(height: 40),
        Text(
          _isCorrect ? '✅' : '❌',
          style: const TextStyle(fontSize: 64),
        ),
        const SizedBox(height: 16),
        Text(
          _isCorrect ? 'Perfect order!' : 'Wrong order!',
          style: TextStyle(
            fontSize: 28,
            fontWeight: FontWeight.bold,
            color: _isCorrect ? const Color(0xFF43A047) : Colors.red,
          ),
        ),
        if (!_isCorrect) ...[
          const SizedBox(height: 24),
          const Text(
            'Correct order:',
            style: TextStyle(fontSize: 16, color: Colors.grey),
          ),
          const SizedBox(height: 12),
          Wrap(
            alignment: WrapAlignment.center,
            spacing: 8,
            children: List.generate(_originalOrder.length, (i) {
              return Container(
                width: 56,
                height: 56,
                decoration: BoxDecoration(
                  color: const Color(0xFFE8F5E9),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(_originalOrder[i],
                        style: const TextStyle(fontSize: 24)),
                    Text('${i + 1}',
                        style:
                            TextStyle(fontSize: 10, color: Colors.grey[600])),
                  ],
                ),
              );
            }),
          ),
        ],
      ],
    );
  }

  Widget _buildStat(String label, String value, IconData icon) {
    return Column(
      children: [
        Icon(icon, color: const Color(0xFF43e97b), size: 20),
        const SizedBox(height: 4),
        Text(
          value,
          style: const TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: Color(0xFF2D3436),
          ),
        ),
        Text(
          label,
          style: TextStyle(fontSize: 12, color: Colors.grey[500]),
        ),
      ],
    );
  }
}
