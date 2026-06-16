import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter/services.dart';
import '../../core/theme/app_theme.dart';
import 'todo_provider.dart';
import 'task_model.dart';

class TodoView extends ConsumerStatefulWidget {
  const TodoView({super.key});

  @override
  ConsumerState<TodoView> createState() => _TodoViewState();
}

class _TodoViewState extends ConsumerState<TodoView> {
  final Set<String> _expandedTaskUuids = {};

  @override
  Widget build(BuildContext context) {
    final rawTasks = ref.watch(todoListProvider);
    final stats = ref.watch(todoProgressProvider);

    final todoList = [...rawTasks]..sort((a, b) {
        if (a.isDone && !b.isDone) return 1;
        if (!a.isDone && b.isDone) return -1;
        if (!a.isDone && !b.isDone) {
          return b.priority.weight.compareTo(a.priority.weight);
        }
        return 0;
      });

    return Column(
      children: [
        if (stats.velocity > 0)
          Padding(
            padding: const EdgeInsets.fromLTRB(24, 8, 24, 16),
            child: TweenAnimationBuilder<double>(
              duration: const Duration(milliseconds: 1500),
              curve: Curves.easeOutCubic,
              tween: Tween<double>(begin: 0, end: stats.progress),
              builder: (context, value, child) {
                final color = Color.lerp(
                  VoidTheme.completed.withOpacity(0.3),
                  const Color(0xFF00E676), // Vibrant Green
                  value,
                );

                return Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'PROGRESS',
                          style: TextStyle(
                            fontSize: 10,
                            color: Colors.grey[600],
                            letterSpacing: 2,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        Text(
                          '${(value * 100).toInt()}%',
                          style: TextStyle(
                            fontSize: 10,
                            color: color,
                            letterSpacing: 2,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(4),
                      child: LinearProgressIndicator(
                        value: value,
                        minHeight: 10,
                        backgroundColor: Colors.white.withOpacity(0.05),
                        valueColor: AlwaysStoppedAnimation<Color>(color!),
                      ),
                    ),
                  ],
                );
              },
            ),
          ),
        Expanded(
          child: todoList.isEmpty
              ? _buildEmptyState()
              : ListView.builder(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  itemCount: todoList.length,
                  itemBuilder: (context, index) {
                    final task = todoList[index];
                    final isExpanded = _expandedTaskUuids.contains(task.uuid);

                    return Column(
                      children: [
                        Container(
                          margin: const EdgeInsets.only(bottom: 12),
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              begin: Alignment.centerLeft,
                              end: Alignment.centerRight,
                              colors: [
                                (task.isDone
                                        ? VoidTheme.completed
                                        : _getPriorityColor(task.priority))
                                    .withOpacity(0.15),
                                Colors.black,
                              ],
                            ),
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(
                              color: Colors.white.withOpacity(0.05),
                              width: 0.5,
                            ),
                          ),
                          child: IntrinsicHeight(
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                // Left-accent stripe
                                Container(
                                  width: 3,
                                  decoration: BoxDecoration(
                                    color: task.isDone
                                        ? VoidTheme.completed
                                        : _getPriorityColor(task.priority),
                                    borderRadius: const BorderRadius.only(
                                      topLeft: Radius.circular(8),
                                      bottomLeft: Radius.circular(8),
                                    ),
                                  ),
                                ),
                                Expanded(
                                  child: ListTile(
                                    contentPadding:
                                        const EdgeInsets.fromLTRB(12, 4, 16, 4),
                                    leading: IconButton(
                                      icon: Icon(Icons.delete_outline,
                                          size: 20,
                                          color: Colors.white.withOpacity(0.1)),
                                      onPressed: () => ref
                                          .read(todoListProvider.notifier)
                                          .deleteTask(task.uuid),
                                    ),
                                    title: Text(
                                      task.title,
                                      style: TextStyle(
                                        fontSize: 16,
                                        decoration: task.isDone
                                            ? TextDecoration.lineThrough
                                            : null,
                                        color: task.isDone
                                            ? VoidTheme.completed
                                                .withOpacity(0.8)
                                            : Colors.white,
                                        fontWeight: FontWeight.w600,
                                        letterSpacing: 0.2,
                                      ),
                                    ),
                                    subtitle: Row(
                                      children: [
                                        Text(
                                          task.priority.label.toUpperCase(),
                                          style: TextStyle(
                                            color: Colors.grey[700],
                                            fontSize: 10,
                                            letterSpacing: 1,
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                        if (task.subTasks.isNotEmpty) ...[
                                          const SizedBox(width: 12),
                                          Text(
                                            '${task.subTasks.where((st) => st.isDone).length}/${task.subTasks.length}',
                                            style: TextStyle(
                                                fontSize: 10,
                                                color: Colors.grey[800]),
                                          ),
                                        ],
                                      ],
                                    ),
                                    trailing: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        if (task.subTasks.isNotEmpty)
                                          IconButton(
                                            icon: Icon(
                                              isExpanded
                                                  ? Icons.keyboard_arrow_up
                                                  : Icons.keyboard_arrow_down,
                                              color: Colors.grey[700],
                                            ),
                                            onPressed: () {
                                              setState(() {
                                                if (isExpanded) {
                                                  _expandedTaskUuids
                                                      .remove(task.uuid);
                                                } else {
                                                  _expandedTaskUuids
                                                      .add(task.uuid);
                                                }
                                              });
                                            },
                                          ),
                                        Checkbox(
                                          value: task.isDone,
                                          activeColor: Colors.white,
                                          checkColor: Colors.black,
                                          side: BorderSide(
                                              color: task.isDone
                                                  ? VoidTheme.completed
                                                  : Colors.grey[800]!,
                                              width: 2),
                                          shape: RoundedRectangleBorder(
                                              borderRadius:
                                                  BorderRadius.circular(4)),
                                          onChanged: task.subTasks.isEmpty
                                              ? (value) {
                                                  HapticFeedback.lightImpact();
                                                  _playCompletionSound();
                                                  ref
                                                      .read(todoListProvider
                                                          .notifier)
                                                      .toggleTask(task.uuid);
                                                }
                                              : null,
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                        if (isExpanded && task.subTasks.isNotEmpty)
                          ...task.subTasks.map(
                            (st) => Padding(
                              padding: const EdgeInsets.only(
                                  left: 48, right: 16, bottom: 4),
                              child: Container(
                                decoration: BoxDecoration(
                                  color: Colors.transparent,
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: ListTile(
                                  dense: true,
                                  contentPadding: const EdgeInsets.symmetric(
                                      horizontal: 12),
                                  title: Text(
                                    st.title,
                                    style: TextStyle(
                                      fontSize: 13,
                                      decoration: st.isDone
                                          ? TextDecoration.lineThrough
                                          : null,
                                      color: st.isDone
                                          ? VoidTheme.completed.withOpacity(0.7)
                                          : Colors.grey[400],
                                    ),
                                  ),
                                  trailing: Checkbox(
                                    value: st.isDone,
                                    activeColor: Colors.white,
                                    checkColor: Colors.black,
                                    side: BorderSide(
                                        color: st.isDone
                                            ? VoidTheme.completed
                                            : Colors.grey[900]!,
                                        width: 1.5),
                                    shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(4)),
                                    onChanged: (value) {
                                      HapticFeedback.lightImpact();
                                      _playCompletionSound();
                                      ref
                                          .read(todoListProvider.notifier)
                                          .toggleSubTask(task.uuid, st.uuid);
                                    },
                                  ),
                                ),
                              ),
                            ),
                          )
                      ],
                    );
                  },
                ),
        ),
      ],
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.blur_on, size: 64, color: Colors.grey[900]),
          const SizedBox(height: 16),
          Text(
            'VOID IS EMPTY',
            style: TextStyle(
              color: Colors.grey[800],
              letterSpacing: 4,
              fontSize: 12,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  Color _getPriorityColor(TaskPriority priority) {
    switch (priority) {
      case TaskPriority.high:
        return VoidTheme.critical;
      case TaskPriority.medium:
        return VoidTheme.important;
      case TaskPriority.low:
        return VoidTheme.defaultSlate;
    }
  }

  void _playCompletionSound() {
    // Placeholder for completion sound effect
    // Path: assets/audio/complete.mp3
  }
}

class AddTaskSheet extends ConsumerStatefulWidget {
  const AddTaskSheet({super.key});

  @override
  ConsumerState<AddTaskSheet> createState() => _AddTaskSheetState();
}

class _AddTaskSheetState extends ConsumerState<AddTaskSheet> {
  final _controller = TextEditingController();
  final _subTaskController = TextEditingController();
  TaskPriority _priority = TaskPriority.low;
  final List<String> _subTaskTitles = [];

  @override
  void dispose() {
    _controller.dispose();
    _subTaskController.dispose();
    super.dispose();
  }

  void _addSubTask() {
    final text = _subTaskController.text.trim();
    if (text.isNotEmpty && _subTaskTitles.length < 5) {
      setState(() {
        _subTaskTitles.add(text);
        _subTaskController.clear();
      });
    }
  }

  void _submit() {
    final text = _controller.text.trim();
    if (text.isEmpty) return;

    ref.read(todoListProvider.notifier).addTask(
          text,
          _priority,
          subTaskTitles: _subTaskTitles.isNotEmpty ? _subTaskTitles : null,
        );

    _controller.clear();
    setState(() {
      _subTaskTitles.clear();
      _priority = TaskPriority.low;
    });
  }

  @override
  Widget build(BuildContext context) {
    final constraints = ref.watch(todoConstraintsProvider);
    final canHaveSubTasks = _priority != TaskPriority.low;

    return Container(
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom + 24,
        left: 24,
        right: 24,
        top: 24,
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
                Text(
                  'NEW TASK',
                  style: TextStyle(
                    color: Colors.grey[600],
                    letterSpacing: 2,
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                if (!constraints.canAddMore)
                  const Text(
                    'LIMIT REACHED',
                    style: TextStyle(
                        color: Colors.redAccent,
                        fontSize: 10,
                        fontWeight: FontWeight.bold),
                  ),
              ],
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _controller,
              autofocus: true,
              style: const TextStyle(
                  color: Colors.white,
                  fontSize: 20,
                  fontWeight: FontWeight.bold),
              decoration: InputDecoration(
                hintText: constraints.canAddMore
                    ? 'What needs to be done?'
                    : 'List capacity reached (10/10)',
                hintStyle: TextStyle(color: Colors.grey[900]),
                border: InputBorder.none,
                enabled: constraints.canAddMore,
              ),
              onSubmitted: (_) => constraints.canAddMore ? _submit() : null,
            ),
            const SizedBox(height: 24),
            Row(
              children: [
                _PriorityButton(
                  label: 'CRITICAL',
                  color: Colors.redAccent,
                  isSelected: _priority == TaskPriority.high,
                  isDisabled: !constraints.canAddCritical,
                  onTap: () => setState(() => _priority = TaskPriority.high),
                ),
                const SizedBox(width: 8),
                _PriorityButton(
                  label: 'IMPORTANT',
                  color: Colors.yellowAccent,
                  isSelected: _priority == TaskPriority.medium,
                  isDisabled: !constraints.canAddImportant,
                  onTap: () => setState(() => _priority = TaskPriority.medium),
                ),
                const SizedBox(width: 8),
                _PriorityButton(
                  label: 'DEFAULT',
                  color: Colors.grey,
                  isSelected: _priority == TaskPriority.low,
                  onTap: () {
                    setState(() {
                      _priority = TaskPriority.low;
                      _subTaskTitles.clear();
                    });
                  },
                ),
              ],
            ),
            const SizedBox(height: 32),
            if (canHaveSubTasks) ...[
              Text(
                'SUB-TASKS (${_subTaskTitles.length}/5)',
                style: TextStyle(
                    color: Colors.grey[600],
                    fontSize: 10,
                    letterSpacing: 1,
                    fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 12),
              ..._subTaskTitles.map((st) => Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: Row(
                      children: [
                        const Icon(Icons.circle,
                            size: 4, color: Colors.white24),
                        const SizedBox(width: 12),
                        Expanded(
                            child: Text(st,
                                style: const TextStyle(
                                    color: Colors.white70, fontSize: 14))),
                        IconButton(
                          icon: const Icon(Icons.remove_circle_outline,
                              size: 16, color: Colors.white10),
                          onPressed: () =>
                              setState(() => _subTaskTitles.remove(st)),
                        ),
                      ],
                    ),
                  )),
              if (_subTaskTitles.length < 5)
                TextField(
                  controller: _subTaskController,
                  style: const TextStyle(color: Colors.white, fontSize: 14),
                  decoration: InputDecoration(
                    hintText: 'Add a sub-task...',
                    hintStyle: TextStyle(color: Colors.grey[900]),
                    border: InputBorder.none,
                    suffixIcon: IconButton(
                      onPressed: _addSubTask,
                      icon: const Icon(Icons.add,
                          size: 18, color: Colors.white24),
                    ),
                  ),
                  onSubmitted: (_) => _addSubTask(),
                ),
            ],
            const SizedBox(height: 32),
            SizedBox(
              width: double.infinity,
              height: 56,
              child: ElevatedButton(
                onPressed: constraints.canAddMore && _controller.text.isNotEmpty
                    ? _submit
                    : null,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.white,
                  foregroundColor: Colors.black,
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16)),
                  disabledBackgroundColor: Colors.grey[900],
                ),
                child: const Text('ADD TO VOID',
                    style: TextStyle(
                        fontWeight: FontWeight.bold, letterSpacing: 1)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _PriorityButton extends StatelessWidget {
  final String label;
  final Color color;
  final bool isSelected;
  final bool isDisabled;
  final VoidCallback onTap;

  const _PriorityButton({
    required this.label,
    required this.color,
    required this.isSelected,
    this.isDisabled = false,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: isDisabled ? null : onTap,
      child: Opacity(
        opacity: isDisabled ? 0.2 : 1.0,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          decoration: BoxDecoration(
            color: isSelected ? color : Colors.transparent,
            border: Border.all(color: isSelected ? color : Colors.white10),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Text(
            label,
            style: TextStyle(
              color: isSelected ? Colors.black : Colors.white,
              fontSize: 10,
              fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
              letterSpacing: 1,
            ),
          ),
        ),
      ),
    );
  }
}
