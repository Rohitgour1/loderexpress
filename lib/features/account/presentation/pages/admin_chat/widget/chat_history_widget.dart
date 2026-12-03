// ignore_for_file: deprecated_member_use

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../../core/utils/custom_loader.dart';
import '../../../../application/acc_bloc.dart';
import '../../../../domain/models/admin_chat_model.dart';

class ChatHistoryWidget extends StatelessWidget {
  final BuildContext cont;
  final List<ChatData> adminChatList;
  const ChatHistoryWidget(
      {super.key, required this.cont, required this.adminChatList});

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.sizeOf(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return BlocProvider.value(
      value: cont.read<AccBloc>(),
      child: BlocBuilder<AccBloc, AccState>(
        builder: (context, state) {
          if (adminChatList.isEmpty) {
            return const SizedBox();
          }

          final userData = context.read<AccBloc>().userData;
          if (userData == null) {
            return const Center(child: Loader());
          }

          return ListView.builder(
            itemCount: adminChatList.length,
            physics: const NeverScrollableScrollPhysics(),
            padding: const EdgeInsets.symmetric(vertical: 8),
            shrinkWrap: true,
            itemBuilder: (context, index) {
              if (index == adminChatList.length - 1) {
                WidgetsBinding.instance.addPostFrameCallback((_) {
                  final scrollController =
                      context.read<AccBloc>().scrollController;
                  if (scrollController.hasClients) {
                    scrollController.animateTo(
                      scrollController.position.maxScrollExtent,
                      duration: const Duration(milliseconds: 300),
                      curve: Curves.easeOut,
                    );
                  }
                });
              }

              final isMe = adminChatList[index].senderId ==
                  userData.id.toString();

              return Align(
                alignment:
                    isMe ? Alignment.centerRight : Alignment.centerLeft,
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 4),
                  child: ConstrainedBox(
                    constraints: BoxConstraints(
                      maxWidth: size.width * 0.76,
                      minWidth: size.width * 0.16,
                    ),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 14, vertical: 10),
                      decoration: BoxDecoration(
                        color: isMe
                            ? Theme.of(context).primaryColor
                            : (isDark
                                ? Theme.of(context).cardColor
                                : const Color(0xFFF1F3F6)),
                        borderRadius: BorderRadius.only(
                          topLeft: const Radius.circular(16),
                          topRight: const Radius.circular(16),
                          bottomLeft: Radius.circular(isMe ? 16 : 4),
                          bottomRight: Radius.circular(isMe ? 4 : 16),
                        ),
                        border: !isMe
                            ? Border.all(
                                color: Theme.of(context)
                                    .dividerColor
                                    .withOpacity(isDark ? 0.25 : 0.4),
                                width: 0.8,
                              )
                            : null,
                        boxShadow: [
                          BoxShadow(
                            color: isMe
                                ? Theme.of(context)
                                    .primaryColor
                                    .withOpacity(0.18)
                                : Colors.black.withOpacity(0.04),
                            blurRadius: 4,
                            offset: const Offset(0, 1.5),
                          ),
                        ],
                      ),
                      child: Column(
                        crossAxisAlignment: isMe
                            ? CrossAxisAlignment.end
                            : CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            adminChatList[index].message,
                            style: TextStyle(
                              fontSize: 14,
                              height: 1.35,
                              fontWeight: FontWeight.w400,
                              color: isMe
                                  ? (isDark
                                      ? const Color(0xFF0F172A)
                                      : Colors.white)
                                  : Theme.of(context).primaryColorDark,
                            ),
                          ),
                          if (adminChatList[index].userTimezone.isNotEmpty) ...[
                            const SizedBox(height: 4),
                            Text(
                              adminChatList[index].userTimezone,
                              style: TextStyle(
                                fontSize: 10,
                                color: isMe
                                    ? (isDark
                                        ? const Color(0xFF0F172A)
                                            .withOpacity(0.65)
                                        : Colors.white.withOpacity(0.75))
                                    : Theme.of(context).hintColor,
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
