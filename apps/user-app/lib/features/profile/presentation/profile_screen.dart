import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/theme.dart';
import '../../../core/errors/error_messages.dart';
import '../../../core/l10n/l10n.dart';
import '../../../core/network/api_exception.dart';
import '../../../core/l10n/locale_controller.dart';
import '../../../core/providers.dart';
import '../../../core/utils/format.dart';
import '../../../core/utils/validators.dart';
import '../../../core/widgets/common.dart';
import '../../../core/widgets/state_views.dart';
import '../../auth/application/session_controller.dart';
import '../../auth/data/auth_models.dart';
import '../../subscriptions/application/subscription_providers.dart';

class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final theme = Theme.of(context);
    final user = ref.watch(sessionControllerProvider).user;
    if (user == null) {
      // Started offline: the profile could not be loaded yet.
      return Scaffold(
        appBar: AppBar(title: Text(l.profileTitle)),
        body: ErrorView(
          error: const ApiException(statusCode: 0, code: 'NO_INTERNET', message: 'Profile not loaded'),
          onRetry: () => ref.read(sessionControllerProvider.notifier).restore(),
        ),
      );
    }
    final active = ref.watch(mySubscriptionsProvider).value?.active;
    final locale = ref.watch(localeControllerProvider);
    return Scaffold(
      appBar: AppBar(title: Text(l.profileTitle)),
      body: RefreshIndicator(
        onRefresh: () => ref.read(sessionControllerProvider.notifier).refreshProfile(),
        child: ListView(
          padding: const EdgeInsets.only(bottom: 32),
          children: [
            Padding(
              padding: const EdgeInsets.all(20),
              child: Row(
                children: [
                  CircleAvatar(
                    radius: 32,
                    backgroundColor: theme.colorScheme.primaryContainer,
                    child: Text(user.fullName.isEmpty ? '?' : user.fullName.characters.first.toUpperCase(), style: theme.textTheme.headlineSmall),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(user.fullName, style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w700)),
                        const SizedBox(height: 4),
                        StatusPill(
                          label: user.isB2B ? l.accountTypeB2B : l.accountTypeB2C,
                          color: user.isB2B ? AppColors.brand : AppColors.muted,
                          icon: user.isB2B ? Icons.business : Icons.person,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            SectionHeader(
              title: l.profilePersonal,
              trailing: TextButton(onPressed: () => context.push('/profile/edit'), child: Text(l.profileEdit)),
            ),
            _VerifiedTile(
              icon: Icons.alternate_email,
              value: user.email,
              verified: user.emailVerifiedAt != null,
              onVerify: () => context.push('/verify/EMAIL'),
            ),
            _VerifiedTile(icon: Icons.phone_outlined, value: user.phone, verified: user.phoneVerifiedAt != null, onVerify: () => context.push('/verify/PHONE')),
            ListTile(
              leading: const Icon(Icons.badge_outlined),
              title: Text(l.profileAccountType),
              trailing: Text(user.isB2B ? l.accountTypeB2B : l.accountTypeB2C),
            ),
            SectionHeader(title: l.profileCompany),
            if (user.company != null) ...[
              ListTile(leading: const Icon(Icons.business), title: Text(user.company!.displayName)),
              ListTile(
                leading: const Icon(Icons.pie_chart_outline),
                title: Text(l.profilePaymentShare),
                trailing: Text(l.allocation(user.companyEmployee?.allocationType)),
              ),
            ] else
              ListTile(
                leading: const Icon(Icons.group_add_outlined),
                title: Text(l.profileJoinCompany),
                subtitle: Text(l.profileJoinCompanyHint),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => _joinCompany(context, ref),
              ),
            SectionHeader(title: l.profileSubscription),
            ListTile(
              leading: const Icon(Icons.card_membership),
              title: Text(active?.planName ?? l.homeNoSubscriptionTitle),
              subtitle: active?.endsAt == null ? null : Text(l.homeValidUntil(Fmt.date(active!.endsAt!))),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => context.go('/plans'),
            ),
            SectionHeader(title: l.profileSecurity),
            ListTile(
              leading: const Icon(Icons.devices_outlined),
              title: Text(l.profileDevices),
              subtitle: Text(l.devicesOnePolicy),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => context.push('/profile/devices'),
            ),
            ListTile(
              leading: const Icon(Icons.shield_outlined),
              title: Text(l.securityTitle),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => context.push('/profile/security'),
            ),
            SectionHeader(title: l.profileLanguage),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: SegmentedButton<String>(
                segments: [
                  ButtonSegment(
                    value: 'az',
                    label: Text(l.languageAz, overflow: TextOverflow.ellipsis),
                  ),
                  ButtonSegment(
                    value: 'en',
                    label: Text(l.languageEn, overflow: TextOverflow.ellipsis),
                  ),
                  ButtonSegment(
                    value: 'ru',
                    label: Text(l.languageRu, overflow: TextOverflow.ellipsis),
                  ),
                ],
                selected: {locale.languageCode},
                onSelectionChanged: (s) => ref.read(localeControllerProvider.notifier).set(Locale(s.first)),
              ),
            ),
            const SizedBox(height: 24),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: OutlinedButton.icon(
                key: const Key('profile.logout'),
                style: OutlinedButton.styleFrom(foregroundColor: theme.colorScheme.error, minimumSize: const Size.fromHeight(52)),
                onPressed: () async {
                  if (await confirmDialog(context, message: l.profileLogoutConfirm, confirmLabel: l.profileLogout, destructive: true)) {
                    await ref.read(sessionControllerProvider.notifier).logout();
                  }
                },
                icon: const Icon(Icons.logout),
                label: Text(l.profileLogout),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _joinCompany(BuildContext context, WidgetRef ref) async {
    final l = context.l10n;
    final code = await showDialog<String>(context: context, builder: (_) => const _InvitationDialog());
    if (code == null || !context.mounted) return;
    try {
      final user = await ref.read(authRepositoryProvider).acceptInvitation(code);
      ref.read(sessionControllerProvider.notifier).updateUser(user);
      if (context.mounted) showInfoSnack(context, l.profileJoined);
    } catch (error) {
      if (context.mounted) showErrorSnack(context, error);
    }
  }
}

class _VerifiedTile extends StatelessWidget {
  const _VerifiedTile({required this.icon, required this.value, required this.verified, required this.onVerify});
  final IconData icon;
  final String value;
  final bool verified;
  final VoidCallback onVerify;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return ListTile(
      leading: Icon(icon),
      title: Text(value),
      subtitle: Text(verified ? l.verified : l.notVerified, style: TextStyle(color: verified ? AppColors.success : AppColors.warning)),
      trailing: verified ? const Icon(Icons.verified, color: AppColors.success) : TextButton(onPressed: onVerify, child: Text(l.commonConfirm)),
    );
  }
}

class _InvitationDialog extends StatefulWidget {
  const _InvitationDialog();

  @override
  State<_InvitationDialog> createState() => _InvitationDialogState();
}

class _InvitationDialogState extends State<_InvitationDialog> {
  final _form = GlobalKey<FormState>();
  final _code = TextEditingController();

  @override
  void dispose() {
    _code.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return AlertDialog(
      title: Text(l.profileJoinCompany),
      content: Form(
        key: _form,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(l.profileJoinCompanyHint),
            const SizedBox(height: 12),
            TextFormField(
              controller: _code,
              maxLength: 10,
              textCapitalization: TextCapitalization.characters,
              decoration: InputDecoration(labelText: l.invitationCodeLabel),
              validator: Validators(l).invitation,
            ),
          ],
        ),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: Text(l.commonCancel)),
        TextButton(
          onPressed: () => _form.currentState!.validate() ? Navigator.pop(context, _code.text.trim().toUpperCase()) : null,
          child: Text(l.commonConfirm),
        ),
      ],
    );
  }
}

/// Edit name, email and phone. Changing email or phone resets its verification.
class EditProfileScreen extends ConsumerStatefulWidget {
  const EditProfileScreen({super.key});

  @override
  ConsumerState<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends ConsumerState<EditProfileScreen> {
  final _form = GlobalKey<FormState>();
  late final UserProfile _user = ref.read(sessionControllerProvider).user!;
  late final _name = TextEditingController(text: _user.fullName);
  late final _email = TextEditingController(text: _user.email);
  late final _phone = TextEditingController(text: _user.phone);
  bool _busy = false;
  String? _error;

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    _phone.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (_busy || !_form.currentState!.validate()) return;
    final name = _name.text.trim();
    final email = _email.text.trim().toLowerCase();
    final phone = Validators.normalizePhone(_phone.text);
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      final user = await ref
          .read(authRepositoryProvider)
          .updateMe(fullName: name == _user.fullName ? null : name, email: email == _user.email ? null : email, phone: phone == _user.phone ? null : phone);
      ref.read(sessionControllerProvider.notifier).updateUser(user);
      if (!mounted) return;
      showInfoSnack(context, context.l10n.profileSaved);
      context.pop();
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
    final emailLocked = _user.company != null;
    return Scaffold(
      appBar: AppBar(title: Text(l.profilePersonal)),
      body: Form(
        key: _form,
        child: FormPage(
          children: [
            if (_error != null)
              Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: Text(_error!, style: TextStyle(color: Theme.of(context).colorScheme.error)),
              ),
            TextFormField(
              controller: _name,
              decoration: InputDecoration(labelText: l.fullNameLabel),
              validator: v.required,
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _email,
              enabled: !emailLocked,
              keyboardType: TextInputType.emailAddress,
              decoration: InputDecoration(labelText: l.emailLabel, helperText: emailLocked ? l.errorEmailLocked : null),
              validator: v.email,
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _phone,
              keyboardType: TextInputType.phone,
              decoration: InputDecoration(labelText: l.phoneLabel, hintText: l.phoneHint),
              validator: v.phone,
            ),
            const SizedBox(height: 12),
            Text(l.profileContactChangeNote, style: Theme.of(context).textTheme.bodySmall),
            const SizedBox(height: 24),
            FilledButton(
              onPressed: _busy ? null : _save,
              child: _busy ? const SizedBox(width: 22, height: 22, child: CircularProgressIndicator(strokeWidth: 2.4)) : Text(l.commonSave),
            ),
          ],
        ),
      ),
    );
  }
}
