import 'package:material_ui/material_ui.dart';

import 'package:glow_up/app/app_language.dart';
import 'package:glow_up/core/feedback/sound_service.dart';
import 'package:glow_up/core/storage/local_store.dart';
import 'package:glow_up/core/supabase/supabase_sync_service.dart';
import 'package:glow_up/core/theme/app_theme.dart';
import 'package:glow_up/l10n/app_localizations.dart';
import 'package:glow_up/shared/l10n/content_text.dart';
import 'package:glow_up/shared/motion/motion.dart';
import 'package:glow_up/shared/utils/reminder_time.dart';
import 'package:glow_up/shared/widgets/app_card.dart';
import 'package:glow_up/shared/widgets/info_card.dart';
import 'package:glow_up/shared/widgets/pill.dart';
import 'package:glow_up/shared/widgets/primary_button.dart';
import 'package:glow_up/shared/widgets/section_title.dart';
import 'package:glow_up/shared/widgets/top_line.dart';

class ProfilePage extends StatefulWidget {
  final LocalStore store;
  final SupabaseSyncService? syncService;
  final LanguageController languageController;
  const ProfilePage({
    super.key,
    required this.store,
    this.syncService,
    required this.languageController,
  });
  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  /// Stored reminder value, see reminder_time.dart.
  String? reminder;
  String? signedInEmail;
  SyncStatus syncStatus = SyncStatus.localOnly;
  @override
  void initState() {
    super.initState();
    signedInEmail = widget.syncService?.signedInEmail.value;
    syncStatus = widget.syncService?.status.value ?? SyncStatus.localOnly;
    widget.syncService?.signedInEmail.addListener(_accountChanged);
    widget.syncService?.status.addListener(_syncStatusChanged);
    widget.store.loadReminder().then((value) {
      if (mounted) {
        setState(() => reminder = value);
      }
    });
    widget.store.loadSoundsEnabled().then((value) {
      if (mounted) SoundService.instance.enabled.value = value;
    });
  }

  void _setSounds(bool value) {
    AppFeedback.selection();
    SoundService.instance.enabled.value = value;
    widget.store.saveSoundsEnabled(value);
  }

  void _accountChanged() {
    if (mounted) {
      setState(() => signedInEmail = widget.syncService?.signedInEmail.value);
    }
  }

  void _syncStatusChanged() {
    if (mounted) {
      setState(
        () => syncStatus =
            widget.syncService?.status.value ?? SyncStatus.localOnly,
      );
    }
  }

  @override
  void dispose() {
    widget.syncService?.signedInEmail.removeListener(_accountChanged);
    widget.syncService?.status.removeListener(_syncStatusChanged);
    super.dispose();
  }

  String _reminderLabel(BuildContext context, String stored) {
    final time = parseReminder(stored);
    if (time == null) return stored;
    return MaterialLocalizations.of(context).formatTimeOfDay(
      time,
      alwaysUse24HourFormat: MediaQuery.alwaysUse24HourFormatOf(context),
    );
  }

