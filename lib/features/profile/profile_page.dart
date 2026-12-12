// ignore_for_file: deprecated_member_use

import 'package:flutter/material.dart';

import 'package:glow_up/app/app_language.dart';
import 'package:glow_up/core/storage/local_store.dart';
import 'package:glow_up/core/supabase/supabase_sync_service.dart';
import 'package:glow_up/core/theme/app_theme.dart';
import 'package:glow_up/l10n/app_localizations.dart';
import 'package:glow_up/shared/l10n/content_text.dart';
import 'package:glow_up/shared/utils/reminder_time.dart';
import 'package:glow_up/shared/widgets/info_card.dart';
import 'package:glow_up/shared/widgets/pill.dart';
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
    if (signedInEmail != null && service != null) {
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
            FilledButton(
              onPressed: () => Navigator.pop(context, true),
              child: Text(l10n.profileSignOut),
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
      backgroundColor: AppColors.surface,
      builder: (_) => _EmailAccountSheet(service: service),
    );
  }

  Future<void> _chooseLanguage() async {
    final controller = widget.languageController;
    final selected = await showModalBottomSheet<String>(
      context: context,
      backgroundColor: AppColors.surface,
      builder: (context) {
        final l10n = AppLocalizations.of(context);
        return SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsetsDirectional.fromSTEB(22, 20, 22, 8),
                child: Text(
                  l10n.profileLanguageSheetTitle,
                  style: Theme.of(context).textTheme.titleMedium,
                ),
              ),
              for (final value in const ['system', 'en', 'ar'])
                ListTile(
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
    return ListView(
      padding: const EdgeInsets.all(22),
      children: [
        TopLine(label: l10n.profileTopLine, trailing: '⚙'),
        const SizedBox(height: 22),
        Text(
          l10n.profileTitle,
          style: Theme.of(context).textTheme.headlineMedium,
        ),
        const SizedBox(height: 8),
        Text(
          l10n.profileSubtitle,
          style: const TextStyle(color: AppColors.muted),
        ),
        const SizedBox(height: 20),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(18),
            child: Row(
              children: [
                Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    color: AppColors.accentDeep,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: const Icon(
                    Icons.person_outline,
                    color: AppColors.accent,
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        signedInEmail == null
                            ? l10n.profileLocalTitle
                            : l10n.profileSignedInTitle,
                        style: const TextStyle(fontWeight: FontWeight.w600),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        signedInEmail ?? l10n.profileNoAccount,
                        style: const TextStyle(
                          color: AppColors.muted,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ),
                // chevron_right mirrors automatically in right-to-left layouts.
                const Icon(Icons.chevron_right, color: AppColors.muted),
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),
        _SettingsTile(
          icon: Icons.mail_outline,
          title: signedInEmail == null
              ? l10n.profileSignInEmail
              : l10n.profileSignOut,
          subtitle: signedInEmail == null
              ? l10n.profileSignInSubtitle
              : l10n.profileSignOutSubtitle,
          onTap: _openAccount,
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            const Icon(Icons.cloud_outlined, size: 17, color: AppColors.muted),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                l10n.profileAccountSync,
                style: const TextStyle(color: AppColors.muted, fontSize: 12),
              ),
            ),
            Pill(text: l10n.syncStatusLabel(syncStatus)),
          ],
        ),
        const SizedBox(height: 9),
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
        const SizedBox(height: 9),
        ValueListenableBuilder<String>(
          valueListenable: widget.languageController,
          builder: (context, language, _) => _SettingsTile(
            icon: Icons.translate,
            title: l10n.profileLanguageTitle,
            subtitle: l10n.languageLabel(language),
            onTap: _chooseLanguage,
          ),
        ),
        const SizedBox(height: 9),
        _SettingsTile(
          icon: Icons.photo_library_outlined,
          title: l10n.profilePhotosTitle,
          subtitle: l10n.profilePhotosSubtitle,
          onTap: () => _showPrivacy(context),
        ),
        const SizedBox(height: 12),
        InfoCard(
          icon: Icons.cloud_sync_outlined,
          title: l10n.profileSyncInfoTitle,
          body: l10n.profileSyncInfoBody,
        ),
        const SizedBox(height: 18),
        SectionTitle(l10n.profileAbout),
        const SizedBox(height: 9),
        InfoCard(
          icon: Icons.favorite_border,
          title: l10n.profileSelfCareTitle,
          body: l10n.profileSelfCareBody,
        ),
        const SizedBox(height: 12),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Text(
              l10n.profileDisclaimer,
              style: const TextStyle(
                color: AppColors.muted,
                fontSize: 12,
                height: 1.5,
              ),
            ),
          ),
        ),
        const SizedBox(height: 24),
        Center(
          child: Text(
            l10n.profileFooter,
            textAlign: TextAlign.center,
            style: const TextStyle(color: AppColors.muted, fontSize: 11),
          ),
        ),
      ],
    );
  }
}

class _EmailAccountSheet extends StatefulWidget {
  final SupabaseSyncService? service;
  const _EmailAccountSheet({required this.service});
  @override
  State<_EmailAccountSheet> createState() => _EmailAccountSheetState();
}

class _EmailAccountSheetState extends State<_EmailAccountSheet> {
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
    if (service == null) {
      _showMessage(l10n.accountNotConfigured);
      return;
    }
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
          22,
          24,
          22,
          MediaQuery.of(context).viewInsets.bottom + 26,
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
              const SizedBox(height: 9),
              Text(
                l10n.accountIntro,
                style: const TextStyle(color: AppColors.muted, height: 1.45),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: emailController,
                keyboardType: TextInputType.emailAddress,
                autofillHints: const [AutofillHints.email],
                decoration: InputDecoration(
                  hintText: l10n.accountEmailHint,
                  prefixIcon: const Icon(Icons.mail_outline),
                ),
              ),
              const SizedBox(height: 10),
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
                  prefixIcon: const Icon(Icons.lock_outline),
                ),
              ),
              if (message != null) ...[
                const SizedBox(height: 10),
                Text(
                  message!,
                  style: TextStyle(
                    color: messageIsInfo ? AppColors.accent : AppColors.peach,
                    fontSize: 12,
                    height: 1.4,
                  ),
                ),
              ],
              if (widget.service == null) ...[
                const SizedBox(height: 10),
                Text(
                  l10n.accountLocalModeNote,
                  style: const TextStyle(
                    color: AppColors.muted,
                    fontSize: 11,
                    height: 1.4,
                  ),
                ),
              ],
              const SizedBox(height: 14),
              SizedBox(
                width: double.infinity,
                child: FilledButton(
                  onPressed: submitting || widget.service == null
                      ? null
                      : submit,
                  child: Text(
                    submitting
                        ? l10n.accountPleaseWait
                        : creatingAccount
                        ? l10n.accountCreateButton
                        : l10n.accountSignInButton,
                  ),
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
  final VoidCallback onTap;
  const _SettingsTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });
  @override
  Widget build(BuildContext context) => Material(
    color: AppColors.surface,
    borderRadius: BorderRadius.circular(18),
    child: ListTile(
      onTap: onTap,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      leading: Icon(icon, color: AppColors.accent),
      title: Text(
        title,
        style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
      ),
      subtitle: Text(
        subtitle,
        style: const TextStyle(fontSize: 11, color: AppColors.muted),
      ),
      // chevron_right mirrors automatically in right-to-left layouts.
      trailing: const Icon(
        Icons.chevron_right,
        color: AppColors.muted,
        size: 20,
      ),
    ),
  );
}
