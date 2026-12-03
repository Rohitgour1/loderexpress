import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:restart_tagxi/common/app_colors.dart';
import 'package:restart_tagxi/core/utils/custom_snack_bar.dart';
import 'package:restart_tagxi/core/utils/custom_text.dart';
import 'package:restart_tagxi/features/bookingpage/application/booking_bloc.dart';
import 'package:restart_tagxi/l10n/app_localizations.dart';

void cancelBookingSheet({required BuildContext context, required Size size}) {
  final bookingBloc = context.read<BookingBloc>();

  showModalBottomSheet(
    context: context,
    isDismissible: true,
    isScrollControlled: true,
    enableDrag: false,
    backgroundColor: Theme.of(context).scaffoldBackgroundColor,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(
        top: Radius.circular(20.0),
      ),
    ),
    builder: (sheetContext) {
      return CancelBookingSheetWidget(
        bookingBloc: bookingBloc,
      );
    },
  );
}

class CancelBookingSheetWidget extends StatefulWidget {
  final BookingBloc bookingBloc;

  const CancelBookingSheetWidget({
    super.key,
    required this.bookingBloc,
  });

  @override
  State<CancelBookingSheetWidget> createState() =>
      _CancelBookingSheetWidgetState();
}

class _CancelBookingSheetWidgetState extends State<CancelBookingSheetWidget> {
  String? _selectedReason;
  late final TextEditingController _commentController;
  late final FocusNode _commentFocusNode;
  bool _hasCommentError = false;
  bool _isSubmitting = false;

  @override
  void initState() {
    super.initState();
    _commentController = TextEditingController();
    _commentFocusNode = FocusNode();
  }

  @override
  void dispose() {
    _commentController.dispose();
    _commentFocusNode.dispose();
    super.dispose();
  }

