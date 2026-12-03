import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:restart_tagxi/app/localization.dart';
import 'package:restart_tagxi/common/custom_header.dart';
import 'package:restart_tagxi/features/auth/presentation/pages/login_page.dart';
import '../../../../../../common/common.dart';
import '../../../../../../core/utils/custom_dialoges.dart';
import '../../../../../../core/utils/custom_loader.dart';
import '../../../../../../core/utils/delete_account_flow.dart';
import '../../../../../../l10n/app_localizations.dart';
import '../../../../application/acc_bloc.dart';
import 'delete_account.dart';
import 'map_settings.dart';

/// Light / dark palette (same as the Account & Help screens).
class _SetColors {
  final bool dark;
  const _SetColors(this.dark);

  Color get bg => dark ? const Color(0xFF0F1115) : const Color(0xFFF5F7FB);
  Color get card => dark ? const Color(0xFF1A1D23) : Colors.white;
  Color get border => dark ? const Color(0xFF2E333C) : const Color(0xFFE5E7EB);
  Color get text => dark ? const Color(0xFFF3F4F6) : const Color(0xFF111827);
  Color get muted => dark ? const Color(0xFF9CA3AF) : const Color(0xFF6B7280);
  Color get hint => dark ? const Color(0xFF6B7280) : const Color(0xFF9CA3AF);
  static const danger = Color(0xFFE53935);
}

