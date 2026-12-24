import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/errors/error_messages.dart';
import '../../../core/l10n/l10n.dart';
import '../../../core/widgets/common.dart';
import '../application/session_controller.dart';
import 'auth_widgets.dart';

String normalizeLogin(String raw) {
  final value = raw.trim();
  return value.contains('@') ? value.toLowerCase() : value.replaceAll(RegExp(r'[\s\-()]'), '');
}

class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({super.key});

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen> {
  final _form = GlobalKey<FormState>();
  final _login = TextEditingController();
  final _password = TextEditingController();
  bool _busy = false;
  String? _error;

  @override
  void dispose() {
    _login.dispose();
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
      await ref.read(sessionControllerProvider.notifier).login(login: normalizeLogin(_login.text), password: _password.text);
    } catch (error) {
      if (mounted) setState(() => _error = describeError(context.l10n, error).message);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    String? required(String? v) => (v == null || v.trim().isEmpty) ? l.validationRequired : null;
    final notice = ref.watch(sessionControllerProvider.select((s) => s.notice));
    final noticeText = switch (notice) {
      null => null,
      'SESSION_REVOKED' => l.noticeSessionRevoked,
      'ACCOUNT_INACTIVE' || 'STAFF_ACCESS_DISABLED' => l.noticeAccountInactive,
      _ => l.noticeSessionExpired,
    };
    return Scaffold(
      body: Form(
        key: _form,
        child: AutofillGroup(
          child: FormPage(
            children: [
              AuthHeader(title: l.loginTitle, subtitle: l.loginSubtitle),
              if (noticeText != null) ...[
                Card(
                  child: ListTile(
                    leading: const Icon(Icons.info_outline),
                    title: Text(noticeText),
                    trailing: IconButton(
                      tooltip: l.commonClose,
                      icon: const Icon(Icons.close),
                      onPressed: ref.read(sessionControllerProvider.notifier).clearNotice,
                    ),
                  ),
                ),
                const SizedBox(height: 16),
              ],
              FormErrorBanner(message: _error),
              TextFormField(
                key: const Key('login.identifier'),
                controller: _login,
                keyboardType: TextInputType.emailAddress,
                textInputAction: TextInputAction.next,
                autofillHints: const [AutofillHints.telephoneNumber, AutofillHints.email],
                decoration: InputDecoration(labelText: l.loginIdentifierLabel, prefixIcon: const Icon(Icons.person_outline)),
                validator: required,
              ),
              const SizedBox(height: 16),
              PasswordField(
                key: const Key('login.password'),
                controller: _password,
                label: l.passwordLabel,
                validator: required,
                autofillHints: const [AutofillHints.password],
                onSubmitted: (_) => _submit(),
              ),
              Align(
                alignment: Alignment.centerRight,
                child: TextButton(onPressed: () => context.push('/forgot-password'), child: Text(l.loginForgot)),
              ),
              BusyButton(key: const Key('login.submit'), label: l.loginButton, busy: _busy, onPressed: _submit),
              const SizedBox(height: 16),
              Text(l.loginDeviceNote, textAlign: TextAlign.center, style: Theme.of(context).textTheme.bodySmall),
            ],
          ),
        ),
      ),
    );
  }
}
