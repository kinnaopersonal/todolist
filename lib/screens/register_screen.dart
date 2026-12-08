import 'package:flutter/material.dart';

import '../repository.dart';
import '../validators.dart';
import '../widgets.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key, required this.repo});
  final Repo repo;

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _formKey = GlobalKey<FormState>();
  final _fullName = TextEditingController();
  final _username = TextEditingController();
  final _password = TextEditingController();
  final _confirm = TextEditingController();
  String? _usernameTakenError;

  @override
  void dispose() {
    _fullName.dispose();
    _username.dispose();
    _password.dispose();
    _confirm.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    _usernameTakenError = null;
    if (!_formKey.currentState!.validate()) return;
    final err = await widget.repo.register(_fullName.text, _username.text, _password.text);
    if (err != null) {
      _usernameTakenError = err;
      _formKey.currentState!.validate();
      return;
    }
    if (mounted) Navigator.of(context).pop(true);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Register')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              AppTextField(
                id: 'register_full_name',
                controller: _fullName,
                label: 'Full Name',
                check: validateFullName,
              ),
              const SizedBox(height: 16),
              AppTextField(
                id: 'register_username',
                controller: _username,
                label: 'Username *',
                onChanged: (_) => _usernameTakenError = null,
                check: (v) => validateUsername(v) ?? _usernameTakenError,
              ),
              const SizedBox(height: 16),
              AppTextField(
                id: 'register_password',
                controller: _password,
                label: 'Password *',
                obscure: true,
                check: validatePassword,
              ),
              const SizedBox(height: 16),
              AppTextField(
                id: 'register_confirm_password',
                controller: _confirm,
                label: 'Confirm password *',
                obscure: true,
                check: (v) => validateConfirm(v, _password.text),
              ),
              const SizedBox(height: 24),
              MergeSemantics(child: Semantics(identifier: 'register_button', child: FilledButton(
                key: const ValueKey('register_button'),
                onPressed: _submit,
                child: const Text('Register'),
              ))),
              MergeSemantics(child: Semantics(identifier: 'back_to_login_button', child: TextButton(
                key: const ValueKey('back_to_login_button'),
                onPressed: () => Navigator.of(context).pop(false),
                child: const Text('Back to Login'),
              ))),
            ],
          ),
        ),
      ),
    );
  }
}
