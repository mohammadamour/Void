import 'package:flutter/material.dart';
import '../../core/theme/app_theme.dart';
import 'habit_model.dart'; // Import the new habit_model to use HabitType and NoteMode enums

/// A StatefulWidget for creating a new habit.
/// It displays a form to input habit details like name, icon, color, type, and frequency.
class CreateHabitForm extends StatefulWidget {
  /// Callback function invoked when the habit form is submitted.
  ///
  /// Parameters reflect the updated Habit model:
  /// - `name`: The name of the habit.
  /// - `icon`: The emoji icon representing the habit.
  /// - `themeColorHex`: The hex integer of the selected theme color.
  /// - `type`: The type of habit (Binary or Incremental).
  /// - `targetIncrements`: Optional, number of increments for incremental habits.
  /// - `incrementLabel`: Optional, label for increments (e.g., "sessions").
  /// - `timesPerWeek`: The desired frequency of the habit per week.
  /// - `noteMode`: How notes are handled for this habit.
  final Function({
    required String name,
    required String icon,
    required int themeColorHex,
    required HabitType type,
    int? targetIncrements,
    String? incrementLabel,
    required int timesPerWeek,
    required NoteMode noteMode,
  }) onSubmit;

  /// Constructor for CreateHabitForm.
  const CreateHabitForm({
    required this.onSubmit,
    super.key,
  });

  @override
  State<CreateHabitForm> createState() => _CreateHabitFormState();
}

/// The private State class for `CreateHabitForm`.
/// Manages the form's internal state, including user input and selections.
class _CreateHabitFormState extends State<CreateHabitForm> {
  late TextEditingController _nameController;
  late TextEditingController
      _incrementLabelController; // New controller for increment label

  String _selectedIcon = '✅';
  HabitType _habitType = HabitType.binary; // New: using HabitType enum
  int _targetIncrements = 4; // New: for incremental habits, default 4
  int _timesPerWeek = 3; // Renamed from _frequency
  Color _selectedColor = const Color(0xFF00FFAA);
  NoteMode _selectedNoteMode = NoteMode.off; // New: default NoteMode
  static const List<String> _emojiOptions = [
    '✅',
    '📚',
    '💪',
    '🏃',
    '🧘',
    '🎯',
    '🔥',
    '💧',
    '🌙',
    '⚡',
    '🎵',
    '📝',
    '🌱',
    '⏰',
    '💻',
    '🚴'
  ];

