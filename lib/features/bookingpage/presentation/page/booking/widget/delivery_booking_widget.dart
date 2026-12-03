import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:restart_tagxi/common/widgets/add_gstin_bottom_sheet.dart';
import 'package:restart_tagxi/core/utils/custom_button.dart';

import '../../../../../../common/common.dart';
import '../../../../../../common/pickup_icon.dart';
// import '../../../../../../core/utils/custom_divider.dart';
import '../../../../../../core/utils/custom_loader.dart';
import '../../../../../../core/utils/custom_text.dart';
import '../../../../../../l10n/app_localizations.dart';
import '../../../../application/booking_bloc.dart';
import 'bottom/apply_coupons_widget.dart';
import 'bottom/select_payment_widget.dart';

class DeliveryBookingWidget extends StatelessWidget {
  final BuildContext cont;
  final dynamic eta;
  final BookingPageArguments arg;
  const DeliveryBookingWidget(
      {super.key, required this.cont, this.eta, required this.arg});

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.sizeOf(context);
    final bookingBloc = cont.read<BookingBloc>();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!bookingBloc.isGstinLoaded && !bookingBloc.isGstinLoading) {
        bookingBloc.add(GetGstinEvent());
      }
    });
    return BlocProvider.value(
        value: cont.read<BookingBloc>(),
        child: BlocBuilder<BookingBloc, BookingState>(
          builder: (context, state) {
            return AnimatedContainer(
              duration: const Duration(milliseconds: 300),
              decoration: BoxDecoration(
                color: Theme.of(context).scaffoldBackgroundColor,
                borderRadius: const BorderRadius.only(
                  topLeft: Radius.circular(20),
                  topRight: Radius.circular(20),
                ),
                boxShadow: [
                  BoxShadow(
                      offset: const Offset(-1, -2),
                      blurRadius: 10,
                      spreadRadius: 2,
                      color: Theme.of(context).splashColor)
                ],
              ),
              child: Container(
                width: size.width,
                decoration: BoxDecoration(
                  color: Theme.of(context).scaffoldBackgroundColor,
                  borderRadius: const BorderRadius.only(
                    topLeft: Radius.circular(20),
                    topRight: Radius.circular(20),
                  ),
                ),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      // const Center(child: CustomDivider()),
                      SizedBox(height: size.width * 0.04),
                      MyText(
                          text: eta.name.toLowerCase().contains('2 wheeler')
                              ? arg.title
                              : AppLocalizations.of(context)!.sendGoods,
                          textStyle: Theme.of(context).textTheme.displayMedium),
                      SizedBox(height: size.width * 0.06),
                      SizedBox(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Container(
                              decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(10),
                                  border: Border.all(
                                      width: 1, color: AppColors.borderColor)),
                              child: Padding(
                                padding: const EdgeInsets.symmetric(
                                    vertical: 10, horizontal: 5),
                                child: Column(
                                  children: [
                                    ListView.builder(
                                        itemCount: arg.pickupAddressList.length,
                                        shrinkWrap: true,
                                        physics:
                                            const NeverScrollableScrollPhysics(),
                                        padding: EdgeInsets.zero,
                                        itemBuilder: (context, index) {
                                          final address = arg.pickupAddressList
                                              .elementAt(index);
                                          return Container(
                                            decoration: BoxDecoration(
                                              color: Theme.of(context)
                                                  .disabledColor
                                                  .withAlpha(
                                                      (0.1 * 255).toInt()),
                                              borderRadius:
                                                  BorderRadius.circular(5),
                                            ),
                                            child: Padding(
                                              padding: const EdgeInsets.all(8),
                                              child: Row(
                                                children: [
                                                  Padding(
                                                    padding:
                                                        EdgeInsets.symmetric(
                                                            horizontal:
                                                                size.width *
                                                                    0.01),
                                                    child: const PickupIcon(),
                                                  ),
                                                  Expanded(
                                                    child: MyText(
                                                      text: address.address,
                                                      textStyle:
                                                          Theme.of(context)
                                                              .textTheme
                                                              .bodySmall!
                                                              .copyWith(
                                                                  fontSize: 13),
                                                    ),
                                                  ),
                                                ],
                                              ),
                                            ),
                                          );
                                        }),
                                    SizedBox(height: size.width * 0.01),
                                    ListView.builder(
                                        itemCount: arg.stopAddressList.length,
                                        shrinkWrap: true,
                                        physics:
                                            const NeverScrollableScrollPhysics(),
                                        padding: EdgeInsets.zero,
                                        itemBuilder: (context, index) {
                                          final address = arg.stopAddressList
                                              .elementAt(index);
                                          return Container(
                                            margin: EdgeInsets.only(
                                                bottom: size.width * 0.01),
                                            decoration: BoxDecoration(
                                              color: Theme.of(context)
                                                  .disabledColor
                                                  .withAlpha(
                                                      (0.1 * 255).toInt()),
                                              borderRadius:
                                                  BorderRadius.circular(5),
                                            ),
                                            child: Padding(
                                              padding: const EdgeInsets.all(8),
                                              child: Row(
                                                children: [
                                                  Padding(
                                                      padding:
                                                          EdgeInsets.symmetric(
                                                              horizontal:
                                                                  size.width *
                                                                      0.005),
                                                      child: const DropIcon()),
                                                  Expanded(
                                                    child: MyText(
                                                      text: address.address,
                                                      textStyle:
                                                          Theme.of(context)
                                                              .textTheme
                                                              .bodySmall!
                                                              .copyWith(
                                                                  fontSize: 13),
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
                            SizedBox(height: size.width * 0.04),
                            Container(
                              decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(10),
                                  border: Border.all(
                                      width: 1, color: AppColors.borderColor)),
                              child: Padding(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 16, vertical: 10),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.spaceBetween,
                                      children: [
                                        Row(
                                          mainAxisAlignment:
                                              MainAxisAlignment.start,
                                          children: [
                                            Center(
                                              child: CachedNetworkImage(
                                                imageUrl: (context
                                                        .read<BookingBloc>()
                                                        .isRentalRide)
                                                    ? eta.icon
                                                    : eta.vehicleIcon,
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
                                            SizedBox(width: size.width * 0.04),
                                            Column(
                                              crossAxisAlignment:
                                                  CrossAxisAlignment.start,
                                              children: [
                                                MyText(
                                                  text: eta.name,
                                                  textStyle: Theme.of(context)
                                                      .textTheme
                                                      .bodyMedium!
                                                      .copyWith(
                                                          fontWeight:
                                                              FontWeight.bold),
                                                ),
                                              ],
                                            ),
                                          ],
                                        ),
                                        Padding(
                                          padding:
                                              const EdgeInsets.only(top: 8.0),
                                          child: Row(
                                            mainAxisAlignment:
                                                MainAxisAlignment.spaceBetween,
                                            children: [
                                              if (context
                                                  .read<BookingBloc>()
                                                  .nearByEtaVechileList
                                                  .isNotEmpty)
                                                MyText(
                                                  text: context
                                                      .read<BookingBloc>()
                                                      .nearByEtaVechileList
                                                      .elementAt(context
                                                          .read<BookingBloc>()
                                                          .nearByEtaVechileList
                                                          .indexWhere(
                                                              (element) =>
                                                                  element
                                                                      .typeId ==
                                                                  eta.typeId))
                                                      .duration,
                                                  textStyle: Theme.of(context)
                                                      .textTheme
                                                      .bodySmall!,
                                                ),
                                            ],
                                          ),
                                        ),
                                      ],
                                    ),
                                    InkWell(
                                      onTap: () {
                                        context
                                            .read<BookingBloc>()
                                            .draggableScrollableController
                                            .animateTo(
                                                context
                                                    .read<BookingBloc>()
                                                    .draggableScrollableController
                                                    .size,
                                                duration: const Duration(
                                                    milliseconds: 300),
                                                curve: Curves.easeIn);
                                      },
                                      child: Container(
                                        padding: const EdgeInsets.only(
                                            left: 5, right: 5),
                                        decoration: BoxDecoration(
                                            color: Theme.of(context)
                                                .primaryColorLight
                                                .withAlpha((0.2 * 255).toInt()),
                                            borderRadius:
                                                const BorderRadius.all(
                                                    Radius.circular(30))),
                                        child: Padding(
                                          padding: const EdgeInsets.all(3),
                                          child: Row(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            mainAxisSize: MainAxisSize.min,
                                            children: [
                                              const Icon(
                                                  Icons.info_outline_rounded,
                                                  size: 15),
                                              SizedBox(
                                                width: size.width * 0.01,
                                              ),
                                              _buildInfo(context, eta),
                                            ],
                                          ),
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                            SizedBox(height: size.width * 0.04),
                            Container(
                              decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(10),
                                  border: Border.all(
                                      width: 1, color: AppColors.borderColor)),
                              child: Padding(
                                padding: const EdgeInsets.all(8.0),
                                child: Row(
                                  children: [
                                    Image.asset(
                                      AppImages.gst,
                                      width: 30,
                                    ),
                                    SizedBox(width: size.width * 0.03),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          MyText(
                                            text: context
                                                    .read<BookingBloc>()
                                                    .gstin
                                                    .isNotEmpty
                                                ? (context
                                                        .read<BookingBloc>()
                                                        .gstFirmName
                                                        .isNotEmpty
                                                    ? context
                                                        .read<BookingBloc>()
                                                        .gstFirmName
                                                    : context
                                                        .read<BookingBloc>()
                                                        .gstin)
                                                : AppLocalizations.of(context)!
                                                    .haveGSTNumber,
                                            textStyle: Theme.of(context)
                                                .textTheme
                                                .bodyMedium!
                                                .copyWith(
                                                  fontWeight: context
                                                          .read<BookingBloc>()
                                                          .gstin
                                                          .isNotEmpty
                                                      ? FontWeight.w600
                                                      : FontWeight.normal,
                                                ),
                                            maxLines: 1,
                                          ),
                                          MyText(
                                            text: context
                                                    .read<BookingBloc>()
                                                    .gstin
                                                    .isNotEmpty
                                                ? (context
                                                        .read<BookingBloc>()
                                                        .gstFirmName
                                                        .isNotEmpty
                                                    ? 'GSTIN: ${context.read<BookingBloc>().gstin}'
                                                    : AppLocalizations.of(
                                                            context)!
                                                        .haveGSTNumber)
                                                : AppLocalizations.of(context)!
                                                    .updateInEasySteps,
                                            textStyle: Theme.of(context)
                                                .textTheme
                                                .bodySmall!
                                                .copyWith(
                                                    color: Theme.of(context)
                                                        .disabledColor),
                                            maxLines: 1,
                                          ),
                                        ],
                                      ),
                                    ),
                                    CustomButton(
                                      width: size.width * 0.25,
                                      height: 35,
                                      borderRadius: 12,
                                      buttonName: context
                                              .read<BookingBloc>()
                                              .gstin
                                              .isNotEmpty
                                          ? AppLocalizations.of(context)!.edit
                                          : AppLocalizations.of(context)!
                                              .addGSTIn,
                                      border: Border.all(
                                          color:
                                              Theme.of(context).primaryColor),
                                      buttonColor: Colors.transparent,
                                      textColor: Theme.of(context).primaryColor,
                                      onTap: () {
                                        _showAddGSTINBottomSheet(context, arg);
                                      },
                                      // width: size.width * 0.3,
                                    ),
                                  ],
                                ),
                              ),
                            ),
                            SizedBox(height: size.width * 0.04),

                            // Apply Coupon Card
                            if (!context.read<BookingBloc>().isRentalRide &&
                                !context
                                    .read<BookingBloc>()
                                    .showBiddingVehicles) ...[
                              InkWell(
                                onTap: () {
                                  final bookingBloc = context
                                      .read<BookingBloc>(); // Store reference
                                  bookingBloc.promoErrorText = '';
                                  bookingBloc.add(UpdateEvent());
                                  showModalBottomSheet(
                                    context: context,
                                    isScrollControlled: true,
                                    barrierColor: Theme.of(context).shadowColor,
                                    backgroundColor: Theme.of(context)
                                        .scaffoldBackgroundColor,
                                    shape: const RoundedRectangleBorder(
                                      borderRadius: BorderRadius.vertical(
                                        top: Radius.circular(20.0),
                                      ),
                                    ),
                                    builder: (_) {
                                      return BlocProvider.value(
                                        value: bookingBloc,
                                        child: ApplyCouponWidget(
                                          arg: arg,
                                          cont: context,
                                        ),
                                      );
                                    },
                                  );
                                },
                                child: Container(
                                  decoration: BoxDecoration(
                                      borderRadius: BorderRadius.circular(10),
                                      border: Border.all(
                                          width: 1,
                                          color: AppColors.borderColor)),
                                  child: Padding(
                                    padding: const EdgeInsets.all(8.0),
                                    child: Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.spaceBetween,
                                      children: [
                                        Row(
                                          children: [
                                            Icon(Icons.percent_rounded,
                                                color: Theme.of(context)
                                                    .primaryColorDark),
                                            MyText(
                                              text:
                                                  AppLocalizations.of(context)!
                                                      .applyCoupon,
                                              textStyle: Theme.of(context)
                                                  .textTheme
                                                  .bodyMedium!
                                                  .copyWith(
                                                      color: Theme.of(context)
                                                          .primaryColorDark),
                                            ),
                                          ],
                                        ),
                                        Row(
                                          children: [
                                            if (eta.hasDiscount)
                                              MyText(
                                                text: AppLocalizations.of(
                                                        context)!
                                                    .remove,
                                                textStyle: Theme.of(context)
                                                    .textTheme
                                                    .bodyMedium!
                                                    .copyWith(
                                                        color: AppColors.red),
                                              ),
                                            if (!eta.hasDiscount)
                                              const Icon(
                                                  Icons
                                                      .arrow_forward_ios_rounded,
                                                  size: 20)
                                          ],
                                        )
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                              SizedBox(height: size.width * 0.04),
                            ],

                            // Trip Fare Card
                            Container(
                              decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(10),
                                  border: Border.all(
                                      width: 1, color: AppColors.borderColor)),
                              child: Padding(
                                padding: const EdgeInsets.all(8.0),
                                child: Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        MyText(
                                          text: AppLocalizations.of(context)!
                                              .tripFare,
                                          textStyle: Theme.of(context)
                                              .textTheme
                                              .bodySmall!
                                              .copyWith(
                                                  color: Theme.of(context)
                                                      .disabledColor),
                                        ),
                                        MyText(
                                          text: AppLocalizations.of(context)!
                                              .amountPayable,
                                          textStyle: Theme.of(context)
                                              .textTheme
                                              .bodyMedium,
                                        ),
                                      ],
                                    ),
                                    Row(
                                      children: [
                                        MyText(
                                            text:
                                                '${eta.currency} ${!context.read<BookingBloc>().isRentalRide ? eta.hasDiscount ? eta.discountTotal : eta.total.toStringAsFixed(1) : eta.hasDiscount ? eta.discountedTotel : eta.fareAmount}',
                                            textStyle: Theme.of(context)
                                                .textTheme
                                                .bodyMedium)
                                      ],
                                    )
                                  ],
                                ),
                              ),
                            ),
                            SizedBox(height: size.width * 0.04),

                            // Goods Type Card
                            Container(
                              decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(10),
                                  border: Border.all(
                                      width: 1, color: AppColors.borderColor)),
                              child: InkWell(
                                onTap: () {
                                  context
                                      .read<BookingBloc>()
                                      .add(GetGoodsTypeEvent());
                                },
                                child: Padding(
                                  padding: const EdgeInsets.all(8.0),
                                  child: Row(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                    children: [
                                      SizedBox(
                                        width: size.width * 0.6,
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            MyText(
                                              text:
                                                  AppLocalizations.of(context)!
                                                      .goodsType,
                                              textStyle: Theme.of(context)
                                                  .textTheme
                                                  .bodySmall!
                                                  .copyWith(
                                                      color: Theme.of(context)
                                                          .disabledColor),
                                            ),
                                            Wrap(
                                              children: [
                                                SizedBox(
                                                  width: size.width * 0.6,
                                                  child: Column(
                                                    crossAxisAlignment:
                                                        CrossAxisAlignment
                                                            .start,
                                                    children: [
                                                      MyText(
                                                        text: (context.read<BookingBloc>().selectedGoodsTypeId ==
                                                                0)
                                                            ? (context.read<BookingBloc>().goodsTypeList.any((element) => element
                                                                    .goodsTypeName
                                                                    .toLowerCase()
                                                                    .contains(
                                                                        'general')))
                                                                ? context
                                                                    .read<
                                                                        BookingBloc>()
                                                                    .goodsTypeList
                                                                    .firstWhere((element) => element
                                                                        .goodsTypeName
                                                                        .toLowerCase()
                                                                        .contains(
                                                                            'general'))
                                                                    .goodsTypeName
                                                                : AppLocalizations.of(context)!
                                                                    .selectGoodsType
                                                            : context
                                                                .read<
                                                                    BookingBloc>()
                                                                .goodsTypeList
                                                                .firstWhere((element) =>
                                                                    element.id ==
                                                                    context
                                                                        .read<BookingBloc>()
                                                                        .selectedGoodsTypeId)
                                                                .goodsTypeName,
                                                        textStyle:
                                                            Theme.of(context)
                                                                .textTheme
                                                                .bodyMedium!,
                                                        maxLines: 2,
                                                      ),
                                                      Builder(
                                                        builder: (context) {
                                                          final bloc =
                                                              context.read<
                                                                  BookingBloc>();
                                                          final details = [
                                                            if (bloc
                                                                .weightController
                                                                .text
                                                                .isNotEmpty)
                                                              '${bloc.weightController.text} Kg',
                                                            if (bloc
                                                                .goodsQtyController
                                                                .text
                                                                .isNotEmpty)
                                                              '${bloc.goodsQtyController.text} Pkg',
                                                            if (bloc
                                                                .worthController
                                                                .text
                                                                .isNotEmpty)
                                                              '₹${bloc.worthController.text}',
                                                          ];
                                                          if (details.isEmpty) {
                                                            return const SizedBox();
                                                          }
                                                          return Padding(
                                                            padding:
                                                                const EdgeInsets
                                                                    .only(
                                                                    top: 2),
                                                            child: MyText(
                                                              text: details
                                                                  .join(' • '),
                                                              textStyle: Theme.of(
                                                                      context)
                                                                  .textTheme
                                                                  .bodySmall!
                                                                  .copyWith(
                                                                    color: const Color(
                                                                        0xFF8492A6),
                                                                    fontSize:
                                                                        11,
                                                                  ),
                                                            ),
                                                          );
                                                        },
                                                      ),
                                                    ],
                                                  ),
                                                ),
                                              ],
                                            )
                                          ],
                                        ),
                                      ),
                                      MyText(
                                          text: (context
                                                      .read<BookingBloc>()
                                                      .selectedGoodsTypeId !=
                                                  0)
                                              ? AppLocalizations.of(context)!
                                                  .changeLower
                                              : AppLocalizations.of(context)!
                                                  .select,
                                          textStyle: Theme.of(context)
                                              .textTheme
                                              .bodyMedium!
                                              .copyWith(
                                                  color: Theme.of(context)
                                                      .primaryColorDark,
                                                  fontWeight: FontWeight.w600))
                                    ],
                                  ),
                                ),
                              ),
                            ),

                            // Commented Section 1
                            SizedBox(height: size.width * 0.04),

                            // Payment Change Method Card
                            Container(
                              decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(10),
                                  border: Border.all(
                                      width: 1, color: AppColors.borderColor)),
                              child: InkWell(
                                onTap: () {
                                  final bookingBloc =
                                      context.read<BookingBloc>();
                                  // Allow payment method change if showPaymentChange is true OR paymentList is not empty
                                  if (bookingBloc.showPaymentChange ||
                                      bookingBloc.paymentList.isNotEmpty) {
                                    showModalBottomSheet(
                                        context: context,
                                        barrierColor:
                                            Theme.of(context).shadowColor,
                                        backgroundColor: Theme.of(context)
                                            .scaffoldBackgroundColor,
                                        builder: (_) {
                                          return SelectPaymentMethodWidget(
                                              cont: context);
                                        });
                                  }
                                },
                                child: Padding(
                                  padding: const EdgeInsets.all(8.0),
                                  child: Row(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                    children: [
                                      Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          MyText(
                                            text: AppLocalizations.of(context)!
                                                .paymentMethod.replaceAll('5. ',''),
                                            textStyle: Theme.of(context)
                                                .textTheme
                                                .bodySmall!
                                                .copyWith(
                                                    color: Theme.of(context)
                                                        .disabledColor),
                                          ),
                                          Row(
                                            mainAxisAlignment:
                                                MainAxisAlignment.start,
                                            children: [
                                              Icon(
                                                  context
                                                          .read<BookingBloc>()
                                                          .isSavedCardChoose
                                                      ? Icons
                                                          .credit_card_rounded
                                                      : context
                                                                  .read<
                                                                      BookingBloc>()
                                                                  .selectedPaymentType ==
                                                              'cash'
                                                          ? Icons
                                                              .payments_outlined
                                                          : context
                                                                      .read<
                                                                          BookingBloc>()
                                                                      .selectedPaymentType ==
                                                                  'card'
                                                              ? Icons
                                                                  .credit_card_rounded
                                                              : Icons
                                                                  .account_balance_wallet_outlined,
                                                  size: 20,
                                                  color: Theme.of(context)
                                                      .primaryColorDark),
                                              SizedBox(
                                                  width: size.width * 0.02),
                                              MyText(
                                                text: context
                                                        .read<BookingBloc>()
                                                        .isSavedCardChoose
                                                    ? AppLocalizations.of(
                                                            context)!
                                                        .card
                                                    : getTitle(
                                                        context,
                                                        context
                                                            .read<BookingBloc>()
                                                            .selectedPaymentType),
                                                textStyle: Theme.of(context)
                                                    .textTheme
                                                    .bodyMedium!
                                                    .copyWith(
                                                        fontWeight:
                                                            FontWeight.bold),
                                              ),
                                            ],
                                          ),
                                        ],
                                      ),
                                      if (context
                                              .read<BookingBloc>()
                                              .showPaymentChange ||
                                          context
                                              .read<BookingBloc>()
                                              .paymentList
                                              .isNotEmpty)
                                        MyText(
                                            text: AppLocalizations.of(context)!
                                                .changeLower,
                                            textStyle: Theme.of(context)
                                                .textTheme
                                                .bodyMedium!
                                                .copyWith(
                                                    color: Theme.of(context)
                                                        .primaryColorDark,
                                                    fontWeight:
                                                        FontWeight.w600))
                                    ],
                                  ),
                                ),
                              ),
                            ),

                            _buildReadBeforeBooking(context,
                                eta: eta, size: size),
                            // Commented Section 2

                            SizedBox(
                              height: size.width * 0.05,
                            )
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        ));
  }

  Widget _buildInfo(BuildContext context, dynamic eta) {
    String freeMins = '';

    if (context.read<BookingBloc>().isRentalRide) {
      freeMins = eta.freeMin?.toString() ?? '';
    } else if (eta.freeWaitingTimeInMinsBeforeTripStart != null &&
        eta.freeWaitingTimeInMinsBeforeTripStart > 0) {
      freeMins = eta.freeWaitingTimeInMinsBeforeTripStart.toString();
    } else if (eta.name.toLowerCase().contains('2 wheeler')) {
      freeMins = '20';
    } else if (eta.name.toLowerCase().contains('mini 3w')) {
      freeMins = '25';
    } else if (eta.name.toLowerCase().contains('e loader')) {
      freeMins = '40';
    } else if (eta.name.toLowerCase().contains('3 wheeler')) {
      freeMins = '50';
    } else if (eta.name.toLowerCase().contains('tata ace')) {
      freeMins = '60';
    } else if (eta.name.toLowerCase().contains('pickup')) {
      freeMins = '80';
    } else {
      freeMins = ((eta.freeWaitingTimeInMinsBeforeTripStart ?? 0) +
              (eta.freeWaitingTimeInMinsAfterTripStart ?? 0))
          .toString();
    }
    return Flexible(
      child: MyText(
        text: AppLocalizations.of(context)!
            .loadingUnloadingTimeInfo
            .replaceAll('**', freeMins),
        textStyle:
            Theme.of(context).textTheme.bodySmall!.copyWith(fontSize: 10),
        maxLines: 2,
      ),
    );
  }

  Widget _buildBulletText(String text, BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(top: 2.0),
            child: Icon(
              Icons.circle,
              size: 5,
              color: Theme.of(context).primaryColorDark.withValues(alpha: 0.5),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: MyText(
              text: text,
              textStyle: Theme.of(context).textTheme.bodySmall!.copyWith(
                    color: Theme.of(context).disabledColor,
                    height: 1.3,
                    fontSize: 13,
                  ),
              maxLines: 2,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildReadBeforeBooking(BuildContext context,
      {required dynamic eta, required Size size}) {
    String loadingTime = '';
    String additionalLoadingTimePrice = '';

    if (eta.freeWaitingTimeInMinsBeforeTripStart != null &&
        eta.freeWaitingTimeInMinsBeforeTripStart > 0) {
      loadingTime = eta.freeWaitingTimeInMinsBeforeTripStart.toString();
    }
    if (eta.waitingCharge != null && eta.waitingCharge > 0) {
      final charge = eta.waitingCharge;
      additionalLoadingTimePrice = (charge % 1 == 0)
          ? charge.toInt().toString()
          : charge.toStringAsFixed(1);
    }

    // Fallback if not provided in dynamic ETA payload
    if (loadingTime.isEmpty || additionalLoadingTimePrice.isEmpty) {
      final name = eta.name.toString().toLowerCase();
      if (name.contains('2 wheeler')) {
        loadingTime = loadingTime.isEmpty ? '20' : loadingTime;
        additionalLoadingTimePrice =
            additionalLoadingTimePrice.isEmpty ? '2' : additionalLoadingTimePrice;
      } else if (name.contains('mini 3w')) {
        loadingTime = loadingTime.isEmpty ? '25' : loadingTime;
        additionalLoadingTimePrice =
            additionalLoadingTimePrice.isEmpty ? '2.5' : additionalLoadingTimePrice;
      } else if (name.contains('e loader')) {
        loadingTime = loadingTime.isEmpty ? '40' : loadingTime;
        additionalLoadingTimePrice =
            additionalLoadingTimePrice.isEmpty ? '2.5' : additionalLoadingTimePrice;
      } else if (name.contains('3 wheeler')) {
        loadingTime = loadingTime.isEmpty ? '50' : loadingTime;
        additionalLoadingTimePrice =
            additionalLoadingTimePrice.isEmpty ? '3.5' : additionalLoadingTimePrice;
      } else if (name.contains('tata ace')) {
        loadingTime = loadingTime.isEmpty ? '60' : loadingTime;
        additionalLoadingTimePrice =
            additionalLoadingTimePrice.isEmpty ? '3.5' : additionalLoadingTimePrice;
      } else if (name.contains('pickup')) {
        loadingTime = loadingTime.isEmpty ? '80' : loadingTime;
        additionalLoadingTimePrice =
            additionalLoadingTimePrice.isEmpty ? '3.5' : additionalLoadingTimePrice;
      }
    }

    final currency = (eta.currency != null && eta.currency.toString().isNotEmpty)
        ? eta.currency.toString()
        : '₹';

    return Column(
      children: [
        SizedBox(height: size.width * 0.03),
        Align(
          alignment: Alignment.centerLeft,
          child: MyText(
            text: AppLocalizations.of(context)!.readBeforeBooking,
            textStyle: Theme.of(context).textTheme.bodyLarge!.copyWith(
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                ),
          ),
        ),
        SizedBox(height: size.width * 0.03),

        // Instructions

        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color:
                Theme.of(context).disabledColor.withAlpha((0.05 * 255).toInt()),
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: AppColors.borderColor, width: 1),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (eta.name.toLowerCase().contains('e loader') ||
                  eta.name.toLowerCase().contains('3 wheeler') ||
                  eta.name.toLowerCase().contains('tata ace') ||
                  eta.name.toLowerCase().contains('pickup'))
                _buildBulletText(
                    AppLocalizations.of(context)!
                        .fareDoesNotIncludeLabourCharges,
                    context),
              _buildBulletText(
                  '${AppLocalizations.of(context)!.fareIncludes} $loadingTime ${AppLocalizations.of(context)!.minsFreeLoadingUnloadingTime}',
                  context),
              _buildBulletText(
                  '$currency$additionalLoadingTimePrice/${AppLocalizations.of(context)!.minAdditionalLoadingUnloadingTime}',
                  context),
              _buildBulletText(
                  AppLocalizations.of(context)!.fareMayChangeRouteLocation,
                  context),
              _buildBulletText(
                  AppLocalizations.of(context)!.parkingChargesCustomer,
                  context),
              _buildBulletText(
                  AppLocalizations.of(context)!.fareIncludesTollPermitCharges,
                  context),
              _buildBulletText(
                  AppLocalizations.of(context)!.weDontAllowOverloading,
                  context),
            ],
          ),
        ),
      ],
    );
  }

  void _showAddGSTINBottomSheet(BuildContext context,
      [BookingPageArguments? bookingArgs]) {
    final bookingBloc = context.read<BookingBloc>();

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      barrierColor: Colors.black.withValues(alpha: 0.45),
      useSafeArea: true,
      builder: (bottomSheetContext) {
        return AddGSTINBottomSheet(
            bookingBloc: bookingBloc, arg: bookingArgs ?? arg);
      },
    );
  }

  String getTitle(BuildContext context, String title) {
    if (title == 'cash') {
      return AppLocalizations.of(context)!.cash;
    } else if (title == 'wallet') {
      return AppLocalizations.of(context)!.wallet;
    } else if (title == 'online') {
      return AppLocalizations.of(context)!.online;
    } else {
      return title;
    }
  }
}

// Commented Section 1 + Commented Section 2
//
// if (!context.read<BookingBloc>().isRentalRide) ...[
//   SizedBox(height: size.width * 0.04),
//   Container(
//     decoration: BoxDecoration(
//         borderRadius: BorderRadius.circular(10),
//         border: Border.all(
//             width: 1,
//             color: AppColors.borderColor)),
//     child: Padding(
//       padding: const EdgeInsets.all(8.0),
//       child: Row(
//         mainAxisAlignment:
//             MainAxisAlignment.spaceBetween,
//         children: [
//           Column(
//             crossAxisAlignment:
//                 CrossAxisAlignment.start,
//             children: [
//               MyText(
//                 text: AppLocalizations.of(context)!
//                     .payment,
//                 textStyle: Theme.of(context)
//                     .textTheme
//                     .bodySmall!
//                     .copyWith(
//                         color: Theme.of(context)
//                             .disabledColor),
//               ),
//               MyText(
//                   text:
//                       AppLocalizations.of(context)!
//                           .payAt,
//                   textStyle: Theme.of(context)
//                       .textTheme
//                       .bodyMedium),
//             ],
//           ),
//           Row(
//             children: [
//               if ((arg.title == 'Send Parcel') ||
//                   (arg.title == 'Receive Parcel' &&
//                       arg.stopAddressList.length ==
//                           1))
//                 InkWell(
//                   onTap: () {
//                     if (context
//                                 .read<BookingBloc>()
//                                 .transportType ==
//                             'delivery' &&
//                         arg.title ==
//                             'Send Parcel') {
//                       context
//                           .read<BookingBloc>()
//                           .showPaymentChange = true;
//                     } else {
//                       context
//                               .read<BookingBloc>()
//                               .showPaymentChange =
//                           false;
//                       context
//                               .read<BookingBloc>()
//                               .isSavedCardChoose =
//                           false;
//                       context
//                           .read<BookingBloc>()
//                           .selectedCardToken = '';
//                       context
//                               .read<BookingBloc>()
//                               .selectedPaymentType =
//                           'cash';
//                     }
//                     context
//                         .read<BookingBloc>()
//                         .payAtDrop = false;
//                     context
//                         .read<BookingBloc>()
//                         .add(UpdateEvent());
//                   },
//                   child: Container(
//                     padding: const EdgeInsets.only(
//                         left: 5, right: 5),
//                     decoration: BoxDecoration(
//                         color: (!context
//                                 .read<BookingBloc>()
//                                 .payAtDrop)
//                             ? Theme.of(context)
//                                 .dividerColor
//                                 .withAlpha(
//                                     (0.8 * 255)
//                                         .toInt())
//                             : null,
//                         borderRadius:
//                             const BorderRadius.all(
//                                 Radius.circular(
//                                     30))),
//                     child: Padding(
//                       padding:
//                           const EdgeInsets.all(3),
//                       child: MyText(
//                         text: AppLocalizations.of(
//                                 context)!
//                             .sender,
//                         textStyle: Theme.of(context)
//                             .textTheme
//                             .bodySmall!
//                             .copyWith(
//                                 fontWeight:
//                                     FontWeight.bold,
//                                 color: Theme.of(
//                                         context)
//                                     .primaryColorDark),
//                       ),
//                     ),
//                   ),
//                 ),
//               SizedBox(width: size.width * 0.01),
//               if (arg.stopAddressList.length == 1 ||
//                   (arg.title == 'Receive Parcel' &&
//                       arg.stopAddressList.length >
//                           1))
//                 InkWell(
//                   onTap: () {
//                     if (context
//                                 .read<BookingBloc>()
//                                 .transportType ==
//                             'delivery' &&
//                         arg.title ==
//                             'Receive Parcel') {
//                       context
//                           .read<BookingBloc>()
//                           .showPaymentChange = true;
//                     } else {
//                       context
//                               .read<BookingBloc>()
//                               .showPaymentChange =
//                           false;
//                       context
//                               .read<BookingBloc>()
//                               .isSavedCardChoose =
//                           false;
//                       context
//                           .read<BookingBloc>()
//                           .selectedCardToken = '';
//                       context
//                               .read<BookingBloc>()
//                               .selectedPaymentType =
//                           'cash';
//                     }
//                     context
//                         .read<BookingBloc>()
//                         .payAtDrop = true;
//                     context
//                         .read<BookingBloc>()
//                         .add(UpdateEvent());
//                   },
//                   child: Container(
//                     padding: const EdgeInsets.only(
//                         left: 5, right: 5),
//                     decoration: BoxDecoration(
//                         color: (context
//                                 .read<BookingBloc>()
//                                 .payAtDrop)
//                             ? Theme.of(context)
//                                 .dividerColor
//                                 .withAlpha(
//                                     (0.5 * 255)
//                                         .toInt())
//                             : null,
//                         borderRadius:
//                             const BorderRadius.all(
//                                 Radius.circular(
//                                     30))),
//                     child: Padding(
//                       padding:
//                           const EdgeInsets.all(3),
//                       child: MyText(
//                         text: AppLocalizations.of(
//                                 context)!
//                             .receiver,
//                         textStyle: Theme.of(context)
//                             .textTheme
//                             .bodySmall!
//                             .copyWith(
//                                 fontWeight:
//                                     FontWeight.bold,
//                                 color: Theme.of(
//                                         context)
//                                     .primaryColorDark),
//                       ),
//                     ),
//                   ),
//                 ),
//             ],
// )
// ],
// ),
// ),
// ),
// ],
//
// Commented Section 2
//
// if (eta.name
//     .toLowerCase()
//     .contains('2 wheeler')) ...[
//   SizedBox(height: size.width * 0.05),
//
// Read before Booking Section
//   Align(
//     alignment: Alignment.centerLeft,
//     child: MyText(
//       text: AppLocalizations.of(context)!
//           .readBeforeBooking,
//       textStyle: Theme.of(context)
//           .textTheme
//           .bodyLarge!
//           .copyWith(
//             fontWeight: FontWeight.bold,
//             fontSize: 16,
//           ),
//     ),
//   ),
//   SizedBox(height: size.width * 0.03),
//   Container(
//     padding: const EdgeInsets.all(12),
//     decoration: BoxDecoration(
//       color: Theme.of(context)
//           .disabledColor
//           .withAlpha((0.05 * 255).toInt()),
//       borderRadius: BorderRadius.circular(10),
//       border: Border.all(
//           color: AppColors.borderColor, width: 1),
//     ),
//     child: Column(
//       crossAxisAlignment: CrossAxisAlignment.start,
//       children: [
//         _buildBulletText(
//             'Fare includes 20 mins free loading/unloading time.',
//             context),
//         _buildBulletText(
//             '₹ 2.0/min for additional loading/unloading time.',
//             context),
//         _buildBulletText(
//             'Fare may change if route or location changes.',
//             context),
//         _buildBulletText(
//             'Parking charges to be paid by customer.',
//             context),
//         _buildBulletText(
//             'Fare includes toll and permit charges, if any.',
//             context),
//         _buildBulletText(
//             'We don\'t allow overloading.',
//             context),
//       ],
//     ),
//   ),
// ] else if (eta.name
//         .toLowerCase()
//         .contains('e loadr') ||
//     eta.name
//         .toLowerCase()
//         .contains('e loader')) ...[
//   SizedBox(height: size.width * 0.05),
//
//   // Read before Booking Section
//   Align(
//     alignment: Alignment.centerLeft,
//     child: MyText(
//       text: AppLocalizations.of(context)!
//           .readBeforeBooking,
//       textStyle: Theme.of(context)
//           .textTheme
//           .bodyLarge!
//           .copyWith(
//             fontWeight: FontWeight.bold,
//             fontSize: 16,
//           ),
//     ),
//   ),
//   SizedBox(height: size.width * 0.03),
//   Container(
//     padding: const EdgeInsets.all(12),
//     decoration: BoxDecoration(
//       color: Theme.of(context)
//           .disabledColor
//           .withAlpha((0.05 * 255).toInt()),
//       borderRadius: BorderRadius.circular(10),
//       border: Border.all(
//           color: AppColors.borderColor, width: 1),
//     ),
//     child: Column(
//       crossAxisAlignment: CrossAxisAlignment.start,
//       children: [
//         _buildBulletText(
//             'Fare doesn\'t include labour charges for loading & unloading',
//             context),
//         _buildBulletText(
//             'Fare includes 40 mins free loading/unloading time.',
//             context),
//         _buildBulletText(
//             '₹ 2.5/min for additional loading/unloading time.',
//             context),
//         _buildBulletText(
//             'Fare may change if route or location changes.',
//             context),
//         _buildBulletText(
//             'Parking charges to be paid by customer.',
//             context),
//         _buildBulletText(
//             'Fare includes toll and permit charges, if any.',
//             context),
//         _buildBulletText(
//             'We don\'t allow overloading.',
//             context),
//       ],
//     ),
//   ),
// ] else if (eta.name
//         .toLowerCase()
//         .contains('3 wheeler') ||
//     eta.name.toLowerCase().contains('3weeler') ||
//     eta.name.toLowerCase().contains('auto')) ...[
//   SizedBox(height: size.width * 0.05),
//
//   // Read before Booking Section
//   Align(
//     alignment: Alignment.centerLeft,
//     child: MyText(
//       text: AppLocalizations.of(context)!
//           .readBeforeBooking,
//       textStyle: Theme.of(context)
//           .textTheme
//           .bodyLarge!
//           .copyWith(
//             fontWeight: FontWeight.bold,
//             fontSize: 16,
//           ),
//     ),
//   ),
//   SizedBox(height: size.width * 0.03),
//   Container(
//     padding: const EdgeInsets.all(12),
//     decoration: BoxDecoration(
//       color: Theme.of(context)
//           .disabledColor
//           .withAlpha((0.05 * 255).toInt()),
//       borderRadius: BorderRadius.circular(10),
//       border: Border.all(
//           color: AppColors.borderColor, width: 1),
//     ),
//     child: Column(
//       crossAxisAlignment: CrossAxisAlignment.start,
//       children: [
//         _buildBulletText(
//             'Fare doesn\'t include labour charges for loading & unloading',
//             context),
//         _buildBulletText(
//             'Fare includes ${eta.name.toLowerCase().contains('auto') ? '20' : eta.name.toLowerCase().contains('500') ? '50' : '60'} mins free loading/unloading time.',
//             context),
//         _buildBulletText(
//             '₹ ${eta.name.toLowerCase().contains('auto') ? '2.0' : '3.5'}/min for additional loading/unloading time.',
//             context),
//         _buildBulletText(
//             'Fare may change if route or location changes.',
//             context),
//         _buildBulletText(
//             'Parking charges to be paid by customer.',
//             context),
//         _buildBulletText(
//             'Fare includes toll and permit charges, if any.',
//             context),
//         _buildBulletText(
//             'We don\'t allow overloading.',
//             context),
//       ],
//     ),
//   ),
// ] else if (eta.name
//         .toLowerCase()
//         .contains('tata ace') ||
//     eta.name.toLowerCase().contains('pickup')) ...[
//   SizedBox(height: size.width * 0.05),
//
//   // Read before Booking Section
//
//   Container(
//     padding: const EdgeInsets.all(12),
//     decoration: BoxDecoration(
//       color: Theme.of(context)
//           .disabledColor
//           .withAlpha((0.05 * 255).toInt()),
//       borderRadius: BorderRadius.circular(10),
//       border: Border.all(
//           color: AppColors.borderColor, width: 1),
//     ),
//     child: Column(
//       crossAxisAlignment: CrossAxisAlignment.start,
//       children: [
//         _buildBulletText(
//             'Fare doesn\'t include labour charges for loading & unloading',
//             context),
//         _buildBulletText(
//             'Fare includes ${eta.name.toLowerCase().contains('pickup') ? '80' : '70'} mins free loading/unloading time.',
//             context),
//         _buildBulletText(
//             '₹${eta.name.toLowerCase().contains('pickup') ? "5" : "3.5"}/min for additional loading/unloading time.',
//             context),
//         _buildBulletText(
//             'Fare may change if route or location changes.',
//             context),
//         _buildBulletText(
//             'Parking charges to be paid by customer.',
//             context),
//         _buildBulletText(
//             'Fare includes toll and permit charges, if any.',
//             context),
//         _buildBulletText(
//             'We don\'t allow overloading.',
//             context),
//       ],
//     ),
//   ),
// ],
