// ignore_for_file: deprecated_member_use

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:flutter_map/flutter_map.dart' as fm;
import 'package:latlong2/latlong.dart' as fmlt;
import 'package:restart_tagxi/l10n/app_localizations.dart';

import '../../../../../../common/common.dart';
import '../../../../../../common/pickup_icon.dart';
import '../../../../../../core/utils/custom_appbar.dart';
import '../../../../../../core/utils/custom_button.dart';
import '../../../../../../core/utils/custom_snack_bar.dart';
import '../../../../../../core/utils/custom_loader.dart';
import '../../../../../../core/utils/custom_text.dart';
import '../../../../../../core/utils/custom_textfield.dart';
import '../../../../../auth/presentation/pages/login_page.dart';
import '../../../../../home/domain/models/stop_address_model.dart';
import '../../../../../home/presentation/pages/confirm_location_page.dart';
import '../../../../application/booking_bloc.dart';
import '../../../../domain/models/edit_location_model.dart';
import '../widget/booking_select_contacts.dart';
import '../widget/delivery_instruction_widget.dart';

class EditLocationPage extends StatefulWidget {
  static const String routeName = '/editLocationPage';
  final EditLocationPageArguments arg;

  const EditLocationPage({super.key, required this.arg});

  @override
  State<EditLocationPage> createState() => _EditLocationPageState();
}

