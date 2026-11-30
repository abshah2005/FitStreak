import 'package:flutter/material.dart';

/// Placeholder for a screen whose feature has not been built yet.
///
/// It names the phase that will fill it in and lists what it will do, so the
/// app is a readable roadmap while it is still a skeleton. Every one of these
/// is deleted by the phase that replaces it.
class ComingSoonView extends StatelessWidget {
  const ComingSoonView({
    super.key,
    required this.icon,
    required this.title,
    required this.phase,
    required this.bullets,
    this.accent,
  });

  final IconData icon;
  final String title;
  final String phase;
  final List<String> bullets;
  final Color? accent;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final color = accent ?? theme.colorScheme.primary;

    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.12),
                shape: BoxShape.circle,
              ),
              child: Icon(icon, size: 36, color: color),
            ),
            const SizedBox(height: 20),
            Text(title, style: theme.textTheme.headlineSmall),
            const SizedBox(height: 6),
            Text(
              phase,
              style: theme.textTheme.labelLarge?.copyWith(color: color),
            ),
            const SizedBox(height: 24),
            ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 320),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  for (final bullet in bullets)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Padding(
                            padding: const EdgeInsets.only(top: 5),
                            child: Icon(
                              Icons.check_circle_outline_rounded,
                              size: 16,
                              color: theme.colorScheme.outline,
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(bullet, style: theme.textTheme.bodyMedium),
                          ),
                        ],
                      ),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
