import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';

import '../../../../../../common/common.dart';
import '../../../../../../common/pickup_icon.dart';
// import '../../../../../../core/utils/custom_divider.dart';
import '../../../../../../core/utils/custom_text.dart';
import '../../../../../home/domain/models/stop_address_model.dart';
import '../../../../../home/presentation/pages/destination_page.dart';
import '../../../../application/booking_bloc.dart';
import 'eta_list_view_widget.dart';
import 'rental_ride/rental_eta_list_view.dart';

class RidePreviewWidget extends StatelessWidget {
  final BuildContext cont;
  final BookingPageArguments arg;

  const RidePreviewWidget({super.key, required this.cont, required this.arg});

  void _openEditLocation(BuildContext context, BookingBloc bookingBloc,
      {required bool isPickup, required int editIndex}) {
    final currentPickups = bookingBloc.pickUpAddressList.isNotEmpty
        ? bookingBloc.pickUpAddressList
        : arg.pickupAddressList;
    final currentDrops = bookingBloc.dropAddressList.isNotEmpty
        ? bookingBloc.dropAddressList
        : arg.stopAddressList;

    final allCurrentAddresses = [
      ...currentPickups,
      ...currentDrops,
    ];

    Navigator.pushNamed(
      context,
      DestinationPage.routeName,
      arguments: DestinationPageArguments(
        title: arg.title ?? '',
        userData: bookingBloc.userData ?? arg.userData,
        pickupAddress:
            currentPickups.isNotEmpty ? currentPickups.first.address : null,
        pickupLatLng: currentPickups.isNotEmpty
            ? LatLng(currentPickups.first.lat, currentPickups.first.lng)
            : null,
        dropAddress: currentDrops.isNotEmpty ? currentDrops.first.address : null,
        dropLatLng: currentDrops.isNotEmpty
            ? LatLng(currentDrops.first.lat, currentDrops.first.lng)
            : null,
        initialAddressList: allCurrentAddresses,
        initialSelectedAddressIndex: editIndex,
        pickUpChange: isPickup,
        mapType: bookingBloc.mapType,
        transportType: bookingBloc.transportType,
        isOutstationRide: bookingBloc.isOutstationRide,
        preferenceId: arg.preferenceId,
        selectedVehicle: bookingBloc.selectedVehicle,
        isScheduledDelivery: bookingBloc.isScheduledDelivery,
        isFromBooking: true,
      ),
    ).then((result) {
      if (result != null && result is Map) {
        final List<AddressModel> newPickups =
            (result['pickupAddressList'] as List).cast<AddressModel>();
        final List<AddressModel> newStops =
            (result['stopAddressList'] as List).cast<AddressModel>();
        bookingBloc.add(BookingUpdateRouteAddressesEvent(
          pickupAddressList: newPickups,
          stopAddressList: newStops,
        ));
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.sizeOf(context);
    return BlocProvider.value(
      value: cont.read<BookingBloc>(),
      child: BlocBuilder<BookingBloc, BookingState>(
        builder: (context, state) {
          final bookingBloc = context.read<BookingBloc>();
          return Container(
            decoration: BoxDecoration(
              color: Theme.of(context).scaffoldBackgroundColor,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Drag handle commented out as this is now a normal page
                // const Row(
                //   mainAxisAlignment: MainAxisAlignment.center,
                //   children: [
                //     Center(child: CustomDivider()),
                //   ],
                // ),
                const SizedBox(height: 8),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16.0),
                  child: Container(
                    decoration: BoxDecoration(
                        border: Border.all(color: AppColors.borderColor),
                        borderRadius: BorderRadius.circular(10)),
                    padding: const EdgeInsets.only(right: 10, top: 12, bottom: 12),
                    child: Column(
                      children: [
                        Builder(builder: (context) {
                          final currentPickups =
                              bookingBloc.pickUpAddressList.isNotEmpty
                                  ? bookingBloc.pickUpAddressList
                                  : arg.pickupAddressList;
                          final currentDrops =
                              bookingBloc.dropAddressList.isNotEmpty
                                  ? bookingBloc.dropAddressList
                                  : arg.stopAddressList;
                          final allAddresses = [
                            ...currentPickups,
                            ...currentDrops,
                          ];
                          return ListView.separated(
                              itemCount: allAddresses.length,
                              shrinkWrap: true,
                              physics: const NeverScrollableScrollPhysics(),
                              padding: const EdgeInsets.all(5),
                              itemBuilder: (context, index) {
                                final address = allAddresses.elementAt(index);
                                final isPickup = index == 0;
                                return InkWell(
                                  onTap: () => _openEditLocation(
                                      context, bookingBloc,
                                      isPickup: isPickup,
                                      editIndex: index),
                                  borderRadius: BorderRadius.circular(8),
                                  child: Padding(
                                    padding: const EdgeInsets.symmetric(
                                        vertical: 3.0),
                                    child: Row(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.center,
                                      children: [
                                        Padding(
                                          padding: EdgeInsets.symmetric(
                                              horizontal: size.width * 0.018),
                                          child: isPickup
                                              ? const PickupIcon()
                                              : const DropIcon(),
                                        ),
                                        Expanded(
                                          child: MyText(
                                            text: address.address,
                                            maxLines: 2,
                                            textStyle: Theme.of(context)
                                                .textTheme
                                                .bodySmall!
                                                .copyWith(fontSize: 13),
                                          ),
                                        ),
                                        Padding(
                                          padding: const EdgeInsets.only(
                                              left: 8.0, right: 4.0),
                                          child: Icon(
                                            Icons.edit_outlined,
                                            size: 18,
                                            color:
                                                Theme.of(context).primaryColor,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                );
                              },
                              separatorBuilder: (context, index) {
                                return const Padding(
                                  padding:
                                      EdgeInsets.symmetric(horizontal: 30.0),
                                  child: SizedBox(
                                    height: 15,
                                    child: Center(
                                      child: Divider(),
                                    ),
                                  ),
                                );
                              });
                        }),
                        // if (arg.pickupAddressList.length == 1)
                        //   const Padding(
                        //         padding: EdgeInsets.symmetric(horizontal: 30.0),
                        //         child: SizedBox(
                        //           height: 15,
                        //           child: Center(
                        //             child: Divider(
                        //             ),
                        //           ),
                        //         ),
                        //       ),
                        // if (arg.stopAddressList.isNotEmpty) ...[
                        //   ListView.separated(
                        //     itemCount: arg.stopAddressList.length,
                        //     shrinkWrap: true,
                        //     physics: const NeverScrollableScrollPhysics(),
                        //     // padding: const EdgeInsets.symmetric(vertical: 10),
                        //     itemBuilder: (context, index) {
                        //       final address =
                        //           arg.stopAddressList.elementAt(index);
                        //       return Row(
                        //         children: [
                        //           Padding(
                        //             padding: EdgeInsets.symmetric(
                        //                 horizontal: size.width * 0.015),
                        //             child: const DropIcon(),
                        //           ),
                        //           Expanded(
                        //             child: MyText(
                        //               text: address.address,
                        //               maxLines: 2,
                        //               textStyle: Theme.of(context)
                        //                   .textTheme
                        //                   .bodySmall!
                        //                   .copyWith(fontSize: 13),
                        //             ),
                        //           ),
                        //         ],
                        //       );
                        //     },
                        //     separatorBuilder: (context, index) {
                        //       return const Padding(
                        //         padding: EdgeInsets.symmetric(horizontal: 30.0),
                        //         child: SizedBox(
                        //           height: 15,
                        //           child: Center(
                        //             child: Divider(
                        //             ),
                        //           ),
                        //         ),
                        //       );
                        //     },
                        //   ),
                        //   SizedBox(height: size.width * 0.03),
                        // ],
                      ],
                    ),
                  ),
                ),
                if (!context.read<BookingBloc>().isRentalRide &&
                    context.read<BookingBloc>().etaDetailsList.isNotEmpty) ...[
                  EtaListViewWidget(cont: context, arg: arg, thisValue: this),
                ],
                if (context.read<BookingBloc>().isRentalRide &&
                    context
                        .read<BookingBloc>()
                        .rentalEtaDetailsList
                        .isNotEmpty) ...[
                  SizedBox(height: size.width * 0.02),
                  RentalEtaListViewWidget(
                      cont: context, arg: arg, thisValue: this),
                ],
              ],
            ),
          );
        },
      ),
    );
  }
}
