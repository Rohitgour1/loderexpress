import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:restart_tagxi/l10n/app_localizations.dart';

import '../../../../common/common.dart';
import '../../../../core/utils/custom_button.dart';
import '../../../../core/utils/custom_text.dart';
import '../../application/home_bloc.dart';
import '../pages/destination_page.dart';

class SendOrReceiveDelivery extends StatelessWidget {
  final BuildContext cont;
  const SendOrReceiveDelivery({
    super.key,
    required this.cont,
  });



  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    return BlocProvider.value(
      value: cont.read<HomeBloc>(),
      child: BlocBuilder<HomeBloc, HomeState>(
        builder: (context, state) {
          return SafeArea(
            child: Container(
              width: size.width,
              padding: EdgeInsets.only(
                  left: 16,
                  right: 16,
                  bottom: MediaQuery.of(context).viewInsets.bottom),
              decoration: BoxDecoration(
                  color: Theme.of(context).scaffoldBackgroundColor,
                  borderRadius: const BorderRadius.only(
                      topLeft: Radius.circular(20),
                      topRight: Radius.circular(20))),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.center,
                mainAxisSize: MainAxisSize.min,
                children: [
                  SizedBox(height: size.width * 0.05),
                  Image.asset(AppImages.parcel, height: size.width * 0.2),
                  SizedBox(height: size.width * 0.01),
                  MyText(
                      text: AppLocalizations.of(context)!.sendAndReceive,
                      textStyle: Theme.of(context)
                          .textTheme
                          .bodyLarge!
                          .copyWith(
                              color: Theme.of(context).primaryColorDark,
                              fontWeight: FontWeight.bold)),
                  SizedBox(height: size.width * 0.01),
                  MyText(
                    text: AppLocalizations.of(context)!.ourParcelService,
                    maxLines: 2,
                    textAlign: TextAlign.center,
                    textStyle: Theme.of(context).textTheme.bodyMedium!.copyWith(
                        color: Theme.of(context).disabledColor,
                        fontWeight: FontWeight.bold),
                  ),
                  SizedBox(height: size.width * 0.1),
                  CustomButton(
                    buttonName: AppLocalizations.of(context)!.sendParcel,
                    width: size.width * 0.8,
                    onTap: () {
                      Navigator.pop(context);
                        Navigator.pushNamed(
                          cont, // Ensure we use the proper context from parent for routing if needed, or context
                          DestinationPage.routeName,
                          arguments: DestinationPageArguments(
                              title: AppLocalizations.of(context)!.sendParcel,
                              pickupAddress:
                                  cont.read<HomeBloc>().currentLocation,
                              pickupLatLng:
                                  cont.read<HomeBloc>().currentLatLng,
                              userData: cont.read<HomeBloc>().userData!,
                              pickUpChange: false,
                              mapType: cont.read<HomeBloc>().mapType,
                              isOutstationRide: false,
                              selectedVehicle: cont.read<HomeBloc>().selectedVehicle,
                              transportType: 'delivery',
                              isScheduledDelivery: cont.read<HomeBloc>().isScheduledDelivery),
                        );
                    },
                  ),
                  SizedBox(height: size.width * 0.05),
                  CustomButton(
                    buttonName: AppLocalizations.of(context)!.receiveParcel,
                    isBorder: true,
                    textColor: Theme.of(context).primaryColor,
                    buttonColor: Theme.of(context).scaffoldBackgroundColor,
                    width: size.width * 0.8,
                    onTap: () {
                      Navigator.pop(context);
                        Navigator.pushNamed(
                          cont,
                          DestinationPage.routeName,
                          arguments: DestinationPageArguments(
                              title: AppLocalizations.of(context)!.receiveParcel,
                              dropAddress:
                                  cont.read<HomeBloc>().currentLocation,
                              dropLatLng: cont.read<HomeBloc>().currentLatLng,
                              userData: cont.read<HomeBloc>().userData!,
                              pickUpChange: true,
                              mapType: cont.read<HomeBloc>().mapType,
                              isOutstationRide: false,
                              selectedVehicle: cont.read<HomeBloc>().selectedVehicle,
                              transportType: 'delivery',
                              isScheduledDelivery: cont.read<HomeBloc>().isScheduledDelivery),
                        );
                    },
                  ),
                  SizedBox(height: size.width * 0.1),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
