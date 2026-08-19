import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/theme/app_theme.dart';
import 'habit_provider.dart';
import 'habit_model.dart';
import 'habit_heatmap.dart';
import 'create_habit_form.dart';

class HabitView extends ConsumerWidget {
  const HabitView({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final globalSettingsAsync = ref.watch(globalSettingsProvider);
    final habitsAsync = ref.watch(habitsProvider);

    return Scaffold(
      backgroundColor: VoidTheme.black,
      body: SafeArea(
        child: globalSettingsAsync.when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (err, stack) => Center(
            child:
                Text('Error: $err', style: const TextStyle(color: Colors.red)),
          ),
          data: (globalSettings) {
            final isPeriodInitialized = globalSettings != null &&
                globalSettings.periodStartDate != null &&
                globalSettings.periodDurationDays >= 10;

            if (!isPeriodInitialized) {
              return _buildPeriodSetupUI(context, ref);
            } else {
              return habitsAsync.when(
                loading: () => const Center(child: CircularProgressIndicator()),
                error: (err, stack) => Center(
                  child: Text('Error loading habits: $err',
                      style: const TextStyle(color: Colors.red)),
                ),
                data: (habits) {
                  return _buildMainHabitTrackerUI(
                    context,
                    ref,
                    habits,
                    globalSettings!,
                  );
                },
              );
            }
          },
        ),
      ),
    );
  }

