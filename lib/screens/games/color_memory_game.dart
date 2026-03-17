import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/game_provider.dart';
import '../../utils/constants.dart';
import '../game_result_screen.dart';

class ColorMemoryGame extends StatefulWidget {
  const ColorMemoryGame({super.key});

  @override
  State<ColorMemoryGame> createState() => _ColorMemoryGameState();
}

class _ColorMemoryGameState extends State<ColorMemoryGame> {
  int _level = 1;
  int _round = 1;
  static const int _totalRounds = 5;
  List<int> _colorSequence = [];
  List<int> _userSequence = [];
  bool _showingColors = true;
  bool _inputPhase = false;
  bool _showResult = false;
  bool _isCorrect = false;
  int _correctCount = 0;
  int _totalAttempts = 0;
  int _currentShowIndex = 0;
  late Stopwatch _stopwatch;
  Timer? _showTimer;

  int get _sequenceLength => 2 + _level; // Level 1 = 3 colors

  @override
  void initState() {
    super.initState();
    _stopwatch = Stopwatch()..start();
    _generateSequence();
  }

  void _generateSequence() {
    final random = Random();
    _colorSequence = List.generate(
        _sequenceLength, (_) => random.nextInt(AppConstants.gameColors.length));
    _userSequence = [];
    _showingColors = true;
    _inputPhase = false;
    _showResult = false;
    _currentShowIndex = -1;

    setState(() {});

    // Show colors one by one
    _showTimer?.cancel();
    int showIndex = 0;
    _showTimer = Timer.periodic(const Duration(milliseconds: 800), (timer) {
      if (!mounted) {
        timer.cancel();
        return;
      }
      if (showIndex < _colorSequence.length) {
        setState(() {
          _currentShowIndex = showIndex;
        });
        showIndex++;
      } else {
        timer.cancel();
        Future.delayed(const Duration(milliseconds: 500), () {
          if (mounted) {
            setState(() {
              _showingColors = false;
              _inputPhase = true;
              _currentShowIndex = -1;
            });
          }
        });
      }
    });
  }

  void _onColorTap(int colorIndex) {
    if (!_inputPhase) return;

    setState(() {
      _userSequence.add(colorIndex);
    });

    // Check if sequence is complete
    if (_userSequence.length == _colorSequence.length) {
      _checkAnswer();
    }
  }

  void _checkAnswer() {
    final provider = Provider.of<GameProvider>(context, listen: false);
    _totalAttempts++;

    bool correct = true;
    for (int i = 0; i < _colorSequence.length; i++) {
      if (_userSequence[i] != _colorSequence[i]) {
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
        _generateSequence();
      }
    });
  }

  void _finishGame() {
    _stopwatch.stop();
    final provider = Provider.of<GameProvider>(context, listen: false);
    final duration = _stopwatch.elapsed.inSeconds;

    provider
        .finishGame('color_memory', _correctCount, _totalAttempts, duration)
        .then((_) {
      if (mounted) {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (_) => GameResultScreen(
              gameType: 'color_memory',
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
    _showTimer?.cancel();
    _stopwatch.stop();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F6FA),
      appBar: AppBar(
        title: Text(
          'Color Memory - Level $_level',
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
              child: Center(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: _showingColors
                      ? _buildShowingPhase()
                      : _showResult
                          ? _buildResultPhase()
                          : _buildInputPhase(),
                ),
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
        const Text(
          'Remember the color sequence',
          style: TextStyle(fontSize: 18, color: Colors.grey),
        ),
        const SizedBox(height: 32),
        // Show sequence
        Wrap(
          alignment: WrapAlignment.center,
          spacing: 12,
          runSpacing: 12,
          children: List.generate(_colorSequence.length, (i) {
            final isActive = i <= _currentShowIndex;
            return AnimatedContainer(
              duration: const Duration(milliseconds: 300),
              width: 60,
              height: 60,
              decoration: BoxDecoration(
                color: isActive
                    ? AppConstants.gameColors[_colorSequence[i]]
                    : Colors.grey[300],
                borderRadius: BorderRadius.circular(16),
                boxShadow: isActive
                    ? [
                        BoxShadow(
                          color: AppConstants.gameColors[_colorSequence[i]]
                              .withOpacity(0.5),
                          blurRadius: 12,
                          offset: const Offset(0, 4),
                        ),
                      ]
                    : [],
              ),
              child: isActive
                  ? Center(
                      child: Text(
                        '${i + 1}',
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                          fontSize: 20,
                        ),
                      ),
                    )
                  : null,
            );
          }),
        ),
        const SizedBox(height: 32),
        Text(
          _currentShowIndex >= 0
              ? 'Color ${_currentShowIndex + 1} of ${_colorSequence.length}'
              : 'Get ready...',
          style: TextStyle(fontSize: 16, color: Colors.grey[600]),
        ),
      ],
    );
  }

  Widget _buildInputPhase() {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        const Text(
          'Tap the colors in order',
          style: TextStyle(fontSize: 18, color: Colors.grey),
        ),
        const SizedBox(height: 16),
        // User progress
        Wrap(
          alignment: WrapAlignment.center,
          spacing: 8,
          children: List.generate(_colorSequence.length, (i) {
            final isSelected = i < _userSequence.length;
            return Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: isSelected
                    ? AppConstants.gameColors[_userSequence[i]]
                    : Colors.grey[200],
                borderRadius: BorderRadius.circular(12),
                border: !isSelected
                    ? Border.all(
                        color: Colors.grey[400]!, style: BorderStyle.solid)
                    : null,
              ),
              child: Center(
                child: Text(
                  isSelected ? '${i + 1}' : '?',
                  style: TextStyle(
                    color: isSelected ? Colors.white : Colors.grey[400],
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                ),
              ),
            );
          }),
        ),
        const SizedBox(height: 32),
        // Color buttons
        Wrap(
          alignment: WrapAlignment.center,
          spacing: 12,
          runSpacing: 12,
          children:
              List.generate(AppConstants.gameColors.length, (i) {
            return GestureDetector(
              onTap: () => _onColorTap(i),
              child: Container(
                width: 64,
                height: 64,
                decoration: BoxDecoration(
                  color: AppConstants.gameColors[i],
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: [
                    BoxShadow(
                      color: AppConstants.gameColors[i].withOpacity(0.4),
                      blurRadius: 8,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
              ),
            );
          }),
        ),
      ],
    );
  }

  Widget _buildResultPhase() {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Text(
          _isCorrect ? '✅' : '❌',
          style: const TextStyle(fontSize: 64),
        ),
        const SizedBox(height: 16),
        Text(
          _isCorrect ? 'Perfect!' : 'Not quite!',
          style: TextStyle(
            fontSize: 28,
            fontWeight: FontWeight.bold,
            color: _isCorrect ? const Color(0xFF43A047) : Colors.red,
          ),
        ),
        if (!_isCorrect) ...[
          const SizedBox(height: 24),
          const Text(
            'Correct sequence:',
            style: TextStyle(fontSize: 16, color: Colors.grey),
          ),
          const SizedBox(height: 12),
          Wrap(
            alignment: WrapAlignment.center,
            spacing: 8,
            children: _colorSequence
                .map((i) => Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        color: AppConstants.gameColors[i],
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ))
                .toList(),
          ),
        ],
      ],
    );
  }

  Widget _buildStat(String label, String value, IconData icon) {
    return Column(
      children: [
        Icon(icon, color: const Color(0xFF4facfe), size: 20),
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
