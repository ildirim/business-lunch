import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/errors/error_messages.dart';
import '../../../core/l10n/l10n.dart';
import '../../../core/providers.dart';
import '../../../core/utils/validators.dart';
import '../../../core/widgets/common.dart';
import '../../../core/widgets/state_views.dart';
import 'auth_widgets.dart';

class ForgotPasswordScreen extends ConsumerStatefulWidget {
  const ForgotPasswordScreen({super.key, this.initialLogin});
  final String? initialLogin;

  @override
  ConsumerState<ForgotPasswordScreen> createState() => _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends ConsumerState<ForgotPasswordScreen> {
  final _form = GlobalKey<FormState>();
  late final _login = TextEditingController(text: widget.initialLogin);
  bool _busy = false;
  String? _error;

  @override
  void dispose() {
    _login.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_busy || !_form.currentState!.validate()) return;
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      final raw = _login.text.trim();
      await ref.read(authRepositoryProvider).forgotPassword(raw.contains('@') ? raw : Validators.normalizePhone(raw));
      if (mounted) unawaited(context.push('/reset-password'));
    } catch (error) {
      if (mounted) setState(() => _error = describeError(context.l10n, error).message);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return Scaffold(
      appBar: AppBar(),
      body: Form(
        key: _form,
        child: FormPage(
          children: [
            AuthHeader(title: l.forgotTitle, subtitle: l.forgotBody),
            FormErrorBanner(message: _error),
            TextFormField(
              key: const Key('forgot.login'),
              controller: _login,
              keyboardType: TextInputType.emailAddress,
              decoration: InputDecoration(labelText: l.loginIdentifierLabel, prefixIcon: const Icon(Icons.person_outline)),
              validator: Validators(l).required,
            ),
            const SizedBox(height: 24),
            BusyButton(label: l.forgotSend, busy: _busy, onPressed: _submit),
            const SizedBox(height: 8),
            TextButton(onPressed: () => context.push('/reset-password'), child: Text(l.forgotHaveCode)),
          ],
        ),
      ),
    );
  }
}

class ResetPasswordScreen extends ConsumerStatefulWidget {
  const ResetPasswordScreen({super.key, this.token});
  final String? token;

  @override
  ConsumerState<ResetPasswordScreen> createState() => _ResetPasswordScreenState();
}

class _ResetPasswordScreenState extends ConsumerState<ResetPasswordScreen> {
  final _form = GlobalKey<FormState>();
  late final _token = TextEditingController(text: widget.token);
  final _password = TextEditingController();
  final _confirm = TextEditingController();
  bool _busy = false;
  String? _error;

  @override
  void dispose() {
    _token.dispose();
    _password.dispose();
    _confirm.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_busy || !_form.currentState!.validate()) return;
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await ref.read(authRepositoryProvider).resetPassword(token: _token.text.trim(), newPassword: _password.text);
      if (!mounted) return;
      showInfoSnack(context, context.l10n.resetDone);
      // A reset signs the account out everywhere.
      context.go('/login');
    } catch (error) {
      if (mounted) setState(() => _error = describeError(context.l10n, error).message);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final v = Validators(l);
    return Scaffold(
      appBar: AppBar(),
      body: Form(
        key: _form,
        child: FormPage(
          children: [
            AuthHeader(title: l.resetTitle),
            FormErrorBanner(message: _error),
            TextFormField(
              controller: _token,
              decoration: InputDecoration(labelText: l.resetCodeLabel, prefixIcon: const Icon(Icons.vpn_key_outlined)),
              validator: v.required,
            ),
            const SizedBox(height: 16),
            PasswordField(
              controller: _password,
              label: l.newPasswordLabel,
              helper: l.passwordHint,
              validator: v.password,
              autofillHints: const [AutofillHints.newPassword],
            ),
            const SizedBox(height: 16),
            PasswordField(
              controller: _confirm,
              label: l.confirmPasswordLabel,
              validator: (value) => value != _password.text ? l.validationPasswordMismatch : null,
            ),
            const SizedBox(height: 24),
            BusyButton(label: l.resetButton, busy: _busy, onPressed: _submit),
          ],
        ),
      ),
    );
  }
}
