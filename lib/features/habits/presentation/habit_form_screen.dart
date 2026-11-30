import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/validation/validators.dart';
import '../../../core/widgets/inline_error_banner.dart';
import '../application/habit_providers.dart';
import '../models/habit.dart';

/// Creates a habit, or edits [habit] when it is not null.
///
/// One form for both, like `ProfileFormScreen` — the fields are identical,
/// only what happens on submit differs.
class HabitFormScreen extends ConsumerStatefulWidget {
  const HabitFormScreen({super.key, this.habit});

  final Habit? habit;

  bool get isEditing => habit != null;

  @override
  ConsumerState<HabitFormScreen> createState() => _HabitFormScreenState();
}

class _HabitFormScreenState extends ConsumerState<HabitFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _title = TextEditingController();
  final _target = TextEditingController();
  final _unit = TextEditingController();

  late String _iconKey;
  late Color _color;
  TimeOfDay? _reminderTime;

  @override
  void initState() {
    super.initState();
    final habit = widget.habit;
    _title.text = habit?.title ?? '';
    _target.text = '${habit?.targetValue ?? 1}';
    _unit.text = habit?.unit ?? '';
    _iconKey = habit?.iconKey ?? habitIconChoices.keys.first;
    _color = habit?.color ?? habitColorPalette.first;
    _reminderTime = habit?.hasReminder ?? false
        ? TimeOfDay(hour: habit!.reminderHour!, minute: habit.reminderMinute!)
        : null;
  }

  @override
  void dispose() {
    _title.dispose();
    _target.dispose();
    _unit.dispose();
    super.dispose();
  }

  Future<void> _pickReminderTime() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: _reminderTime ?? const TimeOfDay(hour: 20, minute: 0),
    );
    if (picked != null) setState(() => _reminderTime = picked);
  }

  void _submit() {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    FocusScope.of(context).unfocus();

    final controller = ref.read(habitFormControllerProvider.notifier);
    final title = _title.text.trim();
    final target = int.parse(_target.text.trim());
    final unit = _unit.text.trim();

    if (widget.isEditing) {
      controller.update(
        widget.habit!.copyWith(
          title: title,
          iconKey: _iconKey,
          colorValue: _color.toARGB32(),
          targetValue: target,
          unit: unit,
          reminderHour: _reminderTime?.hour,
          reminderMinute: _reminderTime?.minute,
          clearReminder: _reminderTime == null,
        ),
      );
    } else {
      controller.create(
        title: title,
        iconKey: _iconKey,
        colorValue: _color.toARGB32(),
        targetValue: target,
        unit: unit,
        reminderHour: _reminderTime?.hour,
        reminderMinute: _reminderTime?.minute,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final state = ref.watch(habitFormControllerProvider);
    final busy = state.isSubmitting;

    ref.listen(habitFormControllerProvider, (previous, next) {
      if (next.savedAt != null && next.savedAt != previous?.savedAt) {
        context.pop();
      }
    });

    return Scaffold(
      appBar: AppBar(title: Text(widget.isEditing ? 'Edit habit' : 'New habit')),
      body: SafeArea(
        child: Form(
          key: _formKey,
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
            children: [
              InlineErrorBanner(error: state.error),
              TextFormField(
                controller: _title,
                enabled: !busy,
                textCapitalization: TextCapitalization.sentences,
                validator: (value) => (value?.trim().isEmpty ?? true)
                    ? 'Give this habit a name.'
                    : null,
                decoration: const InputDecoration(labelText: 'Title'),
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: TextFormField(
                      controller: _target,
                      enabled: !busy,
                      keyboardType: TextInputType.number,
                      inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                      validator: (value) =>
                          Validators.goal(value, min: 1, max: 1000),
                      decoration: const InputDecoration(labelText: 'Target'),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: TextFormField(
                      controller: _unit,
                      enabled: !busy,
                      decoration: const InputDecoration(
                        labelText: 'Unit',
                        hintText: 'glasses, pages, times…',
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),
              Text('Icon', style: theme.textTheme.titleSmall),
              const SizedBox(height: 10),
              Wrap(
                spacing: 10,
                runSpacing: 10,
                children: [
                  for (final entry in habitIconChoices.entries)
                    _IconChoice(
                      icon: entry.value,
                      color: _color,
                      selected: _iconKey == entry.key,
                      onTap: busy ? null : () => setState(() => _iconKey = entry.key),
                    ),
                ],
              ),
              const SizedBox(height: 20),
              Text('Colour', style: theme.textTheme.titleSmall),
              const SizedBox(height: 10),
              Wrap(
                spacing: 10,
                runSpacing: 10,
                children: [
                  for (final color in habitColorPalette)
                    _ColorChoice(
                      color: color,
                      selected: _color.toARGB32() == color.toARGB32(),
                      onTap: busy ? null : () => setState(() => _color = color),
                    ),
                ],
              ),
              const SizedBox(height: 24),
              Card(
                child: ListTile(
                  leading: const Icon(Icons.notifications_outlined),
                  title: const Text('Reminder'),
                  subtitle: Text(
                    _reminderTime == null
                        ? 'Off'
                        : _reminderTime!.format(context),
                  ),
                  trailing: Switch(
                    value: _reminderTime != null,
                    onChanged: busy
                        ? null
                        : (enabled) => enabled
                            ? _pickReminderTime()
                            : setState(() => _reminderTime = null),
                  ),
                  onTap: busy || _reminderTime == null ? null : _pickReminderTime,
                ),
              ),
              const SizedBox(height: 32),
              FilledButton(
                onPressed: busy ? null : _submit,
                child: busy
                    ? const SizedBox(
                        height: 20,
                        width: 20,
                        child: CircularProgressIndicator(strokeWidth: 2.4),
                      )
                    : Text(widget.isEditing ? 'Save changes' : 'Create habit'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _IconChoice extends StatelessWidget {
  const _IconChoice({
    required this.icon,
    required this.color,
    required this.selected,
    required this.onTap,
  });

  final IconData icon;
  final Color color;
  final bool selected;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(24),
      child: CircleAvatar(
        radius: 24,
        backgroundColor: selected ? color.withValues(alpha: 0.2) : null,
        child: Icon(icon, color: selected ? color : null),
      ),
    );
  }
}

class _ColorChoice extends StatelessWidget {
  const _ColorChoice({
    required this.color,
    required this.selected,
    required this.onTap,
  });

  final Color color;
  final bool selected;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(18),
      child: Container(
        width: 36,
        height: 36,
        decoration: BoxDecoration(
          color: color,
          shape: BoxShape.circle,
          border: selected
              ? Border.all(color: Theme.of(context).colorScheme.onSurface, width: 2)
              : null,
        ),
      ),
    );
  }
}
