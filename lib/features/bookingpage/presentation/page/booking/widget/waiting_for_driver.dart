import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:restart_tagxi/core/utils/custom_divider.dart';
import 'package:restart_tagxi/features/account/application/acc_bloc.dart';
import 'package:restart_tagxi/features/bookingpage/presentation/page/booking/helper/cancel_booking_sheet.dart';
import 'package:restart_tagxi/l10n/app_localizations.dart';

import '../../../../../../common/common.dart';
import '../../../../../../common/pickup_icon.dart';
import '../../../../../../core/utils/custom_loader.dart';
import '../../../../../../core/utils/custom_text.dart';
import '../../../../application/booking_bloc.dart';

class WaitingForDriverConfirmation extends StatelessWidget {
  final double maximumTime;

  const WaitingForDriverConfirmation({
    super.key,
    required this.maximumTime,
  });

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;

    return BlocBuilder<BookingBloc, BookingState>(
      builder: (context, state) {
        final timerDuration = context.read<BookingBloc>().timerDuration;
        Duration duration = Duration(seconds: timerDuration);
        String twoDigits(int n) => n.toString().padLeft(2, '0');
        final hours = duration.inHours;
        final minutes = duration.inMinutes.remainder(60);
        final seconds = duration.inSeconds.remainder(60);
        return BlocProvider<AccBloc>(
          create: (accCntx)=> AccBloc()..add(AccGetUserDetailsEvent()),
          child:   BlocBuilder<AccBloc,AccState>(
            builder: (accCntx,accState) {
              final bookingBloc = context.read<BookingBloc>();
              final accUserData = (accState is UserDetailsSuccessState)
                  ? accState.userData
                  : accCntx.read<AccBloc>().userData;
              return Container(
                  width: size.width,
                  decoration: BoxDecoration(
                    color: Theme.of(context).scaffoldBackgroundColor,
                    borderRadius: const BorderRadius.only(
                      topLeft: Radius.circular(20),
                      topRight: Radius.circular(20),
                    ),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        SizedBox(height: size.width * 0.02),
                        const Center(child: CustomDivider()),
                        SizedBox(height: size.width * 0.02),
                        Row(
                          children: [
                            CircleAvatar(
                              radius: 15,
                              backgroundColor: Theme.of(context)
                                  .disabledColor
                                  .withAlpha((0.1 * 255).toInt()),
                              child: Image.asset(AppImages.defaultProfile),
                            ),
                            SizedBox(width: size.width * 0.02),
                            MyText(
                              text: AppLocalizations.of(context)!
                                  .searchingForDriversNearby,
                              textStyle:
                                  Theme.of(context).textTheme.bodyLarge!.copyWith(
                                        color: Theme.of(context).primaryColorDark,
                                        fontWeight: FontWeight.w600,
                                      ),
                            ),
                          ],
                        ),
                        SizedBox(height: size.width * 0.02),
                        Container(
                          height: size.width * 0.02,
                          width: size.width * 0.9,
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(size.width * 0.024),
                            color: (timerDuration == 0)
                                ? Theme.of(context).primaryColor
                                : Colors.grey,
                          ),
                          alignment: Alignment.centerLeft,
                          child: Container(
                            height: size.width * 0.02,
                            width: (size.width * 0.9 * (timerDuration / maximumTime)),
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(size.width * 0.024),
                              color: Theme.of(context).primaryColor,
                            ),
                          ),
                        ),
                        // Row(
                        //   mainAxisAlignment: MainAxisAlignment.end,
                        //   children: [
                        //     MyText(
                        //       text: (hours > 0)
                        //           ? '${twoDigits(hours)}:${twoDigits(minutes)}:${twoDigits(seconds)} ${AppLocalizations.of(context)!.mins}'
                        //           : '${twoDigits(minutes)}:${twoDigits(seconds)} ${AppLocalizations.of(context)!.mins}',
                        //       textStyle: Theme.of(context).textTheme.bodySmall,
                        //     ),
                        //   ],
                        // ),
                        SizedBox(height: size.width * 0.04),
                        MyText(
                          text: AppLocalizations.of(context)!.bookingDetails,
                          // textStyle: Theme.of(context)
                          //     .textTheme
                          //     .bodySmall!
                          //     .copyWith(color: Theme.of(context).disabledColor),
                          textStyle: Theme.of(context).textTheme.bodyMedium!.copyWith(
                              color: Theme.of(context).primaryColorDark,
                              fontWeight: FontWeight.bold),
                        ),
                        SizedBox(height: size.width * 0.03),
                        Container(
                          decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(10),
                              border:
                                  Border.all(width: 1, color: AppColors.borderColor)),
                          child: Padding(
                            padding:
                                const EdgeInsets.symmetric(vertical: 10, horizontal: 5),
                            child: Column(
                              children: [
                                ListView.builder(
                                    itemCount: bookingBloc
                                        .pickUpAddressList
                                        .length,
                                    shrinkWrap: true,
                                    physics: const NeverScrollableScrollPhysics(),
                                    padding: EdgeInsets.zero,
                                    itemBuilder: (context, index) {
                                      final address = bookingBloc
                                          .pickUpAddressList
                                          .elementAt(index);

                                      String senderName = '';
                                      String senderMobile = '';

                                      if (address.name != null &&
                                          address.name!.trim().isNotEmpty) {
                                        senderName = address.name!.trim();
                                      } else if (bookingBloc.requestData?.pickupPocName.isNotEmpty ?? false) {
                                        senderName = bookingBloc.requestData!.pickupPocName.trim();
                                      } else {
                                        senderName = bookingBloc.userData?.name ??
                                            accUserData?.name ??
                                            '';
                                      }

                                      if (address.number != null &&
                                          address.number!.trim().isNotEmpty) {
                                        senderMobile = address.number!.trim();
                                      } else if (bookingBloc.requestData?.pickupPocMobile.isNotEmpty ?? false) {
                                        senderMobile = bookingBloc.requestData!.pickupPocMobile.trim();
                                      } else {
                                        senderMobile = bookingBloc.userData?.mobile ??
                                            accUserData?.mobile ??
                                            '';
                                      }

                                      return Container(
                                        decoration: BoxDecoration(
                                          // color: Theme.of(context)
                                          //     .disabledColor
                                          //     .withAlpha((0.1 * 255).toInt()),
                                          borderRadius: BorderRadius.circular(5),
                                        ),
                                        child: Padding(
                                          padding: const EdgeInsets.all(5),
                                          child: Row(
                                            crossAxisAlignment: CrossAxisAlignment.end,
                                            children: [
                                              Padding(
                                                padding: EdgeInsets.symmetric(
                                                    horizontal: size.width * 0.01),
                                                child: const PickupIcon(),
                                              ),
                                              Expanded(
                                                child: Column(
                                                  children: [
                                                    if (senderName.isNotEmpty || senderMobile.isNotEmpty)
                                                      Row(
                                                        children: [
                                                          if (senderName.isNotEmpty)
                                                            MyText(
                                                              text: senderMobile.isNotEmpty
                                                                  ? '$senderName • '
                                                                  : senderName,
                                                              textStyle: const TextStyle(
                                                                  fontSize: 12,
                                                                  fontWeight:
                                                                      FontWeight.bold),
                                                            ),
                                                          if (senderMobile.isNotEmpty)
                                                            MyText(
                                                              text: senderMobile,
                                                              textStyle:
                                                                  const TextStyle(fontSize: 12),
                                                            )
                                                        ],
                                                      ),
                                                    MyText(
                                                      text: address.address,
                                                    ),
                                                  ],
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                      );
                                    }),
                                SizedBox(height: size.width * 0.01),
                                ListView.builder(
                                    itemCount: bookingBloc
                                        .dropAddressList
                                        .length,
                                    shrinkWrap: true,
                                    physics: const NeverScrollableScrollPhysics(),
                                    padding: EdgeInsets.zero,
                                    itemBuilder: (context, index) {
                                      final address = bookingBloc
                                          .dropAddressList
                                          .elementAt(index);

                                      String receiverName = '';
                                      String receiverMobile = '';

                                      // 1. From AddressModel (saved when confirming delivery instructions)
                                      if (address.name != null &&
                                          address.name!.trim().isNotEmpty) {
                                        receiverName = address.name!.trim();
                                      } else if (bookingBloc.requestData != null) {
                                        // 2. From requestData / requestStops
                                        if (bookingBloc.requestData!.requestStops != null &&
                                            bookingBloc.requestData!.requestStops.data is List &&
                                            bookingBloc.requestData!.requestStops.data.length > index &&
                                            (bookingBloc.requestData!.requestStops.data[index].pocName ?? '')
                                                .toString()
                                                .trim()
                                                .isNotEmpty) {
                                          receiverName = bookingBloc
                                              .requestData!.requestStops.data[index].pocName
                                              .toString()
                                              .trim();
                                        } else if (bookingBloc.requestData!.dropPocName.trim().isNotEmpty) {
                                          receiverName = bookingBloc.requestData!.dropPocName.trim();
                                        }
                                      }

                                      if (receiverName.isEmpty &&
                                          bookingBloc.receiverNameController.text.trim().isNotEmpty) {
                                        receiverName = bookingBloc.receiverNameController.text.trim();
                                      }

                                      if (address.number != null &&
                                          address.number!.trim().isNotEmpty) {
                                        receiverMobile = address.number!.trim();
                                      } else if (bookingBloc.requestData != null) {
                                        if (bookingBloc.requestData!.requestStops != null &&
                                            bookingBloc.requestData!.requestStops.data is List &&
                                            bookingBloc.requestData!.requestStops.data.length > index &&
                                            (bookingBloc.requestData!.requestStops.data[index].pocMobile ?? '')
                                                .toString()
                                                .trim()
                                                .isNotEmpty) {
                                          receiverMobile = bookingBloc
                                              .requestData!.requestStops.data[index].pocMobile
                                              .toString()
                                              .trim();
                                        } else if (bookingBloc.requestData!.dropPocMobile.trim().isNotEmpty) {
                                          receiverMobile = bookingBloc.requestData!.dropPocMobile.trim();
                                        }
                                      }

                                      if (receiverMobile.isEmpty &&
                                          bookingBloc.receiverMobileController.text.trim().isNotEmpty) {
                                        receiverMobile = bookingBloc.receiverMobileController.text.trim();
                                      }

                                      // 3. Fallback to logged-in user if isMyself or not delivery
                                      if (receiverName.isEmpty &&
                                          (bookingBloc.isMyself || bookingBloc.transportType != 'delivery')) {
                                        receiverName = bookingBloc.userData?.name ??
                                            accUserData?.name ??
                                            '';
                                      }
                                      if (receiverMobile.isEmpty &&
                                          (bookingBloc.isMyself || bookingBloc.transportType != 'delivery')) {
                                        receiverMobile = bookingBloc.userData?.mobile ??
                                            accUserData?.mobile ??
                                            '';
                                      }

                                      // 4. Default fallback to user profile if still empty
                                      if (receiverName.isEmpty) {
                                        receiverName = bookingBloc.userData?.name ??
                                            accUserData?.name ??
                                            '';
                                      }
                                      if (receiverMobile.isEmpty) {
                                        receiverMobile = bookingBloc.userData?.mobile ??
                                            accUserData?.mobile ??
                                            '';
                                      }

                                      return Container(
                                        decoration: BoxDecoration(
                                          // color: Theme.of(context)
                                          //     .disabledColor
                                          //     .withAlpha((0.1 * 255).toInt()),
                                          borderRadius: BorderRadius.circular(5),
                                        ),
                                        child: Padding(
                                          padding: const EdgeInsets.all(8),
                                          child: Row(
                                            crossAxisAlignment: CrossAxisAlignment.end,
                                            children: [
                                              Padding(
                                                padding: EdgeInsets.symmetric(
                                                    horizontal: size.width * 0.01),
                                                child: const Icon(Icons.place_rounded,
                                                    size: 20, color: AppColors.red),
                                              ),
                                              Expanded(
                                                child: Column(
                                                  children: [
                                                    if (receiverName.isNotEmpty || receiverMobile.isNotEmpty)
                                                      Row(
                                                        children: [
                                                          if (receiverName.isNotEmpty)
                                                            MyText(
                                                              text: receiverMobile.isNotEmpty
                                                                  ? '$receiverName • '
                                                                  : receiverName,
                                                              textStyle: const TextStyle(
                                                                  fontSize: 12,
                                                                  fontWeight:
                                                                      FontWeight.bold),
                                                            ),
                                                          if (receiverMobile.isNotEmpty)
                                                            MyText(
                                                              text: receiverMobile,
                                                              textStyle:
                                                                  const TextStyle(fontSize: 12),
                                                            )
                                                        ],
                                                      ),
                                                    MyText(
                                                      text: address.address,
                                                    ),
                                                  ],
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                      );
                                    }),
                              ],
                            ),
                          ),
                        ),
                        SizedBox(height: size.width * 0.05),
                        if (context.read<BookingBloc>().requestData != null) ...[
                          MyText(
                            text: AppLocalizations.of(context)!.tripDetails,
                            textStyle: Theme.of(context).textTheme.bodyMedium!.copyWith(
                                color: Theme.of(context).primaryColorDark,
                                fontWeight: FontWeight.bold),
                          ),
                          SizedBox(height: size.width * 0.03),
                          Container(
                            decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(10),
                                border:
                                    Border.all(width: 1, color: AppColors.borderColor)),
                            child: Padding(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 16, vertical: 4),
                              child: Row(
                                children: [
                                  Center(
                                    child: CachedNetworkImage(
                                      imageUrl: context
                                          .read<BookingBloc>()
                                          .requestData!
                                          .vehicleTypeImage,
                                      height: size.width * 0.1,
                                      fit: BoxFit.cover,
                                      placeholder: (context, url) => const Center(
                                        child: Loader(),
                                      ),
                                      errorWidget: (context, url, error) =>
                                          const Center(
                                        child: Text(""),
                                      ),
                                    ),
                                  ),
                                  SizedBox(width: size.width * 0.02),
                                  MyText(
                                    text: context
                                        .read<BookingBloc>()
                                        .requestData!
                                        .vehicleTypeName,
                                    textStyle: Theme.of(context)
                                        .textTheme
                                        .bodyMedium!
                                        .copyWith(),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                        SizedBox(height: size.width * 0.03),
                        MyText(
                          text: AppLocalizations.of(context)!.payment,
                          textStyle: Theme.of(context).textTheme.bodyMedium!.copyWith(
                              color: Theme.of(context).primaryColorDark,
                              fontWeight: FontWeight.bold),
                        ),
                        SizedBox(height: size.width * 0.03),
                        Container(
                          decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(10),
                              border:
                                  Border.all(width: 1, color: AppColors.borderColor)),
                          child: Padding(
                            padding:
                                const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                            child: Row(
                              children: [
                                Icon(
                                    context.read<BookingBloc>().isSavedCardChoose
                                        ? Icons.credit_card_rounded
                                        : context
                                                    .read<BookingBloc>()
                                                    .selectedPaymentType ==
                                                'cash'
                                            ? Icons.payments_outlined
                                            : context
                                                        .read<BookingBloc>()
                                                        .selectedPaymentType ==
                                                    'card'
                                                ? Icons.credit_card_rounded
                                                : Icons.account_balance_wallet_outlined,
                                    color: Theme.of(context).primaryColorDark),
                                SizedBox(width: size.width * 0.05),
                                MyText(
                                  text: context.read<BookingBloc>().isSavedCardChoose
                                      ? 'Card'
                                      : context.read<BookingBloc>().selectedPaymentType,
                                  textStyle: Theme.of(context)
                                      .textTheme
                                      .bodyMedium!
                                      .copyWith(),
                                ),
                              ],
                            ),
                          ),
                        ),
                        // MyText(
                        //   text: AppLocalizations.of(context)!.manageRide,
                        //   textStyle: Theme.of(context).textTheme.bodyMedium!.copyWith(
                        //       color: Theme.of(context).primaryColorDark,
                        //       fontWeight: FontWeight.bold),
                        // ),
                        SizedBox(height: size.width * 0.03),
                        InkWell(
                          onTap: () => cancelBookingSheet(context: context, size: size),
                          child: Container(
                            decoration: BoxDecoration(
                              color: AppColors.red,
                              borderRadius: BorderRadius.circular(5),
                            ),
                            child: Padding(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 16, vertical: 6),
                              child: Column(
                                children: [
                                  Row(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      const Icon(Icons.cancel_outlined,
                                          color: AppColors.white),
                                      SizedBox(width: size.width * 0.025),
                                      MyText(
                                        text: AppLocalizations.of(context)!.cancelTrip,
                                        textStyle: Theme.of(context)
                                            .textTheme
                                            .bodyMedium!
                                            .copyWith(
                                                fontWeight: FontWeight.bold,
                                                color: AppColors.white),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                );
            }
          )
         ,
        );
      },
    );
  }
}
