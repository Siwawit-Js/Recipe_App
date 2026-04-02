import 'dart:async';
import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

/// Parses time mentions from step text.
/// Supports patterns like: "5 นาที", "10 min", "15 minutes", "3 วินาที"
int? _parseSecondsFromStep(String text) {
  // Thai minutes: "5 นาที"
  final thaiMin = RegExp(r'(\d+)\s*นาที');
  final thaiMinMatch = thaiMin.firstMatch(text);
  if (thaiMinMatch != null) {
    return int.parse(thaiMinMatch.group(1)!) * 60;
  }

  // Thai seconds: "30 วินาที"
  final thaiSec = RegExp(r'(\d+)\s*วินาที');
  final thaiSecMatch = thaiSec.firstMatch(text);
  if (thaiSecMatch != null) {
    return int.parse(thaiSecMatch.group(1)!);
  }

  // English minutes: "5 min", "5 minutes", "5min"
  final engMin = RegExp(r'(\d+)\s*min(?:ute)?s?', caseSensitive: false);
  final engMinMatch = engMin.firstMatch(text);
  if (engMinMatch != null) {
    return int.parse(engMinMatch.group(1)!) * 60;
  }

  // English seconds: "30 sec", "30 seconds"
  final engSec = RegExp(r'(\d+)\s*sec(?:ond)?s?', caseSensitive: false);
  final engSecMatch = engSec.firstMatch(text);
  if (engSecMatch != null) {
    return int.parse(engSecMatch.group(1)!);
  }

  return null;
}

class CookingModeScreen extends StatefulWidget {
  final String recipeName;
  final List<String> steps;

  const CookingModeScreen({
    super.key,
    required this.recipeName,
    required this.steps,
  });

  @override
  State<CookingModeScreen> createState() => _CookingModeScreenState();
}

class _CookingModeScreenState extends State<CookingModeScreen> {
  int _currentStep = 0;
  Timer? _timer;
  int _remainingSeconds = 0;
  bool _timerRunning = false;
  int? _totalSeconds;

