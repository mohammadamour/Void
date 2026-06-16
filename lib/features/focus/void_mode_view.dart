import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'focus_provider.dart';

class VoidModeView extends ConsumerStatefulWidget {
  const VoidModeView({super.key});

  @override
  ConsumerState<VoidModeView> createState() => _VoidModeViewState();
}

class _VoidModeViewState extends ConsumerState<VoidModeView> {
  bool _showNumbers = false;
  Timer? _hideTimer;
  Offset _pixelShift = Offset.zero;
  Timer? _shiftTimer;

  @override
  void initState() {
    super.initState();
    // Hide status bar and navigation for true full-screen
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);
    _startPixelShifting();
  }

  @override
  void dispose() {
    _hideTimer?.cancel();
    _shiftTimer?.cancel();
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
    super.dispose();
  }

  void _startPixelShifting() {
    _shiftTimer = Timer.periodic(const Duration(seconds: 30), (timer) {
      if (mounted) {
        setState(() {
          // Subtle movement to prevent burn-in
          _pixelShift = Offset(
            (timer.tick % 5) - 2.0,
            ((timer.tick ~/ 5) % 5) - 2.0,
          );
        });
      }
    });
  }

  void _toggleNumbers() {
    setState(() {
      _showNumbers = !_showNumbers;
    });
    
    _hideTimer?.cancel();
    if (_showNumbers) {
      _hideTimer = Timer(const Duration(seconds: 4), () {
        if (mounted) {
          setState(() => _showNumbers = false);
        }
      });
    }
  }

  void _handleDoubleTap() {
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final focusState = ref.watch(focusProvider);
    
    return Scaffold(
      backgroundColor: Colors.black,
      body: GestureDetector(
        onTap: _toggleNumbers,
        onDoubleTap: _handleDoubleTap,
        child: Stack(
          children: [
            // Circular Progress Ring
            Center(
              child: Transform.translate(
                offset: _pixelShift,
                child: SizedBox(
                  width: 280,
                  height: 280,
                  child: CustomPaint(
                    painter: TimerRingPainter(
                      progress: focusState.remainingSeconds / focusState.initialSeconds,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
            ),

            // On-demand Numeric Timer
            AnimatedOpacity(
              opacity: _showNumbers ? 1.0 : 0.0,
              duration: const Duration(milliseconds: 300),
              child: Center(
                child: Transform.translate(
                  offset: _pixelShift,
                  child: Text(
                    _formatDuration(focusState.remainingSeconds),
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 48,
                      fontFamily: 'monospace',
                      fontWeight: FontWeight.w200,
                      letterSpacing: 4,
                    ),
                  ),
                ),
              ),
            ),

            // Hint for Exit (Top)
            if (_showNumbers)
              Positioned(
                top: 60,
                width: MediaQuery.of(context).size.width,
                child: Center(
                  child: Text(
                    'DOUBLE TAP TO EXIT VOID',
                    style: TextStyle(
                      color: Colors.white.withOpacity(0.3),
                      fontSize: 10,
                      letterSpacing: 2,
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  String _formatDuration(int totalSeconds) {
    final hours = totalSeconds ~/ 3600;
    final minutes = (totalSeconds % 3600) ~/ 60;
    final seconds = totalSeconds % 60;
    
    if (hours > 0) {
      return '${hours.toString().padLeft(2, '0')}:${minutes.toString().padLeft(2, '0')}:${seconds.toString().padLeft(2, '0')}';
    }
    return '${minutes.toString().padLeft(2, '0')}:${seconds.toString().padLeft(2, '0')}';
  }
}

class TimerRingPainter extends CustomPainter {
  final double progress;
  final Color color;

  TimerRingPainter({required this.progress, required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2;
    const strokeWidth = 2.0;

    final bgPaint = Paint()
      ..color = color.withOpacity(0.05)
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth;

    // Background circle (very faint)
    canvas.drawCircle(center, radius, bgPaint);

    // Progress Arc (disappearing)
    final progressPaint = Paint()
      ..color = color.withOpacity(0.6)
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round;

    final sweepAngle = 2 * 3.14159 * progress;
    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      -3.14159 / 2, // Start at top
      sweepAngle,
      false,
      progressPaint,
    );
  }

  @override
  bool shouldRepaint(TimerRingPainter oldDelegate) => 
      oldDelegate.progress != progress;
}
