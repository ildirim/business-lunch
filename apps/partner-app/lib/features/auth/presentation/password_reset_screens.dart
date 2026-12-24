import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/errors/error_messages.dart';
import '../../../core/l10n/l10n.dart';
import '../../../core/providers.dart';
import '../../../core/widgets/common.dart';
import '../../../core/widgets/state_views.dart';
import 'auth_widgets.dart';
import 'login_screen.dart';

class ForgotPasswordScreen extends ConsumerStatefulWidget {
  const ForgotPasswordScreen({super.key});

  @override
  ConsumerState<ForgotPasswordScreen> createState() => _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends ConsumerState<ForgotPasswordScreen> {
  final _form = GlobalKey<FormState>();
  final _login = TextEditingController();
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
      await ref.read(authRepositoryProvider).forgotPassword(normalizeLogin(_login.text));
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
              controller: _login,
              decoration: InputDecoration(labelText: l.loginIdentifierLabel, prefixIcon: const Icon(Icons.person_outline)),
              validator: (v) => (v == null || v.trim().isEmpty) ? l.validationRequired : null,
            ),
            const SizedBox(height: 24),
            BusyButton(label: l.forgotSend, busy: _busy, onPressed: _submit),
            TextButton(onPressed: () => context.push('/reset-password'), child: Text(l.forgotHaveCode)),
          ],
        ),
      ),
    );
  }
}

class ResetPasswordScreen extends ConsumerStatefulWidget {
  const ResetPasswordScreen({super.key});

  @override
  ConsumerState<ResetPasswordScreen> createState() => _ResetPasswordScreenState();
}

class _ResetPasswordScreenState extends ConsumerState<ResetPasswordScreen> {
  final _form = GlobalKey<FormState>();
  final _token = TextEditingController();
  final _password = TextEditingController();
  bool _busy = false;
  String? _error;

  @override
  void dispose() {
    _token.dispose();
    _password.dispose();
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
              decoration: InputDecoration(labelText: l.resetCodeLabel),
              validator: (v) => (v == null || v.trim().isEmpty) ? l.validationRequired : null,
            ),
            const SizedBox(height: 16),
            PasswordField(
              controller: _password,
              label: l.passwordLabel,
              validator: (v) => (v == null || v.length < 10 || !RegExp('[A-Za-z]').hasMatch(v) || !RegExp(r'\d').hasMatch(v)) ? l.validationPassword : null,
            ),
            const SizedBox(height: 24),
            BusyButton(label: l.resetButton, busy: _busy, onPressed: _submit),
          ],
        ),
      ),
    );
  }
}
