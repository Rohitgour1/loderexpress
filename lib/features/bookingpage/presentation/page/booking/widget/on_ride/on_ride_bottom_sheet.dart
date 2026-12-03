import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:restart_tagxi/core/utils/custom_button.dart';
import 'package:share_plus/share_plus.dart';

import '../../../../../../../common/common.dart';
import '../../../../../../../common/pickup_icon.dart';
import '../../../../../../../core/utils/custom_divider.dart';
import '../../../../../../../core/utils/custom_loader.dart';
import '../../../../../../../core/utils/custom_text.dart';
import '../../../../../../../core/utils/custom_snack_bar.dart';
import '../../../../../../../core/utils/functions.dart';
import '../../../../../../../l10n/app_localizations.dart';
import '../../../../../../account/application/acc_bloc.dart';
import '../../../../../application/booking_bloc.dart';
import 'package:google_fonts/google_fonts.dart';
import 'onride_payment_gateway_widget.dart';

class OnRideBottomSheet extends StatelessWidget {
  const OnRideBottomSheet({super.key});

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    return BlocBuilder<BookingBloc, BookingState>(
      builder: (context, state) {
        final bookingBloc = context.read<BookingBloc>();
        return Container(
          color: Colors.transparent,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Container(
                width: size.width,
                decoration: BoxDecoration(
                  color: Theme.of(context).scaffoldBackgroundColor,
                  borderRadius: const BorderRadius.only(
                    topLeft: Radius.circular(30),
                    topRight: Radius.circular(30),
                  ),
                ),
                child: (bookingBloc.requestData != null &&
                        bookingBloc.driverData != null)
                    ? Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          SizedBox(height: size.width * 0.03),
                          const CustomDivider(),
                          SizedBox(height: size.width * 0.03),
                          Container(
                            padding: EdgeInsets.all(size.width * 0.05),
                            margin: EdgeInsets.only(
                                left: size.width * 0.05,
                                right: size.width * 0.05),
                            width: size.width,
                            decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(10),
                                border: Border.all(
                                    width: 1, color: AppColors.grey)),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Expanded(
                                  child: MyText(
                                      text: ((bookingBloc.requestData != null &&
                                              bookingBloc
                                                      .requestData!.acceptedAt !=
                                                  '' &&
                                              bookingBloc
                                                      .requestData!.arrivedAt ==
                                                  "" &&
                                              bookingBloc.requestData!
                                                      .isTripStart ==
                                                  0))
                                          ? AppLocalizations.of(context)!
                                              .onTheWay
                                          : (bookingBloc.tripFlowStage ==
                                                  'loading')
                                              ? AppLocalizations.of(context)!
                                                  .loadingInProgress
                                              : (bookingBloc.tripFlowStage ==
                                                      'unloading')
                                                  ? AppLocalizations.of(context)!
                                                      .unloadingInProgressAt(
                                                      _getCurrentDestinationShortName(
                                                          context, bookingBloc),
                                                    )
                                                  : AppLocalizations.of(context)!
                                                      .reachingDestination(
                                                      _getCurrentDestinationShortName(
                                                          context, bookingBloc),
                                                    ),
                                      maxLines: 1,
                                      textStyle:
                                          Theme.of(context)
                                              .textTheme
                                              .bodyLarge!
                                              .copyWith(
                                                  color: Theme.of(context)
                                                      .primaryColorDark,
                                                  fontWeight: FontWeight.bold)),
                                ),
                                if ((bookingBloc.requestData != null &&
                                    bookingBloc.requestData!.acceptedAt != '' &&
                                    bookingBloc.requestData!.arrivedAt != "" &&
                                    (bookingBloc.requestData!.isTripStart ==
                                            0 ||
                                        (bookingBloc.requestData!
                                                    .transportType ==
                                                'delivery' &&
                                            bookingBloc
                                                    .requestData!.isTripStart ==
                                                1)) &&
                                    bookingBloc.requestData!.showOtpFeature))
                                  Container(
                                    padding:
                                        const EdgeInsets.fromLTRB(10, 5, 10, 5),
                                    decoration: BoxDecoration(
                                        borderRadius: BorderRadius.circular(10),
                                        color: AppColors.greyHeader),
                                    child: Row(
                                      children: [
                                        MyText(
                                          text: 'OTP ',
                                          textStyle: Theme.of(context)
                                              .textTheme
                                              .bodyMedium!
                                              .copyWith(
                                                color: (Theme.of(context)
                                                            .brightness ==
                                                        Brightness.light)
                                                    ? AppColors.white
                                                    : AppColors.black,
                                              ),
                                        ),
                                        MyText(
                                          text: bookingBloc.requestData!.rideOtp
                                              .toString(),
                                          textStyle: Theme.of(context)
                                              .textTheme
                                              .bodyLarge!
                                              .copyWith(
                                                  color: (Theme.of(context)
                                                              .brightness ==
                                                          Brightness.light)
                                                      ? AppColors.black
                                                      : AppColors.white,
                                                  fontWeight: FontWeight.bold),
                                        ),
                                      ],
                                    ),
                                  )
                              ],
                            ),
                          ),
                          _buildTripFlowTimerCard(context, bookingBloc, size),
                          SizedBox(height: size.width * 0.03),
                          if (bookingBloc.requestData != null &&
                              bookingBloc.requestData!.isTripStart == 0) ...[
                            Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              crossAxisAlignment: CrossAxisAlignment.center,
                              children: [
                                SizedBox(
                                  width: size.width * 0.65,
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.center,
                                    children: [
                                      Column(
                                        children: [
                                          (bookingBloc.requestData!
                                                          .acceptedAt !=
                                                      '' &&
                                                  bookingBloc.requestData!
                                                          .arrivedAt ==
                                                      '' &&
                                                  bookingBloc.requestData!
                                                          .isTripStart ==
                                                      0)
                                              ? MyText(
                                                  text: AppLocalizations.of(
                                                          context)!
                                                      .driverArriveText
                                                      .replaceAll('**',
                                                          '${(bookingBloc.duration.isNotEmpty && bookingBloc.duration != '0' && bookingBloc.duration != '0.0') ? double.parse(bookingBloc.duration).toStringAsFixed(0) : 2}'),
                                                  textStyle: Theme.of(context)
                                                      .textTheme
                                                      .bodySmall!,
                                                  maxLines: 2,
                                                  textAlign: TextAlign.center,
                                                )
                                              : (bookingBloc.requestData!
                                                              .acceptedAt !=
                                                          '' &&
                                                      bookingBloc.requestData!
                                                              .arrivedAt !=
                                                          '' &&
                                                      bookingBloc.requestData!
                                                              .isTripStart ==
                                                          0)
                                                  ? (bookingBloc.requestData!
                                                                  .isBidRide ==
                                                              1 ||
                                                          bookingBloc
                                                              .requestData!
                                                              .isRental)
                                                      ? MyText(
                                                          text: AppLocalizations
                                                                  .of(context)!
                                                              .driverArrivedLocation,
                                                          textStyle:
                                                              Theme.of(context)
                                                                  .textTheme
                                                                  .bodySmall!,
                                                          textAlign:
                                                              TextAlign.center,
                                                        )
                                                      : MyText(
                                                          text: (bookingBloc
                                                                          .requestData!
                                                                          .freeWaitingTimeInMinsBeforeTripStart ==
                                                                      0 &&
                                                                  bookingBloc
                                                                          .requestData!
                                                                          .freeWaitingTimeInMinsAfterTripStart ==
                                                                      0)
                                                              ? AppLocalizations
                                                                      .of(
                                                                          context)!
                                                                  .waitingChargeText
                                                                  .replaceAll(
                                                                      '*',
                                                                      '${bookingBloc.requestData!.requestedCurrencySymbol} ${(bookingBloc.requestData!.waitingCharge % 1 == 0) ? bookingBloc.requestData!.waitingCharge.toInt() : bookingBloc.requestData!.waitingCharge}')
                                                              : getWaitingChargeAndTime(
                                                                  context:
                                                                      context,
                                                                  bookingBloc:
                                                                      bookingBloc),
                                                          textStyle:
                                                              Theme.of(context)
                                                                  .textTheme
                                                                  .bodySmall!,
                                                          maxLines: 2,
                                                          textAlign:
                                                              TextAlign.center,
                                                        )
                                                  : MyText(
                                                      text: AppLocalizations.of(
                                                              context)!
                                                          .reachingDestinationInMinutes
                                                          .replaceAll('***',
                                                              '${(bookingBloc.duration.isNotEmpty && bookingBloc.duration != '0' && bookingBloc.duration != '0.0') ? double.parse(bookingBloc.duration).toStringAsFixed(0) : 2}'),
                                                      textStyle:
                                                          Theme.of(context)
                                                              .textTheme
                                                              .bodySmall!,
                                                      textAlign:
                                                          TextAlign.center,
                                                    ),
                                        ],
                                      ),
                                    ],
                                  ),
                                ),
                                if ((bookingBloc.requestData != null &&
                                        bookingBloc.requestData!.acceptedAt !=
                                            '' &&
                                        bookingBloc.requestData!.arrivedAt !=
                                            "" &&
                                        bookingBloc.requestData!.isCompleted ==
                                            0) &&
                                    bookingBloc.waitingTime > 0 &&
                                    bookingBloc.requestData!.isBidRide == 0 &&
                                    !bookingBloc.requestData!.isRental)
                                  SizedBox(
                                    width: size.width * 0.25,
                                    child: Padding(
                                      padding: const EdgeInsets.symmetric(
                                          horizontal: 5.0),
                                      child: Stack(
                                        alignment:
                                            AlignmentDirectional.bottomCenter,
                                        children: [
                                          Image.asset(
                                            AppImages.waitingTime,
                                            color:
                                                Theme.of(context).disabledColor,
                                            width: size.width * 0.098,
                                            fit: BoxFit.contain,
                                          ),
                                          Positioned(
                                              child: Container(
                                                  margin: const EdgeInsets.only(
                                                      bottom: 5),
                                                  decoration: BoxDecoration(
                                                    borderRadius:
                                                        const BorderRadius.all(
                                                            Radius.circular(5)),
                                                    boxShadow: [
                                                      BoxShadow(
                                                          color:
                                                              Theme.of(context)
                                                                  .shadowColor,
                                                          spreadRadius: 1,
                                                          blurRadius: 1)
                                                    ],
                                                    color: AppColors.white,
                                                  ),
                                                  padding: const EdgeInsets
                                                      .symmetric(
                                                      horizontal: 4,
                                                      vertical: 2),
                                                  child: _buildTimer(
                                                      context: context,
                                                      bookingBloc:
                                                          bookingBloc)))
                                        ],
                                      ),
                                    ),
                                  ),
                              ],
                            ),
                          ],
                          SizedBox(height: size.width * 0.03),
                          Container(
                            padding: EdgeInsets.all(size.width * 0.05),
                            margin: EdgeInsets.only(
                                left: size.width * 0.05,
                                right: size.width * 0.05),
                            width: size.width,
                            decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(10),
                                border: Border.all(
                                    width: 1, color: AppColors.grey)),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Padding(
                                  padding:
                                      const EdgeInsets.symmetric(vertical: 8.0),
                                  child: Row(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      const PickupIcon(),
                                      SizedBox(width: size.width * 0.02),
                                      Expanded(
                                          child: MyText(
                                              maxLines: 3,
                                              text: bookingBloc
                                                  .requestData!.pickAddress)),
                                    ],
                                  ),
                                ),
                                if (bookingBloc.requestData!.transportType ==
                                        'delivery' &&
                                    bookingBloc.requestData!
                                        .pickupPocInstruction.isNotEmpty)
                                  Column(
                                    children: [
                                      SizedBox(
                                        width: size.width * 0.8,
                                        child: MyText(
                                          text:
                                              '${AppLocalizations.of(context)!.instructions}: ',
                                          textStyle: Theme.of(context)
                                              .textTheme
                                              .bodySmall!
                                              .copyWith(
                                                  fontWeight: FontWeight.bold),
                                        ),
                                      ),
                                      SizedBox(height: size.width * 0.01),
                                      SizedBox(
                                        width: size.width * 0.8,
                                        child: MyText(
                                            text: bookingBloc.requestData!
                                                .pickupPocInstruction,
                                            maxLines: 5,
                                            textStyle: Theme.of(context)
                                                .textTheme
                                                .bodySmall),
                                      ),
                                      SizedBox(height: size.width * 0.01),
                                    ],
                                  ),
                                if (!bookingBloc.requestData!.isRental &&
                                    bookingBloc.requestData!.requestStops.data
                                        .isNotEmpty)
                                  ListView.builder(
                                    itemCount: bookingBloc
                                        .requestData!.requestStops.data.length,
                                    shrinkWrap: true,
                                    physics:
                                        const NeverScrollableScrollPhysics(),
                                    padding: EdgeInsets.zero,
                                    itemBuilder: (context, index) {
                                      return Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Padding(
                                            padding: const EdgeInsets.symmetric(
                                                vertical: 8.0),
                                            child: Row(
                                              crossAxisAlignment:
                                                  CrossAxisAlignment.start,
                                              children: [
                                                const DropIcon(),
                                                SizedBox(
                                                    width: size.width * 0.02),
                                                Expanded(
                                                  child: MyText(
                                                      maxLines: 2,
                                                      text: bookingBloc
                                                          .requestData!
                                                          .requestStops
                                                          .data[index]
                                                          .address),
                                                ),
                                                if (bookingBloc
                                                    .requestData!
                                                    .requestStops
                                                    .data[index]
                                                    .isCompleted) ...[
                                                  Container(
                                                    padding: const EdgeInsets
                                                        .symmetric(
                                                        horizontal: 6,
                                                        vertical: 2),
                                                    decoration: BoxDecoration(
                                                      color: Colors.green
                                                          .withOpacity(0.1),
                                                      borderRadius:
                                                          BorderRadius.circular(
                                                              4),
                                                      border: Border.all(
                                                          color: Colors.green,
                                                          width: 0.5),
                                                    ),
                                                    child: MyText(
                                                      text: AppLocalizations.of(
                                                              context)!
                                                          .completed,
                                                      textStyle:
                                                          const TextStyle(
                                                        color: Colors.green,
                                                        fontSize: 10,
                                                        fontWeight:
                                                            FontWeight.bold,
                                                      ),
                                                    ),
                                                  ),
                                                ] else if (_canAddOrEditLocation(
                                                        bookingBloc)) ...[
                                                  SizedBox(
                                                      width: size.width * 0.01),
                                                  InkWell(
                                                    onTap: () {
                                                      bookingBloc.add(
                                                          EditLocationEvent(
                                                              requestData:
                                                                  bookingBloc
                                                                      .requestData));
                                                    },
                                                    child: const Icon(
                                                        Icons.edit_outlined,
                                                        size: 20),
                                                  ),
                                                ]
                                              ],
                                            ),
                                          ),
                                          if (bookingBloc.requestData!
                                                      .transportType ==
                                                  'delivery' &&
                                              bookingBloc
                                                  .requestData!
                                                  .requestStops
                                                  .data[index]
                                                  .pocInstruction
                                                  .isNotEmpty)
                                            Column(
                                              children: [
                                                SizedBox(
                                                    height: size.width * 0.02),
                                                SizedBox(
                                                  width: size.width * 0.8,
                                                  child: MyText(
                                                    text:
                                                        '${AppLocalizations.of(context)!.instructions}: ',
                                                    textStyle: Theme.of(context)
                                                        .textTheme
                                                        .bodySmall!
                                                        .copyWith(
                                                            fontWeight:
                                                                FontWeight
                                                                    .bold),
                                                  ),
                                                ),
                                                SizedBox(
                                                    height: size.width * 0.01),
                                                SizedBox(
                                                  width: size.width * 0.8,
                                                  child: MyText(
                                                      text: bookingBloc
                                                          .requestData!
                                                          .requestStops
                                                          .data[index]
                                                          .pocInstruction,
                                                      maxLines: 5,
                                                      textStyle:
                                                          Theme.of(context)
                                                              .textTheme
                                                              .bodySmall),
                                                ),
                                              ],
                                            ),
                                        ],
                                      );
                                    },
                                  ),
                                if (!bookingBloc.requestData!.isRental &&
                                    bookingBloc
                                        .requestData!.requestStops.data.isEmpty)
                                  Padding(
                                    padding: const EdgeInsets.symmetric(
                                        vertical: 8.0),
                                    child: Row(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        const DropIcon(),
                                        SizedBox(width: size.width * 0.02),
                                        Expanded(
                                          child: MyText(
                                              maxLines: 3,
                                              text: bookingBloc.requestData!
                                                      .dropAddress.isNotEmpty
                                                  ? bookingBloc
                                                      .requestData!.dropAddress
                                                  : AppLocalizations.of(context)!
                                                      .destinationAddress),
                                        ),
                                        if (_canAddOrEditLocation(
                                            bookingBloc)) ...[
                                          SizedBox(width: size.width * 0.01),
                                          InkWell(
                                            onTap: () {
                                              bookingBloc.add(EditLocationEvent(
                                                  requestData:
                                                      bookingBloc.requestData));
                                            },
                                            child: const Icon(
                                                Icons.edit_outlined,
                                                size: 20),
                                          ),
                                        ]
                                      ],
                                    ),
                                  ),
                                if (bookingBloc.requestData!.transportType ==
                                        'delivery' &&
                                    !bookingBloc.requestData!.isRental &&
                                    bookingBloc.requestData!.requestStops.data
                                        .isEmpty &&
                                    bookingBloc.requestData!.dropPocInstruction
                                        .isNotEmpty)
                                  Column(
                                    children: [
                                      SizedBox(height: size.width * 0.02),
                                      SizedBox(
                                        width: size.width * 0.8,
                                        child: MyText(
                                          text:
                                              '${AppLocalizations.of(context)!.instructions}: ',
                                          textStyle: Theme.of(context)
                                              .textTheme
                                              .bodySmall!
                                              .copyWith(
                                                  fontWeight: FontWeight.bold),
                                        ),
                                      ),
                                      SizedBox(height: size.width * 0.01),
                                      SizedBox(
                                        width: size.width * 0.8,
                                        child: MyText(
                                            text: bookingBloc.requestData!
                                                .dropPocInstruction,
                                            maxLines: 5,
                                            textStyle: Theme.of(context)
                                                .textTheme
                                                .bodySmall),
                                      ),
                                    ],
                                  ),
                                if (_canAddMoreStops(bookingBloc)) ...[
                                  SizedBox(height: size.width * 0.03),
                                  SizedBox(
                                    width: double.infinity,
                                    height: 42,
                                    child: ElevatedButton.icon(
                                      style: ElevatedButton.styleFrom(
                                        backgroundColor:
                                            Theme.of(context).primaryColor,
                                        foregroundColor: Colors.white,
                                        elevation: 0,
                                        shape: RoundedRectangleBorder(
                                          borderRadius:
                                              BorderRadius.circular(8),
                                        ),
                                      ),
                                      icon: const Icon(
                                          Icons.add_location_alt_outlined,
                                          size: 18,
                                          color: Colors.white),
                                      label: Text(
                                        AppLocalizations.of(context)!.addStop,
                                        style: const TextStyle(
                                          fontSize: 14,
                                          fontWeight: FontWeight.bold,
                                          color: Colors.white,
                                        ),
                                      ),
                                      onPressed: () {
                                        bookingBloc.add(EditLocationEvent(
                                            requestData:
                                                bookingBloc.requestData));
                                      },
                                    ),
                                  ),
                                ],
                              ],
                            ),
                          ),
                          SizedBox(height: size.width * 0.05),
                          Container(
                            padding: EdgeInsets.all(size.width * 0.05),
                            margin: EdgeInsets.only(
                                left: size.width * 0.05,
                                right: size.width * 0.05),
                            width: size.width,
                            decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(10),
                                border: Border.all(
                                    width: 1, color: AppColors.grey)),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Container(
                                  width: size.width,
                                  decoration: BoxDecoration(
                                    borderRadius: BorderRadius.circular(5),
                                  ),
                                  child: Padding(
                                    padding: const EdgeInsets.all(5),
                                    child: Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.spaceBetween,
                                      children: [
                                        Expanded(
                                          child: Column(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            mainAxisAlignment:
                                                MainAxisAlignment.end,
                                            children: [
                                              Row(
                                                crossAxisAlignment:
                                                    CrossAxisAlignment.center,
                                                children: [
                                                  Container(
                                                    height: size.width * 0.1,
                                                    width: size.width * 0.1,
                                                    decoration: BoxDecoration(
                                                        borderRadius:
                                                            BorderRadius
                                                                .circular(20),
                                                        color: Theme.of(context)
                                                            .disabledColor
                                                            .withAlpha(
                                                                (0.2 * 255)
                                                                    .toInt())),
                                                    alignment: Alignment.center,
                                                    child: ClipRRect(
                                                      borderRadius:
                                                          BorderRadius.circular(
                                                              20),
                                                      child: CachedNetworkImage(
                                                        imageUrl: bookingBloc
                                                            .driverData!
                                                            .profilePicture,
                                                        fit: BoxFit.fill,
                                                        placeholder:
                                                            (context, url) =>
                                                                const Center(
                                                          child: Loader(),
                                                        ),
                                                        errorWidget: (context,
                                                                url, error) =>
                                                            const Center(
                                                          child: Text(""),
                                                        ),
                                                      ),
                                                    ),
                                                  ),
                                                  SizedBox(
                                                      width: size.width * 0.02),
                                                  Expanded(
                                                    child: InkWell(
                                                      onTap: () {},
                                                      child: Column(
                                                        crossAxisAlignment:
                                                            CrossAxisAlignment
                                                                .start,
                                                        children: [
                                                          MyText(
                                                            text: bookingBloc
                                                                .driverData!
                                                                .name,
                                                            textStyle: Theme.of(
                                                                    context)
                                                                .textTheme
                                                                .bodyLarge!,
                                                            maxLines: 5,
                                                          ),
                                                          Wrap(
                                                            children: [
                                                              if (bookingBloc
                                                                      .driverData!
                                                                      .rating !=
                                                                  "0") ...[
                                                                Icon(
                                                                  Icons.star,
                                                                  size: 15,
                                                                  color: Theme.of(
                                                                          context)
                                                                      .primaryColor,
                                                                ),
                                                                MyText(
                                                                  text: bookingBloc
                                                                      .driverData!
                                                                      .rating,
                                                                  textStyle: Theme.of(
                                                                          context)
                                                                      .textTheme
                                                                      .bodyMedium!
                                                                      .copyWith(
                                                                          // color: Theme.of(context).primaryColor,
                                                                          fontWeight:
                                                                              FontWeight.w500),
                                                                ),
                                                              ],
                                                              const SizedBox(
                                                                  width: 5),
                                                              if (bookingBloc
                                                                      .driverData!
                                                                      .completedRides !=
                                                                  0)
                                                                Container(
                                                                  width: 1,
                                                                  height: 20,
                                                                  color: Theme.of(
                                                                          context)
                                                                      .disabledColor
                                                                      .withAlpha((0.5 *
                                                                              255)
                                                                          .toInt()),
                                                                ),
                                                              const SizedBox(
                                                                  width: 5),
                                                              if (bookingBloc
                                                                      .driverData!
                                                                      .completedRides !=
                                                                  0)
                                                                MyText(
                                                                  text:
                                                                      '${bookingBloc.driverData!.completedRides} ${AppLocalizations.of(context)!.tripsDone}',
                                                                  textStyle: Theme.of(
                                                                          context)
                                                                      .textTheme
                                                                      .bodySmall!
                                                                      .copyWith(
                                                                        // color: Theme.of(context).primaryColor,
                                                                        fontWeight:
                                                                            FontWeight.bold,
                                                                      ),
                                                                ),
                                                            ],
                                                          ),
                                                        ],
                                                      ),
                                                    ),
                                                  ),
                                                ],
                                              ),
                                              SizedBox(
                                                  height: size.width * 0.01),
                                            ],
                                          ),
                                        ),
                                        SizedBox(width: size.width * 0.03),
                                        Flexible(
                                          child: Column(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.end,
                                            mainAxisAlignment:
                                                MainAxisAlignment.end,
                                            children: [
                                              SizedBox(
                                                height: size.width * 0.15,
                                                width: size.width * 0.15,
                                                child: CachedNetworkImage(
                                                  imageUrl: bookingBloc
                                                      .driverData!
                                                      .vehicleTypeImage
                                                      .toString(),
                                                  height: size.width * 0.15,
                                                  fit: BoxFit.cover,
                                                  placeholder: (context, url) =>
                                                      const Center(
                                                    child: Loader(),
                                                  ),
                                                  errorWidget:
                                                      (context, url, error) =>
                                                          const Center(
                                                    child: Text(""),
                                                  ),
                                                ),
                                              ),
                                              MyText(
                                                text: bookingBloc
                                                    .driverData!.carColor,
                                                textStyle: Theme.of(context)
                                                    .textTheme
                                                    .bodySmall!,
                                              ),
                                              Container(
                                                decoration: BoxDecoration(
                                                    color: Theme.of(context)
                                                        .scaffoldBackgroundColor,
                                                    borderRadius:
                                                        BorderRadius.circular(
                                                            5),
                                                    border: Border.all(
                                                        color: Theme.of(context)
                                                            .primaryColorDark)),
                                                padding:
                                                    const EdgeInsets.symmetric(
                                                        horizontal: 6,
                                                        vertical: 3),
                                                child: MyText(
                                                    text: bookingBloc
                                                        .driverData!.carNumber,
                                                    textStyle: Theme.of(context)
                                                        .textTheme
                                                        .bodySmall),
                                              ),
                                              Wrap(
                                                alignment: WrapAlignment.end,
                                                children: [
                                                  MyText(
                                                    text:
                                                        '${bookingBloc.driverData!.carModelName}|',
                                                    textStyle: Theme.of(context)
                                                        .textTheme
                                                        .bodySmall!,
                                                    maxLines: 1,
                                                  ),
                                                  MyText(
                                                    text: bookingBloc
                                                        .driverData!
                                                        .carMakeName,
                                                    textStyle: Theme.of(context)
                                                        .textTheme
                                                        .bodySmall!,
                                                    maxLines: 1,
                                                  ),
                                                ],
                                              ),
                                            ],
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),

                                if ((bookingBloc.requestData!.transportType ==
                                            'taxi' ||
                                        bookingBloc.requestData!.isOutStation ==
                                            '1' ||
                                        bookingBloc.requestData!.isRental) &&
                                    bookingBloc.requestData!
                                        .pickupPocInstruction.isNotEmpty)
                                  Padding(
                                    padding:
                                        const EdgeInsets.fromLTRB(5, 0, 0, 5),
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        SizedBox(height: size.width * 0.02),
                                        SizedBox(
                                          width: size.width * 0.8,
                                          child: MyText(
                                            text:
                                                '${AppLocalizations.of(context)!.instructions}: ',
                                            textStyle: Theme.of(context)
                                                .textTheme
                                                .bodySmall!
                                                .copyWith(
                                                    fontWeight:
                                                        FontWeight.bold),
                                          ),
                                        ),
                                        SizedBox(height: size.width * 0.01),
                                        SizedBox(
                                          width: size.width * 0.8,
                                          child: MyText(
                                              text: bookingBloc.requestData!
                                                  .pickupPocInstruction,
                                              maxLines: 5,
                                              textStyle: Theme.of(context)
                                                  .textTheme
                                                  .bodySmall),
                                        ),
                                      ],
                                    ),
                                  ),
                                // if (bookingBloc.requestData!
                                //     .requestPreferences.data.isNotEmpty)
                                if (bookingBloc.requestData != null &&
                                    bookingBloc
                                            .requestData!.requestPreferences !=
                                        null &&
                                    bookingBloc.requestData!.requestPreferences
                                        .data.isNotEmpty)
                                  Row(
                                    children: [
                                      MyText(
                                          text:
                                              '${AppLocalizations.of(context)!.preference} : ',
                                          textStyle: Theme.of(context)
                                              .textTheme
                                              .bodySmall!
                                              .copyWith(
                                                  color: Theme.of(context)
                                                      .primaryColorDark,
                                                  fontWeight: FontWeight.w600)),
                                      const SizedBox(
                                        width: 5,
                                      ),
                                      for (int i = 0;
                                          i <
                                              bookingBloc
                                                  .requestData!
                                                  .requestPreferences
                                                  .data
                                                  .length;
                                          i++) ...[
                                        Container(
                                          margin: EdgeInsets.all(
                                              size.width * 0.0025),
                                          width: 16,
                                          height: 16,
                                          decoration: BoxDecoration(
                                            shape: BoxShape.circle,
                                            color: Theme.of(context)
                                                .scaffoldBackgroundColor,
                                          ),
                                          child: CachedNetworkImage(
                                            imageUrl: bookingBloc
                                                .requestData!
                                                .requestPreferences
                                                .data[i]
                                                .icon,
                                            fit: BoxFit.cover,
                                            errorWidget:
                                                (context, url, error) =>
                                                    const Icon(
                                              Icons.error,
                                              size: 16,
                                              color: Colors.red,
                                            ),
                                          ),
                                        ),
                                        if (i !=
                                            bookingBloc
                                                    .requestData!
                                                    .requestPreferences
                                                    .data
                                                    .length -
                                                1) //avoid comma at end
                                          const Text(
                                            ",",
                                            style: TextStyle(
                                                fontSize: 18,
                                                fontWeight: FontWeight.bold),
                                          ),
                                      ]
                                    ],
                                  ),
                                SizedBox(height: size.width * 0.03),
                                if ((bookingBloc.requestData!.isTripStart ==
                                            0 &&
                                        bookingBloc
                                                .requestData!.transportType ==
                                            'taxi') ||
                                    (bookingBloc.requestData!.transportType !=
                                        'taxi')) ...[
                                  //
                                  Row(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      // Chat
                                      _driverActionButton(
                                        context: context,
                                        size: size,
                                        icon: AppImages.messages,
                                        label:
                                            AppLocalizations.of(context)!.chat,
                                        showBadge: bookingBloc
                                                .chatHistoryList.isNotEmpty &&
                                            bookingBloc.chatHistoryList
                                                .where(
                                                  (element) =>
                                                      element.fromType == 2 &&
                                                      element.seen == 0,
                                                )
                                                .isNotEmpty,
                                        onTap: () {
                                          bookingBloc.add(
                                            ChatWithDriverEvent(
                                              requestId:
                                                  bookingBloc.requestData!.id,
                                            ),
                                          );
                                        },
                                      ),

                                      SizedBox(width: size.width * 0.07),

                                      // Call
                                      _driverActionButton(
                                        context: context,
                                        size: size,
                                        icon: AppImages.phone,
                                        label:
                                            AppLocalizations.of(context)!.call,
                                        onTap: () async {
                                          await openUrl(
                                            "tel:${bookingBloc.driverData!.mobile}",
                                          );
                                        },
                                      ),

                                      SizedBox(width: size.width * 0.07),

                                      // Share
                                      _driverActionButton(
                                        context: context,
                                        size: size,
                                        icon: null,
                                        label:
                                            AppLocalizations.of(context)!.share,
                                        customIcon: Icons.share_rounded,
                                        onTap: () async {
                                          await Share.share(
                                            AppLocalizations.of(context)!
                                                .shareDriverDetails(
                                              bookingBloc.driverData!.name,
                                              bookingBloc.driverData!.carColor,
                                              bookingBloc
                                                  .driverData!.carMakeName,
                                              bookingBloc
                                                  .driverData!.carModelName,
                                              bookingBloc.driverData!.carNumber,
                                              '${AppConstants.baseUrl}track/request/${bookingBloc.requestData!.id}',
                                            ),
                                          );
                                        },
                                      ),
                                    ],
                                  ),
                                ],
                              ],
                            ),
                          ),
                          SizedBox(height: size.width * 0.05),
                          Container(
                            margin: EdgeInsets.only(
                                left: size.width * 0.05,
                                right: size.width * 0.05),
                            child: Column(
                              children: [
                                Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          MyText(
                                              text: bookingBloc
                                                      .requestData!.isRental
                                                  ? bookingBloc.requestData!
                                                      .rentalPackageName
                                                  : AppLocalizations.of(
                                                          context)!
                                                      .tripFare,
                                              maxLines: 2,
                                              textAlign: TextAlign.start,
                                              textStyle: Theme.of(context)
                                                  .textTheme
                                                  .bodyMedium!
                                                  .copyWith(
                                                      fontWeight:
                                                          FontWeight.w600)),
                                        Builder(
                                          builder: (context) {
                                            final req = bookingBloc.requestData!;
                                            final currency = req.requestedCurrencySymbol;
                                            final double baseFare = (req.discountedTotal != null &&
                                                    req.discountedTotal.toString().isNotEmpty)
                                                ? (double.tryParse(req.discountedTotal.toString()) ?? req.effectiveFare)
                                                : req.effectiveFare;
                                            final int addedCount = req.calculatedAddedLocationCount;
                                            final double addedCharge = req.calculatedAddedLocationCharge;

                                            return Column(
                                              crossAxisAlignment: CrossAxisAlignment.start,
                                              children: [
                                                MyText(
                                                  text:
                                                      '$currency ${baseFare % 1 == 0 ? baseFare.toInt().toString() : baseFare.toStringAsFixed(2)}',
                                                  textStyle: Theme.of(context)
                                                      .textTheme
                                                      .displayLarge!
                                                      .copyWith(
                                                          fontWeight:
                                                              FontWeight.bold),
                                                ),
                                                if (addedCharge > 0)
                                                  Padding(
                                                    padding: const EdgeInsets.only(top: 4.0),
                                                    child: Wrap(
                                                      spacing: 4,
                                                      runSpacing: 4,
                                                      children: [
                                                        Container(
                                                          padding: const EdgeInsets.symmetric(
                                                              horizontal: 6, vertical: 2),
                                                          decoration: BoxDecoration(
                                                            color: Colors.amber.shade100,
                                                            borderRadius: BorderRadius.circular(4),
                                                            border: Border.all(
                                                                color: Colors.amber.shade700,
                                                                width: 0.5),
                                                          ),
                                                          child: Text(
                                                            AppLocalizations.of(context)!.addedStopsBadge(
                                                                '$currency${addedCharge.toStringAsFixed(0)}',
                                                                addedCount),
                                                            style: TextStyle(
                                                              fontSize: 10,
                                                              fontWeight: FontWeight.w600,
                                                              color: Colors.amber.shade900,
                                                            ),
                                                          ),
                                                        ),
                                                      ],
                                                    ),
                                                  ),
                                              ],
                                            );
                                          },
                                        ),
                                      ],
                                    ),
                                  ),
                                  bookingBloc.requestData!.isPaid == 1
                                        ? Row(
                                            children: [
                                              Icon(
                                                bookingBloc.requestData!
                                                            .paymentOpt ==
                                                        '1'
                                                    ? Icons.payments_outlined
                                                    : bookingBloc.requestData!
                                                                .paymentOpt ==
                                                            '0'
                                                        ? Icons
                                                            .credit_card_rounded
                                                        : Icons
                                                            .account_balance_wallet_outlined,
                                                size: size.width * 0.05,
                                              ),
                                              SizedBox(
                                                width: size.width * 0.025,
                                              ),
                                              MyText(
                                                  text: bookingBloc.requestData!
                                                              .paymentOpt ==
                                                          '1'
                                                      ? AppLocalizations.of(
                                                              context)!
                                                          .cash
                                                      : bookingBloc.requestData!
                                                                  .paymentOpt ==
                                                              '2'
                                                          ? AppLocalizations.of(
                                                                  context)!
                                                              .wallet
                                                          : AppLocalizations.of(
                                                                  context)!
                                                              .online,
                                                  textStyle: Theme.of(context)
                                                      .textTheme
                                                      .bodyLarge!
                                                      .copyWith(
                                                          fontWeight:
                                                              FontWeight.bold)),
                                              const SizedBox(width: 8),
                                              Container(
                                                padding:
                                                    const EdgeInsets.symmetric(
                                                        horizontal: 8,
                                                        vertical: 2),
                                                decoration: BoxDecoration(
                                                  color: AppColors.green
                                                      .withAlpha(
                                                          (0.15 * 255).toInt()),
                                                  borderRadius:
                                                      BorderRadius.circular(4),
                                                  border: Border.all(
                                                      color: AppColors.green,
                                                      width: 0.8),
                                                ),
                                                child: Row(
                                                  mainAxisSize:
                                                      MainAxisSize.min,
                                                  children: [
                                                    const Icon(
                                                        Icons.check_circle,
                                                        size: 13,
                                                        color: AppColors.green),
                                                    const SizedBox(width: 4),
                                                    MyText(
                                                      text: AppLocalizations.of(
                                                              context)!
                                                          .paid,
                                                      textStyle: Theme.of(
                                                              context)
                                                          .textTheme
                                                          .bodySmall!
                                                          .copyWith(
                                                              color: AppColors
                                                                  .green,
                                                              fontWeight:
                                                                  FontWeight
                                                                      .bold,
                                                              fontSize: 11),
                                                    ),
                                                  ],
                                                ),
                                              ),
                                            ],
                                          )
                                        : InkWell(
                                            onTap: () =>
                                                _showUpdatePaymentMethodSheet(
                                                    context, bookingBloc),
                                            borderRadius:
                                                BorderRadius.circular(8),
                                            child: Container(
                                              padding:
                                                  const EdgeInsets.symmetric(
                                                      horizontal: 10,
                                                      vertical: 6),
                                              decoration: BoxDecoration(
                                                color: Theme.of(context)
                                                    .primaryColor
                                                    .withAlpha(
                                                        (0.08 * 255).toInt()),
                                                borderRadius:
                                                    BorderRadius.circular(8),
                                                border: Border.all(
                                                  color: Theme.of(context)
                                                      .primaryColor
                                                      .withAlpha(
                                                          (0.4 * 255).toInt()),
                                                  width: 1,
                                                ),
                                              ),
                                              child: Row(
                                                mainAxisSize: MainAxisSize.min,
                                                children: [
                                                  Icon(
                                                    bookingBloc.requestData!
                                                                .paymentOpt ==
                                                            '1'
                                                        ? Icons
                                                            .payments_outlined
                                                        : bookingBloc
                                                                    .requestData!
                                                                    .paymentOpt ==
                                                                '0'
                                                            ? Icons
                                                                .credit_card_rounded
                                                            : Icons
                                                                .account_balance_wallet_outlined,
                                                    size: size.width * 0.045,
                                                    color: Theme.of(context)
                                                        .primaryColor,
                                                  ),
                                                  SizedBox(
                                                      width: size.width * 0.02),
                                                  MyText(
                                                      text: bookingBloc
                                                                  .requestData!
                                                                  .paymentOpt ==
                                                              '1'
                                                          ? AppLocalizations.of(
                                                                  context)!
                                                              .cash
                                                          : bookingBloc
                                                                      .requestData!
                                                                      .paymentOpt ==
                                                                  '2'
                                                              ? AppLocalizations
                                                                      .of(
                                                                          context)!
                                                                  .wallet
                                                              : AppLocalizations
                                                                      .of(
                                                                          context)!
                                                                  .online,
                                                      textStyle:
                                                          Theme.of(context)
                                                              .textTheme
                                                              .bodyMedium!
                                                              .copyWith(
                                                                fontWeight:
                                                                    FontWeight
                                                                        .bold,
                                                                color: Theme.of(
                                                                        context)
                                                                    .primaryColorDark,
                                                              )),
                                                  const SizedBox(width: 8),
                                                  Container(
                                                    padding: const EdgeInsets
                                                        .symmetric(
                                                        horizontal: 6,
                                                        vertical: 2),
                                                    decoration: BoxDecoration(
                                                      color: Theme.of(context)
                                                          .primaryColor,
                                                      borderRadius:
                                                          BorderRadius.circular(
                                                              4),
                                                    ),
                                                    child: Row(
                                                      mainAxisSize:
                                                          MainAxisSize.min,
                                                      children: [
                                                        Text(
                                                          AppLocalizations.of(
                                                                  context)!
                                                              .change,
                                                          style: const TextStyle(
                                                            fontSize: 10,
                                                            fontWeight:
                                                                FontWeight.w700,
                                                            color: Colors.white,
                                                          ),
                                                        ),
                                                        const SizedBox(width: 2),
                                                        const Icon(
                                                          Icons.arrow_drop_down,
                                                          size: 13,
                                                          color: Colors.white,
                                                        ),
                                                      ],
                                                    ),
                                                  ),
                                                ],
                                              ),
                                            ),
                                          ),
                                  ],
                                ),
                                if (bookingBloc
                                        .additionalChargesReason.isNotEmpty &&
                                    bookingBloc
                                        .additionalChargesAmount.isNotEmpty)
                                  Row(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                    children: [
                                      SizedBox(
                                        width: size.width * 0.5,
                                        child: MyText(
                                            text: bookingBloc
                                                .additionalChargesReason,
                                            maxLines: 5,
                                            textAlign: TextAlign.start,
                                            textStyle: Theme.of(context)
                                                .textTheme
                                                .bodyMedium!
                                                .copyWith(
                                                    fontWeight:
                                                        FontWeight.w600)),
                                      ),
                                      SizedBox(
                                        width: size.width * 0.4,
                                        child: MyText(
                                            text:
                                                '+ ${bookingBloc.requestData!.requestedCurrencySymbol} ${bookingBloc.additionalChargesAmount}',
                                            maxLines: 2,
                                            textAlign: TextAlign.end,
                                            textStyle: Theme.of(context)
                                                .textTheme
                                                .bodyMedium!
                                                .copyWith(
                                                    fontWeight:
                                                        FontWeight.bold)),
                                      ),
                                    ],
                                  )
                              ],
                            ),
                          ),
                          if (bookingBloc.requestData!.transportType ==
                                  'delivery' &&
                              !bookingBloc.payAtDrop &&
                              bookingBloc.requestData!.paymentOpt != '1' &&
                              bookingBloc.requestData!.paymentType != '2' &&
                              bookingBloc.requestData!.isDriverArrived == 1 &&
                              bookingBloc.requestData!.isPaid == 0)
                            Padding(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 20.0, vertical: 10),
                              child: CustomButton(
                                buttonName: AppLocalizations.of(context)!.pay,
                                onTap: () {
                                  final allGateways =
                                      bookingBloc.requestData!.paymentGateways;
                                  final enabledGateways = allGateways
                                      .where((g) => g.enabled == true)
                                      .toList();

                                  if (enabledGateways.length == 1) {
                                    final singleGateway = enabledGateways.first;
                                    final requestData =
                                        bookingBloc.requestData!;
                                    final double baseFare = (requestData.discountedTotal != null &&
                                            requestData.discountedTotal.toString().isNotEmpty)
                                        ? (double.tryParse(requestData.discountedTotal.toString()) ?? requestData.effectiveFare)
                                        : requestData.effectiveFare;
                                    final amount = (baseFare % 1 == 0)
                                        ? baseFare.toInt().toString()
                                        : baseFare.toStringAsFixed(2);

                                    if (singleGateway.gateway
                                        .toLowerCase()
                                        .contains("razorpay")) {
                                      context.read<AccBloc>().add(
                                            RazorpayPayNowEventTrip(
                                              amount: amount,
                                              requestId: requestData.id,
                                            ),
                                          );
                                    } else {
                                      context.read<BookingBloc>().add(
                                            OnRidePaymentWebViewUrlEvent(
                                              currencySymbol: requestData
                                                  .requestedCurrencySymbol,
                                              from: '1',
                                              requestId: requestData.id,
                                              money: amount,
                                              url: singleGateway.url,
                                              userId:
                                                  requestData.userId.toString(),
                                            ),
                                          );
                                    }
                                  } else {
                                    showModalBottomSheet(
                                        context: context,
                                        isScrollControlled: true,
                                        shape: const RoundedRectangleBorder(
                                          borderRadius: BorderRadius.vertical(
                                              top: Radius.circular(20)),
                                        ),
                                        builder: (_) {
                                          return BlocProvider.value(
                                            value: bookingBloc,
                                            child: OnridePaymentGatewayWidget(
                                                cont: context,
                                                walletPaymentGatways:
                                                    bookingBloc.requestData!
                                                        .paymentGateways),
                                          );
                                        });
                                  }
                                },
                              ),
                            )
                          else
                            SizedBox(height: size.width * 0.015),
                          SizedBox(height: size.width * 0.005),
                          if (bookingBloc.requestData!.isTripStart == 0)
                            InkWell(
                              onTap: () {
                                bookingBloc.selectedCancelReason = '';
                                bookingBloc.add(CancelReasonsEvent(
                                    beforeOrAfter: (bookingBloc
                                                .requestData!.isDriverArrived ==
                                            0)
                                        ? 'before'
                                        : 'after'));
                              },
                              child: CustomButton(
                                  width: size.width * 0.9,
                                  buttonColor: AppColors.white,
                                  border: Border.all(
                                    color: AppColors.red,
                                  ),
                                  buttonName:
                                      AppLocalizations.of(context)!.cancelTrip,
                                  style: Theme.of(context)
                                      .textTheme
                                      .bodyMedium!
                                      .copyWith(
                                          fontWeight: FontWeight.bold,
                                          color: AppColors.red)),
                            ),
                          SizedBox(height: size.width * 0.099),
                        ],
                      )
                    : const SizedBox(),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _driverActionButton({
    required BuildContext context,
    required Size size,
    required String? icon,
    required String label,
    required VoidCallback onTap,
    bool showBadge = false,
    IconData? customIcon,
  }) {
    final double buttonSize = size.width * 0.13;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Stack(
          clipBehavior: Clip.none,
          children: [
            Material(
              color: Colors.transparent,
              child: InkWell(
                onTap: onTap,
                borderRadius: BorderRadius.circular(50),
                child: Container(
                  width: buttonSize,
                  height: buttonSize,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: Theme.of(context).colorScheme.surface,
                    border: Border.all(
                      color: AppColors.borderColors,
                      width: 1,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.08),
                        blurRadius: 10,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  alignment: Alignment.center,
                  child: Container(
                    width: buttonSize * 0.68,
                    height: buttonSize * 0.68,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: AppColors.borderColors.withOpacity(0.45),
                    ),
                    alignment: Alignment.center,
                    child: customIcon != null
                        ? Icon(
                            customIcon,
                            size: size.width * 0.055,
                            color: Theme.of(context).primaryColorDark,
                          )
                        : Image.asset(
                            icon!,
                            width: size.width * 0.055,
                            height: size.width * 0.055,
                            color: AppColors.hintColorGrey,
                          ),
                  ),
                ),
              ),
            ),

            // Unread message badge
            if (showBadge)
              Positioned(
                top: -2,
                right: -2,
                child: Container(
                  width: size.width * 0.035,
                  height: size.width * 0.035,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: Theme.of(context).colorScheme.error,
                    border: Border.all(
                      color: Theme.of(context).colorScheme.surface,
                      width: 2,
                    ),
                  ),
                ),
              ),
          ],
        ),
        SizedBox(height: size.height * 0.008),
        Text(
          label,
          style: TextStyle(
            fontSize: size.width * 0.032,
            fontWeight: FontWeight.w500,
            color: Theme.of(context).colorScheme.onSurface,
          ),
        ),
      ],
    );
  }

  Widget _buildTimer(
      {required BuildContext context, required BookingBloc bookingBloc}) {
    int loadingTime = 0;
    final reqData = bookingBloc.requestData;
    final isUnloading =
        reqData != null && reqData.isTripStart == 1 && reqData.arrivedAt != '';
    final dynamicFreeMins = reqData != null
        ? (isUnloading
            ? (reqData.freeWaitingTimeInMinsAfterTripStart > 0
                ? reqData.freeWaitingTimeInMinsAfterTripStart
                : reqData.freeWaitingTimeInMinsBeforeTripStart)
            : (reqData.freeWaitingTimeInMinsBeforeTripStart > 0
                ? reqData.freeWaitingTimeInMinsBeforeTripStart
                : reqData.freeWaitingTimeInMinsAfterTripStart))
        : 0;

    if (dynamicFreeMins > 0) {
      loadingTime = dynamicFreeMins;
    } else {
      final vehicleName = bookingBloc.driverData?.vehicleTypeName ?? '';
      if (vehicleName.toLowerCase().contains('2 wheeler')) {
        loadingTime = 20;
      } else if (vehicleName.toLowerCase().contains('mini 3w')) {
        loadingTime = 25;
      } else if (vehicleName.toLowerCase().contains('e loader')) {
        loadingTime = 40;
      } else if (vehicleName.toLowerCase().contains('3 wheeler')) {
        loadingTime = 50;
      } else if (vehicleName.toLowerCase().contains('tata ace')) {
        loadingTime = 60;
      } else if (vehicleName.toLowerCase().contains('pickup')) {
        loadingTime = 80;
      }
    }
    loadingTime = loadingTime * 60;

    final bool isPaused = (bookingBloc.tripFlowStage != 'loading' &&
            bookingBloc.tripFlowStage != 'unloading') ||
        bookingBloc.isTimerPaused;
    final Color timerColor = isPaused
        ? AppColors.orange
        : ((bookingBloc.waitingTime >= loadingTime)
            ? AppColors.red
            : AppColors.green);

    return MyText(
        text: bookingBloc.formatDuration(bookingBloc.waitingTime),
        maxLines: 1,
        textStyle: Theme.of(context).textTheme.bodySmall!.copyWith(
              color: timerColor,
            ));
  }

  String getWaitingChargeAndTime(
      {required BuildContext context, required BookingBloc bookingBloc}) {
    String loadingTime = '';
    String additionalLoadingTimePrice = '';

    final reqData = bookingBloc.requestData;
    final isUnloading =
        reqData != null && reqData.isTripStart == 1 && reqData.arrivedAt != '';
    final dynamicFreeMins = reqData != null
        ? (isUnloading
            ? (reqData.freeWaitingTimeInMinsAfterTripStart > 0
                ? reqData.freeWaitingTimeInMinsAfterTripStart
                : reqData.freeWaitingTimeInMinsBeforeTripStart)
            : (reqData.freeWaitingTimeInMinsBeforeTripStart > 0
                ? reqData.freeWaitingTimeInMinsBeforeTripStart
                : reqData.freeWaitingTimeInMinsAfterTripStart))
        : 0;
    final dynamicWaitingCharge = reqData?.waitingCharge ?? 0.0;

    if (dynamicFreeMins > 0) {
      loadingTime = dynamicFreeMins.toString();
    }
    if (dynamicWaitingCharge > 0) {
      additionalLoadingTimePrice = (dynamicWaitingCharge % 1 == 0)
          ? dynamicWaitingCharge.toInt().toString()
          : dynamicWaitingCharge.toStringAsFixed(1);
    }

    if (loadingTime.isEmpty || additionalLoadingTimePrice.isEmpty) {
      final vehicleName = bookingBloc.driverData?.vehicleTypeName ?? '';
      if (vehicleName.toLowerCase().contains('2 wheeler')) {
        loadingTime = loadingTime.isEmpty ? '20' : loadingTime;
        additionalLoadingTimePrice = additionalLoadingTimePrice.isEmpty
            ? '2'
            : additionalLoadingTimePrice;
      } else if (vehicleName.toLowerCase().contains('mini 3w')) {
        loadingTime = loadingTime.isEmpty ? '25' : loadingTime;
        additionalLoadingTimePrice = additionalLoadingTimePrice.isEmpty
            ? '2.5'
            : additionalLoadingTimePrice;
      } else if (vehicleName.toLowerCase().contains('e loader')) {
        loadingTime = loadingTime.isEmpty ? '40' : loadingTime;
        additionalLoadingTimePrice = additionalLoadingTimePrice.isEmpty
            ? '2.5'
            : additionalLoadingTimePrice;
      } else if (vehicleName.toLowerCase().contains('3 wheeler')) {
        loadingTime = loadingTime.isEmpty ? '50' : loadingTime;
        additionalLoadingTimePrice = additionalLoadingTimePrice.isEmpty
            ? '3.5'
            : additionalLoadingTimePrice;
      } else if (vehicleName.toLowerCase().contains('tata ace')) {
        loadingTime = loadingTime.isEmpty ? '60' : loadingTime;
        additionalLoadingTimePrice = additionalLoadingTimePrice.isEmpty
            ? '3.5'
            : additionalLoadingTimePrice;
      } else if (vehicleName.toLowerCase().contains('pickup')) {
        loadingTime = loadingTime.isEmpty ? '80' : loadingTime;
        additionalLoadingTimePrice = additionalLoadingTimePrice.isEmpty
            ? '3.5'
            : additionalLoadingTimePrice;
      }
    }

    final currency = reqData?.requestedCurrencySymbol ?? '₹';
    return AppLocalizations.of(context)!
        .arrivedMessage
        .replaceAll('***', '$currency $additionalLoadingTimePrice')
        .replaceAll('*', loadingTime);
  }

  void _showUpdatePaymentMethodSheet(
      BuildContext context, BookingBloc bookingBloc) {
    if (bookingBloc.requestData == null) return;
    final currentOpt = bookingBloc.requestData!.paymentOpt;
    String currentMethod = currentOpt == '1'
        ? 'cash'
        : currentOpt == '2'
            ? 'wallet'
            : 'online';

    final isDark = Theme.of(context).brightness == Brightness.dark;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (sheetContext) {
        String selectedMethod = currentMethod;
        return StatefulBuilder(
          builder: (context, setSheetState) {
            final walletBalance =
                bookingBloc.userData?.wallet.data.amountBalance ?? 0.0;
            final currencySymbol =
                bookingBloc.requestData!.requestedCurrencySymbol;
            final fareAmount = double.tryParse(
                    (bookingBloc.requestData!.isBidRide == 1)
                        ? bookingBloc.requestData!.acceptedRideFare.toString()
                        : bookingBloc.requestData!.requestEtaAmount
                            .toString()) ??
                0.0;

            final hasWalletFeature =
                bookingBloc.userData?.showWalletFeatureOnMobileApp == '1' ||
                    bookingBloc.userData?.wallet != null;

            final options = [
              {
                'key': 'cash',
                'title': AppLocalizations.of(context)!.cash,
                'subtitle': AppLocalizations.of(context)!.payCashDirectlyDriver,
                'icon': Icons.payments_outlined,
              },
              if (hasWalletFeature)
                {
                  'key': 'wallet',
                  'title': AppLocalizations.of(context)!.wallet,
                  'subtitle':
                      AppLocalizations.of(context)!.walletBalanceWithAmount(
                    currencySymbol,
                    walletBalance.toStringAsFixed(2),
                  ),
                  'icon': Icons.account_balance_wallet_outlined,
                  'disabled': walletBalance < fareAmount,
                },
              {
                'key': 'online',
                'title': AppLocalizations.of(context)!.online,
                'subtitle':
                    AppLocalizations.of(context)!.payDigitallyViaMethods,
                'icon': Icons.credit_card_rounded,
              },
            ];

            return Container(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
              decoration: BoxDecoration(
                color: Theme.of(context).scaffoldBackgroundColor,
                borderRadius:
                    const BorderRadius.vertical(top: Radius.circular(20)),
              ),
              child: SafeArea(
                top: false,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Center(
                      child: Container(
                        width: 40,
                        height: 4,
                        decoration: BoxDecoration(
                          color: Colors.grey[400],
                          borderRadius: BorderRadius.circular(2),
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          AppLocalizations.of(context)!.changePaymentMethod,
                          style: GoogleFonts.inter(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: Theme.of(context).primaryColorDark,
                          ),
                        ),
                        IconButton(
                          icon: const Icon(Icons.close, size: 20),
                          padding: EdgeInsets.zero,
                          constraints: const BoxConstraints(),
                          onPressed: () => Navigator.pop(sheetContext),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Text(
                      AppLocalizations.of(context)!.tripFareWithAmount(
                        currencySymbol,
                        fareAmount.toStringAsFixed(2),
                      ),
                      style: GoogleFonts.inter(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: Theme.of(context).primaryColor,
                      ),
                    ),
                    const Divider(height: 20),
                    ...options.map((opt) {
                      final key = opt['key'] as String;
                      final isSelected = selectedMethod == key;
                      final isDisabled = (opt['disabled'] as bool?) ?? false;

                      return Container(
                        margin: const EdgeInsets.only(bottom: 10),
                        decoration: BoxDecoration(
                          color: isSelected
                              ? Theme.of(context)
                                  .primaryColor
                                  .withAlpha((0.08 * 255).toInt())
                              : (isDark ? Colors.grey[900] : Colors.grey[50]),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: isSelected
                                ? Theme.of(context).primaryColor
                                : Theme.of(context).dividerColor,
                            width: isSelected ? 1.5 : 0.8,
                          ),
                        ),
                        child: InkWell(
                          borderRadius: BorderRadius.circular(12),
                          onTap: () {
                            if (isDisabled) {
                              showToast(
                                message: AppLocalizations.of(context)!
                                    .lowWalletBalance,
                              );
                              return;
                            }
                            setSheetState(() {
                              selectedMethod = key;
                            });
                          },
                          child: Padding(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 14, vertical: 12),
                            child: Row(
                              children: [
                                Container(
                                  padding: const EdgeInsets.all(8),
                                  decoration: BoxDecoration(
                                    color: (isSelected
                                            ? Theme.of(context).primaryColor
                                            : Colors.grey)
                                        .withAlpha((0.15 * 255).toInt()),
                                    shape: BoxShape.circle,
                                  ),
                                  child: Icon(
                                    opt['icon'] as IconData,
                                    size: 20,
                                    color: isSelected
                                        ? Theme.of(context).primaryColor
                                        : Theme.of(context).hintColor,
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        opt['title'] as String,
                                        style: GoogleFonts.inter(
                                          fontSize: 14,
                                          fontWeight: FontWeight.w600,
                                          color: isDisabled
                                              ? Theme.of(context).disabledColor
                                              : Theme.of(context)
                                                  .primaryColorDark,
                                        ),
                                      ),
                                      const SizedBox(height: 2),
                                      Text(
                                        opt['subtitle'] as String,
                                        style: GoogleFonts.inter(
                                          fontSize: 11,
                                          color: isDisabled
                                              ? Colors.red.shade400
                                              : Theme.of(context).hintColor,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                Radio<String>(
                                  value: key,
                                  groupValue: selectedMethod,
                                  activeColor: Theme.of(context).primaryColor,
                                  onChanged: isDisabled
                                      ? null
                                      : (val) {
                                          if (val != null) {
                                            setSheetState(() {
                                              selectedMethod = val;
                                            });
                                          }
                                        },
                                ),
                              ],
                            ),
                          ),
                        ),
                      );
                    }),
                    const SizedBox(height: 12),
                    SizedBox(
                      width: double.infinity,
                      height: 46,
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Theme.of(context).primaryColor,
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                        ),
                        onPressed: selectedMethod == currentMethod
                            ? () => Navigator.pop(sheetContext)
                            : () {
                                Navigator.pop(sheetContext);
                                bookingBloc.add(
                                  ChangePaymentMethodEvent(
                                    paymentMethod: selectedMethod,
                                    requestData: bookingBloc.requestData!,
                                  ),
                                );
                              },
                        child: Text(
                          selectedMethod == currentMethod
                              ? AppLocalizations.of(context)!.keepCurrentMethod
                              : AppLocalizations.of(context)!
                                  .updatePaymentMethod,
                          style: GoogleFonts.inter(
                            fontWeight: FontWeight.bold,
                            fontSize: 14,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildTripFlowTimerCard(
      BuildContext context, BookingBloc bookingBloc, Size size) {
    final req = bookingBloc.requestData;
    if (req == null) return const SizedBox.shrink();
    if (req.isCompleted == 1) return const SizedBox.shrink();

    // Determine loading/unloading from tripFlowStage or requestData fallback
    final bool isDriverArrivedPickup =
        (req.arrivedAt != '' || req.isDriverArrived == 1) &&
            req.isTripStart == 0;
    final bool isLoading =
        (bookingBloc.tripFlowStage == 'loading') || isDriverArrivedPickup;

    final bool isDriverArrivedDrop = (req.isTripStart == 1 &&
        (req.isDriverArrived == 1 || bookingBloc.tripFlowStage == 'unloading'));
    final bool isUnloading = (bookingBloc.tripFlowStage == 'unloading') ||
        (isDriverArrivedDrop && bookingBloc.tripFlowStage != 'toDrop');

    final bool isToDrop = (bookingBloc.tripFlowStage == 'toDrop') ||
        (req.isTripStart == 1 && !isUnloading);
    final bool isPaused = bookingBloc.isTimerPaused || isToDrop;

    // Only hide if the driver has NOT arrived at pickup yet (driver still on way to pickup)
    if (!isLoading && !isUnloading && !isToDrop) {
      if (req.arrivedAt == '' && req.isDriverArrived == 0) {
        return const SizedBox.shrink();
      }
    }

    int totalSeconds = bookingBloc.waitingTime;
    if (totalSeconds == 0) {
      if (isLoading && bookingBloc.loadingTimeInSeconds > 0) {
        totalSeconds = bookingBloc.loadingTimeInSeconds;
      } else if (isUnloading && bookingBloc.unloadingTimeInSeconds > 0) {
        totalSeconds = bookingBloc.unloadingTimeInSeconds;
      }
    }

    final duration = Duration(seconds: totalSeconds);
    final formattedTime =
        '${duration.inHours.toString().padLeft(2, '0')}:${(duration.inMinutes % 60).toString().padLeft(2, '0')}:${(duration.inSeconds % 60).toString().padLeft(2, '0')}';

    final shortDest = _getCurrentDestinationShortName(context, bookingBloc);

    int freeMins = isLoading
        ? (bookingBloc.requestData?.freeWaitingTimeInMinsBeforeTripStart ?? 0)
        : (bookingBloc.requestData?.freeWaitingTimeInMinsAfterTripStart ?? 0);
    if (freeMins == 0) {
      freeMins =
          (bookingBloc.requestData?.freeWaitingTimeInMinsBeforeTripStart ?? 0);
    }
    if (freeMins == 0) {
      freeMins = 30;
    }

    final freeSeconds = freeMins * 60;
    final bool isTimerExceeded = freeSeconds > 0 && totalSeconds > freeSeconds;
    final bool isWarning = isPaused || (!isLoading && !isUnloading);
    final Color timerColor = isWarning
        ? AppColors.orange
        : (isTimerExceeded ? AppColors.red : Colors.green);
    final stageColor = isWarning ? AppColors.orange : timerColor;

    final stageTitle = isLoading
        ? AppLocalizations.of(context)!.loadingInProgress.toUpperCase()
        : isUnloading
            ? AppLocalizations.of(context)!
                .unloadingStageTitle(shortDest)
                .toUpperCase()
            : AppLocalizations.of(context)!
                .inTransitToPaused(shortDest)
                .toUpperCase();
    final stageSubtitle = isLoading
        ? AppLocalizations.of(context)!.driverReachedLoadingGoods
        : isUnloading
            ? AppLocalizations.of(context)!
                .driverReachedDestinationGoodsUnloaded(shortDest)
            : AppLocalizations.of(context)!
                .driverOnWayDestinationTimerPaused(shortDest);

    final waitingCharge = bookingBloc.requestData?.waitingCharge ?? 0;
    final currencySymbol =
        bookingBloc.requestData?.requestedCurrencySymbol ?? '₹';

    return Container(
      margin: EdgeInsets.symmetric(
        horizontal: size.width * 0.05,
        vertical: size.width * 0.02,
      ),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: stageColor.withAlpha((0.08 * 255).toInt()),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: stageColor.withAlpha((0.35 * 255).toInt()),
          width: 1.5,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Row(
                  children: [
                    Container(
                      width: 10,
                      height: 10,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: isWarning ? AppColors.orange : stageColor,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        stageTitle,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.bold,
                          letterSpacing: 0.8,
                          color: stageColor,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: timerColor.withAlpha((0.15 * 255).toInt()),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: timerColor.withAlpha((0.4 * 255).toInt()),
                    width: 1,
                  ),
                ),
                child: Text(
                  formattedTime,
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.bold,
                    fontFamily: 'monospace',
                    color: timerColor,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            stageSubtitle,
            style: Theme.of(context).textTheme.bodySmall!.copyWith(
                  fontSize: 12,
                  color: Theme.of(context).primaryColorDark.withOpacity(0.8),
                ),
          ),
          if (freeMins > 0 || waitingCharge > 0) ...[
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 4,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                if (freeMins > 0)
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                    decoration: BoxDecoration(
                      color: timerColor.withAlpha((0.15 * 255).toInt()),
                      borderRadius: BorderRadius.circular(6),
                      border: Border.all(
                        color: timerColor.withAlpha((0.3 * 255).toInt()),
                      ),
                    ),
                    child: Text(
                      isWarning
                          ? (isToDrop
                              ? AppLocalizations.of(context)!.inTransitPaused
                              : AppLocalizations.of(context)!.timerPaused)
                          : (isTimerExceeded
                              ? AppLocalizations.of(context)!.freeTimeExceeded
                              : AppLocalizations.of(context)!
                                  .freeMinutes(freeMins.toString())),
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        color: timerColor,
                      ),
                    ),
                  ),
                if (waitingCharge > 0)
                  Text(
                    AppLocalizations.of(context)!.extraWaitingCharge(
                      currencySymbol,
                      (waitingCharge % 1 == 0)
                          ? waitingCharge.toInt().toString()
                          : waitingCharge.toString(),
                    ),
                    style: const TextStyle(
                      fontSize: 11,
                      color: AppColors.hintColor,
                    ),
                  ),
              ],
            ),
          ],
        ],
      ),
    );
  }

  String _getShortLocationName(BuildContext context, String? address) {
    if (address == null || address.trim().isEmpty) {
      return AppLocalizations.of(context)!.defaultDropLocation;
    }
    final parts = address
        .split(',')
        .map((p) => p.trim())
        .where((p) => p.isNotEmpty)
        .toList();
    if (parts.isEmpty) {
      return AppLocalizations.of(context)!.defaultDropLocation;
    }
    String shortName = parts.first;
    if (shortName.length <= 4 && parts.length > 1) {
      shortName = "${parts[0]}, ${parts[1]}";
    }
    if (shortName.length > 22) {
      shortName = shortName.substring(0, 22).trim();
    }
    return shortName;
  }

  String _getCurrentDestinationShortName(
      BuildContext context, BookingBloc bookingBloc) {
    if (bookingBloc.currentStopAddress.isNotEmpty) {
      return _getShortLocationName(context, bookingBloc.currentStopAddress);
    }
    final req = bookingBloc.requestData;
    if (req != null && !req.isRental && req.requestStops.data.isNotEmpty) {
      for (final stop in req.requestStops.data) {
        if (!stop.isCompleted) {
          return _getShortLocationName(context, stop.address);
        }
      }
    }
    return _getShortLocationName(context, req?.dropAddress);
  }

  bool _canAddOrEditLocation(BookingBloc bookingBloc) {
    final req = bookingBloc.requestData;
    if (req == null) return false;
    if (req.isRental) return false;
    if (req.isCompleted == 1) return false;
    if (req.cancelledRide) return false;
    final bool isAcceptedByDriver = req.acceptedAt.isNotEmpty ||
        bookingBloc.driverData != null ||
        req.isDriverStarted == 1 ||
        req.isDriverArrived == 1 ||
        req.isTripStart == 1;
    return isAcceptedByDriver || req.canAddStopOnTrip || req.enableAddStopOnTrip;
  }

  bool _canAddMoreStops(BookingBloc bookingBloc) {
    if (!_canAddOrEditLocation(bookingBloc)) return false;
    final req = bookingBloc.requestData;
    if (req != null) {
      int stopsCount = 0;
      if (req.requestStops != null && req.requestStops.data is List) {
        stopsCount = (req.requestStops.data as List).length;
      }
      if (stopsCount >= 3 || req.addedLocationCount >= 3) return false;
    }
    return true;
  }
}
