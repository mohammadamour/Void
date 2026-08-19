import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'weekly_provider.dart';
import 'weekly_model.dart';

import 'weekly_detail_view.dart';

class WeeklyView extends ConsumerWidget {
  const WeeklyView({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final weeklyState = ref.watch(weeklyProvider);

    final sortedObjectives = [...weeklyState.objectives]
      ..sort((a, b) {
        // First sort by completion status: incomplete first
        if (a.isDone != b.isDone) {
          return a.isDone ? 1 : -1;
        }
        // Then sort by priority weight: higher weight first
        return b.priority.weight.compareTo(a.priority.weight);
      });

    return Scaffold(
      backgroundColor: Colors.black,
      body: SafeArea(
        child: Stack(
          children: [
            Column(
              children: [
                _buildHeader(context, ref, weeklyState),
                Expanded(
                  child: sortedObjectives.isEmpty
                      ? _buildEmptyState(context)
                      : ListView.builder(
                          padding: const EdgeInsets.all(16),
                          itemCount: sortedObjectives.length,
                          itemBuilder: (context, index) {
                            final objective = sortedObjectives[index];
                            return WeeklyObjectiveCard(objective: objective);
                          },
                        ),
                ),
              ],
            ),
            if (weeklyState.isReviewMode) _buildReviewOverlay(context, ref),
          ],
        ),
      ),
      floatingActionButton: weeklyState.isReviewMode
          ? null
          : FloatingActionButton(
              onPressed: () => _showAddObjectiveSheet(context, ref),
              backgroundColor: Colors.white,
              child: const Icon(Icons.add, color: Colors.black),
            ),
    );
  }

  Widget _buildReviewOverlay(BuildContext context, WidgetRef ref) {
    return Positioned.fill(
      child: ClipRRect(
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 5, sigmaY: 5),
          child: Container(
            color: Colors.black.withOpacity(0.7),
            child: Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Text(
                    'WEEK COMPLETE',
                    style: TextStyle(
                        color: Colors.white,
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 4),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'Review your progress and start fresh.',
                    style: TextStyle(color: Colors.grey[400]),
                  ),
                  const SizedBox(height: 32),
                  ElevatedButton(
                    onPressed: () =>
                        ref.read(weeklyProvider.notifier).startNewWeek(),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.white,
                      foregroundColor: Colors.black,
                      padding: const EdgeInsets.symmetric(
                          horizontal: 32, vertical: 16),
                    ),
                    child: const Text('START NEW WEEK',
                        style: TextStyle(fontWeight: FontWeight.bold)),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context, WidgetRef ref, WeeklyState state) {
    final notifier = ref.read(weeklyProvider.notifier);
    final remaining = notifier.remainingTime;
    final status = notifier.adaptiveStatus;

    final isCritical = remaining.inHours < 24;
    final color = isCritical ? const Color(0xFFFF0000) : Colors.white;

    return Padding(
      padding: const EdgeInsets.all(24.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'TIME REMAINING',
                style: TextStyle(
                  color: Colors.grey[800],
                  letterSpacing: 2,
                  fontWeight: FontWeight.bold,
                  fontSize: 10,
                ),
              ),
              const SizedBox(height: 8),
              Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    _formatDuration(remaining),
                    style: TextStyle(
                      color: color,
                      fontSize: 32,
                      fontFamily: 'monospace',
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Padding(
                    padding: const EdgeInsets.only(bottom: 6.0),
                    child: GestureDetector(
                      onTap: () => _showResetConfirmation(context, ref),
                      child: Icon(Icons.refresh, size: 16, color: Colors.grey[800]),
                    ),
                  ),
                ],
              ),
            ],
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              border: Border.all(color: _getStatusColor(status).withOpacity(0.3)),
              borderRadius: BorderRadius.circular(4),
            ),
            child: Text(
              status,
              style: TextStyle(
                color: _getStatusColor(status),
                fontSize: 10,
                fontWeight: FontWeight.bold,
                letterSpacing: 1,
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _showResetConfirmation(BuildContext context, WidgetRef ref) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: const Color(0xFF0D0D0D),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text(
          'RESET CYCLE',
          style: TextStyle(color: Colors.white, fontSize: 12, letterSpacing: 2, fontWeight: FontWeight.bold),
        ),
        content: const Text(
          'Are you sure you want to reset?',
          style: TextStyle(color: Colors.grey, fontSize: 14),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('CANCEL', style: TextStyle(color: Colors.grey[600], fontSize: 11, letterSpacing: 1)),
          ),
          TextButton(
            onPressed: () {
              ref.read(weeklyProvider.notifier).resetWeeklyCycle();
              Navigator.pop(context);
            },
            child: const Text('RESET', style: TextStyle(color: Colors.redAccent, fontSize: 11, letterSpacing: 1, fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }


  Widget _buildEmptyState(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.auto_awesome_mosaic, size: 48, color: Colors.grey[900]),
          const SizedBox(height: 16),
          Text(
            'DESIGN YOUR WEEK',
            style: TextStyle(
                color: Colors.grey[800], letterSpacing: 4, fontSize: 10, fontWeight: FontWeight.bold),
          ),
        ],
      ),
    );
  }

  String _formatDuration(Duration d) {
    String twoDigits(int n) => n.toString().padLeft(2, "0");
    String days = d.inDays > 0 ? "${d.inDays}D " : "";
    String hours = twoDigits(d.inHours.remainder(24));
    String minutes = twoDigits(d.inMinutes.remainder(60));
    String seconds = twoDigits(d.inSeconds.remainder(60));
    return "$days$hours:$minutes:$seconds";
  }

  Color _getStatusColor(String status) {
    switch (status) {
      case 'CRUSHING IT':
        return Colors.greenAccent;
      case 'ON TRACK':
        return Colors.blueAccent;
      case 'BEHIND':
        return Colors.orangeAccent;
      default:
        return Colors.grey;
    }
  }

  void _showAddObjectiveSheet(BuildContext context, WidgetRef ref) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => const AddObjectiveSheet(),
    );
  }
}

