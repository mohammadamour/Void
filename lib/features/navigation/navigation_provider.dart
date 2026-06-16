import 'package:flutter_riverpod/flutter_riverpod.dart';

enum VoidTab {
  dailyInbox('Daily Inbox'),
  weeklyObjectives('Weekly Objectives'),
  focusTimer('Focus Timer'),
  habitTracker('Habit Tracker'),
  yearlyVision('Yearly Vision'),
  timeline('Timeline'),
  stats('Tracking & Stats'),
  notes('Notes'),
  docs('Documentation'),
  settings('Settings');

  final String label;
  const VoidTab(this.label);
}

final navigationProvider = StateProvider<VoidTab>((ref) => VoidTab.dailyInbox);
