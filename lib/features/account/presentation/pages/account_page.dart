import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:restart_tagxi/features/account/presentation/pages/help/help.dart';
import 'package:restart_tagxi/features/account/presentation/pages/outstation/page/outstation_page.dart';
import 'package:restart_tagxi/features/account/presentation/pages/profile/page/profile_info_page.dart';
import 'package:restart_tagxi/features/language/presentation/page/choose_language_page.dart';
import '../../../../common/common.dart';
import '../../../../core/utils/custom_loader.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../auth/presentation/pages/login_page.dart';
import '../../../home/domain/models/user_details_model.dart';
import '../../application/acc_bloc.dart';
import 'fav_location/page/fav_location.dart';
import 'history/page/history_page.dart';
import 'notification/page/notification_page.dart';
import 'refferal/page/referral_page.dart';
import 'settings/page/faq_page.dart';
import 'settings/page/settings_page.dart';
import 'settings/page/terms_privacy_policy_view_page.dart';
import 'sos/page/sos_page.dart';
import 'wallet/page/wallet_page.dart';

/// Light / dark palette for the account screen (matches the driver & owner
/// account screens in the partner app).
class _AccColors {
  final bool dark;
  const _AccColors(this.dark);

  Color get bg => dark ? const Color(0xFF0F1115) : const Color(0xFFF5F7FB);
  Color get card => dark ? const Color(0xFF1A1D23) : Colors.white;
  Color get border => dark ? const Color(0xFF2E333C) : const Color(0xFFE5E7EB);
  Color get navy => dark ? const Color(0xFF1F2633) : const Color(0xFF2C3545);
  Color get text => dark ? const Color(0xFFF3F4F6) : const Color(0xFF111827);
  Color get muted => dark ? const Color(0xFF9CA3AF) : const Color(0xFF6B7280);
  Color get hint => dark ? const Color(0xFF6B7280) : const Color(0xFF9CA3AF);
  static const danger = Color(0xFFE53935);
}

class AccountPage extends StatelessWidget {
  static const String routeName = '/accountPage';
  final AccountPageArguments arg;

