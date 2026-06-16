import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';
import 'weekly_model.dart';
import 'weekly_provider.dart';

class WeeklyObjectiveDetailView extends ConsumerWidget {
  final WeeklyObjective objective;

  const WeeklyObjectiveDetailView({super.key, required this.objective});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final currentObjective = ref.watch(weeklyProvider).objectives.firstWhere(
          (o) => o.uuid == objective.uuid,
          orElse: () => objective,
        );
    final color = _getPriorityColor(currentObjective.priority);

    return Scaffold(
      backgroundColor: Colors.black,
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            backgroundColor: Colors.black,
            expandedHeight: 200,
            pinned: true,
            flexibleSpace: FlexibleSpaceBar(
              title: Hero(
                tag: 'title_${currentObjective.uuid}',
                child: Material(
                  color: Colors.transparent,
                  child: Text(
                    currentObjective.title,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
              background: Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      color.withOpacity(0.3),
                      Colors.black,
                    ],
                  ),
                ),
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(24.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (currentObjective.why.isNotEmpty) ...[
                    const Text(
                      'THE WHY',
                      style: TextStyle(
                          color: Colors.grey, fontSize: 10, letterSpacing: 2),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      currentObjective.why,
                      style: TextStyle(
                          color: Colors.grey[400], fontSize: 16, height: 1.5),
                    ),
                    const SizedBox(height: 32),
                  ],
                  const Text(
                    'SUB-TASKS',
                    style: TextStyle(
                        color: Colors.grey, fontSize: 10, letterSpacing: 2),
                  ),
                  const SizedBox(height: 16),
                  ...currentObjective.subTasks.map((st) =>
                      _buildSubTaskTile(context, ref, currentObjective, st)),
                  const SizedBox(
                      height: 80), // Extra space for the fixed button
                ],
              ),
            ),
          ),
        ],
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.only(bottom: 24.0),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              SizedBox(
                width: 180,
                height: 44,
                child: OutlinedButton(
                  onPressed: () =>
                      _showEditSheet(context, ref, currentObjective),
                  style: OutlinedButton.styleFrom(
                    side: BorderSide(color: color.withOpacity(0.3)),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12)),
                  ),
                  child: Text(
                    'EDIT OBJECTIVE',
                    style: TextStyle(
                      color: color,
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 1,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showEditSheet(
      BuildContext context, WidgetRef ref, WeeklyObjective objective) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => EditObjectiveSheet(objective: objective),
    );
  }

  Widget _buildSubTaskTile(
      BuildContext context, WidgetRef ref, WeeklyObjective parent, SubTask st) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12.0),
      child: InkWell(
        onTap: () => ref
            .read(weeklyProvider.notifier)
            .toggleSubTask(parent.uuid, st.uuid),
        borderRadius: BorderRadius.circular(12),
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.05),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: Colors.white.withOpacity(0.1)),
          ),
          child: Row(
            children: [
              Icon(
                st.isDone ? Icons.check_circle : Icons.circle_outlined,
                color: st.isDone ? Colors.greenAccent : Colors.grey,
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Text(
                  st.title,
                  style: TextStyle(
                    color: st.isDone ? Colors.grey : Colors.white,
                    fontSize: 16,
                    decoration: st.isDone ? TextDecoration.lineThrough : null,
                  ),
                ),
              ),
            ],
          ),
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

class EditObjectiveSheet extends ConsumerStatefulWidget {
  final WeeklyObjective objective;

  const EditObjectiveSheet({super.key, required this.objective});

  @override
  ConsumerState<EditObjectiveSheet> createState() => _EditObjectiveSheetState();
}

class _EditObjectiveSheetState extends ConsumerState<EditObjectiveSheet> {
  late TextEditingController _titleController;
  late TextEditingController _whyController;
  final _subTaskController = TextEditingController();
  late WeeklyPriority _selectedPriority;
  late List<SubTask> _subTasks;

  @override
  void initState() {
    super.initState();
    _titleController = TextEditingController(text: widget.objective.title);
    _whyController = TextEditingController(text: widget.objective.why);
    _selectedPriority = widget.objective.priority;
    _subTasks = List.from(widget.objective.subTasks);
  }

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
        _subTasks.add(SubTask(
          uuid: const Uuid().v4(),
          title: _subTaskController.text,
          isDone: false,
        ));
        _subTaskController.clear();
      });
    }
  }

  void _submit() {
    if (_titleController.text.isEmpty) return;

    ref.read(weeklyProvider.notifier).editObjective(
          uuid: widget.objective.uuid,
          title: _titleController.text,
          priority: _selectedPriority,
          why: _whyController.text,
          subTasks: _subTasks,
        );
    Navigator.pop(context);
  }

  void _delete() {
    ref.read(weeklyProvider.notifier).deleteObjective(widget.objective.uuid);
    Navigator.pop(context); // Close sheet
    Navigator.pop(context); // Close detail view
  }

  @override
  Widget build(BuildContext context) {
    final weeklyState = ref.watch(weeklyProvider);
    final canAddCritical = !weeklyState.objectives.any((o) =>
        o.priority == WeeklyPriority.critical &&
        o.uuid != widget.objective.uuid);
    final essentialCount = weeklyState.objectives
        .where((o) =>
            o.priority == WeeklyPriority.essential &&
            o.uuid != widget.objective.uuid)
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
                  'EDIT OBJECTIVE',
                  style: TextStyle(
                      color: Colors.white,
                      letterSpacing: 2,
                      fontWeight: FontWeight.bold),
                ),
                TextButton(
                  onPressed: _delete,
                  child: const Text('DELETE',
                      style: TextStyle(
                          color: Colors.redAccent,
                          fontSize: 12,
                          fontWeight: FontWeight.bold)),
                ),
              ],
            ),
            const SizedBox(height: 24),
            TextField(
              controller: _titleController,
              style: const TextStyle(
                  color: Colors.white,
                  fontSize: 20,
                  fontWeight: FontWeight.bold),
              decoration: InputDecoration(
                hintText: 'Goal Title',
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
                      Icon(st.isDone ? Icons.check_circle : Icons.circle,
                          size: 14,
                          color: st.isDone ? Colors.greenAccent : Colors.grey),
                      const SizedBox(width: 12),
                      Expanded(
                          child: Text(st.title,
                              style: TextStyle(
                                  color: st.isDone ? Colors.grey : Colors.white,
                                  fontSize: 14))),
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
                onPressed: _submit,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.white,
                  foregroundColor: Colors.black,
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16)),
                ),
                child: const Text('SAVE CHANGES',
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
