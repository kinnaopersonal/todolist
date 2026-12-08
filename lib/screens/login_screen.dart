import 'package:flutter/material.dart';

import '../repository.dart';
import 'register_screen.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key, required this.repo});
  final Repo repo;

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _username = TextEditingController();
  final _password = TextEditingController();
  String? _error;

  @override
  void dispose() {
    _username.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _login() async {
    final ok = await widget.repo.login(_username.text, _password.text);
    if (!ok && mounted) setState(() => _error = 'Invalid username or password');
    // On success the root ListenableBuilder switches to the todo screen.
  }

  Future<void> _openRegister() async {
    final registered = await Navigator.of(context).push<bool>(
      MaterialPageRoute(builder: (_) => RegisterScreen(repo: widget.repo)),
    );
    if (registered == true && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Registration successful. Please log in.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Login')),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 420),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Semantics(identifier: 'login_username', child: TextField(
                  key: const ValueKey('login_username'),
                  controller: _username,
                  decoration: const InputDecoration(labelText: 'Username', border: OutlineInputBorder()),
                  onChanged: (_) => setState(() => _error = null),
                )),
                const SizedBox(height: 16),
                Semantics(identifier: 'login_password', child: TextField(
                  key: const ValueKey('login_password'),
                  controller: _password,
                  obscureText: true,
                  decoration: const InputDecoration(labelText: 'Password', border: OutlineInputBorder()),
                  onChanged: (_) => setState(() => _error = null),
                )),
                if (_error != null) ...[
                  const SizedBox(height: 12),
                  Semantics(identifier: 'login_error', child: Text(_error!,
                      key: const ValueKey('login_error'),
                      style: TextStyle(color: Theme.of(context).colorScheme.error))),
                ],
                const SizedBox(height: 24),
                MergeSemantics(child: Semantics(identifier: 'login_button', child: FilledButton(
                  key: const ValueKey('login_button'),
                  onPressed: _login,
                  child: const Text('Login'),
                ))),
                const SizedBox(height: 8),
                MergeSemantics(child: Semantics(identifier: 'go_to_register_button', child: TextButton(
                  key: const ValueKey('go_to_register_button'),
                  onPressed: _openRegister,
                  child: const Text('Register'),
                ))),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
