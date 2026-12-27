import 'package:flutter/material.dart';

import '../../../../core/design/tokens.dart';
import '../../../../core/widgets/app_network_image.dart';
import '../../models/user_profile.dart';

/// Avatar, name and email at the top of the Profile tab.
///
/// Takes a plain [UserProfile] and no `ref`, which keeps it reusable and
/// trivial to render in a widget test.
///
/// The avatar sits in a plain hairline ring: the user's face, or their
/// initials, is the only thing in this block that needs to be looked at.
class ProfileHeader extends StatelessWidget {
  const ProfileHeader({super.key, required this.profile});

  final UserProfile profile;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final space = context.space;
    final photoUrl = profile.photoUrl;
    final diameter = space.xxxl + space.lg;

    return Row(
      children: <Widget>[
        Container(
          padding: EdgeInsets.all(space.xs / 2),
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            border: Border.all(
              color: colors.border,
              width: context.shape.hairline,
            ),
          ),
          child: ClipOval(
              child: SizedBox(
                height: diameter,
                width: diameter,
                child: photoUrl == null || photoUrl.isEmpty
                    ? InitialsAvatar(name: profile.name)
                    : AppNetworkImage(
                        url: photoUrl,
                        // A Google avatar that fails to load must not leave
                        // a broken-image icon where someone's face should
                        // be.
                        errorWidget: InitialsAvatar(name: profile.name),
                      ),
              ),
            ),
        ),
        SizedBox(width: space.lg),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text(
                profile.name,
                style: context.type.headline,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              SizedBox(height: space.xs),
              Text(
                profile.email,
                style: context.type.label.copyWith(
                  color: colors.textSecondary,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
      ],
    );
  }
}

/// The user's initials on a quiet disc, used whenever there is no photo. Public so the network-image fallback can reuse it.
class InitialsAvatar extends StatelessWidget {
  const InitialsAvatar({super.key, required this.name});

  final String name;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return ColoredBox(
      color: colors.surfaceAlt,
      child: Center(
        child: Text(
          _initials(name),
          style: context.type.numericSmall.copyWith(color: colors.textPrimary),
        ),
      ),
    );
  }

  /// First letters of the first and last word. Uses runes rather than code
  /// units so a name starting with an emoji is not sliced into an invalid
  /// surrogate half.
  static String _initials(String name) {
    final parts = name
        .trim()
        .split(RegExp(r'\s+'))
        .where((part) => part.isNotEmpty)
        .toList(growable: false);
    if (parts.isEmpty) return '?';
    String first(String word) =>
        String.fromCharCode(word.runes.first).toUpperCase();
    return parts.length == 1
        ? first(parts.first)
        : first(parts.first) + first(parts.last);
  }
}