class SettingsPage extends StatelessWidget {
  static const String routeName = '/settingsPage';
  final SettingsPageArguments args;
  const SettingsPage({super.key, required this.args});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => AccBloc()
        ..add(AccGetDirectionEvent())
        ..add(GetAppVersionEvent()),
      child: BlocListener<AccBloc, AccState>(
        listener: (context, state) async {
          if (state is LogoutLoadingState ||
              state is DeleteAccountLoadingState) {
            CustomLoader.loader(context);
          } else if (state is DeleteAccountFailureState) {
            CustomLoader.dismiss(context);
          } else if (state is LogoutSuccess || state is LogoutFailureState) {
            CustomLoader.dismiss(context);
            await AppSharedPreference.setLoginStatus(false);
            await AppSharedPreference.setToken('');
            if (context.mounted) {
              Navigator.pushNamedAndRemoveUntil(
                  context, LoginPage.routeName, (route) => false);
            } else if (navigatorKey.currentState != null) {
              navigatorKey.currentState!.pushNamedAndRemoveUntil(
                  LoginPage.routeName, (route) => false);
            }
          } else if (state is DeleteAccountSuccess) {
            CustomLoader.dismiss(context);
            Navigator.pushNamed(context, DeleteAccount.routeName);
            await AppSharedPreference.setLoginStatus(false);
            await AppSharedPreference.setToken('');
          }
        },
        child: BlocBuilder<AccBloc, AccState>(builder: (context, state) {
          final accBloc = context.read<AccBloc>();
          final t = AppLocalizations.of(context)!;
          final c = _SetColors(Theme.of(context).brightness == Brightness.dark);
          return Directionality(
            textDirection: accBloc.textDirection == 'rtl'
                ? TextDirection.rtl
                : TextDirection.ltr,
            child: Scaffold(
              backgroundColor: c.bg,
              body: Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: CustomHeader(
                      title: t.settings,
                      automaticallyImplyLeading: true,
                      titleFontSize: 18,
                    ),
                  ),
                  Expanded(
                    child: ListView(
                      padding: const EdgeInsets.only(top: 16, bottom: 24),
                      children: [
                        _group(context, c, t.preferences, [
                          _themeItem(context, c),
                          // If you comment this, also change in HomeBloc
                          // GetUserDetails change MapType
                          if (args.userData.enableMapAppearanceChange == '1')
                            _item(
                              c,
                              icon: Icons.map_outlined,
                              color: const Color(0xFF16A34A),
                              label: t.mapAppearance,
                              onTap: () => Navigator.pushNamed(
                                  context, MapSettingsPage.routeName),
                            ),
                        ]),
                        const SizedBox(height: 8),
                        _logoutButton(context, c),
                        const SizedBox(height: 28),
                        // Destructive action: small, at the very bottom,
                        // behind a two-step confirmation.
                        Center(
                          child: TextButton.icon(
                            onPressed: () => _confirmDelete(context),
                            style: TextButton.styleFrom(
                                foregroundColor: _SetColors.danger),
                            icon: const Icon(Icons.delete_outline_rounded,
                                size: 18),
                            label: Text(t.deleteAccount,
                                style: const TextStyle(
                                    fontSize: 14, fontWeight: FontWeight.w600)),
                          ),
                        ),
                      ],
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.only(bottom: 20, top: 4),
                    child: Text(
                      'V ${accBloc.appVersion}',
                      style: TextStyle(fontSize: 12, color: c.hint),
                    ),
                  ),
                ],
              ),
            ),
          );
        }),
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // UI pieces
  // ---------------------------------------------------------------------------

  Widget _group(
      BuildContext context, _SetColors c, String title, List<Widget> items) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(left: 4, bottom: 8),
            child: Text(
              title.toUpperCase(),
              style: TextStyle(
                fontSize: 13,
                letterSpacing: 0.6,
                fontWeight: FontWeight.w700,
                color: c.dark ? c.muted : Theme.of(context).primaryColor,
              ),
            ),
          ),
          Container(
            clipBehavior: Clip.antiAlias,
            decoration: BoxDecoration(
              color: c.card,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: c.border),
            ),
            child: Column(
              children: [
                for (var i = 0; i < items.length; i++) ...[
                  items[i],
                  if (i != items.length - 1)
                    Divider(height: 1, indent: 76, color: c.border),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _item(
    _SetColors c, {
    required IconData icon,
    required Color color,
    required String label,
    required VoidCallback onTap,
    Widget? trailing,
  }) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
          child: Row(
            children: [
              Container(
                width: 46,
                height: 46,
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(icon, color: color, size: 26),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Text(label,
                    style: TextStyle(
                        fontSize: 16.5,
                        fontWeight: FontWeight.w600,
                        color: c.text)),
              ),
              trailing ?? Icon(Icons.chevron_right_rounded, color: c.muted),
            ],
          ),
        ),
      ),
    );
  }

  /// Dark / light theme switch (same mechanism as before: LocalizationBloc
  /// applies and persists it).
  Widget _themeItem(BuildContext context, _SetColors c) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    Future<void> toggle(bool value) async {
      context.read<AccBloc>().isDarkTheme = value;
      final locale = await AppSharedPreference.getSelectedLanguageCode();
      if (!context.mounted) return;
      context
          .read<LocalizationBloc>()
          .add(LocalizationInitialEvent(isDark: value, locale: Locale(locale)));
    }

    return _item(
      c,
      icon: isDark ? Icons.dark_mode_outlined : Icons.light_mode_outlined,
      color: const Color(0xFF6366F1),
      label: AppLocalizations.of(context)!.theme,
      onTap: () => toggle(!isDark),
      trailing: Switch(
        value: isDark,
        activeThumbColor: Colors.white,
        activeTrackColor: Theme.of(context).primaryColor,
        materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
        onChanged: toggle,
      ),
    );
  }

  Widget _logoutButton(BuildContext context, _SetColors c) {
    final t = AppLocalizations.of(context)!;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: OutlinedButton(
        style: OutlinedButton.styleFrom(
          backgroundColor: c.card,
          side: BorderSide(
              color: _SetColors.danger.withValues(alpha: 0.5), width: 1.4),
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
          padding: const EdgeInsets.symmetric(vertical: 16),
        ),
        onPressed: () => _confirmLogout(context),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.logout_rounded,
                color: _SetColors.danger, size: 24),
            const SizedBox(width: 10),
            Text(t.logout,
                style: const TextStyle(
                    color: _SetColors.danger,
                    fontWeight: FontWeight.bold,
                    fontSize: 17)),
          ],
        ),
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // Actions
  // ---------------------------------------------------------------------------

  void _confirmLogout(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    showDialog(
      context: context,
      barrierColor: Theme.of(context).shadowColor,
      builder: (BuildContext dialogCtx) {
        return BlocProvider.value(
          value: BlocProvider.of<AccBloc>(context),
          child: CustomDoubleButtonDialoge(
            title: t.comeBackSoon,
            content: t.logoutText,
            noBtnName: t.no,
            yesBtnName: t.yes,
            yesBtnColor: Theme.of(context).colorScheme.error,
            noBtnTextColor: Theme.of(context).primaryColor,
            yesBtnFunc: () {
              Navigator.pop(dialogCtx);
              context.read<AccBloc>().add(LogoutEvent());
            },
          ),
        );
      },
    );
  }

  /// Two-step confirmation: warning -> type "DELETE" -> delete.
  Future<void> _confirmDelete(BuildContext context) async {
    final confirmed = await confirmDeleteAccount(context);
    if (!confirmed || !context.mounted) return;
    context.read<AccBloc>().add(DeleteAccountEvent());
  }
}