  const AccountPage({super.key, required this.arg});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => AccBloc()
        ..add(AccGetDirectionEvent())
        ..add(UserDataInitEvent(userDetails: arg.userData)),
      child: BlocListener<AccBloc, AccState>(
        listener: (context, state) async {
          if (state is LogoutLoadingState) {
            CustomLoader.loader(context);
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
          }
        },
        child: BlocBuilder<AccBloc, AccState>(builder: (context, state) {
          final accBloc = context.read<AccBloc>();
          if (accBloc.userData == null) {
            return const Scaffold(body: Loader());
          }
          final c = _AccColors(Theme.of(context).brightness == Brightness.dark);
          return Directionality(
            textDirection: accBloc.textDirection == 'rtl'
                ? TextDirection.rtl
                : TextDirection.ltr,
            child: PopScope(
              canPop: false,
              onPopInvokedWithResult: (didPop, result) {
                if (didPop) return;
                Navigator.pop(context, accBloc.userData);
              },
              child: Scaffold(
                backgroundColor: c.bg,
                body: SafeArea(
                  child: ListView(
                    padding: EdgeInsets.zero,
                    children: [
                      _header(context, c),
                      _quickActions(context, c),
                      ..._sections(context, c),
                      _logoutButton(context),
                      Center(
                        child: Text(
                          "${AppLocalizations.of(context)!.appVersion} ${accBloc.appVersion}",
                          style: TextStyle(color: c.hint, fontSize: 12),
                        ),
                      ),
                      const SizedBox(height: 28),
                    ],
                  ),
                ),
              ),
            ),
          );
        }),
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // Header
  // ---------------------------------------------------------------------------

  Widget _header(BuildContext context, _AccColors c) {
    final t = AppLocalizations.of(context)!;
    final accBloc = context.read<AccBloc>();
    final user = accBloc.userData!;
    final contact = user.email.isNotEmpty ? user.email : user.mobile;
    final showMobileToo = user.email.isNotEmpty && user.mobile.isNotEmpty;

    final primary = Theme.of(context).primaryColor;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(8, 8, 8, 26),
      decoration: BoxDecoration(
        // Follows the app's primary theme colour.
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [primary, Color.lerp(primary, Colors.black, 0.25)!],
        ),
        borderRadius: const BorderRadius.vertical(bottom: Radius.circular(28)),
      ),
      child: Column(
        children: [
          Row(
            children: [
              IconButton(
                onPressed: () => Navigator.pop(context, accBloc.userData),
                icon: const Icon(Icons.arrow_back_rounded, color: Colors.white),
              ),
              const Spacer(),
              TextButton.icon(
                onPressed: () =>
                    Navigator.pushNamed(context, HelpPage.routeName),
                style: TextButton.styleFrom(
                  foregroundColor: Colors.white,
                  backgroundColor: Colors.white.withValues(alpha: 0.12),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(20)),
                  padding:
                      const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                ),
                icon: const Icon(Icons.help_outline_rounded, size: 18),
                label: Text(t.help,
                    style: const TextStyle(fontWeight: FontWeight.w600)),
              ),
              const SizedBox(width: 8),
            ],
          ),
          InkWell(
            customBorder: const CircleBorder(),
            onTap: () => _openProfile(context),
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                Container(
                  padding: const EdgeInsets.all(3),
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(
                        color: Colors.white.withValues(alpha: 0.35), width: 2),
                  ),
                  child: _avatar(context, user.profilePicture, user.name, 84),
                ),
                Positioned(
                  right: 0,
                  bottom: 0,
                  child: Container(
                    padding: const EdgeInsets.all(6),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      shape: BoxShape.circle,
                      border: Border.all(color: primary, width: 2),
                    ),
                    child: Icon(Icons.edit_rounded, size: 14, color: primary),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Text(
              user.name,
              textAlign: TextAlign.center,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: Colors.white),
            ),
          ),
          const SizedBox(height: 4),
          Text(contact,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                  fontSize: 16,
                  color: Colors.white.withValues(alpha: 0.9),
                  fontWeight: FontWeight.w500)),
          if (showMobileToo) ...[
            const SizedBox(height: 2),
            Text(user.mobile,
                style: TextStyle(
                    fontSize: 14.5,
                    color: Colors.white.withValues(alpha: 0.8))),
          ],
          const SizedBox(height: 16),
          ElevatedButton.icon(
            onPressed: () => _openProfile(context),
            icon: const Icon(Icons.edit_outlined, size: 20),
            label: Text(t.editProfileDetails),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.white,
              foregroundColor: primary,
              elevation: 0,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(24)),
              padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 12),
              textStyle:
                  const TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
            ),
          ),
        ],
      ),
    );
  }

  Widget _avatar(BuildContext context, String url, String name, double size) {
    final primary = Theme.of(context).primaryColor;
    final initial = name.trim().isNotEmpty ? name.trim()[0].toUpperCase() : '?';
    final fallback = Text(initial,
        style: TextStyle(
            fontSize: size * 0.42,
            fontWeight: FontWeight.bold,
            color: primary));
    return Container(
      width: size,
      height: size,
      decoration:
          const BoxDecoration(color: Color(0xFFEBF2FF), shape: BoxShape.circle),
      alignment: Alignment.center,
      clipBehavior: Clip.antiAlias,
      child: url.startsWith('http')
          ? Image.network(url,
              width: size,
              height: size,
              fit: BoxFit.cover,
              errorBuilder: (_, __, ___) => fallback)
          : fallback,
    );
  }

  // ---------------------------------------------------------------------------
  // Quick actions
  // ---------------------------------------------------------------------------

  Widget _quickActions(BuildContext context, _AccColors c) {
    final t = AppLocalizations.of(context)!;
    final accBloc = context.read<AccBloc>();
    final user = accBloc.userData!;
    final showWallet = user.showWalletFeatureOnMobileApp == '1';

    String walletValue() {
      final w = accBloc.walletResponse;
      if (w == null) return '';
      final bal = double.tryParse(w.walletBalance) ?? 0;
      return '${w.currencySymbol}${bal.toStringAsFixed(0)}';
    }

    final tiles = <Widget>[
      _quickTile(c, Icons.history_rounded, t.history, const Color(0xFF6366F1),
          () => _openHistory(context)),
      if (showWallet)
        _quickTile(
          c,
          Icons.account_balance_wallet_outlined,
          t.wallet,
          Theme.of(context).primaryColor,
          () => _openWallet(context),
          value: walletValue(),
        ),
      _quickTile(c, Icons.favorite_border_rounded, t.favoriteLocation,
          const Color(0xFFEC4899), () => _openFavourites(context)),
      // Refer & Earn lives in the menu list; it only takes the 3rd quick
      // slot when the wallet feature is turned off.
      if (!showWallet)
        _quickTile(c, Icons.card_giftcard_rounded, t.referEarn,
            const Color(0xFF16A34A), () => _openReferral(context)),
    ];

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 20),
      child: IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (var i = 0; i < tiles.length; i++) ...[
              Expanded(child: tiles[i]),
              if (i != tiles.length - 1) const SizedBox(width: 10),
            ],
          ],
        ),
      ),
    );
  }

  Widget _quickTile(_AccColors c, IconData icon, String label, Color color,
      VoidCallback onTap,
      {String? value}) {
    return Material(
      color: c.card,
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 6),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: c.border),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.14),
                  shape: BoxShape.circle,
                ),
                child: Icon(icon, color: color, size: 30),
              ),
              const SizedBox(height: 10),
              _tileLabel(
                  label,
                  TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      color: c.text)),
              if (value != null && value.isNotEmpty) ...[
                const SizedBox(height: 2),
                Text(value,
                    style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                        color: color)),
              ],
            ],
          ),
        ),
      ),
    );
  }

  /// Tile label that never breaks a word in the middle: a single word shrinks
  /// to fit on one line, multi-word labels wrap between words (max 2 lines).
  Widget _tileLabel(String label, TextStyle style) {
    if (!label.trim().contains(' ')) {
      return FittedBox(
        fit: BoxFit.scaleDown,
        child: Text(label, maxLines: 1, style: style),
      );
    }
    return Text(
      label,
      textAlign: TextAlign.center,
      maxLines: 2,
      overflow: TextOverflow.ellipsis,
      style: style,
    );
  }

  // ---------------------------------------------------------------------------
  // Grouped menu
  // ---------------------------------------------------------------------------

  List<Widget> _sections(BuildContext context, _AccColors c) {
    final t = AppLocalizations.of(context)!;
    final accBloc = context.read<AccBloc>();
    final user = accBloc.userData!;

    return [
      // Refer & Earn (shown here when it isn't one of the quick tiles).
      if (user.showWalletFeatureOnMobileApp == '1')
        _group(context, c, t.benefits, [
          _item(c,
              icon: Icons.card_giftcard_rounded,
              color: const Color(0xFF16A34A),
              label: t.referEarn,
              badge: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: const Color(0xFF16A34A).withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(t.invite,
                    style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF16A34A))),
              ),
              onTap: () => _openReferral(context)),
        ]),
      _group(context, c, t.general, [
        _item(c,
            icon: Icons.notifications_none_rounded,
            color: const Color(0xFFF97316),
            label: t.notifications,
            onTap: () =>
                Navigator.pushNamed(context, NotificationPage.routeName)),
        if (user.showOutstationRideFeature == '1')
          _item(c,
              icon: Icons.local_taxi_outlined,
              color: const Color(0xFF0EA5E9),
              label: t.outStation,
              badge: Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: const Color(0xFFF59E0B).withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(t.newText,
                    style: const TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFFB45309))),
              ),
              onTap: () => Navigator.pushNamed(
                  context, OutstationHistoryPage.routeName,
                  arguments:
                      OutstationHistoryPageArguments(isFromBooking: false))),
        _item(c,
            icon: Icons.sos_rounded,
            color: _AccColors.danger,
            label: t.sos,
            onTap: () => Navigator.pushNamed(context, SosPage.routeName,
                arguments: SOSPageArguments(sosData: user.sos.data))),
        _item(c,
            icon: Icons.support_agent_rounded,
            color: const Color(0xFF8B5CF6),
            label: t.help,
            onTap: () => Navigator.pushNamed(context, HelpPage.routeName)),
      ]),
      _group(context, c, t.preferences, [
        _item(c,
            icon: Icons.language_rounded,
            color: Theme.of(context).primaryColor,
            label: t.changeLanguage, onTap: () {
          Navigator.pushNamed(
            context,
            ChooseLanguagePage.routeName,
            arguments: ChooseLanguageArguments(isInitialLanguageChange: false),
          ).then((value) {
            if (context.mounted) {
              context.read<AccBloc>().add(AccGetDirectionEvent());
            }
          });
        }),
        _item(c,
            icon: Icons.settings_outlined,
            color: c.muted,
            label: t.settings,
            onTap: () => Navigator.pushNamed(context, SettingsPage.routeName,
                arguments: SettingsPageArguments(userData: user))),
      ]),
      _group(context, c, t.others, [
        _item(c,
            icon: Icons.quiz_outlined,
            color: const Color(0xFF14B8A6),
            label: t.faq,
            onTap: () => Navigator.pushNamed(context, FaqPage.routeName)),
        _item(c,
            icon: Icons.privacy_tip_outlined,
            color: const Color(0xFF64748B),
            label: t.privacyPolicyUpper,
            onTap: () => Navigator.pushNamed(
                context, TermsPrivacyPolicyViewPage.routeName,
                arguments:
                    TermsAndPrivacyPolicyArguments(isPrivacyPolicy: true))),
        _item(c,
            icon: Icons.description_outlined,
            color: const Color(0xFF64748B),
            label: t.termsUpper,
            onTap: () => Navigator.pushNamed(
                context, TermsPrivacyPolicyViewPage.routeName,
                arguments:
                    TermsAndPrivacyPolicyArguments(isPrivacyPolicy: false))),
      ]),
    ];
  }

  Widget _group(
      BuildContext context, _AccColors c, String title, List<Widget> items) {
    if (items.isEmpty) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (title.isNotEmpty)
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
    _AccColors c, {
    required IconData icon,
    required Color color,
    required String label,
    required VoidCallback onTap,
    Widget? badge,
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
              if (badge != null) ...[badge, const SizedBox(width: 4)],
              Icon(Icons.chevron_right_rounded, color: c.muted),
            ],
          ),
        ),
      ),
    );
  }

  Widget _logoutButton(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    return Padding(
      padding: const EdgeInsets.fromLTRB(40, 8, 40, 20),
      child: OutlinedButton(
        style: OutlinedButton.styleFrom(
          side: const BorderSide(color: Color(0xFFFCA5A5), width: 1.2),
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
          padding: const EdgeInsets.symmetric(vertical: 14),
        ),
        onPressed: () => _confirmLogout(context),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(t.logout,
                style: const TextStyle(
                    color: _AccColors.danger,
                    fontWeight: FontWeight.bold,
                    fontSize: 17)),
            const SizedBox(width: 8),
            const Icon(Icons.logout_rounded,
                color: _AccColors.danger, size: 22),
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
      builder: (ctx) => AlertDialog(
        title: Text(t.logout),
        content: Text(t.logoutText),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text(t.cancel),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(ctx);
              context.read<AccBloc>().add(LogoutEvent());
            },
            child: Text(
              t.logout,
              style: Theme.of(context)
                  .textTheme
                  .bodyLarge
                  ?.copyWith(color: Theme.of(context).colorScheme.error),
            ),
          ),
        ],
      ),
    );
  }

  void _openProfile(BuildContext context) {
    Navigator.pushNamed(context, ProfileInfoPage.routeName,
            arguments: ProfileInfoPageArguments(
                userData: context.read<AccBloc>().userData!))
        .then((value) {
      if (value != null && context.mounted) {
        context.read<AccBloc>().userData = value as UserDetail;
        context.read<AccBloc>().add(AccUpdateEvent());
      }
    });
  }

  void _openHistory(BuildContext context) {
    Navigator.pushNamed(context, HistoryPage.routeName,
        arguments: HistoryPageArguments(
            isSupportTicketEnabled:
                context.read<AccBloc>().userData!.enableSupportTicketFeature));
  }

  void _openWallet(BuildContext context) {
    Navigator.pushNamed(context, WalletHistoryPage.routeName,
            arguments: WalletPageArguments(
                userData: context.read<AccBloc>().userData!))
        .then((value) {
      if (context.mounted) {
        context.read<AccBloc>().add(AccGetUserDetailsEvent());
      }
    });
  }

  void _openFavourites(BuildContext context) {
    Navigator.pushNamed(context, FavoriteLocationPage.routeName,
            arguments: FavouriteLocationPageArguments(
                userData: context.read<AccBloc>().userData!))
        .then((value) {
      if (!context.mounted) return;
      if (value != null && value is UserDetail) {
        context.read<AccBloc>().userData = value;
        context.read<AccBloc>().add(AccUpdateEvent());
      } else {
        context.read<AccBloc>().add(AccGetUserDetailsEvent());
      }
    });
  }

  void _openReferral(BuildContext context) {
    Navigator.pushNamed(context, ReferralPage.routeName,
        arguments: ReferralArguments(
            title: AppLocalizations.of(context)!.referEarn,
            userData: context.read<AccBloc>().userData!));
  }
}
