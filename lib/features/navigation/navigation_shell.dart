import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'navigation_provider.dart';
import '../todo/todo_view.dart';
import '../todo/todo_provider.dart';
import '../weekly/weekly_view.dart';
import '../weekly/weekly_provider.dart';
import '../focus/focus_view.dart';
import '../habit/habit_view.dart';
import '../vision/vision_view.dart';
import '../timeline/timeline_view.dart';
import '../stats/stats_view.dart';
import '../notes/notes_view.dart';
import '../docs/docs_view.dart';
import '../settings/settings_view.dart';
import '../../core/theme/void_app_bar.dart';

class NavigationShell extends ConsumerWidget {
  const NavigationShell({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final currentTab = ref.watch(navigationProvider);

    // Calculate progress based on current tab
    double progress = 0.0;
    if (currentTab == VoidTab.dailyInbox) {
      progress = ref.watch(todoProgressProvider).progress;
    } else if (currentTab == VoidTab.weeklyObjectives) {
      progress = ref.watch(weeklyProgressProvider);
    }

    return Scaffold(
      backgroundColor: Colors.black,
      appBar: VoidAppBar(
        title: currentTab.label,
        progress: progress,
      ),
      drawer: const VoidSidebar(),
      body: _buildBody(currentTab),
      floatingActionButton: currentTab == VoidTab.dailyInbox
          ? FloatingActionButton(
              onPressed: () => _showAddTaskSheet(context),
              backgroundColor: Colors.white,
              child: const Icon(Icons.add, color: Colors.black),
            )
          : null,
    );
  }

  Widget _buildBody(VoidTab tab) {
    switch (tab) {
      case VoidTab.dailyInbox:
        return const TodoView();
      case VoidTab.weeklyObjectives:
        return const WeeklyView();
      case VoidTab.focusTimer:
        return const FocusView();
      case VoidTab.habitTracker:
        return const HabitView();
      case VoidTab.yearlyVision:
        return const VisionView();
      case VoidTab.timeline:
        return const TimelineView();
      case VoidTab.stats:
        return const StatsView();
      case VoidTab.notes:
        return const NotesView();
      case VoidTab.docs:
        return const DocsView();
      case VoidTab.settings:
        return const SettingsView();
    }
  }

  void _showAddTaskSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => const AddTaskSheet(),
    );
  }
}

class VoidSidebar extends ConsumerWidget {
  const VoidSidebar({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final currentTab = ref.watch(navigationProvider);

    return Drawer(
      backgroundColor: Colors.black,
      child: Column(
        children: [
          const DrawerHeader(
            decoration: BoxDecoration(color: Colors.black),
            child: Center(
              child: Text(
                'VOID',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 32,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 8,
                ),
              ),
            ),
          ),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              children: VoidTab.values.map((tab) {
                final isSelected = currentTab == tab;
                return ListTile(
                  leading: Icon(
                    _getIconForTab(tab),
                    color: isSelected ? Colors.white : Colors.grey[700],
                    size: 20,
                  ),
                  title: Text(
                    tab.label.toUpperCase(),
                    style: TextStyle(
                      color: isSelected ? Colors.white : Colors.grey[700],
                      fontSize: 12,
                      fontWeight:
                          isSelected ? FontWeight.bold : FontWeight.normal,
                      letterSpacing: 2,
                    ),
                  ),
                  selected: isSelected,
                  onTap: () {
                    ref.read(navigationProvider.notifier).state = tab;
                    Navigator.pop(context); // Close drawer
                  },
                );
              }).toList(),
            ),
          ),
        ],
      ),
    );
  }

  IconData _getIconForTab(VoidTab tab) {
    switch (tab) {
      case VoidTab.dailyInbox:
        return Icons.inbox;
      case VoidTab.weeklyObjectives:
        return Icons.view_week;
      case VoidTab.focusTimer:
        return Icons.timer;
      case VoidTab.habitTracker:
        return Icons.repeat;
      case VoidTab.yearlyVision:
        return Icons.visibility;
      case VoidTab.timeline:
        return Icons.history;
      case VoidTab.stats:
        return Icons.bar_chart;
      case VoidTab.notes:
        return Icons.note;
      case VoidTab.docs:
        return Icons.menu_book;
      case VoidTab.settings:
        return Icons.settings;
    }
  }
}
