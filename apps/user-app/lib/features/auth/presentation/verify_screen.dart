import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/errors/error_messages.dart';
import '../../../core/l10n/l10n.dart';
import '../../../core/providers.dart';
import '../../../core/utils/validators.dart';
import '../../../core/widgets/common.dart';
import '../../../core/widgets/state_views.dart';
import '../application/session_controller.dart';
import 'auth_widgets.dart';

/// Email or phone verification with a 6-digit code (`channel`: EMAIL or PHONE).
class VerifyScreen extends ConsumerStatefulWidget {
  const VerifyScreen({super.key, required this.channel});
  final String channel;

  @override
  ConsumerState<VerifyScreen> createState() => _VerifyScreenState();
}

class _VerifyScreenState extends ConsumerState<VerifyScreen> {
  final _form = GlobalKey<FormState>();
  final _code = TextEditingController();
  bool _sent = false;
  bool _busy = false;
  String? _error;

  @override
  void dispose() {
    _code.dispose();
    super.dispose();
  }

  Future<void> _run(Future<void> Function() action) async {
    if (_busy) return;
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await action();
    } catch (error) {
      if (mounted) setState(() => _error = describeError(context.l10n, error).message);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _send() => _run(() async {
    await ref.read(authRepositoryProvider).sendVerification(widget.channel);
    if (mounted) setState(() => _sent = true);
  });

  Future<void> _confirm() async {
    if (!_form.currentState!.validate()) return;
    await _run(() async {
      await ref.read(authRepositoryProvider).confirmVerification(widget.channel, _code.text.trim());
      await ref.read(sessionControllerProvider.notifier).refreshProfile();
      if (!mounted) return;
      showInfoSnack(context, context.l10n.verifySuccess);
      context.pop();
    });
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final user = ref.watch(sessionControllerProvider).user;
    final email = widget.channel == 'EMAIL';
    final destination = (email ? user?.email : user?.phone) ?? '';
    return Scaffold(
      appBar: AppBar(title: Text(email ? l.verifyEmail : l.verifyPhone)),
      body: Form(
        key: _form,
        child: FormPage(
          children: [
            Icon(email ? Icons.mark_email_unread_outlined : Icons.sms_outlined, size: 56, color: Theme.of(context).colorScheme.primary),
            const SizedBox(height: 16),
            Text(_sent ? l.verifyCodeSent(destination) : destination, textAlign: TextAlign.center, style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 24),
            FormErrorBanner(message: _error),
            if (_sent) ...[
              TextFormField(
                controller: _code,
                keyboardType: TextInputType.number,
                maxLength: 6,
                autofillHints: const [AutofillHints.oneTimeCode],
                decoration: InputDecoration(labelText: l.verifyCodeLabel),
                validator: Validators(l).sixDigits,
              ),
              const SizedBox(height: 16),
              BusyButton(label: l.commonConfirm, busy: _busy, onPressed: _confirm),
              TextButton(onPressed: _busy ? null : _send, child: Text(l.verifySendCode)),
            ] else
              BusyButton(label: l.verifySendCode, busy: _busy, onPressed: _send),
          ],
        ),
      ),
    );
  }
}
