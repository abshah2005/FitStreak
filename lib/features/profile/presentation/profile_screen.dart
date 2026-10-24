import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/widgets/error_view.dart';
import '../../../core/widgets/loading_view.dart';
import '../models/user_profile.dart';
import 'profile_view_model.dart';
import 'widgets/profile_header.dart';

class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  Future<void> _confirmSignOut(BuildContext context, WidgetRef ref) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Sign out?'),
        content: const Text('You will need to sign in again to use the app.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Cancel')),
          FilledButton(onPressed: () => Navigator.pop(context, true), child: const Text('Sign out')),
        ],
      ),
    );
    if (confirmed == true) {
      await ref.read(profileViewModelProvider.notifier).signOut();
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profile = ref.watch(profileViewModelProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Profile'),
        actions: [
          IconButton(
            tooltip: 'Sign out',
            icon: const Icon(Icons.logout_rounded),
            onPressed: () => _confirmSignOut(context, ref),
          ),
        ],
      ),
      body: profile.when(
        loading: () => const LoadingView(),
        error: (error, stack) => ErrorView(
          error: error,
          onRetry: () => ref.invalidate(profileViewModelProvider),
        ),
        data: (data) => RefreshIndicator(
          onRefresh: () async {
            try {
              await ref.refresh(profileViewModelProvider.future);
            } catch (_) {
              // Rendered by the error state.
            }
          },
          child: _ProfileBody(profile: data),
        ),
      ),
    );
  }
}

class _ProfileBody extends StatelessWidget {
  const _ProfileBody({required this.profile});

  final UserProfile profile;

  @override
  Widget build(BuildContext context) {
    final birthDate = profile.birthDate;
    final work = [profile.jobTitle, profile.companyName].whereType<String>().join(' at ');

    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
      children: [
        ProfileHeader(profile: profile),
        const SizedBox(height: 24),
        _Section(
          title: 'Contact',
          children: [
            _Field(icon: Icons.alternate_email_rounded, label: 'Email', value: profile.email),
            if (profile.phone != null)
              _Field(icon: Icons.phone_outlined, label: 'Phone', value: profile.phone!),
            if (profile.location != null)
              _Field(icon: Icons.place_outlined, label: 'Location', value: profile.location!),
          ],
        ),
        const SizedBox(height: 16),
        _Section(
          title: 'About',
          children: [
            if (work.isNotEmpty)
              _Field(icon: Icons.work_outline_rounded, label: 'Work', value: work),
            if (profile.department != null)
              _Field(icon: Icons.apartment_rounded, label: 'Department', value: profile.department!),
            if (birthDate != null)
              _Field(
                icon: Icons.cake_outlined,
                label: 'Birthday',
                value: '${birthDate.day}/${birthDate.month}/${birthDate.year}',
              ),
            if (profile.gender != null)
              _Field(icon: Icons.person_outline_rounded, label: 'Gender', value: profile.gender!),
          ],
        ),
      ],
    );
  }
}

class _Section extends StatelessWidget {
  const _Section({required this.title, required this.children});

  final String title;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    if (children.isEmpty) return const SizedBox.shrink();
    final theme = Theme.of(context);
    return Card(
      elevation: 0,
      color: theme.colorScheme.surfaceContainerLow,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
              child: Text(title, style: theme.textTheme.titleSmall),
            ),
            ...children,
          ],
        ),
      ),
    );
  }
}

class _Field extends StatelessWidget {
  const _Field({required this.icon, required this.label, required this.value});

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      dense: true,
      leading: Icon(icon),
      title: Text(label),
      subtitle: Text(value),
    );
  }
}
