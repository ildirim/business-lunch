import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/errors/error_messages.dart';
import '../../../core/l10n/l10n.dart';
import '../../../core/utils/validators.dart';
import '../../../core/widgets/common.dart';
import '../application/session_controller.dart';
import 'auth_widgets.dart';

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
      final raw = _login.text.trim();
      final login = raw.contains('@') ? raw : Validators.normalizePhone(raw);
      await ref.read(sessionControllerProvider.notifier).login(login: login, password: _password.text);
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
    final notice = ref.watch(sessionControllerProvider.select((s) => s.notice));
    final noticeText = switch (notice) {
      'SESSION_REVOKED' => l.noticeSessionRevoked,
      'SESSION_EXPIRED' || 'INVALID_REFRESH_TOKEN' => l.noticeSessionExpired,
      'ACCOUNT_INACTIVE' => l.noticeAccountInactive,
      null => null,
      _ => l.noticeSessionExpired,
    };
    return Scaffold(
      body: Form(
        key: _form,
        child: AutofillGroup(
          child: FormPage(
            children: [
              AuthHeader(title: l.loginTitle, subtitle: l.loginSubtitle),
              if (noticeText != null)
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
              if (noticeText != null) const SizedBox(height: 16),
              FormErrorBanner(message: _error),
              TextFormField(
                key: const Key('login.identifier'),
                controller: _login,
                keyboardType: TextInputType.emailAddress,
                textInputAction: TextInputAction.next,
                autofillHints: const [AutofillHints.email, AutofillHints.telephoneNumber],
                decoration: InputDecoration(labelText: l.loginIdentifierLabel, prefixIcon: const Icon(Icons.person_outline)),
                validator: v.required,
              ),
              const SizedBox(height: 16),
              PasswordField(
                key: const Key('login.password'),
                controller: _password,
                label: l.passwordLabel,
                validator: v.required,
                textInputAction: TextInputAction.done,
                autofillHints: const [AutofillHints.password],
                onSubmitted: (_) => _submit(),
              ),
              Align(
                alignment: Alignment.centerRight,
                child: TextButton(onPressed: () => context.push('/forgot-password'), child: Text(l.loginForgot)),
              ),
              const SizedBox(height: 8),
              BusyButton(key: const Key('login.submit'), label: l.loginButton, busy: _busy, onPressed: _submit),
              const SizedBox(height: 24),
              Wrap(
                alignment: WrapAlignment.center,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  Text(l.loginNoAccount),
                  TextButton(onPressed: () => context.go('/register'), child: Text(l.loginCreateAccount)),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
