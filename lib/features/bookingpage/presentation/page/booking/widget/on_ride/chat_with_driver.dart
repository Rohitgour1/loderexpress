// ignore_for_file: deprecated_member_use

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:restart_tagxi/l10n/app_localizations.dart';

import '../../../../../../../common/common.dart';
import '../../../../../../../core/utils/custom_loader.dart';
import '../../../../../../../core/utils/custom_text.dart';
import '../../../../../../../core/utils/custom_textfield.dart';
import '../../../../../application/booking_bloc.dart';
import '../../../../../domain/models/chat_history_model.dart';

class ChatWithDriverWidget extends StatelessWidget {
  static const String routeName = '/driverChat';

  const ChatWithDriverWidget({super.key});
  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    return BlocBuilder<BookingBloc, BookingState>(builder: (context, state) {
      return Scaffold(
        appBar: AppBar(
          automaticallyImplyLeading: false,
          backgroundColor: AppColors.lightSecondary,
          leading: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 3),
            child: IconButton(
              icon: const Icon(Icons.arrow_back_ios_new_rounded,
                  color: AppColors.white),
              onPressed: () {
                Navigator.pop(context);
              },
            ),
          ),
          bottom: PreferredSize(
            preferredSize: Size(size.width, size.width * 0.15),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  MyText(
                    text: context.read<BookingBloc>().driverData!.name,
                    textStyle: Theme.of(context).textTheme.titleLarge!.copyWith(
                          color: AppColors.white,
                        ),
                  ),
                  SizedBox(width: size.width * 0.03),
                  Container(
                    height: size.width * 0.13,
                    width: size.width * 0.13,
                    decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(25),
                        color: Theme.of(context)
                            .disabledColor
                            .withAlpha((0.2 * 255).toInt())),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(25),
                      child: CachedNetworkImage(
                        imageUrl: context
                            .read<BookingBloc>()
                            .driverData!
                            .profilePicture,
                        fit: BoxFit.fill,
                        placeholder: (context, url) => const Center(
                          child: Loader(),
                        ),
                        errorWidget: (context, url, error) => const Center(
                          child: Text(""),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        body: SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                SizedBox(
                  height: size.width * 0.05,
                ),
                Expanded(
                    child: SingleChildScrollView(
                  controller: context.read<BookingBloc>().chatScrollController,
                  child: Column(
                    children: [
                      chatHistoryData(
                          size, context.read<BookingBloc>().chatHistoryList),
                    ],
                  ),
                )),
                SizedBox(height: size.width * 0.05),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: CustomTextField(
                        controller: context.read<BookingBloc>().chatController,
                        hintText: AppLocalizations.of(context)!.typeMessage,
                        // maxLine: 4,
                      ),
                    ),
                    SizedBox(width: size.width * 0.03),
                    InkWell(
                        onTap: () {
                          if (context
                              .read<BookingBloc>()
                              .chatController
                              .text
                              .isNotEmpty) {
                            context.read<BookingBloc>().add(
                                SendChatMessageEvent(
                                    message: context
                                        .read<BookingBloc>()
                                        .chatController
                                        .text,
                                    requestId: context
                                        .read<BookingBloc>()
                                        .requestData!
                                        .id));
                            context.read<BookingBloc>().chatController.clear();
                          }
                        },
                        child: Icon(Icons.send,
                            color: Theme.of(context).primaryColorDark))
                  ],
                ),
                SizedBox(height: size.width * 0.1)
              ],
            ),
          ),
        ),
      );
    });
  }

  Widget chatHistoryData(Size size, List<ChatHistoryData> chatList) {
    return chatList.isNotEmpty
        ? RawScrollbar(
            radius: const Radius.circular(20),
            child: ListView.builder(
              itemCount: chatList.length,
              physics: const NeverScrollableScrollPhysics(),
              padding: EdgeInsets.zero,
              shrinkWrap: true,
              itemBuilder: (context, index) {
                WidgetsBinding.instance.addPostFrameCallback((_) {
                  context.read<BookingBloc>().chatScrollController.animateTo(
                      context
                          .read<BookingBloc>()
                          .chatScrollController
                          .position
                          .maxScrollExtent,
                      duration: const Duration(milliseconds: 500),
                      curve: Curves.ease);
                });
                final userData = context.read<BookingBloc>().userData;
                if (userData == null) {
                  return const Scaffold(body: Loader());
                }

                final isMe = chatList[index].userId == userData.id;
                final isDark = Theme.of(context).brightness == Brightness.dark;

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
                              chatList[index].message,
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
                            if (chatList[index]
                                .convertedCreatedAt
                                .isNotEmpty) ...[
                              const SizedBox(height: 4),
                              Text(
                                chatList[index].convertedCreatedAt,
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
            ),
          )
        : const SizedBox();
  }
}
