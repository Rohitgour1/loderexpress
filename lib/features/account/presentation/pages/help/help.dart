import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:restart_tagxi/core/utils/custom_appbar.dart';
import 'package:restart_tagxi/features/account/application/acc_bloc.dart';
import 'package:restart_tagxi/features/account/presentation/pages/admin_chat/page/admin_chat.dart';
import 'package:restart_tagxi/features/account/presentation/pages/call_request/page/call_request_page.dart';
import 'package:restart_tagxi/features/account/presentation/pages/settings/page/faq_page.dart';
import 'package:restart_tagxi/features/account/presentation/pages/support_ticket/page/support_ticket.dart';
import '../../../../../../common/common.dart';
import '../../../../../../l10n/app_localizations.dart';

class HelpPage extends StatelessWidget {
  static const String routeName = '/helpPage';
  const HelpPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      // User details are needed to open the admin chat.
      create: (context) => AccBloc()
        ..add(AccGetDirectionEvent())
        ..add(AccGetUserDetailsEvent()),
      child: BlocBuilder<AccBloc, AccState>(builder: (context, state) {
        final accBloc = context.read<AccBloc>();
        final t = AppLocalizations.of(context)!;
        final dark = Theme.of(context).brightness == Brightness.dark;
        final bg = dark ? const Color(0xFF0F1115) : const Color(0xFFF5F7FB);

        return Directionality(
          textDirection: accBloc.textDirection == 'rtl'
              ? TextDirection.rtl
              : TextDirection.ltr,
          child: Scaffold(
            backgroundColor: bg,
            appBar: CustomAppBar(
              title: t.helpCenter,
              automaticallyImplyLeading: true,
              titleFontSize: 18,
            ),
            body: ListView(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 28),
              children: [
                _hero(context),
                const SizedBox(height: 20),
                _option(
                  context,
                  icon: Icons.confirmation_number_outlined,
                  color: Theme.of(context).primaryColor,
                  title: t.supportTicket,
                  subtitle: t.supportTicketDesc,
                  onTap: () => Navigator.pushNamed(
                    context,
                    SupportTicketPage.routeName,
                    arguments: SupportTicketPageArguments(
                        isFromRequest: false, requestId: ''),
                  ),
                ),
                const SizedBox(height: 12),
                _option(
                  context,
                  icon: Icons.chat_bubble_outline_rounded,
                  color: const Color(0xFF16A34A),
                  title: t.chatWithUs,
                  subtitle: t.chatWithUsDesc,
                  onTap: () {
                    final userData = accBloc.userData;
                    if (userData == null) return; // still loading
                    Navigator.pushNamed(
                      context,
                      AdminChat.routeName,
                      arguments: AdminChatPageArguments(userData: userData),
                    );
                  },
                ),
                const SizedBox(height: 12),
                _option(
                  context,
                  icon: Icons.phone_in_talk_outlined,
                  color: const Color(0xFFF97316),
                  title: t.requestACall,
                  subtitle: t.needHelpDesc,
                  onTap: () =>
                      Navigator.pushNamed(context, CallRequestPage.routeName),
                ),
                const SizedBox(height: 12),
                _option(
                  context,
                  icon: Icons.quiz_outlined,
                  color: const Color(0xFF14B8A6),
                  title: t.faq,
                  subtitle: t.faqDesc,
                  onTap: () => Navigator.pushNamed(context, FaqPage.routeName),
                ),
              ],
            ),
          ),
        );
      }),
    );
  }

  Widget _hero(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    final primary = Theme.of(context).primaryColor;
    return Container(
      padding: const EdgeInsets.fromLTRB(20, 22, 20, 22),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [primary, Color.lerp(primary, Colors.black, 0.25)!],
        ),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  t.helpHeroTitle,
                  style: const TextStyle(
                      fontSize: 21,
                      fontWeight: FontWeight.bold,
                      color: Colors.white),
                ),
                const SizedBox(height: 6),
                Text(
                  t.helpHeroSubtitle,
                  style: TextStyle(
                      fontSize: 14.5,
                      height: 1.35,
                      color: Colors.white.withValues(alpha: 0.88)),
                ),
              ],
            ),
          ),
          const SizedBox(width: 14),
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.16),
              shape: BoxShape.circle,
            ),
            child: const Icon(Icons.support_agent_rounded,
                color: Colors.white, size: 40),
          ),
        ],
      ),
    );
  }

  Widget _option(
    BuildContext context, {
    required IconData icon,
    required Color color,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
  }) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    final card = dark ? const Color(0xFF1A1D23) : Colors.white;
    final border = dark ? const Color(0xFF2E333C) : const Color(0xFFE5E7EB);
    final text = dark ? const Color(0xFFF3F4F6) : const Color(0xFF111827);
    final muted = dark ? const Color(0xFF9CA3AF) : const Color(0xFF6B7280);
    final chip = dark ? const Color(0xFF262B33) : const Color(0xFFF3F4F6);

    return Material(
      color: card,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: border),
          ),
          child: Row(
            children: [
              Container(
                width: 54,
                height: 54,
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Icon(icon, color: color, size: 28),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title,
                        style: TextStyle(
                            fontSize: 17,
                            fontWeight: FontWeight.w700,
                            color: text)),
                    const SizedBox(height: 3),
                    Text(subtitle,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                            fontSize: 13.5, height: 1.3, color: muted)),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.all(4),
                decoration: BoxDecoration(color: chip, shape: BoxShape.circle),
                child:
                    Icon(Icons.chevron_right_rounded, color: muted, size: 22),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
