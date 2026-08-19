import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'focus_provider.dart';
import 'focus_model.dart';
import 'void_mode_view.dart';

class FocusView extends ConsumerWidget {
  const FocusView({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final focusState = ref.watch(focusProvider);
    final notifier = ref.read(focusProvider.notifier);

    return Scaffold(
      backgroundColor: Colors.black,
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // Timer Visualization (Ring)
            SizedBox(
              width: 300,
              height: 300,
              child: Stack(
                alignment: Alignment.center,
                children: [
                  CustomPaint(
                    size: const Size(280, 280),
                    painter: TimerRingPainter(
                      progress: focusState.remainingSeconds / focusState.initialSeconds,
                      color: Colors.white,
                    ),
                  ),
                  // Main Numeric Timer
                  Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        _formatDuration(focusState.remainingSeconds),
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 64,
                          fontFamily: 'monospace',
                          fontWeight: FontWeight.bold,
                          letterSpacing: -2,
                        ),
                      ),
                      if (focusState.status == FocusStatus.idle)
                        Text(
                          'READY',
                          style: TextStyle(
                            color: Colors.grey[800],
                            letterSpacing: 4,
                            fontSize: 10,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                    ],
                  ),
                ],
              ),
            ),

            const SizedBox(height: 48),

            // Duration Selector / Input (only when idle)
            if (focusState.status == FocusStatus.idle)
              _buildDurationPicker(context, notifier, focusState),

            const SizedBox(height: 48),

            // Controls
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                if (focusState.status != FocusStatus.idle)
                  IconButton(
                    onPressed: notifier.resetTimer,
                    icon: const Icon(Icons.refresh, color: Colors.white24, size: 28),
                  ),
                const SizedBox(width: 24),
                GestureDetector(
                  onTap: () {
                    if (focusState.status == FocusStatus.running) {
                      notifier.pauseTimer();
                    } else {
                      notifier.startTimer();
                    }
                  },
                  child: Container(
                    width: 72,
                    height: 72,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: Colors.white,
                    ),
                    child: Icon(
                      focusState.status == FocusStatus.running
                          ? Icons.pause
                          : Icons.play_arrow,
                      color: Colors.black,
                      size: 32,
                    ),
                  ),
                ),
                const SizedBox(width: 24),
                if (focusState.status != FocusStatus.idle)
                  IconButton(
                    onPressed: () => _enterVoidMode(context),
                    icon: const Icon(Icons.fullscreen, color: Colors.white24, size: 28),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDurationPicker(BuildContext context, FocusNotifier notifier, FocusState state) {
    return GestureDetector(
      onTap: () => _showCustomDurationSheet(context, notifier, state),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
        decoration: BoxDecoration(
          border: Border.all(color: Colors.white10),
          borderRadius: BorderRadius.circular(16),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.edit_calendar_outlined, color: Colors.white54, size: 16),
            const SizedBox(width: 12),
            Text(
              'SET DURATION',
              style: TextStyle(
                color: Colors.white.withOpacity(0.6),
                letterSpacing: 2,
                fontSize: 10,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showCustomDurationSheet(BuildContext context, FocusNotifier notifier, FocusState state) {
    int h = state.initialSeconds ~/ 3600;
    int m = (state.initialSeconds % 3600) ~/ 60;
    int s = state.initialSeconds % 60;

    showModalBottomSheet(
      context: context,
      backgroundColor: const Color(0xFF0A0A0A),
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(32))),
      builder: (context) => StatefulBuilder(
        builder: (context, setModalState) => Container(
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text(
                'CUSTOM DURATION',
                style: TextStyle(color: Colors.white, letterSpacing: 4, fontSize: 12, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 32),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  _buildTimeUnit(context, 'H', h, (val) => setModalState(() => h = val)),
                  _buildTimeUnit(context, 'M', m, (val) => setModalState(() => m = val)),
                  _buildTimeUnit(context, 'S', s, (val) => setModalState(() => s = val)),
                ],
              ),
              const SizedBox(height: 48),
              SizedBox(
                width: double.infinity,
                height: 56,
                child: ElevatedButton(
                  onPressed: () {
                    notifier.setCustomDuration(h, m, s);
                    Navigator.pop(context);
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.white,
                    foregroundColor: Colors.black,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                  ),
                  child: const Text('CONFIRM', style: TextStyle(fontWeight: FontWeight.bold, letterSpacing: 2)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTimeUnit(BuildContext context, String label, int value, Function(int) onChanged) {
    return Column(
      children: [
        IconButton(
          onPressed: () => onChanged((value + 1) % (label == 'H' ? 24 : 60)),
          icon: const Icon(Icons.keyboard_arrow_up, color: Colors.white54),
        ),
        Text(
          value.toString().padLeft(2, '0'),
          style: const TextStyle(color: Colors.white, fontSize: 32, fontFamily: 'monospace', fontWeight: FontWeight.bold),
        ),
        IconButton(
          onPressed: () => onChanged((value - 1 + (label == 'H' ? 24 : 60)) % (label == 'H' ? 24 : 60)),
          icon: const Icon(Icons.keyboard_arrow_down, color: Colors.white54),
        ),
        const SizedBox(height: 4),
        Text(label, style: TextStyle(color: Colors.grey[800], fontSize: 10, fontWeight: FontWeight.bold)),
      ],
    );
  }

  void _enterVoidMode(BuildContext context) {
    Navigator.of(context).push(
      PageRouteBuilder(
        pageBuilder: (context, animation, secondaryAnimation) => const VoidModeView(),
        transitionsBuilder: (context, animation, secondaryAnimation, child) {
          return FadeTransition(opacity: animation, child: child);
        },
        fullscreenDialog: true,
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

    canvas.drawCircle(center, radius, bgPaint);

    final progressPaint = Paint()
      ..color = color.withOpacity(0.6)
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round;

    final sweepAngle = 2 * 3.14159 * progress;
    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      -3.14159 / 2,
      sweepAngle,
      false,
      progressPaint,
    );
  }

  @override
  bool shouldRepaint(TimerRingPainter oldDelegate) => oldDelegate.progress != progress;
}
