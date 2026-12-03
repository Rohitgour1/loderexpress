import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../../common/common.dart';
import '../../../../../../core/utils/custom_button.dart';
import '../../../../../../core/utils/custom_loader.dart';
import '../../../../../../core/utils/custom_snack_bar.dart';
import '../../../../../../core/utils/custom_text.dart';
import '../../../../../../l10n/app_localizations.dart';
import '../../../../application/acc_bloc.dart';
import '../../../../domain/models/walletpage_model.dart';

class WalletPaymentGatewayListWidget extends StatelessWidget {
  final BuildContext cont;
  final List<PaymentGateway> walletPaymentGatways;
  const WalletPaymentGatewayListWidget(
      {super.key, required this.cont, required this.walletPaymentGatways});

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.sizeOf(context);
    return BlocProvider.value(
      value: cont.read<AccBloc>(),
      child: BlocBuilder<AccBloc, AccState>(builder: (context, state) {
        return walletPaymentGatways.isNotEmpty
            ? SafeArea(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16.0),
                  child: SingleChildScrollView(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        SizedBox(height: size.width * 0.05),
                        Padding(
                          padding: EdgeInsets.symmetric(
                              horizontal: size.width * 0.02),
                          child: MyText(
                            text: "Choose Payment Method",
                            textStyle: Theme.of(context)
                                .textTheme
                                .bodyMedium!
                                .copyWith(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 20,
                                ),
                          ),
                        ),
                        SizedBox(height: size.width * 0.05),
                        ListView.builder(
                          itemCount: walletPaymentGatways.length,
                          physics: const NeverScrollableScrollPhysics(),
                          padding: EdgeInsets.zero,
                          shrinkWrap: true,
                          itemBuilder: (_, index) {
                            return (walletPaymentGatways[index].enabled == true)
                                ? InkWell(
                                    onTap: () {
                                      context.read<AccBloc>().add(
                                          PaymentOnTapEvent(
                                              selectedPaymentIndex: index));
                                    },
                                    child: Container(
                                      padding:
                                          EdgeInsets.all(size.width * 0.04),
                                      margin: EdgeInsets.only(
                                          bottom: size.width * 0.03),
                                      decoration: BoxDecoration(
                                        borderRadius: BorderRadius.circular(12),
                                        border: Border.all(
                                            width: (context
                                                        .read<AccBloc>()
                                                        .choosenPaymentIndex ==
                                                    index)
                                                ? 1
                                                : 1.5,
                                            color: (context
                                                        .read<AccBloc>()
                                                        .choosenPaymentIndex ==
                                                    index)
                                                ? Theme.of(context).primaryColor
                                                : AppColors.borderColors),
                                      ),
                                      child: Row(
                                        children: [
                                          // Icon/Image Container
                                          Container(
                                            width: size.width * 0.12,
                                            height: size.width * 0.12,
                                            decoration: BoxDecoration(
                                              color: ((Theme.of(context)
                                                          .brightness ==
                                                      Brightness.dark))
                                                  ? AppColors.hintColor
                                                  : AppColors.borderColor,
                                              borderRadius:
                                                  BorderRadius.circular(8),
                                            ),
                                            padding: EdgeInsets.all(
                                                size.width * 0.02),
                                            child: walletPaymentGatways[index]
                                                    .isCard
                                                ? _getCardImage(
                                                    walletPaymentGatways[index]
                                                        .image,
                                                    size)
                                                : CachedNetworkImage(
                                                    imageUrl:
                                                        walletPaymentGatways[
                                                                index]
                                                            .image,
                                                    fit: BoxFit.contain,
                                                    placeholder:
                                                        (context, url) =>
                                                            const Center(
                                                      child: Loader(),
                                                    ),
                                                    errorWidget:
                                                        (context, url, error) =>
                                                            const Icon(
                                                                Icons.payment,
                                                                size: 24),
                                                  ),
                                          ),
                                          SizedBox(width: size.width * 0.04),
                                          // Payment Info
                                          Expanded(
                                            child: Column(
                                              crossAxisAlignment:
                                                  CrossAxisAlignment.start,
                                              children: [
                                                MyText(
                                                  text: walletPaymentGatways[
                                                              index]
                                                          .isCard
                                                      ? walletPaymentGatways[
                                                              index]
                                                          .gateway
                                                          .toString()
                                                      : walletPaymentGatways[
                                                              index]
                                                          .gateway
                                                          .toString(),
                                                  textStyle: Theme.of(context)
                                                      .textTheme
                                                      .bodyMedium!
                                                      .copyWith(
                                                        color: Theme.of(context)
                                                            .primaryColorDark,
                                                        fontWeight:
                                                            FontWeight.w600,
                                                        fontSize: 16,
                                                      ),
                                                ),
                                                if (walletPaymentGatways[index]
                                                    .isCard)
                                                  Padding(
                                                    padding: EdgeInsets.only(
                                                        top: size.width * 0.01),
                                                    child: MyText(
                                                      text:
                                                          '**** **** **** ${walletPaymentGatways[index].gateway.toString().substring(walletPaymentGatways[index].gateway.toString().length >= 4 ? walletPaymentGatways[index].gateway.toString().length - 4 : 0)}',
                                                      textStyle:
                                                          Theme.of(context)
                                                              .textTheme
                                                              .bodySmall!
                                                              .copyWith(
                                                                color: AppColors
                                                                    .hintColor,
                                                                fontSize: 14,
                                                              ),
                                                    ),
                                                  ),
                                              ],
                                            ),
                                          ),
                                          // Radio Button
                                          Container(
                                            width: size.width * 0.06,
                                            height: size.width * 0.06,
                                            decoration: BoxDecoration(
                                              shape: BoxShape.circle,
                                              color: (context
                                                          .read<AccBloc>()
                                                          .choosenPaymentIndex ==
                                                      index)
                                                  ? Theme.of(context)
                                                      .primaryColor
                                                  : Colors.transparent,
                                              border: Border.all(
                                                width: 2,
                                                color: (context
                                                            .read<AccBloc>()
                                                            .choosenPaymentIndex ==
                                                        index)
                                                    ? Theme.of(context)
                                                        .primaryColor
                                                    : Theme.of(context)
                                                        .disabledColor
                                                        .withAlpha((0.5 * 255)
                                                            .toInt()),
                                              ),
                                            ),
                                            alignment: Alignment.center,
                                            child: (context
                                                        .read<AccBloc>()
                                                        .choosenPaymentIndex ==
                                                    index)
                                                ? Container(
                                                    width: size.width * 0.03,
                                                    height: size.width * 0.03,
                                                    decoration:
                                                        const BoxDecoration(
                                                      shape: BoxShape.circle,
                                                      color: AppColors.white,
                                                    ),
                                                  )
                                                : const SizedBox(),
                                          ),
                                        ],
                                      ),
                                    ),
                                  )
                                : const SizedBox();
                          },
                        ),
                        SizedBox(height: size.width * 0.05),


                        CustomButton(
                          width: size.width,
                          buttonName: AppLocalizations.of(context)!.pay,
                          // Button enabled when payment method is selected (choosenPaymentIndex != null)
                          // Button disabled when no payment method selected (choosenPaymentIndex == null)
                          // Same logic pattern as border: border shows primaryColor when choosenPaymentIndex == index (selected)
                          buttonColor: (context.read<AccBloc>().choosenPaymentIndex != null)
                              ? Theme.of(context).primaryColor
                              : Theme.of(context).dividerColor,

                          onTap: () {
                            if (context.read<AccBloc>().choosenPaymentIndex ==
                                null) {
                              showToast(
                                  message: AppLocalizations.of(context)!.pleaseSelectPaymentMethod);
                            } else {
                              Navigator.pop(context);

                                      final accBloc = context.read<AccBloc>();

                                      print("------- >>>>>>>>>>> choosenPaymentIndex: ${accBloc.choosenPaymentIndex}");

                                      final gateway = walletPaymentGatways[accBloc.choosenPaymentIndex!];

                                      print("------- >>>>>>>>>>>${gateway.gateway}");
                                      print("------- >>>>>>>>>>>${accBloc.addMoney}");

                                      if (gateway.gateway.toLowerCase().contains("razorpay")) {
                                        ///  NEW – Razorpay added here
                                        context.read<AccBloc>().add(
                                          RazorpayPayNowEvent(amount: accBloc.addMoney.toString()),
                                        );

                                        // context.read<AccBloc>().add(
                                        //   RazorpayPayNowEvent(amount: accBloc.addMoney),
                                        // );

                                        // accBloc.add(RazorPayStartEvent(
                                        //   amount: accBloc.addMoney.toString(),
                                        //   orderId: gateway.orderId,  // orderId must come from API
                                        // ));

                                      } else if (!gateway.isCard) {
                                        accBloc.add(
                                          WalletPageReUpdateEvent(
                                            currencySymbol: accBloc.walletResponse!.currencySymbol,
                                            from: '',
                                            requestId: '',
                                            money: accBloc.addMoney.toString(),
                                            url: gateway.url,
                                            userId: accBloc.userData!.id.toString(),
                                          ),
                                        );
                                      } else {
                                        accBloc.add(
                                          AddMoneyFromCardEvent(
                                            amount: accBloc.addMoney.toString(),
                                            cardToken: gateway.url,
                                          ),
                                        );
                                      }
                            }
                          },
                        ),

                        SizedBox(height: size.width * 0.1)
                      ],
                    ),
                  ),
                ),
              )
            : const SizedBox();
      }),
    );
  }

  Widget _getCardImage(String imageString, Size size) {
    final imageLower = imageString.toLowerCase();

    if (imageLower.contains('visa')) {
      return Image.asset(AppImages.visa, fit: BoxFit.contain);
    } else if (imageLower.contains('eftpos')) {
      return Image.asset(AppImages.eftpos, fit: BoxFit.contain);
    } else if (imageLower.contains('american')) {
      return Image.asset(AppImages.americanExpress, fit: BoxFit.contain);
    } else if (imageLower.contains('jcb')) {
      return Image.asset(AppImages.jcb, fit: BoxFit.contain);
    } else if (imageLower.contains('discover') ||
        imageLower.contains('dinners')) {
      return Image.asset(AppImages.discover, fit: BoxFit.contain);
    } else {
      return Image.asset(AppImages.master, fit: BoxFit.contain);
    }
  }
}