  Future<void> _openAccount() async {
    final l10n = AppLocalizations.of(context);
    final service = widget.syncService;
    // Without a configured account service there is nothing to open; the
    // sign-in tile shows that accounts are not available.
    if (service == null) return;
    if (signedInEmail != null) {
      final signOut = await showDialog<bool>(
        context: context,
        builder: (context) => AlertDialog(
          title: Text(l10n.signOutDialogTitle),
          content: Text(l10n.signOutDialogBody(signedInEmail!)),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: Text(l10n.commonCancel),
            ),
            PrimaryButton(
              onPressed: () => Navigator.pop(context, true),
              label: l10n.profileSignOut,
            ),
          ],
        ),
      );
      if (signOut == true) {
        try {
          await service.signOut();
        } catch (error) {
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text(l10n.signOutFailed('$error'))),
            );
          }
        }
      }
      return;
    }
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (_) => EmailAccountSheet(service: service),
    );
  }

  Future<void> _chooseLanguage() async {
    final controller = widget.languageController;
    final selected = await showModalBottomSheet<String>(
      context: context,
      builder: (context) {
        final l10n = AppLocalizations.of(context);
        return SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsetsDirectional.fromSTEB(
                  AppSpace.lg,
                  0,
                  AppSpace.lg,
                  AppSpace.xs,
                ),
                child: Text(
                  l10n.profileLanguageSheetTitle,
                  style: Theme.of(context).textTheme.titleMedium,
                ),
              ),
              for (final value in const ['system', 'en', 'ar'])
                ListTile(
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: AppSpace.lg,
                  ),
                  title: Text(l10n.languageLabel(value)),
                  trailing: controller.value == value
                      ? const Icon(Icons.check, color: AppColors.accent)
                      : null,
                  onTap: () => Navigator.pop(context, value),
                ),
            ],
          ),
        );
      },
    );
    if (selected != null) await controller.setLanguage(selected);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final textTheme = Theme.of(context).textTheme;
    const accountTone = CardTone.lavender;
    final accountsAvailable = widget.syncService != null;
    return ListView(
      padding: const EdgeInsetsDirectional.fromSTEB(
        AppSpace.page,
        AppSpace.page,
        AppSpace.page,
        AppSpace.pageBottom,
      ),
      children: staggered(context, [
        TopLine(label: l10n.profileTopLine, icon: Icons.settings_outlined),
        const SizedBox(height: AppSpace.page),
        Text(l10n.profileTitle, style: textTheme.headlineMedium),
        const SizedBox(height: AppSpace.xs),
        Text(
          l10n.profileSubtitle,
          style: textTheme.bodyMedium?.copyWith(color: AppColors.muted),
        ),
        const SizedBox(height: AppSpace.lg),
        AppCard(
          tone: accountTone,
          onTap: accountsAvailable ? _openAccount : null,
          child: Row(
            children: [
              const IconBadge(icon: Icons.person_outline, size: 52),
              const SizedBox(width: AppSpace.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      signedInEmail == null
                          ? l10n.profileLocalTitle
                          : l10n.profileSignedInTitle,
                      style: const TextStyle(
                        fontWeight: FontWeight.w600,
                        fontSize: 16,
                      ),
                    ),
                    const SizedBox(height: AppSpace.xxs),
                    Text(
                      signedInEmail ?? l10n.profileNoAccount,
                      style: TextStyle(
                        color: accountTone.foregroundMuted,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
              // chevron_right mirrors automatically in right-to-left layouts.
              if (accountsAvailable) const Icon(Icons.chevron_right),
            ],
          ),
        ),
        const SizedBox(height: AppSpace.sm),
        _SettingsTile(
          icon: Icons.mail_outline,
          title: signedInEmail == null
              ? l10n.profileSignInEmail
              : l10n.profileSignOut,
          subtitle: !accountsAvailable
              ? l10n.profileAccountsUnavailable
              : signedInEmail == null
              ? l10n.profileSignInSubtitle
              : l10n.profileSignOutSubtitle,
          enabled: accountsAvailable,
          onTap: _openAccount,
        ),
        const SizedBox(height: AppSpace.sm),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppSpace.xs),
          child: Row(
            children: [
              const Icon(
                Icons.cloud_outlined,
                size: 18,
                color: AppColors.muted,
              ),
              const SizedBox(width: AppSpace.xs),
              Expanded(
                child: Text(
                  l10n.profileAccountSync,
                  style: textTheme.bodySmall,
                ),
              ),
              const SizedBox(width: AppSpace.xs),
              Pill(text: l10n.syncStatusLabel(syncStatus)),
            ],
          ),
        ),
        const SizedBox(height: AppSpace.sm),
        _SettingsTile(
          icon: Icons.notifications_none,
          title: l10n.profileReminderTitle,
          subtitle: reminder == null
              ? l10n.profileReminderEmpty
              : l10n.profileReminderValue(_reminderLabel(context, reminder!)),
          onTap: () async {
            final time = await showTimePicker(
              context: context,
              initialTime: const TimeOfDay(hour: 8, minute: 0),
            );
            if (time != null && context.mounted) {
              final stored = reminderStorageValue(
                time,
                use24Hour: MediaQuery.alwaysUse24HourFormatOf(context),
              );
              await widget.store.saveReminder(stored);
              widget.syncService?.requestSync();
              if (mounted) setState(() => reminder = stored);
            }
          },
        ),
        const SizedBox(height: AppSpace.xs),
        ValueListenableBuilder<String>(
          valueListenable: widget.languageController,
          builder: (context, language, _) => _SettingsTile(
            icon: Icons.translate,
            title: l10n.profileLanguageTitle,
            subtitle: l10n.languageLabel(language),
            onTap: _chooseLanguage,
          ),
        ),
        const SizedBox(height: AppSpace.xs),
        ValueListenableBuilder<bool>(
          valueListenable: SoundService.instance.enabled,
          builder: (context, on, _) => MergeSemantics(
            child: _SettingsTile(
              icon: on ? Icons.volume_up_outlined : Icons.volume_off_outlined,
              title: l10n.profileSoundsTitle,
              subtitle: l10n.profileSoundsSubtitle,
              onTap: () => _setSounds(!on),
              trailing: Switch(value: on, onChanged: _setSounds),
            ),
          ),
        ),
        const SizedBox(height: AppSpace.xs),
        _SettingsTile(
          icon: Icons.photo_library_outlined,
          title: l10n.profilePhotosTitle,
          subtitle: l10n.profilePhotosSubtitle,
          onTap: () => _showPrivacy(context),
        ),
        const SizedBox(height: AppSpace.sm),
        InfoCard(
          icon: Icons.cloud_sync_outlined,
          title: l10n.profileSyncInfoTitle,
          body: l10n.profileSyncInfoBody,
        ),
        const SizedBox(height: AppSpace.lg),
        SectionTitle(l10n.profileAbout),
        const SizedBox(height: AppSpace.sm),
        InfoCard(
          icon: Icons.favorite_border,
          title: l10n.profileSelfCareTitle,
          body: l10n.profileSelfCareBody,
        ),
        const SizedBox(height: AppSpace.sm),
        AppCard(
          padding: const EdgeInsets.all(AppSpace.md),
          child: Text(
            l10n.profileDisclaimer,
            style: textTheme.bodySmall?.copyWith(height: 1.5),
          ),
        ),
        const SizedBox(height: AppSpace.lg),
        Center(
          child: Text(
            l10n.profileFooter,
            textAlign: TextAlign.center,
            style: textTheme.bodySmall,
          ),
        ),
      ]),
    );
  }
}