  Widget _buildPeriodSetupUI(BuildContext context, WidgetRef ref) {
    final notifier = ref.read(habitProvider.notifier);
    final selectedDuration = ValueNotifier<int>(30);
    final startDate = ValueNotifier<DateTime>(
      DateTime.now().subtract(const Duration(days: 7)),
    );

    return Padding(
      padding: const EdgeInsets.all(24.0),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.calendar_month,
              color: VoidTheme.white.withOpacity(0.2), size: 64),
          const SizedBox(height: 24),
          Text(
            'NO HABITS YET',
            style: TextStyle(
              color: VoidTheme.white.withOpacity(0.3),
              fontSize: 18,
              fontWeight: FontWeight.bold,
              letterSpacing: 2,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Set your challenge period, then start adding habits.',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: VoidTheme.white.withOpacity(0.5),
              fontSize: 14,
            ),
          ),
          const SizedBox(height: 48),
          _buildSection(
            label: 'CHALLENGE DURATION',
            child: ValueListenableBuilder<int>(
              valueListenable: selectedDuration,
              builder: (context, currentDuration, _) {
                return Column(
                  children: [
                    Slider(
                      value: currentDuration.toDouble(),
                      min: 10,
                      max: 45,
                      divisions: 35,
                      label: '$currentDuration days',
                      activeColor: VoidTheme.white,
                      inactiveColor: VoidTheme.white.withOpacity(0.1),
                      onChanged: (value) =>
                          selectedDuration.value = value.toInt(),
                    ),
                    Text(
                      '$currentDuration DAYS',
                      style: TextStyle(
                        color: VoidTheme.white.withOpacity(0.7),
                        fontSize: 16,
                      ),
                    ),
                    const SizedBox(height: 16),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        _buildDurationChip(10, selectedDuration),
                        _buildDurationChip(14, selectedDuration),
                        _buildDurationChip(21, selectedDuration),
                        _buildDurationChip(30, selectedDuration),
                        _buildDurationChip(45, selectedDuration),
                      ],
                    ),
                  ],
                );
              },
            ),
          ),
          const SizedBox(height: 32),
          _buildSection(
            label: 'START DATE',
            child: ValueListenableBuilder<DateTime>(
              valueListenable: startDate,
              builder: (context, currentStartDate, _) {
                final endDate = currentStartDate
                    .add(Duration(days: selectedDuration.value - 1));
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    GestureDetector(
                      onTap: () async {
                        final pickedDate = await showDatePicker(
                          context: context,
                          initialDate: currentStartDate,
                          firstDate: DateTime.now()
                              .subtract(const Duration(days: 365)),
                          lastDate:
                              DateTime.now().add(const Duration(days: 365)),
                          builder: (context, child) {
                            return Theme(
                              data: ThemeData.dark().copyWith(
                                colorScheme: const ColorScheme.dark(
                                  primary: VoidTheme.white,
                                  onPrimary: VoidTheme.black,
                                  onSurface: VoidTheme.white,
                                  surface: VoidTheme.black,
                                ),
                                dialogBackgroundColor: VoidTheme.black,
                              ),
                              child: child!,
                            );
                          },
                        );
                        if (pickedDate != null) {
                          startDate.value = pickedDate;
                        }
                      },
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                            vertical: 12, horizontal: 16),
                        decoration: BoxDecoration(
                          border: Border.all(
                              color: VoidTheme.white.withOpacity(0.2)),
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: Row(
                          children: [
                            const Icon(Icons.date_range,
                                color: VoidTheme.white),
                            const SizedBox(width: 12),
                            Text(
                              _formatDate(currentStartDate),
                              style: const TextStyle(
                                  color: VoidTheme.white, fontSize: 16),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      'END DATE: ${_formatDate(endDate)}',
                      style: TextStyle(
                        color: VoidTheme.white.withOpacity(0.5),
                        fontSize: 12,
                        letterSpacing: 1,
                      ),
                    ),
                  ],
                );
              },
            ),
          ),
          const SizedBox(height: 48),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: () {
                notifier.startFreshPeriod(
                  startDate: startDate.value,
                  durationDays: selectedDuration.value,
                );
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: VoidTheme.white,
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
              child: const Text(
                'START CHALLENGE →',
                style: TextStyle(
                  color: VoidTheme.black,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 1.5,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMainHabitTrackerUI(
    BuildContext context,
    WidgetRef ref,
    List<Habit> habits,
    GlobalSettings globalSettings,
  ) {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              IconButton(
                icon: Icon(Icons.settings,
                    color: VoidTheme.white.withOpacity(0.7)),
                onPressed: () async {
                  final action = await showDialog<String>(
                    context: context,
                    builder: (context) => AlertDialog(
                      backgroundColor: VoidTheme.black,
                      title: const Text(
                        'Habit demo actions',
                        style: TextStyle(color: VoidTheme.white),
                      ),
                      content: const Text(
                        'Reset the demo habit period or remove placeholder habits named rrtt, csdg, hi, and h.',
                        style: TextStyle(color: VoidTheme.white),
                      ),
                      actions: [
                        TextButton(
                          onPressed: () => Navigator.pop(context, 'cancel'),
                          child: const Text('Cancel',
                              style: TextStyle(color: VoidTheme.white)),
                        ),
                        TextButton(
                          onPressed: () => Navigator.pop(context, 'delete'),
                          child: const Text('Delete placeholders',
                              style: TextStyle(color: Colors.red)),
                        ),
                        TextButton(
                          onPressed: () => Navigator.pop(context, 'reset'),
                          child: const Text('Reset period',
                              style: TextStyle(color: VoidTheme.white)),
                        ),
                      ],
                    ),
                  );
                  if (action == 'reset') {
                    ref.read(habitProvider.notifier).startDemoPeriod();
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text(
                          'Demo habit period reset to one week ago.',
                        ),
                      ),
                    );
                  } else if (action == 'delete') {
                    await ref.read(habitProvider.notifier).deleteHabitsByNames(
                      ['rrtt', 'csdg', 'hi', 'h'],
                    );
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text(
                          'Placeholder habits removed.',
                        ),
                      ),
                    );
                  }
                },
              ),
              IconButton(
                icon: const Icon(Icons.add, color: VoidTheme.white),
                onPressed: () {
                  showModalBottomSheet(
                    context: context,
                    isScrollControlled: true,
                    backgroundColor: Colors.transparent,
                    builder: (_) => CreateHabitForm(
                      onSubmit: ({
                        required String name,
                        required String icon,
                        required int themeColorHex,
                        required HabitType type,
                        int? targetIncrements,
                        String? incrementLabel,
                        required int timesPerWeek,
                        required NoteMode noteMode,
                      }) {
                        ref.read(habitProvider.notifier).addHabit(
                              name: name,
                              icon: icon,
                              themeColorHex: themeColorHex,
                              type: type,
                              targetIncrements: targetIncrements,
                              incrementLabel: incrementLabel,
                              timesPerWeek: timesPerWeek,
                              noteMode: noteMode,
                            );
                      },
                    ),
                  );
                },
              ),
            ],
          ),
        ),
        Expanded(
          child: SingleChildScrollView(
            child: Column(
              children: [
                const SizedBox(height: 16),
                HabitOverviewCard(
                  globalSettings: globalSettings,
                  habitCount: habits.length,
                ),
                const SizedBox(height: 24),
                if (habits.isEmpty)
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: Column(
                      children: [
                        Icon(Icons.check_circle_outline,
                            color: VoidTheme.white.withOpacity(0.1), size: 64),
                        const SizedBox(height: 24),
                        Text(
                          'NO HABITS CREATED YET',
                          style: TextStyle(
                            color: VoidTheme.white.withOpacity(0.2),
                            fontSize: 12,
                            letterSpacing: 2,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'Tap the "+" button to add your first habit.',
                          style: TextStyle(
                            color: VoidTheme.white.withOpacity(0.4),
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  )
                else
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: Column(
                      children: habits
                          .map((habit) => HabitCard(
                                habit: habit,
                                globalSettings: globalSettings,
                              ))
                          .toList(),
                    ),
                  ),
                const SizedBox(height: 24),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildSection({required String label, required Widget child}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(
            color: VoidTheme.white.withOpacity(0.6),
            fontSize: 11,
            fontWeight: FontWeight.bold,
            letterSpacing: 1.5,
          ),
        ),
        const SizedBox(height: 12),
        child,
      ],
    );
  }

  Widget _buildDurationChip(int duration, ValueNotifier<int> selectedDuration) {
    final bool isSelected = selectedDuration.value == duration;
    return GestureDetector(
      onTap: () => selectedDuration.value = duration,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected ? VoidTheme.white : Colors.transparent,
          border: Border.all(color: VoidTheme.white.withOpacity(0.2)),
          borderRadius: BorderRadius.circular(20),
        ),
        child: Text(
          '${duration}d',
          style: TextStyle(
            color:
                isSelected ? VoidTheme.black : VoidTheme.white.withOpacity(0.7),
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }

  String _formatDate(DateTime date) {
    return '${date.month.toString().padLeft(2, '0')}/'
        '${date.day.toString().padLeft(2, '0')}/'
        '${date.year}';
  }
}

class HabitOverviewCard extends StatelessWidget {
  final GlobalSettings globalSettings;
  final int habitCount;

  const HabitOverviewCard({
    super.key,
    required this.globalSettings,
    required this.habitCount,
  });

  @override
  Widget build(BuildContext context) {
    final start = globalSettings.periodStartDate!;
    final duration = globalSettings.periodDurationDays;
    final now = DateTime.now();
    final elapsed = now.difference(start).inDays + 1;
    final dayIndex = elapsed.clamp(1, duration);
    final remaining = (duration - elapsed).clamp(0, duration);

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: VoidTheme.white.withOpacity(0.05),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: VoidTheme.white.withOpacity(0.1)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('HABIT TRACKER',
              style: TextStyle(
                color: VoidTheme.white.withOpacity(0.7),
                fontSize: 12,
                letterSpacing: 1.5,
              )),
          const SizedBox(height: 10),
          Text(
            'Day $dayIndex of $duration',
            style: const TextStyle(
              color: VoidTheme.white,
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 12),
          LinearProgressIndicator(
            value: dayIndex / duration,
            backgroundColor: VoidTheme.white.withOpacity(0.08),
            color: VoidTheme.white,
            minHeight: 6,
          ),
          const SizedBox(height: 14),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _buildMiniStat('HABITS', habitCount.toString()),
              _buildMiniStat('DAYS LEFT', remaining.toString()),
              _buildMiniStat('END DATE',
                  '${globalSettings.periodStartDate!.add(Duration(days: duration - 1)).month.toString().padLeft(2, '0')}/${globalSettings.periodStartDate!.add(Duration(days: duration - 1)).day.toString().padLeft(2, '0')}'),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildMiniStat(String label, String value) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          value,
          style: const TextStyle(
              color: VoidTheme.white,
              fontSize: 16,
              fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 4),
        Text(
          label,
          style: TextStyle(
            color: VoidTheme.white.withOpacity(0.5),
            fontSize: 10,
            letterSpacing: 1.5,
          ),
        ),
      ],
    );
  }
}

class HabitCard extends ConsumerStatefulWidget {
  final Habit habit;
  final GlobalSettings globalSettings;

  const HabitCard({
    required this.habit,
    required this.globalSettings,
    super.key,
  });

  @override
  ConsumerState<HabitCard> createState() => _HabitCardState();
}

class _HabitCardState extends ConsumerState<HabitCard> {
  late DateTime _selectedDate;

  @override
  void initState() {
    super.initState();
    final now = DateTime.now().toUtc().copyWith(
          hour: 0,
          minute: 0,
          second: 0,
          millisecond: 0,
          microsecond: 0,
        );
    final periodStart = widget.globalSettings.periodStartDate!.toUtc().copyWith(
        hour: 0, minute: 0, second: 0, millisecond: 0, microsecond: 0);
    _selectedDate = now.isBefore(periodStart) ? periodStart : now;
  }

  @override
  Widget build(BuildContext context) {
    final periodStart = widget.globalSettings.periodStartDate!;
    final periodEnd = periodStart.add(
      Duration(days: widget.globalSettings.periodDurationDays - 1),
    );

    final habitLogsAsync = ref.watch(
      habitLogsProvider((widget.habit.id, periodStart, periodEnd)),
    );

    HabitLog? selectedLog;
    habitLogsAsync.maybeWhen(
      data: (logs) {
        for (final log in logs) {
          if (DateUtils.isSameDay(log.date, _selectedDate)) {
            selectedLog = log;
            break;
          }
        }
      },
      orElse: () {},
    );

    final bool isSelectedDateLogged = selectedLog != null;
    final selectedDateLabel =
        '${_selectedDate.month.toString().padLeft(2, '0')}/'
        '${_selectedDate.day.toString().padLeft(2, '0')}/'
        '${_selectedDate.year}';

    final bool isComplete = selectedLog != null;

    return GestureDetector(
      onLongPress: () async {
        final confirmed = await showDialog<bool>(
          context: context,
          builder: (context) => AlertDialog(
            backgroundColor: VoidTheme.black,
            title: const Text(
              'Delete habit?',
              style: TextStyle(color: VoidTheme.white),
            ),
            content: Text(
              'This will delete "${widget.habit.name}" and all its logs.',
              style: TextStyle(color: VoidTheme.white.withOpacity(0.7)),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context, false),
                child: const Text('Cancel',
                    style: TextStyle(color: VoidTheme.white)),
              ),
              TextButton(
                onPressed: () => Navigator.pop(context, true),
                child:
                    const Text('Delete', style: TextStyle(color: Colors.red)),
              ),
            ],
          ),
        );

        if (confirmed == true) {
          ref.read(habitProvider.notifier).deleteHabit(
                habitId: widget.habit.id,
              );
        }
      },
      child: Container(
        margin: const EdgeInsets.only(bottom: 16),
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: VoidTheme.white.withOpacity(0.05),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: VoidTheme.white.withOpacity(0.1)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Text(widget.habit.icon, style: const TextStyle(fontSize: 24)),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(widget.habit.name,
                          style: const TextStyle(
                            color: VoidTheme.white,
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          )),
                      const SizedBox(height: 4),
                      Text(
                        widget.habit.type == HabitType.binary
                            ? 'Binary habit'
                            : 'Incremental • ${widget.habit.targetIncrements ?? 1} ${widget.habit.incrementLabel ?? 'units'}',
                        style: TextStyle(
                          color: VoidTheme.white.withOpacity(0.5),
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  decoration: BoxDecoration(
                    color: isComplete
                        ? Color(widget.habit.themeColorHex).withOpacity(0.2)
                        : Colors.transparent,
                    borderRadius: BorderRadius.circular(24),
                    border: Border.all(
                      color: isComplete
                          ? Color(widget.habit.themeColorHex)
                          : Colors.white24,
                    ),
                  ),
                  child: Text(
                    isComplete ? 'DONE' : 'SELECT DATE',
                    style: TextStyle(
                      color: isComplete
                          ? Color(widget.habit.themeColorHex)
                          : VoidTheme.white.withOpacity(0.8),
                      fontSize: 10,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Selected: $selectedDateLabel',
                  style: TextStyle(
                    color: VoidTheme.white.withOpacity(0.6),
                    fontSize: 12,
                  ),
                ),
                if (isSelectedDateLogged)
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                    decoration: BoxDecoration(
                      color: VoidTheme.white.withOpacity(0.08),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      'LOGGED',
                      style: TextStyle(
                        color: VoidTheme.white.withOpacity(0.8),
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 16),
            HabitHeatmap(
              habit: widget.habit,
              globalSettings: widget.globalSettings,
              selectedDate: _selectedDate,
              onSquareTap: (date, existingLog) {
                setState(() {
                  _selectedDate = date.toUtc().copyWith(
                        hour: 0,
                        minute: 0,
                        second: 0,
                        millisecond: 0,
                        microsecond: 0,
                      );
                });
              },
            ),
            const SizedBox(height: 14),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  widget.habit.timesPerWeek == 1
                      ? '1 time / week'
                      : '${widget.habit.timesPerWeek} times / week',
                  style: TextStyle(
                    color: VoidTheme.white.withOpacity(0.6),
                    fontSize: 12,
                  ),
                ),
                TextButton(
                  onPressed: isSelectedDateLogged
                      ? null
                      : () {
                          final incrementValue =
                              widget.habit.type == HabitType.binary
                                  ? 1
                                  : (widget.habit.targetIncrements ?? 1);
                          ref.read(habitProvider.notifier).logSession(
                                habitId: widget.habit.id,
                                date: _selectedDate,
                                completedIncrements: incrementValue,
                              );
                        },
                  style: TextButton.styleFrom(
                    backgroundColor: isSelectedDateLogged
                        ? VoidTheme.white.withOpacity(0.08)
                        : Color(widget.habit.themeColorHex),
                    padding: const EdgeInsets.symmetric(
                        horizontal: 20, vertical: 12),
                  ),
                  child: Text(
                    isSelectedDateLogged ? 'LOGGED' : 'CHECK IN',
                    style: TextStyle(
                      color: isSelectedDateLogged
                          ? VoidTheme.white
                          : VoidTheme.black,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                )
              ],
            ),
          ],
        ),
      ),
    );
  }
}
