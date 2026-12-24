import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/errors/error_messages.dart';
import '../../../core/l10n/l10n.dart';
import '../../../core/utils/validators.dart';
import '../../../core/widgets/common.dart';
import '../application/session_controller.dart';
import 'auth_widgets.dart';

/// One active device per account: binding this installation needs the password and signs the
/// account out on every other device.
class DeviceBindingScreen extends ConsumerStatefulWidget {
  const DeviceBindingScreen({super.key, this.voluntary = false});

  /// Opened from Security settings (rather than required after sign-in): return when done.
  final bool voluntary;

  @override
  ConsumerState<DeviceBindingScreen> createState() => _DeviceBindingScreenState();
}

class _DeviceBindingScreenState extends ConsumerState<DeviceBindingScreen> {
  final _form = GlobalKey<FormState>();
  final _password = TextEditingController();
  bool _busy = false;
  String? _error;

  @override
  void dispose() {
    _password.dispose();
    super.dispose();
  }

  Future<void> _bind() async {
    if (_busy || !_form.currentState!.validate()) return;
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await ref.read(sessionControllerProvider.notifier).bindThisDevice(_password.text);
      if (mounted && widget.voluntary) context.pop();
    } catch (error) {
      if (mounted) setState(() => _error = describeError(context.l10n, error).message);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final theme = Theme.of(context);
    return Scaffold(
      appBar: widget.voluntary ? AppBar() : null,
      body: Form(
        key: _form,
        child: FormPage(
          children: [
            const SizedBox(height: 24),
            Icon(Icons.phonelink_lock_rounded, size: 64, color: theme.colorScheme.primary),
            const SizedBox(height: 20),
            Text(
              l.deviceTitle,
              textAlign: TextAlign.center,
              style: theme.textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 12),
            Text(l.deviceBody, textAlign: TextAlign.center, style: theme.textTheme.bodyLarge),
            const SizedBox(height: 8),
            Text(
              l.deviceWhy,
              textAlign: TextAlign.center,
              style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
            ),
            const SizedBox(height: 24),
            FormErrorBanner(message: _error),
            PasswordField(
              key: const Key('device.password'),
              controller: _password,
              label: l.passwordLabel,
              validator: Validators(l).required,
              onSubmitted: (_) => _bind(),
            ),
            const SizedBox(height: 20),
            BusyButton(key: const Key('device.bind'), label: l.deviceBindButton, busy: _busy, onPressed: _bind),
            const SizedBox(height: 8),
            if (!widget.voluntary)
              TextButton(onPressed: _busy ? null : ref.read(sessionControllerProvider.notifier).logout, child: Text(l.deviceSignOutInstead)),
          ],
        ),
      ),
    );
  }
}
