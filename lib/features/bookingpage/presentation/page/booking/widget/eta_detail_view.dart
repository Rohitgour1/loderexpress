import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:restart_tagxi/common/app_colors.dart';
import 'package:restart_tagxi/l10n/app_localizations.dart';

import '../../../../../../core/utils/custom_text.dart';
import '../../../../application/booking_bloc.dart';

class EtaDetailsWidget extends StatelessWidget {
  final BuildContext cont;
  final dynamic etaInfo;
  const EtaDetailsWidget({
    super.key,
    required this.etaInfo,
    required this.cont,
  });

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    return BlocProvider.value(
      value: cont.read<BookingBloc>(),
      child: BlocBuilder<BookingBloc, BookingState>(
        builder: (context, state) {
          return SafeArea(
            child: Container(
              width: size.width,
              padding: EdgeInsets.all(size.width * 0.05),
              decoration: BoxDecoration(
                color: Theme.of(context).scaffoldBackgroundColor,
                borderRadius: const BorderRadius.only(
                  topLeft: Radius.circular(20),
                  topRight: Radius.circular(20),
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      SizedBox(
                        width: size.width * 0.6,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            MyText(
                                text: etaInfo
                                    .name, //- ${etaInfo.currency.toString()} ${etaInfo.total.toString()}',
                                textStyle: Theme.of(context)
                                    .textTheme
                                    .bodyMedium!
                                    .copyWith(fontWeight: FontWeight.bold)),
                            MyText(
                              text: etaInfo.description,
                              maxLines: 4,
                              textStyle: Theme.of(context)
                                  .textTheme
                                  .bodySmall!
                                  .copyWith(color: AppColors.hintColor),
                            ),
                          ],
                        ),
                      ),
                      CachedNetworkImage(
                        imageUrl: (context.read<BookingBloc>().isRentalRide)
                            ? etaInfo.icon
                            : etaInfo.vehicleIcon,
                        width: size.width * 0.2,
                        height: size.width * 0.1,
                        fit: BoxFit.contain,
                        placeholder: (context, url) => const Center(
                          child: CircularProgressIndicator(),
                        ),
                        errorWidget: (context, url, error) => const Center(
                          child: Text(
                            "",
                            style: TextStyle(
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ),
                      InkWell(
                          onTap: () {
                            Navigator.pop(context);
                          },
                          child: const Icon(
                            Icons.cancel_outlined,
                          ))
                    ],
                  ),
                  SizedBox(height: size.width * 0.02),
                  const Divider(color: AppColors.borderColors),
                  SizedBox(height: size.width * 0.01),
                  if (context.read<BookingBloc>().isRentalRide) ...[
                    Flexible(
                      child: MyText(
                        text: etaInfo.description,
                        textStyle: Theme.of(context).textTheme.bodySmall,
                        maxLines: 2,
                      ),
                    ),
                  ],
                  if (!context.read<BookingBloc>().isRentalRide) ...[
                    // Show grand total
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        MyText(
                          text: AppLocalizations.of(context)!.total,
                          textStyle: Theme.of(context)
                              .textTheme
                              .bodyMedium!
                              .copyWith(
                                  fontSize: 16,
                                  color: Theme.of(context).primaryColorDark,
                                  fontWeight: FontWeight.bold),
                        ),
                        MyText(
                          text:
                              '${etaInfo.currency}${etaInfo.total.toStringAsFixed(2)}',
                          textStyle: Theme.of(context)
                              .textTheme
                              .bodyMedium!
                              .copyWith(
                                  fontSize: 16,
                                  color: Theme.of(context).primaryColorDark,
                                  fontWeight: FontWeight.bold),
                        )
                      ],
                    ),
                    SizedBox(height: size.width * 0.01),
                    MyText(
                      text: AppLocalizations.of(context)!.totalEstimatedFare,
                      textStyle: Theme.of(context)
                          .textTheme
                          .bodySmall!
                          .copyWith(
                            fontSize: 12,
                            color: AppColors.hintColor,
                          ),
                    ),
                    SizedBox(height: size.width * 0.025),
                    MyText(
                      text: (etaInfo.tollAmount != null && etaInfo.tollAmount > 0)
                          ? AppLocalizations.of(context)!.estimatedTollIncludedParkingExcluded
                          : AppLocalizations.of(context)!.tollChargesAndParkingExcluded,
                      textStyle: Theme.of(context)
                          .textTheme
                          .bodySmall!
                          .copyWith(
                        fontSize: 12,
                        color: AppColors.hintColor,
                      ),
                    ),
                    SizedBox(height: size.width * 0.025),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.start,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          height: size.width * 0.015,
                          width: size.width * 0.015,
                          margin: const EdgeInsets.only(top: 7),
                          decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: Theme.of(context).primaryColorDark),
                        ),
                        SizedBox(width: size.width * 0.01),
                        Flexible(
                          child: MyText(
                            text: AppLocalizations.of(context)!
                                .infoWaitingPrice
                                .replaceAll(
                                    '***',
                                    () {
                                      final rate = etaInfo.waitingChargePerMin > 0 ? etaInfo.waitingChargePerMin : etaInfo.waitingCharge;
                                      final rateStr = (rate % 1 == 0) ? rate.toInt().toString() : rate.toStringAsFixed(1);
                                      return '${etaInfo.currency} $rateStr';
                                    }())
                                .replaceAll('*',
                                    '${etaInfo.freeWaitingTimeInMinsBeforeTripStart}'),
                            textStyle: Theme.of(context)
                                .textTheme
                                .bodySmall!
                                .copyWith(
                                    fontSize: 12, color: AppColors.hintColor),
                            maxLines: 2,
                          ),
                        ),
                      ],
                    ),
                  ],
                  SizedBox(height: size.width * 0.03),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
