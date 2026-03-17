import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/game_provider.dart';


class DailyChallengeScreen extends StatefulWidget {
  const DailyChallengeScreen({super.key});

  @override
  State<DailyChallengeScreen> createState() => _DailyChallengeScreenState();
}

class _DailyChallengeScreenState extends State<DailyChallengeScreen> {
  bool _loading = true;
  bool _alreadyCompleted = false;
  bool _challengeStarted = false;

  // Challenge: Remember 8 numbers
  String _numberSequence = '';
  String _userInput = '';
  bool _showingNumbers = false;
  bool _inputPhase = false;
  bool _showResult = false;
  bool _isCorrect = false;
  double _timeRemaining = 1.0;
  Timer? _displayTimer;
  late Stopwatch _stopwatch;

  static const int _challengeDigits = 8;
  static const int _challengeXP = 50;

  @override
  void initState() {
    super.initState();
    _stopwatch = Stopwatch();
    _checkChallenge();
  }

  Future<void> _checkChallenge() async {
    final provider = Provider.of<GameProvider>(context, listen: false);
    final completed = await provider.hasDailyChallengeToday();
    setState(() {
      _alreadyCompleted = completed;
      _loading = false;
    });
  }

  void _startChallenge() {
    final random = Random();
    _numberSequence =
        List.generate(_challengeDigits, (_) => random.nextInt(10)).join('');
    _userInput = '';
    _showingNumbers = true;
    _inputPhase = false;
    _showResult = false;
    _challengeStarted = true;
    _timeRemaining = 1.0;
    _stopwatch.start();

    setState(() {});

    const showDuration = 5;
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
    _stopwatch.stop();

    final provider = Provider.of<GameProvider>(context, listen: false);
    final correct = _userInput == _numberSequence;

    if (correct) {
      provider.addCorrect();
      // Bonus XP for daily challenge
      for (int i = 0; i < 4; i++) {
        provider.addCorrect();
      }
    } else {
      provider.addWrong();
    }

    setState(() {
      _isCorrect = correct;
      _showResult = true;
      _inputPhase = false;
    });

    final duration = _stopwatch.elapsed.inSeconds;
    provider.finishGame(
        'daily_challenge', correct ? 1 : 0, 1, duration);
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
        title: const Text(
          'Daily Challenge',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
        backgroundColor: Colors.transparent,
        elevation: 0,
        foregroundColor: const Color(0xFF2D3436),
      ),
      body: SafeArea(
        child: _loading
            ? const Center(child: CircularProgressIndicator())
            : _alreadyCompleted
                ? _buildAlreadyCompleted()
                : !_challengeStarted
                    ? _buildChallengeIntro()
                    : _showingNumbers
                        ? _buildShowingPhase()
                        : _showResult
                            ? _buildResultPhase()
                            : _buildInputPhase(),
      ),
    );
  }

  Widget _buildAlreadyCompleted() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Text('✅', style: TextStyle(fontSize: 72)),
            const SizedBox(height: 24),
            const Text(
              'Challenge Completed!',
              style: TextStyle(
                fontSize: 28,
                fontWeight: FontWeight.bold,
                color: Color(0xFF2D3436),
              ),
            ),
            const SizedBox(height: 12),
            Text(
              'You\'ve already completed today\'s challenge.\nCome back tomorrow for a new one!',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 16,
                color: Colors.grey[600],
              ),
            ),
            const SizedBox(height: 32),
            SizedBox(
              width: 200,
              height: 50,
              child: ElevatedButton(
                onPressed: () => Navigator.pop(context),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF6C63FF),
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                ),
                child: const Text('Go Back',
                    style:
                        TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildChallengeIntro() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 120,
              height: 120,
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Color(0xFFFF9800), Color(0xFFFF5722)],
                ),
                borderRadius: BorderRadius.circular(30),
                boxShadow: [
                  BoxShadow(
                    color: const Color(0xFFFF9800).withOpacity(0.4),
                    blurRadius: 20,
                    offset: const Offset(0, 10),
                  ),
                ],
              ),
              child: const Center(
                child: Text('🏆', style: TextStyle(fontSize: 56)),
              ),
            ),
            const SizedBox(height: 32),
            const Text(
              "Today's Challenge",
              style: TextStyle(
                fontSize: 28,
                fontWeight: FontWeight.bold,
                color: Color(0xFF2D3436),
              ),
            ),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.05),
                    blurRadius: 10,
                  ),
                ],
              ),
              child: Column(
                children: [
                  const Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text('🔢', style: TextStyle(fontSize: 28)),
                      SizedBox(width: 12),
                      Text(
                        'Remember 8 numbers',
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF2D3436),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 16, vertical: 8),
                    decoration: BoxDecoration(
                      color: const Color(0xFFFFF3E0),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text('⚡', style: TextStyle(fontSize: 18)),
                        SizedBox(width: 8),
                        Text(
                          'Reward: $_challengeXP XP',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFFE65100),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    'You have 5 seconds to memorize',
                    style: TextStyle(fontSize: 14, color: Colors.grey[500]),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 32),
            SizedBox(
              width: double.infinity,
              height: 56,
              child: ElevatedButton(
                onPressed: _startChallenge,
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFFFF9800),
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                  elevation: 4,
                ),
                child: const Text(
                  'Start Challenge',
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildShowingPhase() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Text(
              'Remember this number!',
              style: TextStyle(fontSize: 18, color: Colors.grey),
            ),
            const SizedBox(height: 32),
            Container(
              padding:
                  const EdgeInsets.symmetric(horizontal: 32, vertical: 24),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Color(0xFFFF9800), Color(0xFFFF5722)],
                ),
                borderRadius: BorderRadius.circular(20),
                boxShadow: [
                  BoxShadow(
                    color: const Color(0xFFFF9800).withOpacity(0.4),
                    blurRadius: 20,
                    offset: const Offset(0, 10),
                  ),
                ],
              ),
              child: Text(
                _numberSequence.split('').join('  '),
                style: const TextStyle(
                  fontSize: 32,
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
                    _timeRemaining > 0.3
                        ? const Color(0xFFFF9800)
                        : Colors.red,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInputPhase() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const SizedBox(height: 20),
          const Text(
            'Enter the number',
            style: TextStyle(fontSize: 18, color: Colors.grey),
          ),
          const SizedBox(height: 24),
          Container(
            width: double.infinity,
            padding:
                const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              border:
                  Border.all(color: const Color(0xFFFF9800), width: 2),
            ),
            child: Text(
              _userInput.isEmpty
                  ? '_ ' * _numberSequence.length
                  : _userInput.split('').join('  '),
              style: TextStyle(
                fontSize: 28,
                fontWeight: FontWeight.bold,
                color: _userInput.isEmpty
                    ? Colors.grey[300]
                    : const Color(0xFF2D3436),
                letterSpacing: 4,
              ),
              textAlign: TextAlign.center,
            ),
          ),
          const SizedBox(height: 32),
          _buildNumberPad(),
          const SizedBox(height: 16),
          SizedBox(
            width: 200,
            height: 50,
            child: ElevatedButton(
              onPressed: _userInput.length == _numberSequence.length
                  ? _onSubmit
                  : null,
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFFF9800),
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
              ),
              child: const Text(
                'Submit',
                style:
                    TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
            ),
          ),
        ],
      ),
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
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              _isCorrect ? '🎉' : '💪',
              style: const TextStyle(fontSize: 72),
            ),
            const SizedBox(height: 16),
            Text(
              _isCorrect ? 'Challenge Complete!' : 'Not quite!',
              style: TextStyle(
                fontSize: 28,
                fontWeight: FontWeight.bold,
                color:
                    _isCorrect ? const Color(0xFF43A047) : Colors.red,
              ),
            ),
            const SizedBox(height: 16),
            if (_isCorrect)
              Container(
                padding: const EdgeInsets.symmetric(
                    horizontal: 20, vertical: 12),
                decoration: BoxDecoration(
                  color: const Color(0xFFFFF3E0),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: const Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text('⚡', style: TextStyle(fontSize: 24)),
                    SizedBox(width: 8),
                    Text(
                      '+$_challengeXP XP earned!',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFFE65100),
                      ),
                    ),
                  ],
                ),
              ),
            if (!_isCorrect) ...[
              const SizedBox(height: 16),
              Text(
                'Answer: ${_numberSequence.split('').join('  ')}',
                style: const TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFFFF9800),
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Your input: ${_userInput.split('').join('  ')}',
                style: TextStyle(
                  fontSize: 16,
                  color: Colors.grey[600],
                ),
              ),
            ],
            const SizedBox(height: 32),
            SizedBox(
              width: 200,
              height: 50,
              child: ElevatedButton(
                onPressed: () => Navigator.pop(context),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF6C63FF),
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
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
    );
  }
}