  void _onCancelTrip(AppLocalizations localizations) {
    if (_isSubmitting) return;

    if (_selectedReason == null) {
      showToast(message: localizations.chooseReasonForCancellation);
      return;
    }

    final commentText = _commentController.text.trim();
    final isCustomReason =
        _selectedReason == localizations.myReasonIsNotListed;

    if (isCustomReason && commentText.isEmpty) {
      setState(() {
        _hasCommentError = true;
      });
      _commentFocusNode.requestFocus();
      showToast(message: localizations.pleaseEnterReason);
      return;
    }

    _isSubmitting = true;

    // Pop the sheet cleanly before initiating bloc cancel actions
    Navigator.of(context).pop();

    final bookingBloc = widget.bookingBloc;
    final isNormalRide = bookingBloc.requestData?.isBidRide != 1;

    String? reasonToSend = _selectedReason;
    if (bookingBloc.cancelReasonsList.isNotEmpty && _selectedReason != null) {
      for (final item in bookingBloc.cancelReasonsList) {
        if (item.reason.toLowerCase().trim() ==
            _selectedReason!.toLowerCase().trim()) {
          reasonToSend = item.id;
          break;
        }
      }
    }

    // Cancel timers and reset search states
    if (isNormalRide) {
      bookingBloc.normalRideTimer?.cancel();
    } else {
      bookingBloc.biddingRideSearchTimer?.cancel();
    }
    bookingBloc.isNormalRideSearching = false;
    bookingBloc.isBiddingRideSearching = false;
    bookingBloc.add(TimerEvent(duration: 0));
    bookingBloc.onRideBottomPosition = -250;

    if (bookingBloc.requestData != null) {
      bookingBloc.add(
        BookingCancelRequestEvent(
          requestId: bookingBloc.requestData!.id,
          reason: reasonToSend,
          customReason: commentText.isNotEmpty ? commentText : null,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final localizations = AppLocalizations.of(context)!;
    final primaryColor = Theme.of(context).primaryColor;
    final primaryDark = Theme.of(context).primaryColorDark;

    final List<String> cancelReasons = [
      localizations.driverWasNotAllocated,
      localizations.changedMyMind,
      localizations.myReasonIsNotListed,
    ];

    return Padding(
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom,
      ),
      child: SafeArea(
        top: false,
        child: SingleChildScrollView(
          physics: const ClampingScrollPhysics(),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 24, 20, 20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                MyText(
                  text: localizations.chooseReasonForCancellation,
                  textStyle: Theme.of(context).textTheme.titleLarge?.copyWith(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: primaryDark,
                          ) ??
                      TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: primaryDark,
                      ),
                ),
                const SizedBox(height: 20),
                ...cancelReasons.map((reason) {
                  final isSelected = _selectedReason == reason;
                  return Padding(
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    child: InkWell(
                      onTap: () {
                        setState(() {
                          _selectedReason = reason;
                          if (reason == localizations.myReasonIsNotListed) {
                            _commentFocusNode.requestFocus();
                          } else {
                            _hasCommentError = false;
                          }
                        });
                      },
                      splashColor: Colors.transparent,
                      highlightColor: Colors.transparent,
                      child: Row(
                        children: [
                          Container(
                            width: 22,
                            height: 22,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: isSelected
                                    ? primaryColor
                                    : const Color(0xFF2C3E50),
                                width: 2,
                              ),
                            ),
                            child: isSelected
                                ? Center(
                                    child: Container(
                                      width: 12,
                                      height: 12,
                                      decoration: BoxDecoration(
                                        shape: BoxShape.circle,
                                        color: primaryColor,
                                      ),
                                    ),
                                  )
                                : null,
                          ),
                          const SizedBox(width: 14),
                          Expanded(
                            child: MyText(
                              text: reason,
                              textStyle: Theme.of(context)
                                      .textTheme
                                      .bodyMedium
                                      ?.copyWith(
                                        fontSize: 16,
                                        fontWeight: isSelected
                                            ? FontWeight.w600
                                            : FontWeight.w500,
                                        color: primaryDark,
                                      ) ??
                                  TextStyle(
                                    fontSize: 16,
                                    fontWeight: isSelected
                                        ? FontWeight.w600
                                        : FontWeight.w500,
                                    color: primaryDark,
                                  ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                }),
                const SizedBox(height: 16),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(
                      horizontal: 14, vertical: 8),
                  decoration: BoxDecoration(
                    color: Theme.of(context).brightness == Brightness.dark
                        ? Theme.of(context).cardColor
                        : const Color(0xFFF6F8FB),
                    borderRadius: BorderRadius.circular(12),
                    border: _hasCommentError
                        ? Border.all(color: Colors.red.shade400, width: 1.2)
                        : null,
                  ),
                  child: TextField(
                    controller: _commentController,
                    focusNode: _commentFocusNode,
                    maxLines: 3,
                    onChanged: (val) {
                      if (_hasCommentError && val.trim().isNotEmpty) {
                        setState(() {
                          _hasCommentError = false;
                        });
                      }
                    },
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          fontSize: 14,
                          color: primaryDark,
                        ),
                    decoration: InputDecoration(
                      isDense: true,
                      border: InputBorder.none,
                      hintText: localizations.additionalCommentHelpImprove,
                      hintStyle: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w400,
                        color: _hasCommentError
                            ? Colors.red.shade300
                            : (Theme.of(context).brightness == Brightness.dark
                                ? Colors.white38
                                : const Color(0xFF8B95A5)),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 20),
                Row(
                  children: [
                    Expanded(
                      child: SizedBox(
                        height: 48,
                        child: OutlinedButton(
                          onPressed: () {
                            Navigator.of(context).pop();
                          },
                          style: OutlinedButton.styleFrom(
                            side: BorderSide(
                              color: primaryColor,
                              width: 1.5,
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(14),
                            ),
                            backgroundColor:
                                Theme.of(context).scaffoldBackgroundColor,
                          ),
                          child: MyText(
                            text: localizations.goBack,
                            textStyle: TextStyle(
                              color: primaryColor,
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: SizedBox(
                        height: 48,
                        child: ElevatedButton(
                          onPressed: () => _onCancelTrip(localizations),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: primaryColor,
                            elevation: 0,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(14),
                            ),
                          ),
                          child: MyText(
                            text: localizations.submit,
                            textStyle: const TextStyle(
                              color: AppColors.white,
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