  @override
  void initState() {
    super.initState();
    _setupTimerForStep(_currentStep);
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _setupTimerForStep(int stepIndex) {
    _timer?.cancel();
    _timerRunning = false;
    _totalSeconds = _parseSecondsFromStep(widget.steps[stepIndex]);
    _remainingSeconds = _totalSeconds ?? 0;
  }

  void _startTimer() {
    if (_totalSeconds == null || _totalSeconds == 0) return;
    setState(() => _timerRunning = true);
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_remainingSeconds <= 0) {
        timer.cancel();
        setState(() => _timerRunning = false);
        return;
      }
      setState(() => _remainingSeconds--);
    });
  }

  void _pauseTimer() {
    _timer?.cancel();
    setState(() => _timerRunning = false);
  }

  void _resetTimer() {
    _timer?.cancel();
    setState(() {
      _timerRunning = false;
      _remainingSeconds = _totalSeconds ?? 0;
    });
  }

  void _goToStep(int step) {
    if (step < 0 || step >= widget.steps.length) return;
    _timer?.cancel();
    setState(() {
      _currentStep = step;
      _setupTimerForStep(step);
    });
  }

  String _formatTime(int totalSeconds) {
    final min = totalSeconds ~/ 60;
    final sec = totalSeconds % 60;
    return '${min.toString().padLeft(2, '0')}:${sec.toString().padLeft(2, '0')}';
  }

  @override
  Widget build(BuildContext context) {
    final step = widget.steps[_currentStep];
    final hasTimer = _totalSeconds != null && _totalSeconds! > 0;
    final isFirst = _currentStep == 0;
    final isLast = _currentStep == widget.steps.length - 1;

    // Progress fraction
    final progress = ((_currentStep + 1) / widget.steps.length);

    return Scaffold(
      backgroundColor: AppColors.dark,
      body: SafeArea(
        child: Column(
          children: [
            // ═══ Top bar ═══
            Padding(
              padding: const EdgeInsets.fromLTRB(8, 8, 8, 0),
              child: Row(
                children: [
                  IconButton(
                    onPressed: () => Navigator.pop(context),
                    icon: const Icon(
                      Icons.close_rounded,
                      color: Colors.white70,
                      size: 24,
                    ),
                  ),
                  Expanded(
                    child: Text(
                      widget.recipeName,
                      textAlign: TextAlign.center,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: Colors.white70,
                      ),
                    ),
                  ),
                  const SizedBox(width: 48), // Balance the close button
                ],
              ),
            ),

            // ═══ Progress bar ═══
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 12, 24, 0),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(4),
                child: LinearProgressIndicator(
                  value: progress,
                  minHeight: 4,
                  backgroundColor: Colors.white12,
                  valueColor:
                      const AlwaysStoppedAnimation<Color>(AppColors.brand),
                ),
              ),
            ),

            // ═══ Step content ═══
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 32),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    // Step number
                    Container(
                      width: 56,
                      height: 56,
                      decoration: BoxDecoration(
                        color: AppColors.brand,
                        shape: BoxShape.circle,
                        boxShadow: [
                          BoxShadow(
                            color: AppColors.brand.withOpacity(0.4),
                            blurRadius: 20,
                            spreadRadius: 2,
                          ),
                        ],
                      ),
                      child: Center(
                        child: Text(
                          '${_currentStep + 1}',
                          style: const TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.w800,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'ขั้นตอนที่ ${_currentStep + 1} จาก ${widget.steps.length}',
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                        color: Colors.white38,
                      ),
                    ),
                    const SizedBox(height: 28),

                    // Step text
                    Text(
                      step,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w500,
                        color: Colors.white,
                        height: 1.6,
                      ),
                    ),

                    // ═══ Timer section ═══
                    if (hasTimer) ...[
                      const SizedBox(height: 36),
                      // Timer display
                      Text(
                        _formatTime(_remainingSeconds),
                        style: TextStyle(
                          fontSize: 48,
                          fontWeight: FontWeight.w800,
                          color: _remainingSeconds <= 10 && _timerRunning
                              ? AppColors.brand
                              : Colors.white,
                          fontFeatures: const [
                            FontFeature.tabularFigures(),
                          ],
                        ),
                      ),
                      const SizedBox(height: 16),
                      // Timer controls
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          // Reset
                          _timerControl(
                            icon: Icons.replay_rounded,
                            label: 'รีเซ็ต',
                            onTap: _resetTimer,
                          ),
                          const SizedBox(width: 20),
                          // Play / Pause
                          GestureDetector(
                            onTap: _timerRunning
                                ? _pauseTimer
                                : _startTimer,
                            child: Container(
                              width: 56,
                              height: 56,
                              decoration: BoxDecoration(
                                color: AppColors.brand,
                                shape: BoxShape.circle,
                                boxShadow: [
                                  BoxShadow(
                                    color:
                                        AppColors.brand.withOpacity(0.4),
                                    blurRadius: 16,
                                  ),
                                ],
                              ),
                              child: Icon(
                                _timerRunning
                                    ? Icons.pause_rounded
                                    : Icons.play_arrow_rounded,
                                color: Colors.white,
                                size: 28,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ],
                ),
              ),
            ),

            // ═══ Navigation buttons ═══
            Padding(
              padding: EdgeInsets.fromLTRB(
                24,
                0,
                24,
                16 + MediaQuery.of(context).padding.bottom,
              ),
              child: Row(
                children: [
                  // Previous
                  if (!isFirst)
                    Expanded(
                      child: _navButton(
                        label: 'ก่อนหน้า',
                        icon: Icons.arrow_back_rounded,
                        isPrimary: false,
                        onTap: () => _goToStep(_currentStep - 1),
                      ),
                    ),
                  if (!isFirst && !isLast) const SizedBox(width: 12),
                  // Next / Done
                  Expanded(
                    child: _navButton(
                      label: isLast ? 'เสร็จสิ้น ✅' : 'ถัดไป',
                      icon: isLast ? null : Icons.arrow_forward_rounded,
                      isPrimary: true,
                      onTap: isLast
                          ? () => Navigator.pop(context)
                          : () => _goToStep(_currentStep + 1),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _timerControl({
    required IconData icon,
    required String label,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Column(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: const BoxDecoration(
              color: Colors.white12,
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: Colors.white70, size: 20),
          ),
          const SizedBox(height: 4),
          Text(
            label,
            style: const TextStyle(
              fontSize: 10,
              color: Colors.white38,
            ),
          ),
        ],
      ),
    );
  }

  Widget _navButton({
    required String label,
    IconData? icon,
    required bool isPrimary,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 50,
        decoration: BoxDecoration(
          color: isPrimary ? AppColors.brand : Colors.white12,
          borderRadius: BorderRadius.circular(AppShape.buttonRadius),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (icon != null && !isPrimary) ...[
              Icon(icon, color: Colors.white70, size: 18),
              const SizedBox(width: 6),
            ],
            Text(
              label,
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w700,
                color: isPrimary ? Colors.white : Colors.white70,
              ),
            ),
            if (icon != null && isPrimary) ...[
              const SizedBox(width: 6),
              Icon(icon, color: Colors.white, size: 18),
            ],
          ],
        ),
      ),
    );
  }
}