/// Email sign-in and account creation, shown only when accounts are
/// configured.
class EmailAccountSheet extends StatefulWidget {
  final SupabaseSyncService? service;
  const EmailAccountSheet({super.key, required this.service});
  @override
  State<EmailAccountSheet> createState() => _EmailAccountSheetState();
}

class _EmailAccountSheetState extends State<EmailAccountSheet> {
  final emailController = TextEditingController();
  final passwordController = TextEditingController();
  bool creatingAccount = false;
  bool submitting = false;
  String? message;

  /// True when [message] is a confirmation rather than an error.
  bool messageIsInfo = false;
  @override
  void dispose() {
    emailController.dispose();
    passwordController.dispose();
    super.dispose();
  }

  void _showMessage(String text, {bool info = false}) => setState(() {
    message = text;
    messageIsInfo = info;
  });

  Future<void> submit() async {
    final l10n = AppLocalizations.of(context);
    final email = emailController.text.trim();
    final password = passwordController.text;
    if (!email.contains('@') || !email.contains('.')) {
      _showMessage(l10n.accountInvalidEmail);
      return;
    }
    if (password.length < 6) {
      _showMessage(l10n.accountShortPassword);
      return;
    }
    final service = widget.service;
    if (service == null) return;
    setState(() {
      submitting = true;
      message = null;
      messageIsInfo = false;
    });
    try {
      if (creatingAccount) {
        final response = await service.signUp(email, password);
        if (!mounted) return;
        if (response.session == null) {
          setState(() {
            submitting = false;
            message = l10n.accountConfirmEmail;
            messageIsInfo = true;
          });
          return;
        }
      } else {
        await service.signIn(email, password);
      }
      if (mounted) Navigator.pop(context);
    } catch (error) {
      if (mounted) {
        setState(() {
          submitting = false;
          message = error.toString();
          messageIsInfo = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return SafeArea(
      child: Padding(
        padding: EdgeInsetsDirectional.fromSTEB(
          AppSpace.lg,
          0,
          AppSpace.lg,
          MediaQuery.viewInsetsOf(context).bottom + AppSpace.lg,
        ),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                creatingAccount
                    ? l10n.accountCreateTitle
                    : l10n.profileSignInEmail,
                style: Theme.of(context).textTheme.headlineSmall,
              ),
              const SizedBox(height: AppSpace.xs),
              Text(
                l10n.accountIntro,
                style: const TextStyle(color: AppColors.muted, height: 1.45),
              ),
              const SizedBox(height: AppSpace.md),
              TextField(
                controller: emailController,
                keyboardType: TextInputType.emailAddress,
                autofillHints: const [AutofillHints.email],
                decoration: InputDecoration(
                  hintText: l10n.accountEmailHint,
                  hintMaxLines: 2,
                  prefixIcon: const Icon(Icons.mail_outline),
                ),
              ),
              const SizedBox(height: AppSpace.sm),
              TextField(
                controller: passwordController,
                obscureText: true,
                autofillHints: [
                  creatingAccount
                      ? AutofillHints.newPassword
                      : AutofillHints.password,
                ],
                decoration: InputDecoration(
                  hintText: l10n.accountPasswordHint,
                  hintMaxLines: 2,
                  prefixIcon: const Icon(Icons.lock_outline),
                ),
              ),
              if (message != null) ...[
                const SizedBox(height: AppSpace.sm),
                Text(
                  message!,
                  style: TextStyle(
                    color: messageIsInfo ? AppColors.accent : AppColors.peach,
                    fontSize: 12,
                    height: 1.4,
                  ),
                ),
              ],
              const SizedBox(height: AppSpace.md),
              SizedBox(
                width: double.infinity,
                child: PrimaryButton(
                  onPressed: submitting || widget.service == null
                      ? null
                      : submit,
                  label: submitting
                      ? l10n.accountPleaseWait
                      : creatingAccount
                      ? l10n.accountCreateButton
                      : l10n.accountSignInButton,
                ),
              ),
              TextButton(
                onPressed: submitting
                    ? null
                    : () => setState(() {
                        creatingAccount = !creatingAccount;
                        message = null;
                        messageIsInfo = false;
                      }),
                child: Text(
                  creatingAccount
                      ? l10n.accountSwitchToSignIn
                      : l10n.accountSwitchToCreate,
                ),
              ),
              Text(
                l10n.accountFooter,
                style: const TextStyle(
                  color: AppColors.muted,
                  fontSize: 11,
                  height: 1.4,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

void _showPrivacy(BuildContext context) {
  final l10n = AppLocalizations.of(context);
  showDialog<void>(
    context: context,
    builder: (context) => AlertDialog(
      title: Text(l10n.privacyDialogTitle),
      content: Text(l10n.privacyDialogBody),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(l10n.privacyDialogOk),
        ),
      ],
    ),
  );
}

class _SettingsTile extends StatelessWidget {
  final IconData icon;
  final String title, subtitle;
  final VoidCallback? onTap;

  /// Shown instead of the chevron, for example a switch.
  final Widget? trailing;

  /// A disabled tile is dimmed, has no chevron and cannot be tapped.
  final bool enabled;
  const _SettingsTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    this.onTap,
    this.trailing,
    this.enabled = true,
  });
  @override
  Widget build(BuildContext context) => Material(
    color: AppColors.surface,
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(AppRadius.tile),
    ),
    clipBehavior: Clip.antiAlias,
    child: ListTile(
      enabled: enabled,
      onTap: enabled ? onTap : null,
      contentPadding: const EdgeInsetsDirectional.fromSTEB(
        AppSpace.sm,
        AppSpace.xxs,
        AppSpace.md,
        AppSpace.xxs,
      ),
      leading: Opacity(
        opacity: enabled ? 1 : .55,
        child: IconBadge(icon: icon, size: 40),
      ),
      title: Text(
        title,
        style: TextStyle(
          fontSize: 14,
          fontWeight: FontWeight.w600,
          color: enabled ? AppColors.text : AppColors.muted,
        ),
      ),
      subtitle: Text(
        subtitle,
        style: const TextStyle(fontSize: 12, color: AppColors.muted),
      ),
      // chevron_right mirrors automatically in right-to-left layouts.
      trailing:
          trailing ??
          (enabled
              ? const Icon(
                  Icons.chevron_right,
                  color: AppColors.muted,
                  size: 20,
                )
              : null),
    ),
  );
}
