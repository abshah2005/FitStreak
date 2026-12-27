import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/design/tokens.dart';
import '../../../../core/ui/ui.dart';
import '../../application/reminder_settings_controller.dart';
import '../../models/reminder_settings.dart';
import '../../models/user_profile.dart';

/// Water interval reminders.
///
/// Every change writes straight through `ReminderSettingsController` — no
/// local draft, the profile stream is the only state — so there is no save
/// button and nothing to lose by navigating away mid-edit.
///
/// The interval rows collapse and expand with `AnimatedSize` when the
/// switch is toggled, rather than appearing between frames.
class ReminderSettingsCard extends ConsumerWidget {
  const ReminderSettingsCard({super.key, required this.profile});

  final UserProfile profile;

  static const List<int> _intervalOptions = <int>[30, 60, 90, 120, 180, 240];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = context.colors;
    final space = context.space;
    final motion = context.motion;
    final settings = profile.reminderSettings;

    void apply(ReminderSettings next) =>
        ref.read(reminderSettingsControllerProvider).update(profile, next);

    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          _ReminderToggle(
            enabled: settings.waterRemindersEnabled,
            onChanged: (value) =>
                apply(settings.copyWith(waterRemindersEnabled: value)),
          ),
          AnimatedSize(
            duration: motion.standard,
            curve: motion.inPlace,
            alignment: Alignment.topCenter,
            child: settings.waterRemindersEnabled
                ? Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: <Widget>[
                      SizedBox(height: space.lg),
                      _IntervalPicker(
                        label: 'Every',
                        value: settings.waterIntervalMinutes,
                        options: _intervalOptions,
                        labelOf: (minutes) => minutes < 60
                            ? '$minutes min'
                            : '${minutes ~/ 60} h'
                                '${minutes % 60 == 0 ? '' : ' ${minutes % 60}'}',
                        onChanged: (minutes) => apply(
                          settings.copyWith(waterIntervalMinutes: minutes),
                        ),
                      ),
                      SizedBox(height: space.lg),
                      _HourRange(
                        settings: settings,
                        onChanged: apply,
                      ),
                    ],
                  )
                : const SizedBox(width: double.infinity),
          ),
          SizedBox(height: space.lg),
          Text(
            'Per-habit reminders are set on each habit, in the Habits tab.',
            style: context.type.caption.copyWith(color: colors.textSecondary),
          ),
        ],
      ),
    );
  }
}

class _ReminderToggle extends StatelessWidget {
  const _ReminderToggle({required this.enabled, required this.onChanged});

  final bool enabled;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final space = context.space;
    final shape = context.shape;

    return Pressable(
      onTap: () => onChanged(!enabled),
      borderRadius: shape.radiusSmall,
      semanticLabel: 'Water reminders',
      enforceMinTapTarget: false,
      child: Row(
        children: <Widget>[
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text('Water reminders', style: context.type.bodyStrong),
                SizedBox(height: space.xs),
                Text(
                  'A notification every interval, during your chosen hours.',
                  style: context.type.caption.copyWith(
                    color: colors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          SizedBox(width: space.md),
          // Material's `Switch`, themed. A hand-rolled one would add a
          // widget without adding anything the theme has not already
          // restyled.
          Switch(value: enabled, onChanged: onChanged),
        ],
      ),
    );
  }
}

/// Horizontally scrolling chips rather than a dropdown: six options fit,
/// and a chip row gets the app's press feedback where a `DropdownButton`
/// opens a stock Material menu.
class _IntervalPicker extends StatelessWidget {
  const _IntervalPicker({
    required this.label,
    required this.value,
    required this.options,
    required this.labelOf,
    required this.onChanged,
  });

  final String label;
  final int value;
  final List<int> options;
  final String Function(int value) labelOf;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    final space = context.space;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Text(
          label,
          style: context.type.label.copyWith(
            color: context.colors.textSecondary,
          ),
        ),
        SizedBox(height: space.sm),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: <Widget>[
              for (final option in options) ...<Widget>[
                AppChip(
                  label: labelOf(option),
                  selected: option == value,
                  showSelectedCheck: true,
                  onTap: () => onChanged(option),
                ),
                SizedBox(width: space.sm),
              ],
            ],
          ),
        ),
      ],
    );
  }
}

/// From / until, as two scrolling hour rows.
class _HourRange extends StatelessWidget {
  const _HourRange({required this.settings, required this.onChanged});

  final ReminderSettings settings;
  final ValueChanged<ReminderSettings> onChanged;

  static String _formatHour(int hour) {
    final period = hour < 12 ? 'AM' : 'PM';
    final display = hour % 12 == 0 ? 12 : hour % 12;
    return '$display $period';
  }

  @override
  Widget build(BuildContext context) {
    final space = context.space;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        _IntervalPicker(
          label: 'From',
          value: settings.waterStartHour,
          options: List<int>.generate(24, (hour) => hour),
          labelOf: _formatHour,
          onChanged: (hour) {
            // Keep the window valid: moving the start past the end drags
            // the end along rather than leaving an impossible range.
            final end = hour >= settings.waterEndHour
                ? hour + 1
                : settings.waterEndHour;
            onChanged(
              settings.copyWith(
                waterStartHour: hour,
                waterEndHour: end.clamp(0, 23),
              ),
            );
          },
        ),
        SizedBox(height: space.lg),
        _IntervalPicker(
          label: 'Until',
          value: settings.waterEndHour,
          options: <int>[
            for (var hour = settings.waterStartHour + 1; hour <= 23; hour++)
              hour,
          ],
          labelOf: _formatHour,
          onChanged: (hour) => onChanged(settings.copyWith(waterEndHour: hour)),
        ),
      ],
    );
  }
}