class WeeklyObjectiveCard extends ConsumerWidget {
  final WeeklyObjective objective;

  const WeeklyObjectiveCard({super.key, required this.objective});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isDone = objective.isDone;
    final color =
        isDone ? Colors.greenAccent : _getPriorityColor(objective.priority);

    return Opacity(
      opacity: isDone ? 0.5 : 1.0,
      child: Padding(
        padding: const EdgeInsets.only(bottom: 16.0),
        child: GestureDetector(
          onTap: () => Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) =>
                  WeeklyObjectiveDetailView(objective: objective),
            ),
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: BackdropFilter(
              filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
              child: Container(
                decoration: BoxDecoration(
                  color: isDone
                      ? Colors.greenAccent.withOpacity(0.02)
                      : Colors.white.withOpacity(0.05),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: isDone
                        ? Colors.greenAccent.withOpacity(0.1)
                        : Colors.white.withOpacity(0.1),
                  ),
                ),
                child: IntrinsicHeight(
                  child: Row(
                    children: [
                      Container(
                        width: 4,
                        color: color,
                      ),
                      Expanded(
                        child: Padding(
                          padding: const EdgeInsets.all(16.0),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  isDone
                                      ? _buildDonePill()
                                      : _buildPriorityPill(objective.priority),
                                  Text(
                                    '${objective.subTasks.where((st) => st.isDone).length}/${objective.subTasks.length}',
                                    style: TextStyle(
                                        color: isDone
                                            ? Colors.greenAccent.withOpacity(0.5)
                                            : Colors.grey[600],
                                        fontSize: 10),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 8),
                              Hero(
                                tag: 'title_${objective.uuid}',
                                child: Material(
                                  color: Colors.transparent,
                                  child: Text(
                                    objective.title,
                                    style: TextStyle(
                                      color: isDone
                                          ? Colors.greenAccent.withOpacity(0.7)
                                          : Colors.white,
                                      fontSize: 18,
                                      fontWeight: FontWeight.bold,
                                      decoration:
                                          isDone ? TextDecoration.lineThrough : null,
                                    ),
                                  ),
                                ),
                              ),
                              if (objective.subTasks.isNotEmpty) ...[
                                const SizedBox(height: 8),
                                ...objective.subTasks.take(2).map((st) => Padding(
                                      padding:
                                          const EdgeInsets.only(bottom: 4.0),
                                      child: Row(
                                        children: [
                                          Icon(
                                            st.isDone
                                                ? Icons.check_circle
                                                : Icons.circle_outlined,
                                            size: 12,
                                            color: st.isDone
                                                ? Colors.greenAccent
                                                : Colors.grey,
                                          ),
                                          const SizedBox(width: 8),
                                          Text(
                                            st.title,
                                            style: TextStyle(
                                              color: st.isDone
                                                  ? Colors.greenAccent
                                                  : Colors.grey[400],
                                              fontSize: 12,
                                              decoration: st.isDone
                                                  ? TextDecoration.lineThrough
                                                  : null,
                                            ),
                                          ),
                                        ],
                                      ),
                                    )),
                              ],
                              const Spacer(),
                              const SizedBox(height: 12),
                              _buildManualSlider(context, ref),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildDonePill() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        color: Colors.greenAccent.withOpacity(0.2),
        borderRadius: BorderRadius.circular(4),
      ),
      child: const Text(
        'COMPLETED',
        style: TextStyle(
          color: Colors.greenAccent,
          fontSize: 8,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }

  Widget _buildPriorityPill(WeeklyPriority priority) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        color: _getPriorityColor(priority).withOpacity(0.2),
        borderRadius: BorderRadius.circular(4),
      ),
      child: Text(
        priority.label.toUpperCase(),
        style: TextStyle(
          color: _getPriorityColor(priority),
          fontSize: 8,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }

  Widget _buildManualSlider(BuildContext context, WidgetRef ref) {
    final color = _getPriorityColor(objective.priority);
    final effectiveProgress = objective.effectiveProgress;
    final manualProgress = objective.manualProgress;

    return Column(
      children: [
        Stack(
          children: [
            Container(
              height: 2,
              width: double.infinity,
              color: Colors.white.withOpacity(0.1),
            ),
            // Sub-task progress (Reality Sync)
            FractionallySizedBox(
              alignment: Alignment.centerLeft,
              widthFactor: effectiveProgress,
              child: Container(
                height: 2,
                color: color.withOpacity(0.5),
              ),
            ),
            // Manual slider line
            SliderTheme(
              data: SliderTheme.of(context).copyWith(
                trackHeight: 2,
                thumbShape: SliderComponentShape.noThumb,
                overlayShape: SliderComponentShape.noOverlay,
                activeTrackColor: color,
                inactiveTrackColor: Colors.transparent,
              ),
              child: Slider(
                value: manualProgress,
                min: 0.0,
                max: 1.0,
                onChanged: (value) {
                  // Cannot move lower than sub-task completion
                  final subTaskProgress = objective.subTasks.isEmpty
                      ? 0.0
                      : objective.subTasks.where((st) => st.isDone).length /
                          objective.subTasks.length;

                  ref.read(weeklyProvider.notifier).updateManualProgress(
                      objective.uuid, value.clamp(subTaskProgress, 1.0));
                },
              ),
            ),
          ],
        ),
      ],
    );
  }

  Color _getPriorityColor(WeeklyPriority p) {
    switch (p) {
      case WeeklyPriority.critical:
        return Colors.redAccent;
      case WeeklyPriority.essential:
        return Colors.orangeAccent;
      case WeeklyPriority.important:
        return Colors.yellowAccent;
      case WeeklyPriority.trivial:
        return Colors.blueGrey;
      case WeeklyPriority.optional:
        return Colors.grey;
    }
  }
}

class AddObjectiveSheet extends ConsumerStatefulWidget {
  const AddObjectiveSheet({super.key});

  @override
  ConsumerState<AddObjectiveSheet> createState() => _AddObjectiveSheetState();
}

class _AddObjectiveSheetState extends ConsumerState<AddObjectiveSheet> {
  final _titleController = TextEditingController();
  final _whyController = TextEditingController();
  final _subTaskController = TextEditingController();
  WeeklyPriority _selectedPriority = WeeklyPriority.trivial;
  final List<String> _subTasks = [];

  @override
  void dispose() {
    _titleController.dispose();
    _whyController.dispose();
    _subTaskController.dispose();
    super.dispose();
  }

  void _addSubTask() {
    if (_subTaskController.text.isNotEmpty && _subTasks.length < 10) {
      setState(() {
        _subTasks.add(_subTaskController.text);
        _subTaskController.clear();
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final weeklyState = ref.watch(weeklyProvider);
    final canAddCritical = !weeklyState.objectives
        .any((o) => o.priority == WeeklyPriority.critical);
    final essentialCount = weeklyState.objectives
        .where((o) => o.priority == WeeklyPriority.essential)
        .length;
    final canAddEssential = essentialCount < 2;

    return Container(
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom + 24,
        top: 24,
        left: 24,
        right: 24,
      ),
      decoration: const BoxDecoration(
        color: Color(0xFF0A0A0A),
        borderRadius: BorderRadius.vertical(top: Radius.circular(32)),
        border: Border(top: BorderSide(color: Colors.white10)),
      ),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'NEW OBJECTIVE',
                  style: TextStyle(
                      color: Colors.white,
                      letterSpacing: 2,
                      fontWeight: FontWeight.bold),
                ),
                IconButton(
                  onPressed: () => Navigator.pop(context),
                  icon: const Icon(Icons.close, color: Colors.grey),
                ),
              ],
            ),
            const SizedBox(height: 24),
            TextField(
              controller: _titleController,
              autofocus: true,
              style: const TextStyle(
                  color: Colors.white,
                  fontSize: 20,
                  fontWeight: FontWeight.bold),
              decoration: InputDecoration(
                hintText: 'What is the goal?',
                hintStyle: TextStyle(color: Colors.grey[800]),
                border: InputBorder.none,
              ),
            ),
            TextField(
              controller: _whyController,
              style: TextStyle(color: Colors.grey[400], fontSize: 14),
              decoration: InputDecoration(
                hintText: 'Why does this matter?',
                hintStyle: TextStyle(color: Colors.grey[900]),
                border: InputBorder.none,
              ),
            ),
            const SizedBox(height: 24),
            const Text('PRIORITY',
                style: TextStyle(
                    color: Colors.grey, fontSize: 10, letterSpacing: 1)),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              children: WeeklyPriority.values.map((p) {
                final isSelected = _selectedPriority == p;
                final isDisabled =
                    (p == WeeklyPriority.critical && !canAddCritical) ||
                        (p == WeeklyPriority.essential && !canAddEssential);

                return GestureDetector(
                  onTap: isDisabled
                      ? null
                      : () => setState(() => _selectedPriority = p),
                  child: Opacity(
                    opacity: isDisabled ? 0.3 : 1.0,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 12, vertical: 8),
                      decoration: BoxDecoration(
                        color: isSelected
                            ? _getPriorityColor(p)
                            : Colors.transparent,
                        border: Border.all(
                            color: isSelected
                                ? _getPriorityColor(p)
                                : Colors.white10),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        p.label,
                        style: TextStyle(
                          color: isSelected ? Colors.black : Colors.white,
                          fontSize: 12,
                          fontWeight:
                              isSelected ? FontWeight.bold : FontWeight.normal,
                        ),
                      ),
                    ),
                  ),
                );
              }).toList(),
            ),
            const SizedBox(height: 32),
            const Text('SUB-TASKS',
                style: TextStyle(
                    color: Colors.grey, fontSize: 10, letterSpacing: 1)),
            const SizedBox(height: 12),
            ..._subTasks.map((st) => Padding(
                  padding: const EdgeInsets.only(bottom: 8.0),
                  child: Row(
                    children: [
                      const Icon(Icons.circle, size: 6, color: Colors.grey),
                      const SizedBox(width: 12),
                      Expanded(
                          child: Text(st,
                              style: const TextStyle(
                                  color: Colors.white70, fontSize: 14))),
                      IconButton(
                        onPressed: () => setState(() => _subTasks.remove(st)),
                        icon: const Icon(Icons.remove_circle_outline,
                            size: 16, color: Colors.redAccent),
                      ),
                    ],
                  ),
                )),
            if (_subTasks.length < 10)
              TextField(
                controller: _subTaskController,
                style: const TextStyle(color: Colors.white, fontSize: 14),
                onSubmitted: (_) => _addSubTask(),
                decoration: InputDecoration(
                  hintText: 'Add a sub-task...',
                  hintStyle: TextStyle(color: Colors.grey[900]),
                  border: InputBorder.none,
                  suffixIcon: IconButton(
                    onPressed: _addSubTask,
                    icon: const Icon(Icons.add_circle_outline,
                        color: Colors.greenAccent),
                  ),
                ),
              ),
            const SizedBox(height: 32),
            SizedBox(
              width: double.infinity,
              height: 56,
              child: ElevatedButton(
                onPressed: _titleController.text.isEmpty
                    ? null
                    : () {
                        ref.read(weeklyProvider.notifier).addObjective(
                              title: _titleController.text,
                              why: _whyController.text,
                              priority: _selectedPriority,
                              subTaskTitles: _subTasks,
                            );
                        Navigator.pop(context);
                      },
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.white,
                  foregroundColor: Colors.black,
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16)),
                ),
                child: const Text('ACTIVATE OBJECTIVE',
                    style: TextStyle(
                        fontWeight: FontWeight.bold, letterSpacing: 1)),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Color _getPriorityColor(WeeklyPriority p) {
    switch (p) {
      case WeeklyPriority.critical:
        return Colors.redAccent;
      case WeeklyPriority.essential:
        return Colors.orangeAccent;
      case WeeklyPriority.important:
        return Colors.yellowAccent;
      case WeeklyPriority.trivial:
        return Colors.blueGrey;
      case WeeklyPriority.optional:
        return Colors.grey;
    }
  }
}
