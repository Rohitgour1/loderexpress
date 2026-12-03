import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:restart_tagxi/l10n/app_localizations.dart';

import '../../../../application/acc_bloc.dart';

class InstantChatOptionItem {
  final String key;
  final String defaultText;
  final bool isUrgent;
  final String Function(AppLocalizations l10n) getLocalized;

  const InstantChatOptionItem({
    required this.key,
    required this.defaultText,
    this.isUrgent = false,
    required this.getLocalized,
  });
}

class InstantChatOptionsWidget extends StatelessWidget {
  const InstantChatOptionsWidget({super.key});

  static final List<InstantChatOptionItem> options = [
    InstantChatOptionItem(
      key: 'driver_not_arrived',
      defaultText: 'Driver Not Arrived',
      isUrgent: true,
      getLocalized: (l10n) => l10n.driverNotArrived,
    ),
    InstantChatOptionItem(
      key: 'trip_cancellation',
      defaultText: 'Trip Cancellation',
      isUrgent: true,
      getLocalized: (l10n) => l10n.tripCancellation,
    ),
    InstantChatOptionItem(
      key: 'driver_related_issue',
      defaultText: 'Driver Related Issue',
      getLocalized: (l10n) => l10n.driverRelatedIssue,
    ),
    InstantChatOptionItem(
      key: 'vehicle_related_issue',
      defaultText: 'Vehicle Related Issue',
      getLocalized: (l10n) => l10n.vehicleRelatedIssue,
    ),
    InstantChatOptionItem(
      key: 'trip_booking_issue',
      defaultText: 'Trip Booking Issue',
      isUrgent: true,
      getLocalized: (l10n) => l10n.tripBookingIssue,
    ),
    InstantChatOptionItem(
      key: 'fare_and_bill_issue',
      defaultText: 'Fare & Bill Issue',
      getLocalized: (l10n) => l10n.fareAndBillIssue,
    ),
    InstantChatOptionItem(
      key: 'payment_failed',
      defaultText: 'Payment Failed',
      isUrgent: true,
      getLocalized: (l10n) => l10n.paymentFailed,
    ),
    InstantChatOptionItem(
      key: 'refund_request',
      defaultText: 'Refund Request',
      getLocalized: (l10n) => l10n.refundRequest,
    ),
    InstantChatOptionItem(
      key: 'goods_shipment_issue',
      defaultText: 'Goods & Cargo Safety',
      getLocalized: (l10n) => l10n.goodsShipmentIssue,
    ),
    InstantChatOptionItem(
      key: 'location_change_issue',
      defaultText: 'Location Change Issue',
      getLocalized: (l10n) => l10n.locationChangeIssue,
    ),
    InstantChatOptionItem(
      key: 'app_not_working',
      defaultText: 'App Not Working',
      getLocalized: (l10n) => l10n.appNotWorking,
    ),
    InstantChatOptionItem(
      key: 'general_query',
      defaultText: 'General Query',
      getLocalized: (l10n) => l10n.generalQuery,
    ),
  ];

  @override
  Widget build(BuildContext context) {
    // Hide when keyboard is open to keep chat messages visible
    if (MediaQuery.of(context).viewInsets.bottom > 0) {
      return const SizedBox.shrink();
    }

    final isDark = Theme.of(context).brightness == Brightness.dark;
    final l10n = AppLocalizations.of(context);
    final size = MediaQuery.sizeOf(context);
    final accBloc = context.watch<AccBloc>();
    final isSending = accBloc.isSendingAdminMessage;

    return IgnorePointer(
      ignoring: isSending,
      child: AnimatedOpacity(
        duration: const Duration(milliseconds: 200),
        opacity: isSending ? 0.45 : 1.0,
        child: Container(
          constraints: BoxConstraints(maxHeight: size.height * 0.22),
          margin: const EdgeInsets.only(bottom: 8),
          width: double.infinity,
          child: ScrollConfiguration(
            behavior: ScrollConfiguration.of(context).copyWith(scrollbars: false),
            child: SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              child: Wrap(
                spacing: 8,
                runSpacing: 8,
                children: options.map((option) {
                  final text =
                      l10n != null ? option.getLocalized(l10n) : option.defaultText;
                  final textColor = option.isUrgent
                      ? const Color(0xFFDC2626)
                      : (isDark ? Colors.white : const Color(0xFF1E293B));

                  final splashColor = (option.isUrgent
                          ? const Color(0xFFDC2626)
                          : Theme.of(context).primaryColor)
                      .withValues(alpha: 0.25);
                  final highlightColor = (option.isUrgent
                          ? const Color(0xFFDC2626)
                          : Theme.of(context).primaryColor)
                      .withValues(alpha: 0.12);

                  return Container(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(8),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.04),
                          blurRadius: 4,
                          offset: const Offset(0, 1),
                        ),
                      ],
                    ),
                    child: Material(
                      color: isDark
                          ? const Color(0xFF27272A)
                          : const Color(0xFFE2E8F0),
                      borderRadius: BorderRadius.circular(8),
                      clipBehavior: Clip.antiAlias,
                      child: InkWell(
                        borderRadius: BorderRadius.circular(8),
                        splashColor: splashColor,
                        highlightColor: highlightColor,
                        onTap: isSending
                            ? null
                            : () {
                                accBloc.add(
                                  SendAdminMessageEvent(
                                    newChat:
                                        accBloc.adminChatList.isEmpty ? '0' : '1',
                                    message: text,
                                    chatId: accBloc.adminChatList.isEmpty
                                        ? ""
                                        : accBloc.adminChatList[0].conversationId,
                                  ),
                                );
                              },
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 14, vertical: 7.5),
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(
                              color:
                                  isDark ? Colors.white24 : const Color(0xFFCBD5E1),
                              width: 1.0,
                            ),
                          ),
                          child: Text(
                            text,
                            style: TextStyle(
                              color: textColor,
                              fontSize: 13,
                              fontWeight: FontWeight.w700,
                              letterSpacing: 0.2,
                            ),
                          ),
                        ),
                      ),
                    ),
                  );
                }).toList(),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
