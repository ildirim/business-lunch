import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/api_exception.dart';
import '../../core/session.dart';

class LoginScreen extends StatelessWidget {
  const LoginScreen({super.key});

  @override
  Widget build(BuildContext context) => _AuthForm(
    title: 'Sign in',
    isRegistration: false,
    footer: TextButton(
      onPressed: () => context.go('/register'),
      child: const Text('Create an account'),
    ),
  );
}

class RegisterScreen extends StatelessWidget {
  const RegisterScreen({super.key});

  @override
  Widget build(BuildContext context) => _AuthForm(
    title: 'Create an account',
    isRegistration: true,
    footer: TextButton(
      onPressed: () => context.go('/login'),
      child: const Text('I already have an account'),
    ),
  );
}

class _AuthForm extends ConsumerStatefulWidget {
  const _AuthForm({required this.title, required this.isRegistration, required this.footer});

  final String title;
  final bool isRegistration;
  final Widget footer;

  @override
  ConsumerState<_AuthForm> createState() => _AuthFormState();
}

class _AuthFormState extends ConsumerState<_AuthForm> {
  final _form = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _email = TextEditingController();
  final _password = TextEditingController();
  final _joinCode = TextEditingController();
  bool _busy = false;
  String? _failure;

  @override
  void dispose() {
    for (final controller in [_name, _email, _password, _joinCode]) {
      controller.dispose();
    }
    super.dispose();
  }

  Future<void> _submit() async {
    if (_busy || !_form.currentState!.validate()) return;
    setState(() {
      _busy = true;
      _failure = null;
    });
    try {
      final joinCode = _joinCode.text.trim();
      await ref.read(sessionProvider.notifier).open(widget.isRegistration ? 'register' : 'login', {
        'email': _email.text.trim(),
        'password': _password.text,
        'deviceId': await ref.read(apiClientProvider).store.deviceId(),
        if (widget.isRegistration) 'fullName': _name.text.trim(),
        if (joinCode.isNotEmpty) 'companyJoinCode': joinCode,
      });
    } on ApiException catch (error) {
      if (mounted) setState(() => _failure = error.message);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: Text(widget.title)),
    body: SafeArea(
      child: Form(
        key: _form,
        child: ListView(
          padding: const EdgeInsets.all(24),
          children: [
            if (widget.isRegistration)
              TextFormField(
                controller: _name,
                decoration: const InputDecoration(labelText: 'Full name'),
                autofillHints: const [AutofillHints.name],
                validator: (value) => (value ?? '').trim().length < 2 ? 'Enter your name' : null,
              ),
            TextFormField(
              controller: _email,
              decoration: const InputDecoration(labelText: 'E-mail'),
              keyboardType: TextInputType.emailAddress,
              autocorrect: false,
              autofillHints: const [AutofillHints.email],
              validator: (value) => RegExp(r'^\S+@\S+\.\S+$').hasMatch((value ?? '').trim())
                  ? null
                  : 'Enter your e-mail address',
            ),
            TextFormField(
              controller: _password,
              decoration: const InputDecoration(labelText: 'Password'),
              obscureText: true,
              autofillHints: [
                widget.isRegistration ? AutofillHints.newPassword : AutofillHints.password,
              ],
              validator: (value) {
                final length = (value ?? '').length;
                if (length == 0) return 'Enter your password';
                if (widget.isRegistration && length < 10) return 'Use at least 10 characters';
                return null;
              },
            ),
            if (widget.isRegistration)
              TextFormField(
                controller: _joinCode,
                decoration: const InputDecoration(labelText: 'Company code (optional)'),
                textCapitalization: TextCapitalization.characters,
                validator: (value) {
                  final length = (value ?? '').trim().length;
                  return length == 0 || length == 8 ? null : 'The code has 8 characters';
                },
              ),
            const SizedBox(height: 24),
            if (_failure != null)
              Padding(
                padding: const EdgeInsets.only(bottom: 16),
                child: Text(
                  _failure!,
                  style: TextStyle(color: Theme.of(context).colorScheme.error),
                ),
              ),
            FilledButton(
              onPressed: _busy ? null : _submit,
              child: Text(
                _busy
                    ? 'Please wait'
                    : widget.isRegistration
                    ? 'Create account'
                    : 'Continue',
              ),
            ),
            widget.footer,
          ],
        ),
      ),
    ),
  );
}
