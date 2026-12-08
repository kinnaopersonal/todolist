import 'package:flutter/material.dart';

import '../repository.dart';
import '../validators.dart';
import '../widgets.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key, required this.repo});
  final Repo repo;

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _fullName =
      TextEditingController(text: widget.repo.currentUser!.fullName);
  final _newPassword = TextEditingController();
  final _confirm = TextEditingController();

  @override
  void dispose() {
    _fullName.dispose();
    _newPassword.dispose();
    _confirm.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    await widget.repo.updateProfile(fullName: _fullName.text, newPassword: _newPassword.text);
    _newPassword.clear();
    _confirm.clear();
    _formKey.currentState!.reset(); // clears validation state
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Profile updated')));
    }
  }

  Future<void> _logout() async {
    Navigator.of(context).pop();
    await widget.repo.logout();
  }

  Future<void> _delete() async {
    final nav = Navigator.of(context);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete account?'),
        content: const Text('This will permanently delete your account and your todo list.'),
        actions: [
          MergeSemantics(child: Semantics(identifier: 'delete_cancel_button', child: TextButton(
            key: const ValueKey('delete_cancel_button'),
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Cancel'),
          ))),
          MergeSemantics(child: Semantics(identifier: 'delete_confirm_button', child: FilledButton(
            key: const ValueKey('delete_confirm_button'),
            onPressed: () => Navigator.of(ctx).pop(true),
            child: const Text('Delete'),
          ))),
        ],
      ),
    );
    if (confirmed != true) return;
    nav.pop();
    await widget.repo.deleteCurrentUser();
  }

  @override
  Widget build(BuildContext context) {
    final user = widget.repo.currentUser!;
    return Scaffold(
      appBar: AppBar(title: const Text('Profile')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Semantics(identifier: 'profile_username', child: Text('Username: ${user.username}', key: const ValueKey('profile_username'))),
              const SizedBox(height: 16),
              AppTextField(
                id: 'profile_full_name',
                controller: _fullName,
                label: 'Full Name',
                check: validateFullName,
              ),
              const SizedBox(height: 16),
              AppTextField(
                id: 'profile_new_password',
                controller: _newPassword,
                label: 'New password (leave empty to keep current)',
                obscure: true,
                check: (v) => v.isEmpty ? null : validatePassword(v),
              ),
              const SizedBox(height: 16),
              AppTextField(
                id: 'profile_confirm_password',
                controller: _confirm,
                label: 'Confirm new password',
                obscure: true,
                check: (v) => _newPassword.text.isEmpty && v.isEmpty ? null : validateConfirm(v, _newPassword.text),
              ),
              const SizedBox(height: 24),
              MergeSemantics(child: Semantics(identifier: 'profile_save_button', child: FilledButton(
                key: const ValueKey('profile_save_button'),
                onPressed: _save,
                child: const Text('Save'),
              ))),
              const SizedBox(height: 8),
              MergeSemantics(child: Semantics(identifier: 'logout_button', child: OutlinedButton(
                key: const ValueKey('logout_button'),
                onPressed: _logout,
                child: const Text('Logout'),
              ))),
              const SizedBox(height: 8),
              MergeSemantics(child: Semantics(identifier: 'delete_account_button', child: TextButton(
                key: const ValueKey('delete_account_button'),
                style: TextButton.styleFrom(foregroundColor: Theme.of(context).colorScheme.error),
                onPressed: _delete,
                child: const Text('Delete account'),
              ))),
            ],
          ),
        ),
      ),
    );
  }
}
