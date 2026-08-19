import 'dart:ui' show PathMetric;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/theme/app_theme.dart';
import 'habit_model.dart';
import 'habit_provider.dart';

/// A grid layout heatmap where each row represents one week and columns represent Mon-Sun.
/// Displays progress for all days within the global challenge period.
class HabitHeatmap extends ConsumerStatefulWidget {
  final Habit habit;
  final GlobalSettings globalSettings;
  final DateTime selectedDate;
  // Callback when a heatmap square is tapped. Provides the date and any existing log for that day.
  final Function(DateTime date, HabitLog? existingLog) onSquareTap;

  const HabitHeatmap({
    required this.habit,
    required this.globalSettings,
    required this.selectedDate,
    required this.onSquareTap,
    super.key,
  });

  @override
  ConsumerState<HabitHeatmap> createState() => _HabitHeatmapState();
}

class _HabitHeatmapState extends ConsumerState<HabitHeatmap> {
  DateTime? _revealedDate;

  DateTime get _todayUtc {
    return DateTime.now().toUtc().copyWith(
          hour: 0,
          minute: 0,
          second: 0,
          millisecond: 0,
          microsecond: 0,
        );
  }

  String _formatDate(DateTime date) {
    const months = [
      'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'
    ];
    final monthStr = months[date.month - 1];
    return '$monthStr ${date.day}, ${date.year}';
  }

  static const List<String> _weekdays = [
    'Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'
  ];

