import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/design/tokens.dart';
import '../../../core/ui/ui.dart';
import '../../../core/validation/validators.dart';
import '../application/habit_providers.dart';
import '../models/habit.dart';

/// Creates a habit, or edits [habit] when it is not null.
///
/// One form for both, like `ProfileFormScreen` — the fields are identical,
/// only what happens on submit differs.
///
/// Layout intent: a live preview card at the top that updates as the icon
/// and colour are picked, so the choice is made against the thing it will
/// produce rather than against two abstract swatch grids.
class HabitFormScreen extends ConsumerStatefulWidget {
  const HabitFormScreen({super.key, this.habit});

  final Habit? habit;

  bool get isEditing => habit != null;

  @override
  ConsumerState<HabitFormScreen> createState() => _HabitFormScreenState();
}

class _HabitFormScreenState extends ConsumerState<HabitFormScreen> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _title = TextEditingController();
  final TextEditingController _target = TextEditingController();
  final TextEditingController _unit = TextEditingController();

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
    final space = context.space;
    final state = ref.watch(habitFormControllerProvider);
    final busy = state.isSubmitting;

    ref.listen(habitFormControllerProvider, (previous, next) {
      if (next.savedAt != null && next.savedAt != previous?.savedAt) {
        context.pop();
      }
    });

    return AppScreen(
      title: widget.isEditing ? 'Edit habit' : 'New habit',
      leading: BackChevron(onTap: () => context.pop()),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: space.pageGutter.add(space.scrollBottomInset),
          children: <Widget>[
            FieldError(message: state.error?.message),
            SizedBox(height: space.sm),
            _Preview(
              title: _title.text,
              iconKey: _iconKey,
              colour: _color,
              target: int.tryParse(_target.text.trim()) ?? 1,
              unit: _unit.text.trim(),
            ),
            SizedBox(height: space.xl),
            AppField(
              controller: _title,
              label: 'Title',
              icon: Icons.title_rounded,
              enabled: !busy,
              textCapitalization: TextCapitalization.sentences,
              hint: 'Read for 20 minutes',
              validator: (value) => (value?.trim().isEmpty ?? true)
                  ? 'Give this habit a name.'
                  : null,
              // Rebuilds the preview as the name is typed.
              onChanged: (_) => setState(() {}),
            ),
            SizedBox(height: space.lg),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Expanded(
                  child: AppField(
                    controller: _target,
                    label: 'Target',
                    enabled: !busy,
                    keyboardType: TextInputType.number,
                    inputFormatters: <TextInputFormatter>[
                      FilteringTextInputFormatter.digitsOnly,
                    ],
                    validator: (value) =>
                        Validators.goal(value, min: 1, max: 1000),
                    onChanged: (_) => setState(() {}),
                  ),
                ),
                SizedBox(width: space.md),
                Expanded(
                  child: AppField(
                    controller: _unit,
                    label: 'Unit',
                    enabled: !busy,
                    hint: 'pages, times…',
                    onChanged: (_) => setState(() {}),
                  ),
                ),
              ],
            ),
            SizedBox(height: space.xl),
            const SectionLabel('Icon'),
            _IconGrid(
              selected: _iconKey,
              colour: _color,
              enabled: !busy,
              onChanged: (key) => setState(() => _iconKey = key),
            ),
            SizedBox(height: space.xl),
            const SectionLabel('Colour'),
            _ColourGrid(
              selected: _color,
              enabled: !busy,
              onChanged: (colour) => setState(() => _color = colour),
            ),
            SizedBox(height: space.xl),
            const SectionLabel('Reminder'),
            _ReminderRow(
              time: _reminderTime,
              enabled: !busy,
              onPick: _pickReminderTime,
              onClear: () => setState(() => _reminderTime = null),
            ),
            SizedBox(height: space.xxl),
            AppButton(
              label: widget.isEditing ? 'Save changes' : 'Create habit',
              isLoading: busy,
              onPressed: busy ? null : _submit,
            ),
          ],
        ),
      ),
    );
  }
}

/// A live habit row built from the form's current values. Every colour and
/// icon tap animates here, which is where the choice actually matters.
class _Preview extends StatelessWidget {
  const _Preview({
    required this.title,
    required this.iconKey,
    required this.colour,
    required this.target,
    required this.unit,
  });

  final String title;
  final String iconKey;
  final Color colour;
  final int target;
  final String unit;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final space = context.space;
    final shape = context.shape;
    final motion = context.motion;

