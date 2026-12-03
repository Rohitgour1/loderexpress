
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:restart_tagxi/core/utils/custom_appbar.dart';
import 'package:restart_tagxi/core/utils/custom_button.dart';
import 'package:restart_tagxi/core/utils/custom_text.dart';
import 'package:restart_tagxi/core/utils/custom_textfield.dart';
import 'package:restart_tagxi/l10n/app_localizations.dart';

import '../../../../../application/booking_bloc.dart';

class SelectCancelReasonList extends StatelessWidget {
  const SelectCancelReasonList({super.key});

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    final bookingBloc = context.read<BookingBloc>();
    final localizations = AppLocalizations.of(context)!;

    final List<String> cancelReasons = [
      localizations.wrongInappropriateVehicle,
      localizations.myReasonIsNotListed,
      localizations.driverAskedMeToCancel,
      localizations.changedMyMind,
      localizations.driverIssueDelayingToCome,
      localizations.unableToContactDriver,
      localizations.expectedShorterArrivalTime,
      localizations.driverAskingForExtraMoney,
      localizations.driverNotMoving,
      localizations.otherReason,
    ];

    return BlocBuilder<BookingBloc, BookingState>(
      builder: (context, state) {
        final selectedReason = bookingBloc.selectedCancelReason;

        final isOtherSelected =
            selectedReason == localizations.otherReason;

        final canCancel = selectedReason.isNotEmpty &&
            (!isOtherSelected ||
                bookingBloc.otherReasonController.text.trim().isNotEmpty);

        return Scaffold(
          resizeToAvoidBottomInset: true,
          backgroundColor:
              Theme.of(context).scaffoldBackgroundColor,

          body: SafeArea(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  CustomAppBar(
                    title: localizations.cancelReason,
                    automaticallyImplyLeading: true,
                    titleFontSize: 18,
                  ),

                  SizedBox(height: size.width * 0.04),

                  MyText(
                    text: localizations.selectCancelReason,
                    textStyle:
                        Theme.of(context).textTheme.bodyMedium!.copyWith(
                              fontSize: 16,
                              fontWeight: FontWeight.w500,
                            ),
                    maxLines: 2,
                  ),

                  SizedBox(height: size.width * 0.03),

                  Expanded(
                    child: SingleChildScrollView(
                      physics: const BouncingScrollPhysics(),
                      child: Column(
                        children: [
                          // Cancel reasons
                          ...List.generate(
                            cancelReasons.length,
                            (index) {
                              final reason = cancelReasons[index];

                              final isSelected =
                                  selectedReason == reason;

                              final isOther =
                                  reason == localizations.otherReason;

                              return Container(
                                margin:
                                    const EdgeInsets.only(bottom: 10),
                                decoration: BoxDecoration(
                                  color: isSelected
                                      ? Theme.of(context)
                                          .primaryColor
                                          .withOpacity(0.06)
                                      : Theme.of(context)
                                          .scaffoldBackgroundColor,
                                  borderRadius:
                                      BorderRadius.circular(12),
                                  border: Border.all(
                                    color: isSelected
                                        ? Theme.of(context)
                                            .primaryColor
                                        : Theme.of(context)
                                            .dividerColor
                                            .withOpacity(0.5),
                                    width: isSelected ? 1.2 : 1,
                                  ),
                                ),
                                child: RadioListTile<String>(
                                  value: reason,
                                  groupValue: selectedReason,
                                  contentPadding:
                                      const EdgeInsets.symmetric(
                                    horizontal: 8,
                                  ),
                                  dense: true,
                                  activeColor:
                                      Theme.of(context).primaryColor,
                                  onChanged: (value) {
                                    if (value == null) return;

                                    bookingBloc
                                      ..selectedCancelReason = value
                                      ..selectedCancelReasonId =
                                          '';

                                    // Clear custom reason when
                                    // selecting a normal reason.
                                    if (!isOther) {
                                      bookingBloc
                                          .otherReasonController
                                          .clear();
                                    }

                                    bookingBloc.add(UpdateEvent());
                                  },
                                  title: MyText(
                                    text: reason,
                                    maxLines: 2,
                                    textStyle: Theme.of(context)
                                        .textTheme
                                        .bodyMedium!
                                        .copyWith(
                                          fontSize: 14,
                                          fontWeight: isSelected
                                              ? FontWeight.w600
                                              : FontWeight.w400,
                                        ),
                                  ),
                                ),
                              );
                            },
                          ),

                          // Custom reason field
                          if (isOtherSelected) ...[
                            const SizedBox(height: 4),

                            CustomTextField(
                              controller:
                                  bookingBloc.otherReasonController,
                              maxLine: 5,
                              filled: true,
                              hintText: localizations.otherReason,
                              onChange: (value) {
                                bookingBloc
                                  ..selectedCancelReason =
                                      localizations.otherReason
                                  ..selectedCancelReasonId = '';

                                bookingBloc.add(UpdateEvent());
                              },
                            ),

                            const SizedBox(height: 10),
                          ],
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),

          bottomNavigationBar: SafeArea(
            child: Container(
              padding: const EdgeInsets.fromLTRB(
                16,
                10,
                16,
                12,
              ),
              decoration: BoxDecoration(
                color:
                    Theme.of(context).scaffoldBackgroundColor,
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.06),
                    blurRadius: 10,
                    offset: const Offset(0, -3),
                  ),
                ],
              ),
              child: CustomButton(
                buttonName: localizations.cancelTrip,
                width: size.width,
                buttonColor: canCancel
                    ? Theme.of(context).primaryColor
                    : Theme.of(context).primaryColorLight,
                onTap: canCancel
                    ? () {
                        Navigator.pop(context);

                        bookingBloc.add(
                          BookingCancelRequestEvent(
                            requestId:
                                bookingBloc.requestData!.id,
                            reason:
                                bookingBloc.selectedCancelReasonId,
                            customReason:
                                bookingBloc
                                    .otherReasonController
                                    .text
                                    .trim(),
                          ),
                        );

                        bookingBloc.add(
                          TripRideCancelEvent(
                            isCancelByDriver: false,
                          ),
                        );
                      }
                    : null,
              ),
            ),
          ),
        );
      },
    );
  }
}
