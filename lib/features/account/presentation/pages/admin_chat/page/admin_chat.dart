// ignore_for_file: deprecated_member_use

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:restart_tagxi/l10n/app_localizations.dart';

import '../../../../../../common/common.dart';
import '../../../../../../core/utils/custom_appbar.dart';
import '../../../../application/acc_bloc.dart';
import '../widget/chat_history_widget.dart';
import '../widget/instant_chat_options_widget.dart';

class AdminChat extends StatelessWidget {
  static const String routeName = '/adminchat';
  final AdminChatPageArguments arg;

  const AdminChat({super.key, required this.arg});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => AccBloc()..add(AdminChatInitEvent(arg: arg)),
      child: BlocListener<AccBloc, AccState>(
        listener: (context, state) {
          if (state is SendAdminMessageSuccessState) {
            context.read<AccBloc>().add(GetAdminChatHistoryListEvent());
          }
        },
        child: BlocBuilder<AccBloc, AccState>(builder: (context, state) {
          final isSending = state is SendAdminMessageLoadingState ||
              context.read<AccBloc>().isSendingAdminMessage;
          return Scaffold(
            appBar: CustomAppBar(
              title: AppLocalizations.of(context)!.supportChat,
              automaticallyImplyLeading: true,
              onBackTap: () {
                Navigator.of(context).pop();
                context.read<AccBloc>().chatStream?.cancel();
              },
            ),
            body: SingleChildScrollView(
              controller: context.read<AccBloc>().scrollController,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Column(
                  children: [
                    ChatHistoryWidget(
                        cont: context,
                        adminChatList: context.read<AccBloc>().adminChatList),
                  ],
                ),
              ),
            ),
            bottomNavigationBar: Padding(
              padding: EdgeInsets.fromLTRB(
                  12, 8, 12, MediaQuery.of(context).viewInsets.bottom + 8),
              child: SafeArea(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const InstantChatOptionsWidget(),
                    Container(
                      padding:
                          const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(28),
                        border: Border.all(
                          color: Theme.of(context).dividerColor.withOpacity(0.3),
                          width: 1,
                        ),
                        color: Theme.of(context).cardColor,
                        boxShadow: [
                          BoxShadow(
                            color:
                                Theme.of(context).shadowColor.withOpacity(0.04),
                            blurRadius: 6,
                            offset: const Offset(0, 2),
                          ),
                        ],
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: TextField(
                              controller: context.read<AccBloc>().adminchatText,
                              style: TextStyle(
                                fontSize: 14,
                                color: Theme.of(context).primaryColorDark,
                              ),
                              decoration: InputDecoration(
                                border: InputBorder.none,
                                enabledBorder: InputBorder.none,
                                focusedBorder: InputBorder.none,
                                errorBorder: InputBorder.none,
                                focusedErrorBorder: InputBorder.none,
                                disabledBorder: InputBorder.none,
                                filled: false,
                                hintText:
                                    AppLocalizations.of(context)!.typeMessage,
                                hintStyle: TextStyle(
                                  fontSize: 14,
                                  color: Theme.of(context).hintColor,
                                ),
                                contentPadding:
                                    const EdgeInsets.symmetric(vertical: 10),
                                isDense: true,
                              ),
                              minLines: 1,
                              maxLines: 4,
                            ),
                          ),
                          const SizedBox(width: 8),
                          InkWell(
                            borderRadius: BorderRadius.circular(20),
                            onTap: isSending
                                ? null
                                : () {
                                    final text = context
                                        .read<AccBloc>()
                                        .adminchatText
                                        .text
                                        .trim();
                                    if (text.isNotEmpty) {
                                      context.read<AccBloc>().add(
                                            SendAdminMessageEvent(
                                              newChat: context
                                                      .read<AccBloc>()
                                                      .adminChatList
                                                      .isEmpty
                                                  ? '0'
                                                  : '1',
                                              message: text,
                                              chatId: context
                                                      .read<AccBloc>()
                                                      .adminChatList
                                                      .isEmpty
                                                  ? ""
                                                  : context
                                                      .read<AccBloc>()
                                                      .adminChatList[0]
                                                      .conversationId,
                                            ),
                                          );
                                      context
                                          .read<AccBloc>()
                                          .adminchatText
                                          .clear();
                                    }
                                  },
                            child: Container(
                              width: 38,
                              height: 38,
                              decoration: BoxDecoration(
                                color: isSending
                                    ? Theme.of(context)
                                        .disabledColor
                                        .withOpacity(0.5)
                                    : Theme.of(context).primaryColor,
                                shape: BoxShape.circle,
                              ),
                              child: isSending
                                  ? const Center(
                                      child: SizedBox(
                                        width: 18,
                                        height: 18,
                                        child: CircularProgressIndicator(
                                          strokeWidth: 2,
                                          valueColor:
                                              AlwaysStoppedAnimation<Color>(
                                                  Colors.white),
                                        ),
                                      ),
                                    )
                                  : Icon(
                                      Icons.send_rounded,
                                      size: 18,
                                      color: Theme.of(context).brightness ==
                                              Brightness.dark
                                          ? const Color(0xFF0F172A)
                                          : Colors.white,
                                    ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        }),
      ),
    );
  }
}
