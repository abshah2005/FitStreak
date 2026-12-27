import 'package:flutter/material.dart';

import '../design/tokens.dart';
import 'pressable.dart';

/// Every signed-in screen's frame.
///
/// Replaces `Scaffold(appBar: AppBar(...))`: the title is part of the
/// scrolling content rather than a bar with its own surface and shadow,
/// which is what stops the app reading as stock Material. [trailing] sits
/// opposite the title.
class AppScreen extends StatelessWidget {
  const AppScreen({
    super.key,
    required this.title,
    required this.body,
    this.subtitle,
    this.trailing,
    this.leading,
    this.floatingAction,
  });

  final String title;
  final String? subtitle;
  final Widget body;
  final Widget? trailing;
  final Widget? leading;
  final Widget? floatingAction;

  @override
  Widget build(BuildContext context) {
    final space = context.space;

    return Scaffold(
      backgroundColor: context.colors.background,
      floatingActionButton: floatingAction,
      body: SafeArea(
        bottom: false,
        child: Column(
          children: <Widget>[
            Padding(
              padding: space.pageGutter.add(
                EdgeInsets.only(top: space.xl, bottom: space.xl),
              ),
              child: ScreenHeader(
                title: title,
                subtitle: subtitle,
                trailing: trailing,
                leading: leading,
              ),
            ),
            Expanded(child: body),
          ],
        ),
      ),
    );
  }
}

/// The title block. Separate from [AppScreen] so a screen that needs the
/// header *inside* its scroll view (the Today screen, which scrolls the
/// whole thing including the ring) can place it itself.
class ScreenHeader extends StatelessWidget {
  const ScreenHeader({
    super.key,
    required this.title,
    this.subtitle,
    this.trailing,
    this.leading,
    this.eyebrow,
  });

  final String title;
  final String? subtitle;
  final Widget? trailing;
  final Widget? leading;

  /// A small all-caps line above the title — the date on the Today screen.
  final String? eyebrow;

  @override
  Widget build(BuildContext context) {
    final space = context.space;

    // With a single-line title everything centres on it; once there is an
    // eyebrow or a subtitle the side actions pin to the top line instead of
    // floating in the middle of a paragraph.
    final multiLine = subtitle != null || eyebrow != null;

    return Row(
      crossAxisAlignment:
          multiLine ? CrossAxisAlignment.start : CrossAxisAlignment.center,
      children: <Widget>[
        if (leading != null) ...<Widget>[
          leading!,
          SizedBox(width: space.sm),
        ],
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              if (eyebrow != null) ...<Widget>[
                Text(
                  eyebrow!.toUpperCase(),
                  style: context.type.overline.copyWith(
                    color: context.colors.textSecondary,
                  ),
                ),
                SizedBox(height: space.sm),
              ],
              Text(title, style: context.type.display),
              if (subtitle != null) ...<Widget>[
                SizedBox(height: space.xs),
                Text(
                  subtitle!,
                  style: context.type.label.copyWith(
                    color: context.colors.textSecondary,
                  ),
                ),
              ],
            ],
          ),
        ),
        if (trailing != null) ...<Widget>[
          SizedBox(width: space.md),
          trailing!,
        ],
      ],
    );
  }
}

/// A back chevron for a pushed screen. Not `AppBar`'s, so it gets the same
/// press feedback as everything else.
class BackChevron extends StatelessWidget {
  const BackChevron({super.key, required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final shape = context.shape;
    return Pressable(
      onTap: onTap,
      borderRadius: shape.radiusPill,
      semanticLabel: 'Back',
      child: SizedBox(
        width: shape.minTapTarget,
        height: shape.minTapTarget,
        child: Align(
          alignment: Alignment.centerLeft,
          child: Container(
            width: shape.minTapTarget - context.space.sm,
            height: shape.minTapTarget - context.space.sm,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: context.colors.surface,
              shape: BoxShape.circle,
              border: Border.all(
                color: context.colors.border,
                width: shape.hairline,
              ),
            ),
            child: Icon(
              Icons.arrow_back_rounded,
              size: shape.iconSmall + 2,
              color: context.colors.textPrimary,
            ),
          ),
        ),
      ),
    );
  }
}

/// A section heading above a group of cards, with an optional trailing
/// action. Sentence case at title weight: a quiet heading the eye can find,
/// rather than a shouted all-caps label on every block.
class SectionLabel extends StatelessWidget {
  const SectionLabel(this.text, {super.key, this.action});

  final String text;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    final space = context.space;
    return Padding(
      padding: EdgeInsets.only(bottom: action == null ? space.md : space.xs),
      child: Row(
        children: <Widget>[
          Expanded(
            child: Text(text, style: context.type.title),
          ),
          if (action != null) action!,
        ],
      ),
    );
  }
}

/// A text action sized to the 48dp minimum, for use beside a [SectionLabel]
/// or inside a card.
class TextAction extends StatelessWidget {
  const TextAction({
    super.key,
    required this.label,
    required this.onTap,
    this.icon,
    this.colour,
  });

  final String label;

  /// Null disables it, which fades the label rather than leaving a live
  /// target that does nothing.
  final VoidCallback? onTap;

  final IconData? icon;
  final Color? colour;

  @override
  Widget build(BuildContext context) {
    final space = context.space;
    final shape = context.shape;
    final tint = (colour ?? context.colors.primaryText)
        .withValues(alpha: onTap == null ? 0.4 : 1.0);

    return Pressable(
      onTap: onTap,
      borderRadius: shape.radiusSmall,
      semanticLabel: label,
      enforceMinTapTarget: false,
      child: Container(
        height: shape.minTapTarget,
        padding: EdgeInsets.symmetric(horizontal: space.sm),
        alignment: Alignment.center,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Text(
              label,
              style: context.type.label.copyWith(
                color: tint,
                fontWeight: FontWeight.w600,
              ),
            ),
            if (icon != null) ...<Widget>[
              SizedBox(width: space.xs),
              Icon(icon, size: shape.iconSmall, color: tint),
            ],
          ],
        ),
      ),
    );
  }
}

/// Opens a bottom sheet with the app's radius, surface and motion instead of
/// Material's defaults. One helper so no screen configures a sheet itself.
Future<T?> showAppSheet<T>({
  required BuildContext context,
  required WidgetBuilder builder,
  bool isScrollControlled = true,
}) {
  final colors = context.colors;
  final shape = context.shape;
  final space = context.space;

  return showModalBottomSheet<T>(
    context: context,
    isScrollControlled: isScrollControlled,
    backgroundColor: colors.surfaceElevated,
    barrierColor: colors.shadow.withValues(alpha: 0.6),
    elevation: 0,
    shape: RoundedRectangleBorder(borderRadius: shape.radiusSheetTop),
    builder: (sheetContext) => Padding(
      padding: EdgeInsets.only(
        left: space.lg,
        right: space.lg,
        top: space.sm,
        // Clears the keyboard when a sheet contains a field.
        bottom: space.xl + MediaQuery.viewInsetsOf(sheetContext).bottom,
      ),
      child: builder(sheetContext),
    ),
  );
}
