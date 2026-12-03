// ignore_for_file: deprecated_member_use

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../../../common/common.dart';
import '../../../../../../core/utils/custom_text.dart';
import '../../../../../../l10n/app_localizations.dart';
import '../../../../application/acc_bloc.dart';
import 'package:restart_tagxi/features/bookingpage/presentation/page/booking/widget/user_trip_fare_breakdown_widget.dart';

class TripFarebreakupWidget extends StatefulWidget {
  final BuildContext cont;
  final TripHistoryPageArguments arg;
  const TripFarebreakupWidget({
    super.key,
    required this.cont,
    required this.arg,
  });

  @override
  State<TripFarebreakupWidget> createState() => _TripFarebreakupWidgetState();
}

class _TripFarebreakupWidgetState extends State<TripFarebreakupWidget> {
  bool _isExpanded = false;

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.sizeOf(context);
    final historyData = widget.arg.historyData;

    return BlocProvider.value(
      value: widget.cont.read<AccBloc>(),
      child: BlocBuilder<AccBloc, AccState>(
        builder: (context, state) {
          if (historyData.isCancelled == 1) {
            return _buildCancelledCard(context, size);
          }

          if (historyData.requestBill != null) {
            return _buildDetailedInvoice(context, size);
          }

          return _buildFallbackCard(context, size);
        },
      ),
    );
  }

  Widget _buildDetailedInvoice(BuildContext context, Size size) {
    final historyData = widget.arg.historyData;
    final bill = historyData.requestBill.data;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final String symbol = (bill.requestedCurrencySymbol != null &&
            bill.requestedCurrencySymbol.toString().isNotEmpty)
        ? bill.requestedCurrencySymbol.toString()
        : (historyData.requestedCurrencySymbol.isNotEmpty
            ? historyData.requestedCurrencySymbol
            : '₹');

    final double addedLocationCharge = bill.addedLocationCharge > 0
        ? bill.addedLocationCharge
        : historyData.calculatedAddedLocationCharge;
    final int addedLocationCount = bill.addedLocationCount > 0
        ? bill.addedLocationCount
        : historyData.calculatedAddedLocationCount;

    final double rawTotal =
        double.tryParse(bill.totalAmount.toString()) ?? 0.0;
    final double totalAmount = (bill.addedLocationCharge <= 0 && addedLocationCharge > 0)
        ? rawTotal + addedLocationCharge
        : rawTotal;
    final double tips = double.tryParse(bill.driverTips.toString()) ?? 0.0;
    final double finalTotal = totalAmount + tips;

    final double serviceTax = (bill.serviceTax is num)
        ? (bill.serviceTax as num).toDouble()
        : (double.tryParse(bill.serviceTax?.toString() ?? '0') ?? 0.0);

    final double basePrice = (bill.basePrice is num)
        ? (bill.basePrice as num).toDouble()
        : 0.0;
    final double distancePrice = (bill.distancePrice is num)
        ? (bill.distancePrice as num).toDouble()
        : 0.0;
    final double timePrice = (bill.timePrice is num)
        ? (bill.timePrice as num).toDouble()
        : 0.0;
    final double waitingCharge = (bill.waitingCharge is num)
        ? (bill.waitingCharge as num).toDouble()
        : 0.0;
    final double additionalChargesAmount = (bill.additionalChargesAmount is num)
        ? (bill.additionalChargesAmount as num).toDouble()
        : 0.0;
    final double airportSurgeFee = (bill.airportSurgeFee is num)
        ? (bill.airportSurgeFee as num).toDouble()
        : 0.0;
    final double cancellationFee = (bill.cancellationFee is num)
        ? (bill.cancellationFee as num).toDouble()
        : 0.0;
    final double adminCommision = (bill.adminCommision is num)
        ? (bill.adminCommision as num).toDouble()
        : 0.0;
    final double preferencePriceTotal = (bill.preferencePriceTotal is num)
        ? (bill.preferencePriceTotal as num).toDouble()
        : 0.0;
    final double promoDiscount = (bill.promoDiscount is num)
        ? (bill.promoDiscount as num).toDouble()
        : 0.0;

    double rideFare = basePrice +
        distancePrice +
        timePrice +
        waitingCharge +
        additionalChargesAmount +
        airportSurgeFee +
        cancellationFee +
        preferencePriceTotal;

    if (rideFare <= 0) {
      rideFare = (totalAmount - addedLocationCharge - serviceTax - adminCommision + promoDiscount) > 0
          ? (totalAmount - addedLocationCharge - serviceTax - adminCommision + promoDiscount)
          : (totalAmount - addedLocationCharge > 0 ? totalAmount - addedLocationCharge : totalAmount);
    }

    final double convenienceFee = adminCommision;
    final double fareWithoutTax = rideFare + convenienceFee - promoDiscount;

    double rounding = finalTotal - (fareWithoutTax + serviceTax);
    if (rounding.abs() < 0.005) {
      rounding = 0.0;
    }

    String paymentTypeTitle = 'Cash';
    if (historyData.paymentOpt == '2' ||
        historyData.paymentType.toLowerCase().contains('wallet')) {
      paymentTypeTitle = 'Wallet';
    } else if (historyData.paymentOpt == '0' ||
        historyData.paymentOpt == 'card' ||
        historyData.paymentOpt == 'online' ||
        historyData.paymentType.toLowerCase().contains('card') ||
        historyData.paymentType.toLowerCase().contains('online')) {
      paymentTypeTitle = 'Online';
    } else if (historyData.paymentTypeString.isNotEmpty &&
        historyData.paymentTypeString.toLowerCase() != 'null') {
      paymentTypeTitle = historyData.paymentTypeString;
    }

    final String effectiveGstin = (historyData.gstin ?? '').trim();
    final bool hasGstin = effectiveGstin.isNotEmpty &&
        effectiveGstin.toLowerCase() != 'null' &&
        effectiveGstin != '0';

    final String effectiveFirmName = (historyData.gstFirmName ?? '').trim();
    final String firmName = (effectiveFirmName.isNotEmpty &&
            effectiveFirmName.toLowerCase() != 'null')
        ? effectiveFirmName
        : 'Zovez Shopping World';

        final tripFareDetails = bill.tripFareDetails ??
        historyData.tripFareDetails ??
        UserTripFareBreakdownWidget.buildDefaultDetails(
          currency: symbol,
          totalFare: (fareWithoutTax + serviceTax).clamp(0.0, double.infinity),
          waitingCharge: waitingCharge,
          waitingChargePerMin: (bill.waitingChargePerMin is num && bill.waitingChargePerMin > 0)
              ? (bill.waitingChargePerMin as num).toDouble()
              : (historyData.waitingCharge > 0 ? historyData.waitingCharge : 3.5),
          waitingTimeMins: (bill.calculatedWaitingTime is num)
              ? (bill.calculatedWaitingTime as num).toInt()
              : (int.tryParse(bill.calculatedWaitingTime.toString()) ?? 0),
          liveLocationCharge: addedLocationCharge,
          tips: tips,
        );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Section 1: Fare Details Heading
        Text(
          AppLocalizations.of(context)!.fareDetails,
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
                fontSize: 16,
                color: Theme.of(context).primaryColorDark,
              ),
        ),
        const SizedBox(height: 8),

        // Main Simplified Fare Breakdown
        UserTripFareBreakdownWidget(tripFareDetails: tripFareDetails),

        const SizedBox(height: 12),

        // Payment Details Box
        Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          decoration: BoxDecoration(
            color: Theme.of(context).cardColor,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(
              width: 1,
              color: isDark ? const Color(0xFF374151) : AppColors.borderColors,
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                AppLocalizations.of(context)!.paymentDetails,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      fontSize: 15,
                      fontWeight: FontWeight.bold,
                      color: Theme.of(context).primaryColorDark,
                    ),
              ),
              const SizedBox(height: 6),
              _buildFareRow(
                context: context,
                title: paymentTypeTitle,
                amount: '$symbol ${finalTotal.toStringAsFixed(1)}',
                fontSize: 14,
              ),
            ],
          ),
        ),

        // Break Down Toggle Button
        const SizedBox(height: 8),
        Center(
          child: InkWell(
            onTap: () {
              setState(() {
                _isExpanded = !_isExpanded;
              });
            },
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 4, horizontal: 8),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Flexible(
                    child: Text(
                      _isExpanded ?  AppLocalizations.of(context)!.hideBreakdown :  AppLocalizations.of(context)!.breakDown,
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            color: isDark
                                ? const Color(0xFF9CA3AF)
                                : const Color(0xFF4B5563),
                          ),
                    ),
                  ),
                  const SizedBox(width: 5),
                  Icon(
                    _isExpanded ? Icons.arrow_drop_up : Icons.arrow_drop_down,
                    color: isDark ? const Color(0xFF9CA3AF) : const Color(0xFF4B5563),
                  )
                ],
              ),
            ),
          ),
        ),

        // Expanded Break Down Items
        if (_isExpanded) ...[
          const SizedBox(height: 8),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4),
            child: Column(
              children: [
                if (addedLocationCharge > 0) ...[
                  Builder(
                    builder: (context) {
                      final chargePerStop = (addedLocationCount > 0)
                          ? (addedLocationCharge / addedLocationCount).toStringAsFixed(0)
                          : '50';
                      final label = (addedLocationCount > 0)
                          ? '${AppLocalizations.of(context)!.addLocationChargeLiveTrips} ($addedLocationCount × $symbol$chargePerStop)'
                          : AppLocalizations.of(context)!.addLocationChargeLiveTrips;
                      return _buildFareRow(
                        context: context,
                        title: label,
                        amount: '$symbol ${addedLocationCharge.toStringAsFixed(1)}',
                        fontSize: 14,
                      );
                    },
                  ),
                  const SizedBox(height: 6),
                ],
                // _buildFareRow(
                //   context: context,
                //   title: AppLocalizations.of(context)!.locationChangeCharges,
                //   amount:
                //       '$symbol ${(additionalChargesAmount > 0 ? additionalChargesAmount : 0.0).toStringAsFixed(1)}',
                //   fontSize: 14,
                // ),
                // const SizedBox(height: 6),
                Builder(
                  builder: (context) {
                    final int waitTime = (bill.calculatedWaitingTime != null && int.tryParse(bill.calculatedWaitingTime.toString()) != null)
                        ? int.parse(bill.calculatedWaitingTime.toString())
                        : 0;
                    String waitTitle = AppLocalizations.of(context)!.extraWaitingTimeCharges;
                    if (waitTime > 0) {
                      if (waitingCharge > 0) {
                        final double rate = waitingCharge / waitTime;
                        final String rateStr = (rate % 1 == 0)
                            ? rate.toInt().toString()
                            : rate.toStringAsFixed(1);
                        waitTitle =
                            '${AppLocalizations.of(context)!.extraWaitingTimeCharges} ($waitTime ${AppLocalizations.of(context)!.mins} × $symbol$rateStr)';
                      } else {
                        waitTitle =
                            '${AppLocalizations.of(context)!.extraWaitingTimeCharges} ($waitTime ${AppLocalizations.of(context)!.mins})';
                      }
                    }
                    return _buildFareRow(
                      context: context,
                      title: waitTitle,
                      amount: '$symbol ${waitingCharge.toStringAsFixed(1)}',
                      fontSize: 14,
                    );
                  },
                ),
                // if (basePrice != 0) ...[
                //   const SizedBox(height: 6),
                //   _buildFareRow(
                //     context: context,
                //     title:
                //         '${AppLocalizations.of(context)!.baseDistancePrice} (${bill.baseDistance} ${bill.unit})',
                //     amount: '$symbol ${basePrice.toStringAsFixed(1)}',
                //     fontSize: 14,
                //   ),
                // ],
                // if (distancePrice != 0) ...[
                //   const SizedBox(height: 6),
                //   _buildFareRow(
                //     context: context,
                //     title:
                //         '${AppLocalizations.of(context)!.distancePrice} (${bill.calculatedDistance} ${bill.unit})',
                //     amount: '$symbol ${distancePrice.toStringAsFixed(1)}',
                //     fontSize: 14,
                //   ),
                // ],
                // if (timePrice != 0) ...[
                //   const SizedBox(height: 6),
                //   _buildFareRow(
                //     context: context,
                //     title:
                //         '${AppLocalizations.of(context)!.timePrice} (${bill.totalTime.toString().contains('min') ? bill.totalTime : '${bill.totalTime} mins'})',
                //     amount: '$symbol ${timePrice.toStringAsFixed(1)}',
                //     fontSize: 14,
                //   ),
                // ],
                // if (convenienceFee != 0) ...[
                //   const SizedBox(height: 6),
                //   _buildFareRow(
                //     context: context,
                //     title: AppLocalizations.of(context)!.convenienceFee,
                //     amount: '$symbol ${convenienceFee.toStringAsFixed(1)}',
                //     fontSize: 14,
                //   ),
                // ],
                // if (airportSurgeFee != 0) ...[
                //   const SizedBox(height: 6),
                //   _buildFareRow(
                //     context: context,
                //     title: AppLocalizations.of(context)!.airportSurgefee,
                //     amount: '$symbol ${airportSurgeFee.toStringAsFixed(1)}',
                //     fontSize: 14,
                //   ),
                // ],
                // if (cancellationFee != 0) ...[
                //   const SizedBox(height: 6),
                //   _buildFareRow(
                //     context: context,
                //     title: AppLocalizations.of(context)!.cancellationFee,
                //     amount: '$symbol ${cancellationFee.toStringAsFixed(1)}',
                //     fontSize: 14,
                //   ),
                // ],
                // if (preferencePriceTotal != 0) ...[
                //   const SizedBox(height: 6),
                //   _buildFareRow(
                //     context: context,
                //     title: AppLocalizations.of(context)!.preferenceTotal,
                //     amount: '$symbol ${preferencePriceTotal.toStringAsFixed(1)}',
                //     fontSize: 14,
                //   ),
                // ],
                if (tips > 0) ...[
                  const SizedBox(height: 6),
                  _buildFareRow(
                    context: context,
                    title: AppLocalizations.of(context)!.tips,
                    amount: '$symbol ${tips.toStringAsFixed(1)}',
                    fontSize: 14,
                  ),
                ],
                if (promoDiscount != 0) ...[
                  const SizedBox(height: 6),
                  _buildFareRow(
                    context: context,
                    title: AppLocalizations.of(context)!.discount,
                    amount: '-$symbol ${promoDiscount.toStringAsFixed(1)}',
                    fontSize: 14,
                  ),
                ],
                // const SizedBox(height: 10),
                // Center(
                //   child: InkWell(
                //     onTap: () {
                //       setState(() {
                //         _isExpanded = false;
                //       });
                //     },
                //     child: Padding(
                //       padding: const EdgeInsets.symmetric(
                //           vertical: 4, horizontal: 8),
                //       child: Text(
                //         'Hide Break Down ^',
                //         style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                //               fontSize: 13,
                //               fontWeight: FontWeight.w600,
                //               color: isDark
                //                   ? const Color(0xFF9CA3AF)
                //                   : const Color(0xFF4B5563),
                //             ),
                //       ),
                //     ),
                //   ),
                // ),
              ],
            ),
          ),
        ],

        // RCM GST Declaration (if GSTIN was added)
        if (hasGstin)
          _buildRcmGstDisclaimerCard(
              context, firmName, finalTotal, symbol, isDark),
      ],
    );
  }

  Widget _buildCancelledCard(BuildContext context, Size size) {
    final historyData = widget.arg.historyData;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      padding: EdgeInsets.all(size.width * 0.05),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(
          width: 1,
          color: isDark ? const Color(0xFF374151) : AppColors.borderColors,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          MyText(
            text: AppLocalizations.of(context)!.cancelled,
            textStyle: Theme.of(context).textTheme.bodyLarge!.copyWith(
                  color: AppColors.red,
                  fontWeight: FontWeight.bold,
                  fontSize: 20,
                ),
          ),
          if (historyData.requestBill != null &&
              historyData.requestBill.data.cancellationFee != 0.0 &&
              historyData.requestBill.data.cancellationFee != 0) ...[
            SizedBox(height: size.width * 0.03),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                MyText(
                  text: AppLocalizations.of(context)!.cancellationFee,
                  textStyle: Theme.of(context).textTheme.bodyMedium,
                ),
                MyText(
                  text:
                      '${historyData.requestBill.data.requestedCurrencySymbol} ${historyData.requestBill.data.cancellationFee}',
                  textStyle: Theme.of(context).textTheme.bodyMedium!.copyWith(
                        fontWeight: FontWeight.bold,
                        color: AppColors.red,
                      ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildFallbackCard(BuildContext context, Size size) {
    final historyData = widget.arg.historyData;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final paymentText = (historyData.paymentOpt == '1')
        ? AppLocalizations.of(context)!.cash
        : (historyData.paymentOpt == '2')
            ? AppLocalizations.of(context)!.wallet
            : (historyData.paymentOpt == '0' || historyData.paymentOpt == 'card')
                ? AppLocalizations.of(context)!.card
                : '';
    final fareText = (historyData.isBidRide == 1)
        ? '${historyData.requestedCurrencySymbol} ${historyData.acceptedRideFare}'
        : '${historyData.requestedCurrencySymbol} ${historyData.requestEtaAmount}';

    return Container(
      padding: EdgeInsets.all(size.width * 0.05),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(
          width: 1,
          color: isDark ? const Color(0xFF374151) : AppColors.borderColors,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          if (paymentText.isNotEmpty) ...[
            MyText(
              text: paymentText,
              textStyle: Theme.of(context)
                  .textTheme
                  .displayMedium!
                  .copyWith(fontSize: 16),
            ),
            SizedBox(height: size.width * 0.02),
          ],
          MyText(
            text: fareText,
            textStyle: Theme.of(context).textTheme.displayLarge!.copyWith(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                ),
          ),
        ],
      ),
    );
  }

  Widget _buildFareRow({
    required BuildContext context,
    required String title,
    required String amount,
    bool isBold = false,
    double fontSize = 14,
  }) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          title,
          style: Theme.of(context).textTheme.bodyMedium!.copyWith(
                fontSize: fontSize,
                fontWeight: isBold ? FontWeight.w700 : FontWeight.w500,
                color: isBold
                    ? Theme.of(context).primaryColorDark
                    : (isDark
                        ? const Color(0xFFD1D5DB)
                        : const Color(0xFF374151)),
              ),
        ),
        Text(
          amount,
          style: Theme.of(context).textTheme.bodyMedium!.copyWith(
                fontSize: fontSize,
                fontWeight: isBold ? FontWeight.w700 : FontWeight.w500,
                color: isBold
                    ? Theme.of(context).primaryColorDark
                    : (isDark
                        ? const Color(0xFFD1D5DB)
                        : const Color(0xFF374151)),
              ),
        ),
      ],
    );
  }

  Widget _buildRcmGstDisclaimerCard(BuildContext context, String firmName,
      double finalTotal, String symbol, bool isDark) {
    final double gst5Percent = finalTotal * 0.05;
    final String formattedGst5 =
        '$symbol${gst5Percent.toStringAsFixed(2).padLeft(5, '0')}';

    return Container(
      margin: const EdgeInsets.only(top: 14),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF262010) : const Color(0xFFFFFDF5),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(
          color: const Color(0xFFFDB022),
          width: 1.2,
        ),
      ),
      child: IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Left Document Icon with Checkmark Badge
            Padding(
              padding: const EdgeInsets.only(top: 2, right: 10),
              child: Stack(
                clipBehavior: Clip.none,
                children: [
                  Container(
                    width: 38,
                    height: 44,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(6),
                      border: Border.all(
                        color: const Color(0xFF0091FF),
                        width: 2,
                      ),
                    ),
                    padding:
                        const EdgeInsets.symmetric(horizontal: 5, vertical: 6),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          width: 24,
                          height: 2,
                          color: const Color(0xFF0091FF),
                        ),
                        Container(
                          width: 24,
                          height: 2,
                          color: const Color(0xFF0091FF),
                        ),
                        Container(
                          width: 14,
                          height: 2,
                          color: const Color(0xFF0091FF),
                        ),
                      ],
                    ),
                  ),
                  Positioned(
                    bottom: -3,
                    right: -4,
                    child: Container(
                      decoration: BoxDecoration(
                        color: isDark
                            ? const Color(0xFF262010)
                            : const Color(0xFFFFFDF5),
                        shape: BoxShape.circle,
                      ),
                      padding: const EdgeInsets.all(1),
                      child: const Icon(
                        Icons.check_circle,
                        size: 16,
                        color: Color(0xFF0091FF),
                      ),
                    ),
                  ),
                ],
              ),
            ),

            // Vertical Amber Divider Line
            Container(
              width: 1.2,
              color: const Color(0xFFFDB022),
              margin: const EdgeInsets.only(right: 10),
            ),

            // Text Declaration
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    AppLocalizations.of(context)!.reverseChargeMechanismGstDeclaration,
                    style: Theme.of(context).textTheme.bodySmall!.copyWith(
                          color: const Color(0xFF0091FF),
                          fontWeight: FontWeight.bold,
                          fontSize: 11.5,
                          height: 1.25,
                        ),
                  ),
                  const SizedBox(height: 5),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        '* ',
                        style: TextStyle(
                          color: Color(0xFF0091FF),
                          fontWeight: FontWeight.bold,
                          fontSize: 12,
                        ),
                      ),
                      Expanded(
                        child: RichText(
                          text: TextSpan(
                            style:
                                Theme.of(context).textTheme.bodySmall!.copyWith(
                                      color: isDark
                                          ? const Color(0xFFD1D5DB)
                                          : const Color(0xFF344054),
                                      fontSize: 11,
                                      height: 1.3,
                                    ),
                            children:  [
                              TextSpan(
                                text:
                                    '${AppLocalizations.of(context)!.whetherGstIsPayableOnReverseChargeBasis}\n',
                              ),
                              TextSpan(
                                text: AppLocalizations.of(context)!.yes,
                                style: const TextStyle(
                                  color: Color(0xFF0091FF),
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 5),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        '* ',
                        style: TextStyle(
                          color: Color(0xFF0091FF),
                          fontWeight: FontWeight.bold,
                          fontSize: 12,
                        ),
                      ),
                      Expanded(
                        child: _buildLiableToPayGstText(
                            context, firmName, formattedGst5, isDark),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLiableToPayGstText(
    BuildContext context,
    String firmName,
    String formattedGst5,
    bool isDark,
  ) {
    const firmMarker = '###FIRM###';
    const gstMarker = '###GST###';
    final rawText = AppLocalizations.of(context)!
        .theReceiptIsLiableToPayGst(firmMarker, gstMarker);
    final pattern = RegExp('(###FIRM###|###GST###)');
    final spans = <InlineSpan>[];
    int currentIndex = 0;

    for (final match in pattern.allMatches(rawText)) {
      if (match.start > currentIndex) {
        spans.add(TextSpan(
          text: rawText.substring(currentIndex, match.start),
        ));
      }
      if (match.group(0) == firmMarker) {
        spans.add(TextSpan(
          text: firmName,
          style: const TextStyle(fontWeight: FontWeight.bold),
        ));
      } else if (match.group(0) == gstMarker) {
        spans.add(TextSpan(
          text: formattedGst5,
          style: const TextStyle(fontWeight: FontWeight.bold),
        ));
      }
      currentIndex = match.end;
    }

    if (currentIndex < rawText.length) {
      spans.add(TextSpan(
        text: rawText.substring(currentIndex),
      ));
    }

    return Text.rich(
      TextSpan(
        style: Theme.of(context).textTheme.bodySmall!.copyWith(
              color: isDark
                  ? const Color(0xFFD1D5DB)
                  : const Color(0xFF344054),
              fontSize: 11,
              height: 1.3,
            ),
        children: spans,
      ),
    );
  }
}
