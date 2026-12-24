import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/errors/error_messages.dart';
import '../../../core/l10n/l10n.dart';
import '../../../core/utils/validators.dart';
import '../../../core/widgets/common.dart';
import '../application/session_controller.dart';
import 'auth_widgets.dart';

/// Personal (B2C) or corporate (B2B) registration. A corporate account can only be created
/// with an invitation code the company sent to the same email address; the server enforces it.
class RegisterScreen extends ConsumerStatefulWidget {
  const RegisterScreen({super.key});

  @override
  ConsumerState<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends ConsumerState<RegisterScreen> {
  final _form = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _phone = TextEditingController();
  final _email = TextEditingController();
  final _code = TextEditingController();
  final _password = TextEditingController();
  final _confirm = TextEditingController();
  bool _corporate = false;
  bool _busy = false;
  String? _error;

  @override
  void dispose() {
    for (final c in [_name, _phone, _email, _code, _password, _confirm]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _submit() async {
    if (_busy || !_form.currentState!.validate()) return;
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await ref
          .read(sessionControllerProvider.notifier)
          .register(
            fullName: _name.text.trim(),
            email: _email.text.trim().toLowerCase(),
            phone: Validators.normalizePhone(_phone.text),
            password: _password.text,
            invitationCode: _corporate ? _code.text.trim().toUpperCase() : null,
          );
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
      appBar: AppBar(leading: BackButton(onPressed: () => context.go('/login'))),
      body: Form(
        key: _form,
        child: AutofillGroup(
          child: FormPage(
            children: [
              AuthHeader(title: l.registerTitle),
              SegmentedButton<bool>(
                segments: [
                  ButtonSegment(value: false, label: Text(l.registerTypePersonal), icon: const Icon(Icons.person_outline)),
                  ButtonSegment(value: true, label: Text(l.registerTypeCorporate), icon: const Icon(Icons.business_outlined)),
                ],
                selected: {_corporate},
                onSelectionChanged: (s) => setState(() => _corporate = s.first),
              ),
              const SizedBox(height: 20),
              FormErrorBanner(message: _error),
              if (_corporate) ...[
                Text(l.registerCorporateHint, style: Theme.of(context).textTheme.bodySmall),
                const SizedBox(height: 12),
                TextFormField(
                  key: const Key('register.invitation'),
                  controller: _code,
                  textCapitalization: TextCapitalization.characters,
                  maxLength: 10,
                  decoration: InputDecoration(labelText: l.invitationCodeLabel, prefixIcon: const Icon(Icons.vpn_key_outlined)),
                  validator: v.invitation,
                ),
                const SizedBox(height: 8),
              ],
              TextFormField(
                key: const Key('register.name'),
                controller: _name,
                textCapitalization: TextCapitalization.words,
                textInputAction: TextInputAction.next,
                autofillHints: const [AutofillHints.name],
                decoration: InputDecoration(labelText: l.fullNameLabel, prefixIcon: const Icon(Icons.badge_outlined)),
                validator: v.required,
              ),
              const SizedBox(height: 16),
              TextFormField(
                key: const Key('register.phone'),
                controller: _phone,
                keyboardType: TextInputType.phone,
                textInputAction: TextInputAction.next,
                autofillHints: const [AutofillHints.telephoneNumber],
                decoration: InputDecoration(labelText: l.phoneLabel, hintText: l.phoneHint, prefixIcon: const Icon(Icons.phone_outlined)),
                validator: v.phone,
              ),
              const SizedBox(height: 16),
              TextFormField(
                key: const Key('register.email'),
                controller: _email,
                keyboardType: TextInputType.emailAddress,
                textInputAction: TextInputAction.next,
                autofillHints: const [AutofillHints.email],
                decoration: InputDecoration(labelText: l.emailLabel, prefixIcon: const Icon(Icons.alternate_email)),
                validator: v.email,
              ),
              const SizedBox(height: 16),
              PasswordField(
                key: const Key('register.password'),
                controller: _password,
                label: l.passwordLabel,
                helper: l.passwordHint,
                validator: v.password,
                textInputAction: TextInputAction.next,
                autofillHints: const [AutofillHints.newPassword],
              ),
              const SizedBox(height: 16),
              PasswordField(
                key: const Key('register.confirm'),
                controller: _confirm,
                label: l.confirmPasswordLabel,
                validator: (value) => value != _password.text ? l.validationPasswordMismatch : null,
                textInputAction: TextInputAction.done,
                onSubmitted: (_) => _submit(),
              ),
              const SizedBox(height: 24),
              BusyButton(key: const Key('register.submit'), label: l.registerButton, busy: _busy, onPressed: _submit),
              const SizedBox(height: 16),
              Wrap(
                alignment: WrapAlignment.center,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  Text(l.registerHaveAccount),
                  TextButton(onPressed: () => context.go('/login'), child: Text(l.loginButton)),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
