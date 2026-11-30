import 'package:flutter/material.dart';

import '../../../../core/widgets/app_network_image.dart';
import '../../models/user_profile.dart';

/// Avatar, name and email at the top of the Profile tab.
///
/// Takes a plain [UserProfile] and no `ref`, which keeps it reusable and
/// trivial to render in a widget test.
class ProfileHeader extends StatelessWidget {
  const ProfileHeader({super.key, required this.profile});

  final UserProfile profile;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final photoUrl = profile.photoUrl;

    return Row(
      children: [
        ClipOval(
          child: SizedBox(
            height: 64,
            width: 64,
            child: photoUrl == null || photoUrl.isEmpty
                ? _InitialsAvatar(name: profile.name)
                : AppNetworkImage(
                    url: photoUrl,
                    // A Google avatar that fails to load must not leave a
                    // broken-image icon where someone's face should be.
                    errorWidget: _InitialsAvatar(name: profile.name),
                  ),
          ),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                profile.name,
                style: theme.textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 2),
              Text(
                profile.email,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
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

class _InitialsAvatar extends StatelessWidget {
  const _InitialsAvatar({required this.name});

  final String name;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return ColoredBox(
      color: scheme.primaryContainer,
      child: Center(
        child: Text(
          _initials(name),
          style: TextStyle(
            fontSize: 22,
            fontWeight: FontWeight.w700,
            color: scheme.onPrimaryContainer,
          ),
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
