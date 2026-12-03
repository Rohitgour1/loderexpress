import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../../../core/utils/custom_button.dart';
import '../../../../../../../core/utils/custom_snack_bar.dart';
import '../../../../../../../core/utils/custom_text.dart';
import '../../../../../../../l10n/app_localizations.dart';
import '../../../../../../account/application/acc_bloc.dart';
import '../../../../../../home/domain/models/user_details_model.dart';
import '../../../../../application/booking_bloc.dart';

class OnridePaymentGatewayWidget extends StatefulWidget {
  final BuildContext cont;
  final List<PaymentGatewayData> walletPaymentGatways;
  const OnridePaymentGatewayWidget(
      {super.key, required this.cont, required this.walletPaymentGatways});

  @override
  State<OnridePaymentGatewayWidget> createState() =>
      _OnridePaymentGatewayWidgetState();
}

class _OnridePaymentGatewayWidgetState
    extends State<OnridePaymentGatewayWidget> {
  int? selectedPaymentIndex;

  @override
  void initState() {
    super.initState();
    final enabledIndex =
        widget.walletPaymentGatways.indexWhere((g) => g.enabled == true);
    if (enabledIndex != -1) {
      selectedPaymentIndex = enabledIndex;
    }
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.sizeOf(context);
    final gateways = widget.walletPaymentGatways;

    return gateways.isNotEmpty
        ? SafeArea(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                SizedBox(height: size.width * 0.05),
                Container(
                  constraints: BoxConstraints(maxHeight: size.height * 0.4),
                  child: ListView.builder(
                    itemCount: gateways.length,
                    physics: const AlwaysScrollableScrollPhysics(),
                    padding: EdgeInsets.zero,
                    shrinkWrap: true,
                    itemBuilder: (_, index) {
                      final item = gateways[index];
                      if (item.enabled != true) return const SizedBox();
                      final isSelected = selectedPaymentIndex == index;

                      return Column(
                        children: [
                          InkWell(
                            onTap: () {
                              setState(() {
                                selectedPaymentIndex = index;
                              });
                            },
                            child: Container(
                              width: size.width * 0.9,
                              padding: EdgeInsets.all(size.width * 0.02),
                              margin:
                                  EdgeInsets.only(bottom: size.width * 0.025),
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(5),
                                border: Border.all(
                                  width: 0.5,
                                  color: isSelected
                                      ? Theme.of(context).primaryColor
                                      : Theme.of(context)
                                          .primaryColorDark
                                          .withAlpha((0.5 * 255).toInt()),
                                ),
                              ),
                              child: Row(
                                children: [
                                  Expanded(
                                    child: Padding(
                                      padding: EdgeInsets.symmetric(
                                          horizontal: size.width * 0.03,
                                          vertical: size.width * 0.02),
                                      child: MyText(
                                        text: item.gateway.toString(),
                                        textStyle: Theme.of(context)
                                            .textTheme
                                            .bodyMedium!
                                            .copyWith(
                                              color: Theme.of(context)
                                                  .primaryColorDark,
                                              fontWeight: FontWeight.w600,
                                            ),
                                      ),
                                    ),
                                  ),
                                  Container(
                                    width: size.width * 0.05,
                                    height: size.width * 0.05,
                                    decoration: BoxDecoration(
                                      shape: BoxShape.circle,
                                      border: Border.all(
                                        width: 1.5,
                                        color: isSelected
                                            ? Theme.of(context).primaryColor
                                            : Theme.of(context)
                                                .primaryColorDark,
                                      ),
                                    ),
                                    alignment: Alignment.center,
                                    child: Container(
                                      width: size.width * 0.03,
                                      height: size.width * 0.03,
                                      decoration: BoxDecoration(
                                        shape: BoxShape.circle,
                                        color: isSelected
                                            ? Theme.of(context).primaryColor
                                            : Colors.transparent,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      );
                    },
                  ),
                ),
                Padding(
                  padding: EdgeInsets.symmetric(horizontal: size.width * 0.05),
                  child: CustomButton(
                    buttonName: AppLocalizations.of(widget.cont)!.pay,
                    onTap: () {
                      if (selectedPaymentIndex == null) {
                        showToast(message: AppLocalizations.of(widget.cont)!.pleaseSelectPaymentMethod);
                        return;
                      }

                      final gateway = gateways[selectedPaymentIndex!];
                      final bookingBloc = widget.cont.read<BookingBloc>();
                      final requestData = bookingBloc.requestData!;

                      // Calculate amount considering bid ride and driver tips
                      final double baseFare = (requestData.discountedTotal != null &&
                              requestData.discountedTotal.toString().isNotEmpty)
                          ? (double.tryParse(requestData.discountedTotal.toString()) ?? requestData.effectiveFare)
                          : requestData.effectiveFare;
                      final amount = (baseFare % 1 == 0)
                          ? baseFare.toInt().toString()
                          : baseFare.toStringAsFixed(2);

                      Navigator.pop(context);

                      if (gateway.gateway.toLowerCase().contains("razorpay")) {
                        // Razorpay payment for on-ride trip
                        widget.cont.read<AccBloc>().add(
                              RazorpayPayNowEventTrip(
                                amount: amount,
                                requestId: requestData.id,
                              ),
                            );
                      } else {
                        // Web view payment flow
                        widget.cont.read<BookingBloc>().add(
                              OnRidePaymentWebViewUrlEvent(
                                currencySymbol:
                                    requestData.requestedCurrencySymbol,
                                from: '1',
                                requestId: requestData.id,
                                money: amount,
                                url: gateway.url,
                                userId: requestData.userId.toString(),
                              ),
                            );
                      }
                    },
                  ),
                ),
                SizedBox(height: size.width * 0.05),
              ],
            ),
          )
        : const SizedBox();
  }
}
