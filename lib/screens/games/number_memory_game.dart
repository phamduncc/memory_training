import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/game_provider.dart';
import '../game_result_screen.dart';

class NumberMemoryGame extends StatefulWidget {
  const NumberMemoryGame({super.key});

  @override
  State<NumberMemoryGame> createState() => _NumberMemoryGameState();
}

class _NumberMemoryGameState extends State<NumberMemoryGame> {
  int _level = 1;
  int _round = 1;
  static const int _totalRounds = 5;
  String _numberSequence = '';
  String _userInput = '';
  bool _showingNumbers = true;
  bool _inputPhase = false;
  bool _showResult = false;
  bool _isCorrect = false;
  int _correctCount = 0;
  int _totalAttempts = 0;
  late Stopwatch _stopwatch;
  Timer? _displayTimer;
  double _timeRemaining = 1.0;

  int get _digitCount => 2 + _level; // Level 1 = 3 digits, Level 2 = 4, etc.

  @override
  void initState() {
    super.initState();
    _stopwatch = Stopwatch()..start();
    _generateNumber();
  }

  void _generateNumber() {
    final random = Random();
    final digits = List.generate(_digitCount, (_) => random.nextInt(10));
    _numberSequence = digits.join('');
    _userInput = '';
    _showingNumbers = true;
    _inputPhase = false;
    _showResult = false;
    _timeRemaining = 1.0;

    setState(() {});

    // Show numbers for 3 seconds with countdown
    const showDuration = 3;
    _displayTimer?.cancel();
    _displayTimer = Timer.periodic(const Duration(milliseconds: 50), (timer) {
      if (!mounted) {
        timer.cancel();
        return;
      }
      setState(() {
        _timeRemaining -= 0.05 / showDuration;
        if (_timeRemaining <= 0) {
          _timeRemaining = 0;
          _showingNumbers = false;
          _inputPhase = true;
          timer.cancel();
        }
      });
    });
  }

  void _onDigitPress(String digit) {
    if (!_inputPhase) return;
    if (_userInput.length >= _numberSequence.length) return;
    setState(() {
      _userInput += digit;
    });
  }

  void _onBackspace() {
    if (_userInput.isNotEmpty) {
      setState(() {
        _userInput = _userInput.substring(0, _userInput.length - 1);
      });
    }
  }

  void _onSubmit() {
    if (_userInput.isEmpty) return;

    final provider = Provider.of<GameProvider>(context, listen: false);
    _totalAttempts++;

    final correct = _userInput == _numberSequence;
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
          if (correct && _round % 2 == 0) _level++;
        });
        _generateNumber();
      }
    });
  }

  void _finishGame() {
    _stopwatch.stop();
    final provider = Provider.of<GameProvider>(context, listen: false);
    final duration = _stopwatch.elapsed.inSeconds;

    provider
        .finishGame('number_memory', _correctCount, _totalAttempts, duration)
        .then((_) {
      if (mounted) {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (_) => GameResultScreen(
              gameType: 'number_memory',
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
    _displayTimer?.cancel();
    _stopwatch.stop();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F6FA),
      appBar: AppBar(
        title: Text(
          'Number Memory - Level $_level',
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
            // Progress & Score
            Container(
              margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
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
                    _buildStat(
                        'Round', '$_round/$_totalRounds', Icons.repeat_rounded),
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
                  child: _showingNumbers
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
          'Remember this number',
          style: TextStyle(
            fontSize: 18,
            color: Colors.grey,
          ),
        ),
        const SizedBox(height: 32),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 24),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [Color(0xFFf093fb), Color(0xFFf5576c)],
            ),
            borderRadius: BorderRadius.circular(20),
            boxShadow: [
              BoxShadow(
                color: const Color(0xFFf5576c).withOpacity(0.4),
                blurRadius: 20,
                offset: const Offset(0, 10),
              ),
            ],
          ),
          child: Text(
            _numberSequence.split('').join('  '),
            style: const TextStyle(
              fontSize: 40,
              fontWeight: FontWeight.bold,
              color: Colors.white,
              letterSpacing: 4,
            ),
          ),
        ),
        const SizedBox(height: 32),
        SizedBox(
          width: 200,
          child: ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: LinearProgressIndicator(
              value: _timeRemaining,
              minHeight: 8,
              backgroundColor: Colors.grey[300],
              valueColor: AlwaysStoppedAnimation<Color>(
                _timeRemaining > 0.3 ? const Color(0xFF43A047) : Colors.red,
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildInputPhase() {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        const Text(
          'Enter the number',
          style: TextStyle(
            fontSize: 18,
            color: Colors.grey,
          ),
        ),
        const SizedBox(height: 24),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
          margin: const EdgeInsets.symmetric(horizontal: 20),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: const Color(0xFF6C63FF), width: 2),
          ),
          child: Text(
            _userInput.isEmpty
                ? '_ ' * _numberSequence.length
                : _userInput.split('').join('  '),
            style: TextStyle(
              fontSize: 32,
              fontWeight: FontWeight.bold,
              color:
                  _userInput.isEmpty ? Colors.grey[300] : const Color(0xFF2D3436),
              letterSpacing: 4,
            ),
            textAlign: TextAlign.center,
          ),
        ),
        const SizedBox(height: 32),
        // Number pad
        _buildNumberPad(),
        const SizedBox(height: 16),
        // Submit button
        SizedBox(
          width: 200,
          height: 50,
          child: ElevatedButton(
            onPressed: _userInput.length == _numberSequence.length
                ? _onSubmit
                : null,
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF6C63FF),
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
              elevation: 4,
            ),
            child: const Text(
              'Submit',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildNumberPad() {
    return Wrap(
      alignment: WrapAlignment.center,
      spacing: 10,
      runSpacing: 10,
      children: [
        ...List.generate(9, (i) => _buildDigitButton('${i + 1}')),
        _buildDigitButton('⌫', isBackspace: true),
        _buildDigitButton('0'),
        const SizedBox(width: 64),
      ],
    );
  }

  Widget _buildDigitButton(String label, {bool isBackspace = false}) {
    return SizedBox(
      width: 64,
      height: 56,
      child: ElevatedButton(
        onPressed: isBackspace ? _onBackspace : () => _onDigitPress(label),
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.white,
          foregroundColor: const Color(0xFF2D3436),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          elevation: 2,
          padding: EdgeInsets.zero,
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: isBackspace ? 20 : 24,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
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
          _isCorrect ? 'Correct!' : 'Wrong!',
          style: TextStyle(
            fontSize: 28,
            fontWeight: FontWeight.bold,
            color: _isCorrect ? const Color(0xFF43A047) : Colors.red,
          ),
        ),
        const SizedBox(height: 16),
        if (!_isCorrect) ...[
          Text(
            'Answer: ${_numberSequence.split('').join('  ')}',
            style: const TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: Color(0xFF6C63FF),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Your input: ${_userInput.split('').join('  ')}',
            style: TextStyle(
              fontSize: 18,
              color: Colors.grey[600],
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildStat(String label, String value, IconData icon) {
    return Column(
      children: [
        Icon(icon, color: const Color(0xFFf5576c), size: 20),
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