  static const List<Color> _colorOptions = [
    Color(0xFF00FFAA), // Cyan
    Color(0xFFFF00FF), // Magenta
    Color(0xFFFFFF00), // Yellow
    Color(0xFF00FF00), // Lime
    Color(0xFFFF6600), // Orange
    Color(0xFF0099FF), // Blue
    Color(0xFFFF0099), // Pink
    Color(0xFF00CCFF), // Light Cyan
  ];

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController();
    _incrementLabelController =
        TextEditingController(); // Initialize new controller
  }

  @override
  void dispose() {
    _nameController.dispose();
    _incrementLabelController.dispose(); // Dispose new controller
    super.dispose();
  }

  /// Handles the submission of the habit form.
  /// Validates input, calls the onSubmit callback, and closes the form.
  void _submit() {
    if (_nameController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter a habit name')),
      );
      return;
    }

    widget.onSubmit(
      name: _nameController.text.trim(),
      icon: _selectedIcon,
      themeColorHex: _selectedColor.value, // Changed to int
      type: _habitType, // New: Pass HabitType enum
      targetIncrements: (_habitType == HabitType.incremental)
          ? _targetIncrements
          : null, // Conditional
      incrementLabel: (_habitType == HabitType.incremental)
          ? _incrementLabelController.text.trim()
          : null, // Conditional
      timesPerWeek: _timesPerWeek, // Renamed
      noteMode: _selectedNoteMode, // New: Pass NoteMode enum
    );

    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    return DraggableScrollableSheet(
      initialChildSize: 0.9,
      minChildSize: 0.5,
      maxChildSize: 0.95,
      builder: (context, scrollController) {
        return Container(
          color: VoidTheme.black,
          child: SingleChildScrollView(
            controller: scrollController,
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Header
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      // Cancel Button
                      TextButton(
                        onPressed: () => Navigator.of(context).pop(),
                        child: Text(
                          'CANCEL',
                          style: TextStyle(
                            color: VoidTheme.white.withOpacity(0.5),
                            fontSize: 14,
                            fontWeight: FontWeight.bold,
                            letterSpacing: 1,
                          ),
                        ),
                      ),
                      // Title
                      const Text(
                        'NEW HABIT',
                        style: TextStyle(
                          color: VoidTheme.white,
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          letterSpacing: 2,
                        ),
                      ),
                      // Save Button (now using _submit)
                      TextButton(
                        onPressed: _submit,
                        child: Text(
                          'SAVE',
                          style: TextStyle(
                            color:
                                _selectedColor, // Save button accent with selected color
                            fontSize: 14,
                            fontWeight: FontWeight.bold,
                            letterSpacing: 1,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 32),

                  // Name Input
                  _buildSection(
                    label: 'HABIT NAME',
                    child: TextField(
                      controller: _nameController,
                      style: const TextStyle(color: VoidTheme.white),
                      decoration: InputDecoration(
                        hintText: 'e.g., Morning Run',
                        hintStyle: TextStyle(
                          color: VoidTheme.white.withOpacity(0.3),
                        ),
                        enabledBorder: UnderlineInputBorder(
                          borderSide: BorderSide(
                            color: VoidTheme.white.withOpacity(0.2),
                          ),
                        ),
                        focusedBorder: const UnderlineInputBorder(
                          borderSide: BorderSide(color: VoidTheme.white),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 32),

                  // Icon Selection
                  _buildSection(
                    label: 'ICON',
                    child: Wrap(
                      spacing: 12,
                      runSpacing: 12,
                      children: _emojiOptions.map((emoji) {
                        final isSelected = _selectedIcon == emoji;
                        return GestureDetector(
                          onTap: () => setState(() => _selectedIcon = emoji),
                          child: Container(
                            width: 48,
                            height: 48,
                            decoration: BoxDecoration(
                              border: Border.all(
                                color: isSelected
                                    ? _selectedColor
                                    : Colors.transparent,
                                width: 2,
                              ),
                              borderRadius: BorderRadius.circular(4),
                            ),
                            child: Center(
                              child: Text(
                                emoji,
                                style: const TextStyle(fontSize: 24),
                              ),
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                  ),
                  const SizedBox(height: 32),

                  // Color Selection
                  _buildSection(
                    label: 'THEME COLOR',
                    child: Wrap(
                      spacing: 12,
                      runSpacing: 12,
                      children: _colorOptions.map((color) {
                        final isSelected = _selectedColor == color;
                        return GestureDetector(
                          onTap: () => setState(() => _selectedColor = color),
                          child: Container(
                            width: 48,
                            height: 48,
                            decoration: BoxDecoration(
                              color: color,
                              border: Border.all(
                                color: isSelected
                                    ? VoidTheme.white
                                    : Colors.transparent,
                                width: 2,
                              ),
                              borderRadius: BorderRadius.circular(4),
                            ),
                            child: isSelected
                                ? const Center(
                                    child: Icon(
                                      Icons.check,
                                      color: VoidTheme.black,
                                      size: 20,
                                    ),
                                  )
                                : null,
                          ),
                        );
                      }).toList(),
                    ),
                  ),
                  const SizedBox(height: 32),

                  // Habit Type Toggle
                  _buildSection(
                    label: 'HABIT TYPE',
                    child: Row(
                      children: [
                        Expanded(
                          child: _buildTypeButton(
                            label: 'BINARY',
                            isSelected: _habitType == HabitType.binary,
                            onTap: () =>
                                setState(() => _habitType = HabitType.binary),
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: _buildTypeButton(
                            label: 'INCREMENTAL',
                            isSelected: _habitType == HabitType.incremental,
                            onTap: () => setState(
                                () => _habitType = HabitType.incremental),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 32),

                  // Conditional Incremental Fields (Target Increments & Label)
                  if (_habitType == HabitType.incremental) ...[
                    _buildSection(
                      label: 'TARGET INCREMENTS',
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          _buildStepperButton(
                            icon: Icons.remove,
                            onTap: () => setState(() {
                              if (_targetIncrements > 1) _targetIncrements--;
                            }),
                          ),
                          Text(
                            _targetIncrements.toString(),
                            style: const TextStyle(
                                color: VoidTheme.white, fontSize: 18),
                          ),
                          _buildStepperButton(
                            icon: Icons.add,
                            onTap: () => setState(() {
                              if (_targetIncrements < 10) _targetIncrements++;
                            }),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 32),
                    _buildSection(
                      label: 'INCREMENT LABEL',
                      child: TextField(
                        controller: _incrementLabelController,
                        style: const TextStyle(color: VoidTheme.white),
                        decoration: InputDecoration(
                          hintText: 'e.g., sessions, glasses, pages',
                          hintStyle: TextStyle(
                            color: VoidTheme.white.withOpacity(0.3),
                          ),
                          enabledBorder: UnderlineInputBorder(
                            borderSide: BorderSide(
                              color: VoidTheme.white.withOpacity(0.2),
                            ),
                          ),
                          focusedBorder: const UnderlineInputBorder(
                            borderSide: BorderSide(color: VoidTheme.white),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 32),
                  ],

                  // Frequency Slider
                  _buildSection(
                    label: 'FREQUENCY (TIMES / WEEK)', // Updated label
                    child: Column(
                      children: [
                        Slider(
                          value: _timesPerWeek.toDouble(), // Renamed
                          min: 1, // Changed range as per Habit model
                          max: 7, // Changed range as per Habit model
                          divisions: 6, // Updated divisions (1,2,3,4,5,6,7)
                          label: '$_timesPerWeek',
                          activeColor: _selectedColor,
                          inactiveColor: VoidTheme.white.withOpacity(0.1),
                          onChanged: (value) {
                            setState(
                                () => _timesPerWeek = value.toInt()); // Renamed
                          },
                        ),
                        Text(
                          '$_timesPerWeek times per week', // Updated label
                          style: TextStyle(
                            color: VoidTheme.white.withOpacity(0.5),
                            fontSize: 12,
                            letterSpacing: 1,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 32),

                  // Note Mode Selection
                  _buildSection(
                    label: 'NOTE ON CHECK-OFF',
                    child: Column(
                      children: [
                        _buildNoteModeButton(
                          label: 'OFF',
                          mode: NoteMode.off,
                          isSelected: _selectedNoteMode == NoteMode.off,
                          onTap: () =>
                              setState(() => _selectedNoteMode = NoteMode.off),
                        ),
                        const SizedBox(height: 12),
                        _buildNoteModeButton(
                          label: 'OPTIONAL',
                          mode: NoteMode.optional,
                          isSelected: _selectedNoteMode == NoteMode.optional,
                          onTap: () => setState(
                              () => _selectedNoteMode = NoteMode.optional),
                        ),
                        const SizedBox(height: 12),
                        _buildNoteModeButton(
                          label: 'REQUIRED',
                          mode: NoteMode.required,
                          isSelected: _selectedNoteMode == NoteMode.required,
                          onTap: () => setState(
                              () => _selectedNoteMode = NoteMode.required),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 24), // Spacer at the bottom
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildSection({
    required String label,
    required Widget child,
  }) {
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

  Widget _buildTypeButton({
    required String label,
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(
          border: Border.all(
            color:
                isSelected ? _selectedColor : VoidTheme.white.withOpacity(0.2),
            width: 1.5,
          ),
          borderRadius: BorderRadius.circular(4),
          color:
              isSelected ? _selectedColor.withOpacity(0.1) : Colors.transparent,
        ),
        child: Center(
          child: Text(
            label,
            style: TextStyle(
              color: isSelected
                  ? _selectedColor
                  : VoidTheme.white.withOpacity(0.5),
              fontSize: 11,
              fontWeight: FontWeight.bold,
              letterSpacing: 1,
            ),
          ),
        ),
      ),
    );
  }

  // New helper for increment stepper buttons
  Widget _buildStepperButton({
    required IconData icon,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 48,
        height: 48,
        decoration: BoxDecoration(
          border:
              Border.all(color: VoidTheme.white.withOpacity(0.2), width: 1.5),
          borderRadius: BorderRadius.circular(4),
        ),
        child: Center(
          child: Icon(icon, color: VoidTheme.white.withOpacity(0.7), size: 24),
        ),
      ),
    );
  }

  // New helper for note mode selection buttons
  Widget _buildNoteModeButton({
    required String label,
    required NoteMode mode,
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(
          border: Border.all(
            color:
                isSelected ? _selectedColor : VoidTheme.white.withOpacity(0.2),
            width: 1.5,
          ),
          borderRadius: BorderRadius.circular(4),
          color:
              isSelected ? _selectedColor.withOpacity(0.1) : Colors.transparent,
        ),
        child: Center(
          child: Text(
            label,
            style: TextStyle(
              color: isSelected
                  ? _selectedColor
                  : VoidTheme.white.withOpacity(0.5),
              fontSize: 11,
              fontWeight: FontWeight.bold,
              letterSpacing: 1,
            ),
          ),
        ),
      ),
    );
  }
}