class _EditLocationPageState extends State<EditLocationPage>
    with WidgetsBindingObserver, TickerProviderStateMixin {
  @override
  void initState() {
    WidgetsBinding.instance.addObserver(this);
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    return builderWidget(size);
  }

  Widget builderWidget(Size size) {
    return BlocProvider(
      create: (context) => BookingBloc()
        ..add(GetDirectionEvent(vsync: this))
        ..add(EditLocationPageInitEvent(arg: widget.arg)),
      child: BlocListener<BookingBloc, BookingState>(
        listener: (context, state) async {
          if (state is BookingInitialState) {
            CustomLoader.loader(context);
          } else if (state is BookingLoadingStartState) {
            CustomLoader.loader(context);
          } else if (state is BookingLoadingStopState) {
            CustomLoader.dismiss(context);
          } else if (state is LogoutState) {
            final bookingBloc = context.read<BookingBloc>();
            if (bookingBloc.nearByVechileSubscription != null) {
              bookingBloc.nearByVechileSubscription?.cancel();
              bookingBloc.nearByVechileSubscription = null;
            }
            Navigator.pushNamedAndRemoveUntil(
                context, LoginPage.routeName, (route) => false);
            await AppSharedPreference.setLoginStatus(false);
          } else if (state is SelectFromMapState) {
            final bookingBloc = context.read<BookingBloc>();
            Navigator.pushNamed(context, ConfirmLocationPage.routeName,
                    arguments: ConfirmLocationPageArguments(
                        userData: widget.arg.userData,
                        isPickupEdit: false,
                        isEditAddress: true,
                        isOutstationRide:
                            widget.arg.requestData.isOutStation == '1',
                        mapType: widget.arg.mapType,
                        latlng: LatLng(
                            bookingBloc
                                .dropAddressList[
                                    bookingBloc.choosenAddressIndex]
                                .lat,
                            bookingBloc
                                .dropAddressList[
                                    bookingBloc.choosenAddressIndex]
                                .lng),
                        transportType: widget.arg.requestData.transportType))
                .then(
              (value) {
                if (value != null) {
                  if (!context.mounted) return;
                  final address = value as AddressModel;
                  final bookingBloc = context.read<BookingBloc>();
                  if (widget.arg.requestData.transportType.toLowerCase() ==
                      'delivery') {
                    showModalBottomSheet(
                      context: context,
                      isDismissible: true,
                      enableDrag: false,
                      isScrollControlled: true,
                      barrierColor: Theme.of(context).shadowColor,
                      builder: (_) {
                        return BlocProvider.value(
                          value: bookingBloc,
                          child: DeliveryInstructions(
                            cont: context,
                            address: address,
                            isReceiveParcel:
                                widget.arg.requestData.parcelType ==
                                    'Receive Parcel',
                            name: widget.arg.userData.name,
                            number: widget.arg.userData.mobile,
                            transportType: widget.arg.requestData.transportType,
                          ),
                        );
                      },
                    );
                  } else {
                    bookingBloc.add(BookingAddOrEditStopAddressEvent(
                      choosenAddressIndex: bookingBloc.choosenAddressIndex,
                      newAddress: address,
                    ));
                    FocusScope.of(context).requestFocus(FocusNode());
                  }
                }
              },
            );
          } else if (state is SelectContactDetailsState) {
            final bookingBloc = context.read<BookingBloc>();
            bookingBloc.isMyself = false;
            showModalBottomSheet(
              context: context,
              isDismissible: true,
              enableDrag: true,
              useRootNavigator: true,
              isScrollControlled: true,
              builder: (_) {
                return BlocProvider.value(
                  value: bookingBloc,
                  child: const BookingSelectContacts(),
                );
              },
            );
          } else if (state is DestinationChangeSuccessState) {
            Navigator.pop(
                context,
                EditLocation(
                    requestData: state.requestData,
                    dropAddressList: state.dropAddressList));
          }
        },
        child: BlocBuilder<BookingBloc, BookingState>(
          builder: (context, state) {
            final bookingBloc = context.read<BookingBloc>();
            if (widget.arg.mapType == 'google_map') {
              if (Theme.of(context).brightness == Brightness.dark) {
                if (bookingBloc.googleMapController != null) {
                  context
                      .read<BookingBloc>()
                      .googleMapController!
                      .setMapStyle(bookingBloc.darkMapString);
                }
              } else {
                if (bookingBloc.googleMapController != null) {
                  context
                      .read<BookingBloc>()
                      .googleMapController!
                      .setMapStyle(bookingBloc.lightMapString);
                }
              }
            }

            return Directionality(
              textDirection: bookingBloc.textDirection == 'rtl'
                  ? TextDirection.rtl
                  : TextDirection.ltr,
              child: Scaffold(
                backgroundColor: Theme.of(context).scaffoldBackgroundColor,
                resizeToAvoidBottomInset: true,
                appBar: CustomAppBar(
                  title: AppLocalizations.of(context)!.edit,
                  automaticallyImplyLeading: true,
                ),
                body: bodyMapBuilder(size, bookingBloc),
                bottomNavigationBar:
                    bottomConfirmationWidget(size, bookingBloc),
              ),
            );
          },
        ),
      ),
    );
  }

  Stack bodyMapBuilder(Size size, BookingBloc bookingBloc) {
    return Stack(
      children: [
        Stack(
          children: [
            (widget.arg.mapType == 'google_map')
                ? GoogleMap(
                    onMapCreated: (GoogleMapController controller) {
                      bookingBloc.googleMapController ??= controller;
                    },
                    compassEnabled: false,
                    initialCameraPosition: CameraPosition(
                      target: LatLng(
                        AppConstants.currentLocations.latitude,
                        AppConstants.currentLocations.longitude,
                      ),
                      zoom: 15.0,
                    ),
                    minMaxZoomPreference: const MinMaxZoomPreference(0, 20),
                    markers: Set.from(bookingBloc.markerList),
                    polylines: bookingBloc.polylines,
                    rotateGesturesEnabled: true,
                    buildingsEnabled: false,
                    zoomControlsEnabled: false,
                    myLocationEnabled: true,
                    myLocationButtonEnabled: false)
                : fm.FlutterMap(
                    mapController: bookingBloc.fmController,
                    options: fm.MapOptions(
                      onTap: (tapPosition, latLng) {},
                      onMapEvent: (v) async {},
                      onPositionChanged: (p, l) async {},
                      initialCenter: fmlt.LatLng(
                          AppConstants.currentLocations.latitude,
                          AppConstants.currentLocations.longitude),
                      initialZoom: 16,
                      minZoom: 5,
                      maxZoom: 20,
                    ),
                    children: [
                      fm.TileLayer(
                        urlTemplate:
                            'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                        userAgentPackageName: 'app.example.com',
                      ),
                      if (bookingBloc.markerList.isNotEmpty)
                        fm.MarkerLayer(
                          markers: List.generate(bookingBloc.markerList.length,
                              (index) {
                            final marker = bookingBloc.markerList[index];
                            return fm.Marker(
                              point: fmlt.LatLng(
                                marker.position.latitude,
                                marker.position.longitude,
                              ),
                              alignment: Alignment.topCenter,
                              child: RotationTransition(
                                turns: AlwaysStoppedAnimation(
                                    marker.rotation / 360),
                                child: Image.asset(
                                  marker.markerId.value.toString() == 'pick'
                                      ? AppImages.pickPin
                                      : (marker.markerId.value.toString() ==
                                                  'drop' ||
                                              marker.markerId.value
                                                  .toString()
                                                  .contains('drop'))
                                          ? AppImages.dropPin
                                          : '',
                                  width: 16,
                                  height: 30,
                                  errorBuilder: (context, error, stackTrace) {
                                    return const SizedBox();
                                  },
                                ),
                              ),
                            );
                          }),
                        ),
                      if (bookingBloc.fmpoly.isNotEmpty)
                        fm.PolylineLayer(
                          polylines: [
                            fm.Polyline(
                              points: bookingBloc.fmpoly,
                              color: AppColors.blue,
                              strokeWidth: 6,
                            ),
                          ],
                        ),
                      const fm.RichAttributionWidget(attributions: []),
                    ],
                  ),
            Positioned(
              bottom: 0,
              right: 16,
              child: InkWell(
                onTap: () {
                  context.read<BookingBloc>().add(BookingLocateMeEvent(
                      mapType: widget.arg.mapType,
                      controller: (widget.arg.mapType == 'google_map')
                          ? bookingBloc.googleMapController
                          : bookingBloc.fmController));
                },
                child: Container(
                  height: size.width * 0.1,
                  width: size.width * 0.1,
                  decoration: BoxDecoration(
                      color: AppColors.white,
                      borderRadius: BorderRadius.circular(20),
                      boxShadow: [
                        BoxShadow(
                            color: Theme.of(context).shadowColor,
                            blurRadius: 1,
                            spreadRadius: 1)
                      ]),
                  margin: const EdgeInsets.only(bottom: 5),
                  child: const Center(
                      child: Icon(
                    Icons.my_location,
                    size: 20,
                    color: AppColors.black,
                  )),
                ),
              ),
            )
          ],
        ),
      ],
    );
  }

  Widget bottomConfirmationWidget(Size size, BookingBloc bookingBloc) {
    return SafeArea(
      child: Container(
        width: size.width,
        decoration: BoxDecoration(
          color: Theme.of(context).scaffoldBackgroundColor,
          boxShadow: [
            BoxShadow(
                color: Theme.of(context).shadowColor,
                offset: const Offset(8, 0),
                blurRadius: 9,
                spreadRadius: 1)
          ],
          borderRadius: const BorderRadius.only(
            topLeft: Radius.circular(10),
            topRight: Radius.circular(10),
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(height: size.width * 0.01),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  MyText(
                      textStyle: Theme.of(context).textTheme.bodyMedium,
                      text: AppLocalizations.of(context)!.destinationAddress),
                  if (bookingBloc.dropAddressList.length < 3)
                    Row(
                      children: [
                        InkWell(
                          onTap: () {
                            bookingBloc.add(AddStopEvent(isExtendTrip: false));
                          },
                          child: Row(
                            children: [
                              const Icon(
                                Icons.add_circle_outline,
                                size: 18,
                              ),
                              const SizedBox(width: 4),
                              MyText(
                                  text: AppLocalizations.of(context)!.addStop,
                                  textStyle: Theme.of(context)
                                      .textTheme
                                      .bodyMedium!
                                      .copyWith(fontWeight: FontWeight.w600)),
                            ],
                          ),
                        ),
                        const SizedBox(width: 12),
                        InkWell(
                          onTap: () {
                            bookingBloc.add(AddStopEvent(isExtendTrip: true));
                          },
                          child: Row(
                            children: [
                              Icon(
                                Icons.add_location_alt_outlined,
                                size: 18,
                                color: Theme.of(context).primaryColor,
                              ),
                              const SizedBox(width: 4),
                              MyText(
                                  text:
                                      AppLocalizations.of(context)!.extendTrip,
                                  textStyle: Theme.of(context)
                                      .textTheme
                                      .bodyMedium!
                                      .copyWith(
                                          fontWeight: FontWeight.w600,
                                          color:
                                              Theme.of(context).primaryColor)),
                            ],
                          ),
                        ),
                      ],
                    )
                ],
              ),
              SizedBox(height: size.width * 0.05),
              buildLocationSelect(size, bookingBloc),
              SizedBox(height: size.width * 0.04),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                decoration: BoxDecoration(
                  color: Colors.amber.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(
                      color: Colors.amber.withValues(alpha: 0.4), width: 0.8),
                ),
                child: Row(
                  children: [
                    Icon(Icons.info_outline,
                        size: 18, color: Colors.amber.shade800),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        AppLocalizations.of(context)!
                            .changingLocationOrAddingStopsMayAlterTripFare,
                        style: TextStyle(
                          fontSize: 12,
                          color: Colors.amber.shade900,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              SizedBox(height: size.width * 0.03),
              CustomButton(
                buttonName: AppLocalizations.of(context)!.continueN,
                width: size.width,
                textSize: bookingBloc.languageCode == 'fr' ? 14 : null,
                onTap: () {
                  if (bookingBloc.dropAddressList
                      .any((element) => element.address.trim().isEmpty)) {
                    showToast(
                        message: AppLocalizations.of(context)!
                            .pleaseChooseAddressForAllStops);
                    return;
                  }
                  if (bookingBloc.dropAddressList.length > 3) {
                    showToast(
                        message: 'A trip can have a maximum of 3 drop-off locations (1 original + 2 additional stops).');
                    return;
                  }
                  bookingBloc.add(ChangeDestinationEvent(
                      requestId: bookingBloc.requestData!.id,
                      duration: bookingBloc.duration,
                      distance: bookingBloc.distance,
                      polyLine: bookingBloc.polyLine,
                      dropAddressList: bookingBloc.dropAddressList));
                  bookingBloc.add(UpdateEvent());
                },
              ),
              SizedBox(height: size.width * 0.05),
            ],
          ),
        ),
      ),
    );
  }

  Widget buildLocationSelect(Size size, BookingBloc bookingBloc) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (bookingBloc.dropAddressList.isNotEmpty) ...[
          Theme(
            data: Theme.of(context).copyWith(
              canvasColor: Colors.white,
              shadowColor: Colors.transparent,
            ),
            child: ReorderableListView(
              shrinkWrap: true,
              padding: EdgeInsets.zero,
              clipBehavior: Clip.antiAlias,
              onReorder: (oldIndex, newIndex) {
                if (oldIndex < bookingBloc.dropAddressList.length &&
                    bookingBloc.dropAddressList[oldIndex].isCompleted) {
                  return;
                }
                int lastCompleted = -1;
                for (int i = 0; i < bookingBloc.dropAddressList.length; i++) {
                  if (bookingBloc.dropAddressList[i].isCompleted) {
                    lastCompleted = i;
                  }
                }
                if (lastCompleted != -1 && newIndex <= lastCompleted + 1) {
                  return;
                }
                bookingBloc
                    .add(ReorderEvent(oldIndex: oldIndex, newIndex: newIndex));
              },
              children: List.generate(
                bookingBloc.dropAddressList.length,
                (index) {
                  final addressItem = bookingBloc.dropAddressList[index];
                  final isCompleted = addressItem.isCompleted;
                  TextEditingController controller =
                      bookingBloc.addressTextControllerList.elementAt(index);
                  return Padding(
                    key: ValueKey(controller),
                    padding: EdgeInsets.only(bottom: size.width * 0.02),
                    child: Row(
                      children: [
                        if (index != 0 &&
                            index !=
                                bookingBloc.dropAddressList.length - 1) ...[
                          Container(
                            height: size.width * 0.05,
                            width: size.width * 0.05,
                            decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                border: Border.all(
                                    width: 0.3,
                                    color: Theme.of(context).disabledColor)),
                            child: Center(
                              child: MyText(
                                  text: '$index',
                                  textStyle:
                                      Theme.of(context).textTheme.bodySmall),
                            ),
                          ),
                          SizedBox(width: size.width * 0.02),
                        ],
                        Expanded(
                          child: Container(
                            decoration: BoxDecoration(
                                color: isCompleted
                                    ? Colors.grey
                                        .withAlpha((0.08 * 255).toInt())
                                    : null,
                                borderRadius: BorderRadius.circular(5),
                                border: Border.all(
                                    width: 0.3,
                                    color: isCompleted
                                        ? Colors.green
                                            .withAlpha((0.5 * 255).toInt())
                                        : Theme.of(context).disabledColor)),
                            child: Row(
                              children: [
                                Expanded(
                                  child: CustomTextField(
                                    controller: controller,
                                    enabled: !isCompleted,
                                    filled: true,
                                    autofocus: false,
                                    keyboardType: TextInputType.none,
                                    fillColor: isCompleted
                                        ? Colors.grey
                                            .withAlpha((0.1 * 255).toInt())
                                        : Theme.of(context)
                                            .disabledColor
                                            .withAlpha((0.1 * 255).toInt()),
                                    enabledBorder: OutlineInputBorder(
                                        borderSide: BorderSide(
                                            width: 0.5,
                                            color: Theme.of(context)
                                                .disabledColor
                                                .withAlpha(
                                                    (0.3 * 255).toInt()))),
                                    focusedBorder: OutlineInputBorder(
                                        borderSide: BorderSide(
                                            width: 0.8,
                                            color: Theme.of(context)
                                                .disabledColor)),
                                    hintText: (index ==
                                            bookingBloc.dropAddressList.length -
                                                1)
                                        ? AppLocalizations.of(context)!
                                            .destinationAddress
                                        : AppLocalizations.of(context)!
                                            .addStopAddress,
                                    hintTextStyle:
                                        Theme.of(context).textTheme.bodyMedium,
                                    prefixConstraints: BoxConstraints(
                                        maxWidth: size.width * 0.065),
                                    prefixIcon: (index == 0 ||
                                            index ==
                                                bookingBloc.dropAddressList
                                                        .length -
                                                    1)
                                        ? const Center(child: DropIcon())
                                        : null,
                                    suffixConstraints: BoxConstraints(
                                        maxWidth: size.width * 0.28),
                                    suffixIcon: isCompleted
                                        ? Padding(
                                            padding: const EdgeInsets.symmetric(
                                                horizontal: 8),
                                            child: Row(
                                              mainAxisSize: MainAxisSize.min,
                                              children: [
                                                const Icon(Icons.check_circle,
                                                    size: 16,
                                                    color: Colors.green),
                                                const SizedBox(width: 4),
                                                Text(
                                                  AppLocalizations.of(context)!
                                                      .completed,
                                                  style: const TextStyle(
                                                      color: Colors.green,
                                                      fontSize: 11,
                                                      fontWeight:
                                                          FontWeight.w600),
                                                ),
                                              ],
                                            ),
                                          )
                                        : controller.text.isNotEmpty
                                            ? Padding(
                                                padding: const EdgeInsets.only(
                                                    right: 10, left: 10),
                                                child: InkWell(
                                                  onTap: () {
                                                    bookingBloc
                                                            .choosenAddressIndex =
                                                        index;
                                                    bookingBloc
                                                        .add(UpdateEvent());
                                                    bookingBloc.add(
                                                        SelectFromMapEvent());
                                                  },
                                                  child: Icon(
                                                    Icons.edit,
                                                    size: 20,
                                                    color: Theme.of(context)
                                                        .disabledColor
                                                        .withAlpha((0.4 * 255)
                                                            .toInt()),
                                                  ),
                                                ),
                                              )
                                            : null,
                                    onTap: isCompleted
                                        ? null
                                        : () {
                                            bookingBloc.choosenAddressIndex =
                                                index;
                                            bookingBloc.add(UpdateEvent());
                                            bookingBloc
                                                .add(SelectFromMapEvent());
                                          },
                                  ),
                                ),
                                if (!isCompleted &&
                                    bookingBloc.dropAddressList.length > 1) ...[
                                  SizedBox(width: size.width * 0.01),
                                  Icon(Icons.drag_indicator_rounded,
                                      color: Theme.of(context).primaryColorDark,
                                      size: 20),
                                  SizedBox(width: size.width * 0.01),
                                ],
                              ],
                            ),
                          ),
                        ),
                        (!isCompleted && bookingBloc.dropAddressList.length > 1)
                            ? InkWell(
                                onTap: () {
                                  bookingBloc.dropAddressList.removeAt(index);
                                  bookingBloc.addressTextControllerList
                                      .removeAt(index);
                                  bookingBloc.add(PolylineEvent(
                                    pickLat: double.parse(
                                        bookingBloc.requestData!.pickLat),
                                    pickLng: double.parse(
                                        bookingBloc.requestData!.pickLng),
                                    dropLat:
                                        bookingBloc.dropAddressList.last.lat,
                                    dropLng:
                                        bookingBloc.dropAddressList.last.lng,
                                    stops:
                                        (bookingBloc.dropAddressList.length > 1)
                                            ? bookingBloc.dropAddressList
                                            : [],
                                    pickAddress:
                                        bookingBloc.requestData!.pickAddress,
                                    dropAddress: bookingBloc
                                        .dropAddressList.last.address,
                                    isDropChanged: true,
                                  ));
                                  bookingBloc.add(AddMarkersEvent(
                                      requestData: bookingBloc.requestData!,
                                      addressList:
                                          bookingBloc.dropAddressList));
                                  bookingBloc.add(UpdateEvent());
                                },
                                child: Padding(
                                  padding:
                                      EdgeInsets.only(left: size.width * 0.015),
                                  child: Icon(
                                    Icons.close,
                                    size: 20,
                                    color: Theme.of(context).disabledColor,
                                  ),
                                ),
                              )
                            : const SizedBox()
                      ],
                    ),
                  );
                },
              ),
            ),
          ),
        ],
      ],
    );
  }
}