    final side = shape.minTapTarget - space.xs;
    return AppCard(
      child: Row(
        children: <Widget>[
          AnimatedContainer(
            duration: motion.standard,
            curve: motion.inPlace,
            width: side,
            height: side,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: colors.muted(colour),
              borderRadius: shape.radiusSmall,
            ),
            child: Icon(
              habitIconFor(iconKey),
              size: shape.iconMedium,
              color: colour,
            ),
          ),
          SizedBox(width: space.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  title.trim().isEmpty ? 'Your new habit' : title.trim(),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: context.type.bodyStrong.copyWith(
                    color: title.trim().isEmpty
                        ? colors.textSecondary
                        : colors.textPrimary,
                  ),
                ),
                SizedBox(height: space.xs),
                Text(
                  '0 / $target${unit.isEmpty ? '' : ' $unit'} today',
                  style: context.type.caption.copyWith(
                    color: colors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _IconGrid extends StatelessWidget {
  const _IconGrid({
    required this.selected,
    required this.colour,
    required this.enabled,
    required this.onChanged,
  });

  final String selected;
  final Color colour;
  final bool enabled;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    final space = context.space;

    return Wrap(
      spacing: space.sm,
      runSpacing: space.sm,
      children: <Widget>[
        for (final entry in habitIconChoices.entries)
          _SwatchButton(
            selected: selected == entry.key,
            tint: colour,
            onTap: enabled ? () => onChanged(entry.key) : null,
            child: Icon(
              entry.value,
              size: context.shape.iconMedium,
              color: selected == entry.key
                  ? colour
                  : context.colors.textSecondary,
            ),
          ),
      ],
    );
  }
}

class _ColourGrid extends StatelessWidget {
  const _ColourGrid({
    required this.selected,
    required this.enabled,
    required this.onChanged,
  });

  final Color selected;
  final bool enabled;
  final ValueChanged<Color> onChanged;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final space = context.space;
    final shape = context.shape;
    final motion = context.motion;

    return Wrap(
      spacing: space.sm,
      runSpacing: space.sm,
      children: <Widget>[
        for (final colour in habitColorPalette)
          Builder(
            builder: (context) {
              final isSelected = selected.toARGB32() == colour.toARGB32();
              return Pressable(
                onTap: enabled ? () => onChanged(colour) : null,
                borderRadius: shape.radiusPill,
                semanticLabel: 'Colour',
                // A ring around the chosen swatch with a gap of page
                // colour between, plus a tick inside it, so the selection
                // does not rely on telling two hues apart.
                child: AnimatedContainer(
                  duration: motion.standard,
                  curve: motion.inPlace,
                  width: shape.minTapTarget,
                  height: shape.minTapTarget,
                  padding: EdgeInsets.all(space.xs - 1),
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: isSelected ? colors.textPrimary : Colors.transparent,
                      width: shape.hairline * 2,
                    ),
                  ),
                  child: Container(
                    decoration: BoxDecoration(
                      color: colour,
                      shape: BoxShape.circle,
                    ),
                    child: isSelected
                        ? Icon(
                            Icons.check_rounded,
                            size: shape.iconSmall + 2,
                            color: ThemeData.estimateBrightnessForColor(
                                      colour,
                                    ) ==
                                    Brightness.dark
                                ? Colors.white
                                : colors.onAccent,
                          )
                        : null,
                  ),
                ),
              );
            },
          ),
      ],
    );
  }
}

/// The shared 48dp swatch cell for the icon and colour grids.
class _SwatchButton extends StatelessWidget {
  const _SwatchButton({
    required this.selected,
    required this.tint,
    required this.onTap,
    required this.child,
  });

  final bool selected;
  final Color tint;
  final VoidCallback? onTap;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final shape = context.shape;
    final motion = context.motion;

    return Pressable(
      onTap: onTap,
      borderRadius: shape.radiusSmall,
      child: AnimatedContainer(
        duration: motion.standard,
        curve: motion.inPlace,
        width: shape.minTapTarget,
        height: shape.minTapTarget,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: selected ? colors.muted(tint) : colors.surface,
          borderRadius: shape.radiusSmall,
          border: Border.all(
            color: selected ? tint : colors.border,
            width: shape.hairline * (selected ? 1.5 : 1),
          ),
        ),
        child: child,
      ),
    );
  }
}

class _ReminderRow extends StatelessWidget {
  const _ReminderRow({
    required this.time,
    required this.enabled,
    required this.onPick,
    required this.onClear,
  });

  final TimeOfDay? time;
  final bool enabled;
  final VoidCallback onPick;
  final VoidCallback onClear;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final space = context.space;
    final shape = context.shape;
    final isOn = time != null;

    return AppCard(
      onTap: enabled ? onPick : null,
      child: Row(
        children: <Widget>[
          Icon(
            isOn
                ? Icons.notifications_active_outlined
                : Icons.notifications_off_outlined,
            size: shape.iconMedium,
            color: isOn ? colors.textPrimary : colors.textSecondary,
          ),
          SizedBox(width: space.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text('Daily reminder', style: context.type.bodyStrong),
                SizedBox(height: space.xs),
                Text(
                  isOn ? time!.format(context) : 'Off · tap to set a time',
                  style: context.type.caption.copyWith(
                    color: colors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          if (isOn)
            AppIconButton(
              icon: Icons.close_rounded,
              tooltip: 'Turn reminder off',
              onPressed: enabled ? onClear : null,
            ),
        ],
      ),
    );
  }
}
