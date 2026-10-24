import 'package:flutter/material.dart';

import '../../models/user_profile.dart';

class ProfileHeader extends StatelessWidget {
  const ProfileHeader({super.key, required this.profile});

  final UserProfile profile;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      children: [
        const SizedBox(height: 8),
        CircleAvatar(
          radius: 44,
          backgroundColor: theme.colorScheme.primaryContainer,
          foregroundImage: profile.avatarUrl.isEmpty ? null : NetworkImage(profile.avatarUrl),
          // If the avatar fails to load, fall back to the initials quietly.
          onForegroundImageError: profile.avatarUrl.isEmpty ? null : (error, stack) {},
          child: Text(
            profile.initials,
            style: theme.textTheme.headlineSmall?.copyWith(
              color: theme.colorScheme.onPrimaryContainer,
            ),
          ),
        ),
        const SizedBox(height: 12),
        Text(profile.fullName, style: theme.textTheme.titleLarge),
        const SizedBox(height: 2),
        Text(
          '@${profile.username}',
          style: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.onSurfaceVariant),
        ),
      ],
    );
  }
}