  @override
  Widget build(BuildContext context) {
    if (widget.globalSettings.periodStartDate == null ||
        widget.globalSettings.periodDurationDays < 1) {
      return const SizedBox.shrink(); // No heatmap if period not initialized
    }

    final startDate = widget.globalSettings.periodStartDate!;
    final endDate =
        startDate.add(Duration(days: widget.globalSettings.periodDurationDays - 1));

    // Watch all logs for this habit within the global period
    final habitLogsAsync = ref.watch(habitLogsProvider(
      (widget.habit.id, startDate, endDate),
    ));

    return habitLogsAsync.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (err, stack) => Center(
          child: Text('Error loading logs: $err',
              style: const TextStyle(color: Colors.red))),
      data: (logs) {
        // Map logs for quick lookup by date
        final logsByDate = {
          for (var log in logs)
            log.date.copyWith(
              hour: 0,
              minute: 0,
              second: 0,
              millisecond: 0,
              microsecond: 0,
            ): log
        };

        // Align grid with Mon-Sun weekdays (Dart weekday starts at 1 = Monday)
        final startWeekMonday =
            startDate.subtract(Duration(days: startDate.weekday - 1));
        final endWeekSunday =
            endDate.add(Duration(days: 7 - endDate.weekday));
        final totalGridDays =
            endWeekSunday.difference(startWeekMonday).inDays + 1;
        final numWeeks = totalGridDays ~/ 7;

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            // Date reveal text field
            Padding(
              padding: const EdgeInsets.only(bottom: 12.0),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    _formatDate(_revealedDate ?? _todayUtc).toUpperCase(),
                    style: TextStyle(
                      color: _revealedDate != null
                          ? Color(widget.habit.themeColorHex)
                          : VoidTheme.white.withOpacity(0.6),
                      fontSize: 12,
                      fontFamily: 'monospace',
                      fontWeight: FontWeight.bold,
                      letterSpacing: 1.2,
                    ),
                  ),
                  Text(
                    _revealedDate != null ? 'REVEALED' : 'TODAY',
                    style: TextStyle(
                      color: _revealedDate != null
                          ? Color(widget.habit.themeColorHex).withOpacity(0.7)
                          : VoidTheme.white.withOpacity(0.3),
                      fontSize: 9,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 1.0,
                    ),
                  ),
                ],
              ),
            ),

            // Column weekday headers
            Padding(
              padding: const EdgeInsets.only(bottom: 6.0),
              child: Row(
                children: List.generate(7, (index) {
                  return Expanded(
                    child: Center(
                      child: Text(
                        _weekdays[index],
                        style: TextStyle(
                          color: VoidTheme.white.withOpacity(0.3),
                          fontSize: 9,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  );
                }),
              ),
            ),

            // Grid of squares (rendered as Rows inside a Column)
            Column(
              children: List.generate(numWeeks, (rowIndex) {
                return Padding(
                  padding: const EdgeInsets.symmetric(vertical: 3.0),
                  child: Row(
                    children: List.generate(7, (colIndex) {
                      final dayOffset = rowIndex * 7 + colIndex;
                      final currentDate =
                          startWeekMonday.add(Duration(days: dayOffset));
                      final isWithinChallenge =
                          !currentDate.isBefore(startDate) &&
                              !currentDate.isAfter(endDate);

                      if (!isWithinChallenge) {
                        return const Expanded(
                          child: SizedBox(
                            width: 20,
                            height: 20,
                          ),
                        );
                      }

                      final isToday =
                          DateUtils.isSameDay(currentDate, _todayUtc);
                      final isFutureDay = currentDate.isAfter(_todayUtc);

                      final normalizedDate = currentDate.copyWith(
                        hour: 0,
                        minute: 0,
                        second: 0,
                        millisecond: 0,
                        microsecond: 0,
                      );
                      final habitLog = logsByDate[normalizedDate];

                      return Expanded(
                        child: Center(
                          child: _buildSquareWrapper(
                            currentDate: currentDate,
                            habitLog: habitLog,
                            isToday: isToday,
                            isFutureDay: isFutureDay,
                            isWithinChallenge: isWithinChallenge,
                          ),
                        ),
                      );
                    }),
                  ),
                );
              }),
            ),
          ],
        );
      },
    );
  }

  Widget _buildSquareWrapper({
    required DateTime currentDate,
    required HabitLog? habitLog,
    required bool isToday,
    required bool isFutureDay,
    required bool isWithinChallenge,
  }) {
    final themeColor = Color(widget.habit.themeColorHex);

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTapDown: (_) {
        setState(() {
          _revealedDate = currentDate;
        });
      },
      onTapUp: (_) {
        setState(() {
          _revealedDate = null;
        });
        _handleSquareTap(currentDate, habitLog, isFutureDay);
      },
      onTapCancel: () {
        setState(() {
          _revealedDate = null;
        });
      },
      child: _buildSquare(
        currentDate: currentDate,
        habitLog: habitLog,
        themeColor: themeColor,
        isToday: isToday,
        isFutureDay: isFutureDay,
      ),
    );
  }

  void _handleSquareTap(DateTime date, HabitLog? habitLog, bool isFutureDay) {
    if (isFutureDay) return;

    // Trigger update selected date in parent view
    widget.onSquareTap(date, habitLog);

    if (habitLog == null) {
      // Missed/empty day: Trigger logging flow
      if (widget.habit.type == HabitType.binary) {
        // Log immediately
        ref.read(habitProvider.notifier).logSession(
              habitId: widget.habit.id,
              date: date,
              completedIncrements: 1,
            );
      } else {
        // Incremental habit: open the incremental popup dialog
        _showIncrementalLogPopup(context, ref, date);
      }
    }
  }

  Widget _buildSquare({
    required DateTime currentDate,
    required HabitLog? habitLog,
    required Color themeColor,
    required bool isToday,
    required bool isFutureDay,
  }) {
    Color? fillColor;
    Border? border;

    if (isFutureDay) {
      // Low opacity dashed border container for future days
      return CustomPaint(
        size: const Size(20, 20),
        painter: DashedBorderPainter(
          color: VoidTheme.white.withOpacity(0.12),
          borderRadius: 4.0,
        ),
        child: Container(
          width: 20,
          height: 20,
          decoration: BoxDecoration(
            color: VoidTheme.white.withOpacity(0.01),
            borderRadius: BorderRadius.circular(4),
          ),
        ),
      );
    } else if (habitLog == null) {
      // Missed day: Neutral dark hollow cell with solid border
      fillColor = VoidTheme.grey900.withOpacity(0.7);
      border = Border.all(
        color: isToday
            ? themeColor.withOpacity(0.6) // highlight today if missed
            : VoidTheme.white.withOpacity(0.12),
        width: isToday ? 1.5 : 1.0,
      );
    } else {
      // Logged day: Apply theme color based on completion
      if (widget.habit.type == HabitType.binary) {
        fillColor = themeColor; // Full theme color for complete binary
      } else {
        // Incremental habit
        final completed = habitLog.completedIncrements;
        final target = widget.habit.targetIncrements ?? 1;
        final opacity = completed / target;
        // Clamp opacity to show darker variants for partial progress
        fillColor = themeColor.withOpacity(opacity.clamp(0.25, 1.0));
      }
      if (isToday) {
        border = Border.all(color: VoidTheme.white.withOpacity(0.8), width: 1.5);
      }
    }

    return Container(
      width: 20,
      height: 20,
      decoration: BoxDecoration(
        color: fillColor,
        border: border,
        borderRadius: BorderRadius.circular(4),
      ),
    );
  }

  void _showIncrementalLogPopup(
      BuildContext context, WidgetRef ref, DateTime date) {
    final target = widget.habit.targetIncrements ?? 1;
    final label = widget.habit.incrementLabel ?? 'units';
    int selectedValue = target; // Default to full target

    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            return Container(
              padding: EdgeInsets.only(
                bottom: MediaQuery.of(context).viewInsets.bottom + 32,
                top: 24,
                left: 24,
                right: 24,
              ),
              decoration: const BoxDecoration(
                color: VoidTheme.grey900,
                borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
                border: Border(top: BorderSide(color: Colors.white10)),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'LOG PROGRESS',
                        style: TextStyle(
                          color: VoidTheme.white.withOpacity(0.5),
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                          letterSpacing: 2,
                        ),
                      ),
                      IconButton(
                        onPressed: () => Navigator.pop(context),
                        icon: const Icon(Icons.close, color: Colors.grey, size: 20),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Text(
                    widget.habit.name.toUpperCase(),
                    style: const TextStyle(
                      color: VoidTheme.white,
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 1.5,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    _formatDate(date).toUpperCase(),
                    style: TextStyle(
                      color: Color(widget.habit.themeColorHex),
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                      fontFamily: 'monospace',
                    ),
                  ),
                  const SizedBox(height: 32),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      GestureDetector(
                        onTap: () {
                          if (selectedValue > 1) {
                            setModalState(() {
                              selectedValue--;
                            });
                          }
                        },
                        child: Container(
                          width: 48,
                          height: 48,
                          decoration: BoxDecoration(
                            border: Border.all(
                              color: VoidTheme.white.withOpacity(0.2),
                              width: 1.5,
                            ),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: const Icon(Icons.remove, color: VoidTheme.white),
                        ),
                      ),
                      Column(
                        children: [
                          Text(
                            '$selectedValue',
                            style: const TextStyle(
                              color: VoidTheme.white,
                              fontSize: 36,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          Text(
                            'of $target $label',
                            style: TextStyle(
                              color: VoidTheme.white.withOpacity(0.5),
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                      GestureDetector(
                        onTap: () {
                          if (selectedValue < target) {
                            setModalState(() {
                              selectedValue++;
                            });
                          }
                        },
                        child: Container(
                          width: 48,
                          height: 48,
                          decoration: BoxDecoration(
                            border: Border.all(
                              color: VoidTheme.white.withOpacity(0.2),
                              width: 1.5,
                            ),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: const Icon(Icons.add, color: VoidTheme.white),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 32),
                  SizedBox(
                    width: double.infinity,
                    height: 50,
                    child: ElevatedButton(
                      onPressed: () {
                        ref.read(habitProvider.notifier).logSession(
                              habitId: widget.habit.id,
                              date: date,
                              completedIncrements: selectedValue,
                            );
                        Navigator.pop(context);
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Color(widget.habit.themeColorHex),
                        foregroundColor: VoidTheme.black,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                      child: const Text(
                        'LOG SESSION',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          letterSpacing: 1.5,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }
}

/// A CustomPainter that draws a dashed border around a rounded rectangle.
class DashedBorderPainter extends CustomPainter {
  final Color color;
  final double strokeWidth;
  final double gap;
  final double dashLength;
  final double borderRadius;

  DashedBorderPainter({
    required this.color,
    this.strokeWidth = 1.0,
    this.gap = 2.0,
    this.dashLength = 3.0,
    this.borderRadius = 4.0,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = strokeWidth
      ..style = PaintingStyle.stroke;

    final path = Path()
      ..addRRect(RRect.fromRectAndRadius(
        Rect.fromLTWH(0, 0, size.width, size.height),
        Radius.circular(borderRadius),
      ));

    final Path dashedPath = Path();
    double distance = 0.0;
    for (final PathMetric measure in path.computeMetrics()) {
      while (distance < measure.length) {
        dashedPath.addPath(
          measure.extractPath(distance, distance + dashLength),
          Offset.zero,
        );
        distance += dashLength + gap;
      }
    }
    canvas.drawPath(dashedPath, paint);
  }

  @override
  bool shouldRepaint(covariant DashedBorderPainter oldDelegate) {
    return oldDelegate.color != color ||
        oldDelegate.strokeWidth != strokeWidth ||
        oldDelegate.gap != gap ||
        oldDelegate.dashLength != dashLength ||
        oldDelegate.borderRadius != borderRadius;
  }
}
