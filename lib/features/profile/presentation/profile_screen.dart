import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../auth/domain/user_model.dart';
import '../../auth/presentation/auth_controller.dart';
import '../../auth/presentation/login_screen.dart';

class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(authControllerProvider).value;

    return Scaffold(
      appBar: AppBar(
        title: const Text('My Profile'),
        actions: [
          if (user != null)
            IconButton(
              tooltip: 'Edit profile',
              onPressed: () => _editProfile(context, ref, user),
              icon: const Icon(Icons.edit),
            ),
        ],
      ),
      body: user == null
          ? const Center(child: Text('Not logged in'))
          : ListView(
              padding: const EdgeInsets.all(20),
              children: [
                Center(
                  child: Column(
                    children: [
                      CircleAvatar(
                        radius: 50,
                        backgroundImage: user.avatarUrl.isNotEmpty
                            ? NetworkImage(user.avatarUrl)
                            : null,
                        child: user.avatarUrl.isEmpty
                            ? const Icon(Icons.person, size: 50)
                            : null,
                      ),
                      const SizedBox(height: 16),
                      Text(
                        user.name,
                        style: const TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        user.email,
                        style: const TextStyle(
                          color: Colors.grey,
                          fontSize: 16,
                        ),
                      ),
                      if (user.bio.isNotEmpty) ...[
                        const SizedBox(height: 8),
                        Text(
                          user.bio,
                          textAlign: TextAlign.center,
                          style: const TextStyle(color: Colors.grey),
                        ),
                      ],
                    ],
                  ),
                ),
                const SizedBox(height: 32),
                const Divider(),
                const ListTile(
                  leading: Icon(Icons.storefront, color: Color(0xFF6366F1)),
                  title: Text('My Published Listings'),
                  trailing: Icon(Icons.chevron_right),
                ),
                ListTile(
                  leading: const Icon(
                    Icons.lock_outline,
                    color: Color(0xFF6366F1),
                  ),
                  title: const Text('Change password'),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => _changePassword(context, ref),
                ),
                ListTile(
                  leading: const Icon(Icons.logout, color: Colors.red),
                  title: const Text(
                    'Logout',
                    style: TextStyle(color: Colors.red),
                  ),
                  onTap: () async {
                    Object? logoutError;
                    try {
                      await ref.read(authControllerProvider.notifier).signOut();
                    } catch (error) {
                      logoutError = error;
                    }
                    if (!context.mounted) return;
                    Navigator.pushAndRemoveUntil(
                      context,
                      MaterialPageRoute(
                        builder: (context) => const LoginScreen(),
                      ),
                      (route) => false,
                    );
                    if (logoutError != null) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(
                            'Signed out locally, but the server could not revoke the refresh token: $logoutError',
                          ),
                        ),
                      );
                    }
                  },
                ),
              ],
            ),
    );
  }

  Future<void> _editProfile(
    BuildContext context,
    WidgetRef ref,
    UserModel user,
  ) async {
    final name = TextEditingController(text: user.name);
    final bio = TextEditingController(text: user.bio);
    final avatarUrl = TextEditingController(text: user.avatarUrl);
    final formKey = GlobalKey<FormState>();

    try {
      final updates = await showDialog<Map<String, String>>(
        context: context,
        builder: (dialogContext) => AlertDialog(
          title: const Text('Edit profile'),
          content: Form(
            key: formKey,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextFormField(
                    controller: name,
                    decoration: const InputDecoration(labelText: 'Name'),
                    validator: (value) => value == null || value.trim().isEmpty
                        ? 'Name is required'
                        : null,
                  ),
                  TextFormField(
                    controller: bio,
                    decoration: const InputDecoration(labelText: 'Bio'),
                    maxLength: 2000,
                  ),
                  TextFormField(
                    controller: avatarUrl,
                    decoration: const InputDecoration(labelText: 'Avatar URL'),
                    keyboardType: TextInputType.url,
                  ),
                ],
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () {
                if (formKey.currentState!.validate()) {
                  Navigator.pop(dialogContext, {
                    'name': name.text.trim(),
                    'bio': bio.text.trim(),
                    'avatar_url': avatarUrl.text.trim(),
                  });
                }
              },
              child: const Text('Save'),
            ),
          ],
        ),
      );
      if (updates == null) return;
      await ref
          .read(authControllerProvider.notifier)
          .updateProfile(
            name: updates['name'],
            bio: updates['bio'],
            avatarUrl: updates['avatar_url'],
          );
      if (context.mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text('Profile updated')));
      }
    } catch (error) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Could not update profile: $error')),
        );
      }
    } finally {
      name.dispose();
      bio.dispose();
      avatarUrl.dispose();
    }
  }

  Future<void> _changePassword(BuildContext context, WidgetRef ref) async {
    final currentPassword = TextEditingController();
    final newPassword = TextEditingController();
    final formKey = GlobalKey<FormState>();

    try {
      final passwords = await showDialog<(String, String)>(
        context: context,
        builder: (dialogContext) => AlertDialog(
          title: const Text('Change password'),
          content: Form(
            key: formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextFormField(
                  controller: currentPassword,
                  obscureText: true,
                  decoration: const InputDecoration(
                    labelText: 'Current password',
                  ),
                  validator: (value) => value == null || value.isEmpty
                      ? 'Enter your current password'
                      : null,
                ),
                TextFormField(
                  controller: newPassword,
                  obscureText: true,
                  decoration: const InputDecoration(labelText: 'New password'),
                  validator: (value) =>
                      value == null || value.length < 8 || value.length > 72
                      ? 'Use 8 to 72 characters'
                      : null,
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () {
                if (formKey.currentState!.validate()) {
                  Navigator.pop(dialogContext, (
                    currentPassword.text,
                    newPassword.text,
                  ));
                }
              },
              child: const Text('Change'),
            ),
          ],
        ),
      );
      if (passwords == null) return;
      await ref
          .read(authControllerProvider.notifier)
          .changePassword(
            currentPassword: passwords.$1,
            newPassword: passwords.$2,
          );
      if (context.mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text('Password changed')));
      }
    } catch (error) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Could not change password: $error')),
        );
      }
    } finally {
      currentPassword.dispose();
      newPassword.dispose();
    }
  }
}
