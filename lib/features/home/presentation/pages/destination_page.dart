// ignore_for_file: deprecated_member_use

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:speech_to_text/speech_to_text.dart' as stt;
import 'package:restart_tagxi/common/pickup_icon.dart';
import 'package:restart_tagxi/core/utils/custom_divider.dart';
import 'package:restart_tagxi/l10n/app_localizations.dart';
import '../../../../common/common.dart';
import '../../../../core/utils/custom_button.dart';
import '../../../../core/utils/custom_loader.dart';
import '../../../../core/utils/custom_snack_bar.dart';
import '../../../../core/utils/custom_text.dart';
import '../../../account/presentation/pages/fav_location/page/fav_location.dart';
import '../../../auth/presentation/pages/login_page.dart';
import '../../../bookingpage/presentation/page/booking/page/booking_page.dart';
import '../../application/home_bloc.dart';
import '../../domain/models/stop_address_model.dart';
import '../../domain/models/user_details_model.dart';
import '../widgets/leave_instruction.dart';
import '../widgets/select_contact.dart';
import 'confirm_location_page.dart';

class DestinationPage extends StatefulWidget {
  static const String routeName = '/destinationPage';
  final DestinationPageArguments arg;

  const DestinationPage({super.key, required this.arg});

  @override
  State<DestinationPage> createState() => _DestinationPageState();
}

class _DestinationPageState extends State<DestinationPage> {
  final stt.SpeechToText _speechToText = stt.SpeechToText();
  bool _isListening = false;
  int? _listeningIndex;
  bool _speechEnabled = false;

  @override
  void initState() {
    super.initState();
    _initSpeech();
  }

  void _initSpeech() async {
    try {
      _speechEnabled = await _speechToText.initialize(
        onError: (errorNotification) {
          debugPrint('Speech error: $errorNotification');
          if (mounted) {
            setState(() {
              _isListening = false;
              _listeningIndex = null;
            });
          }
        },
        onStatus: (status) {
          debugPrint('Speech status: $status');
          if (status == 'done' || status == 'notListening') {
            if (mounted) {
              setState(() {
                _isListening = false;
                _listeningIndex = null;
              });
            }
          }
        },
      );
      if (mounted) {
        setState(() {});
      }
    } catch (e) {
      debugPrint('Error initializing speech: $e');
    }
  }

  void _toggleListening(int index, HomeBloc homeBloc) async {
    if (_isListening && _listeningIndex == index) {
      await _speechToText.stop();
      if (mounted) {
        setState(() {
          _isListening = false;
          _listeningIndex = null;
        });
      }
      return;
    }

    if (_isListening) {
      await _speechToText.stop();
    }

    final micStatus = await Permission.microphone.request();
    if (micStatus.isDenied || micStatus.isPermanentlyDenied) {
      if (mounted) {
        showToast(message: AppLocalizations.of(context)!.micPermissionRequired);
      }
      return;
    }

    if (!_speechEnabled) {
      _speechEnabled = await _speechToText.initialize(
        onError: (error) {
          debugPrint('Speech error: $error');
          if (mounted) {
            setState(() {
              _isListening = false;
              _listeningIndex = null;
            });
          }
        },
        onStatus: (status) {
          debugPrint('Speech status: $status');
          if (status == 'done' || status == 'notListening') {
            if (mounted) {
              setState(() {
                _isListening = false;
                _listeningIndex = null;
              });
            }
          }
        },
      );
    }

    if (!_speechEnabled) {
      if (mounted) {
        showToast(
            message:
                AppLocalizations.of(context)!.speechRecognitionNotAvailable);
      }
      return;
    }

    homeBloc.isPickupSelect = (index == 0);
    homeBloc.choosenAddressIndex = index;
    homeBloc.add(UpdateEvent());

    if (mounted) {
      setState(() {
        _isListening = true;
        _listeningIndex = index;
      });
    }

    await _speechToText.listen(
      onResult: (result) {
        final recognizedWords = result.recognizedWords.trim();
        if (recognizedWords.isNotEmpty) {
          if (index < homeBloc.addressTextControllerList.length) {
            final controller = homeBloc.addressTextControllerList[index];
            controller.text = recognizedWords;
            controller.selection = TextSelection.fromPosition(
              TextPosition(offset: controller.text.length),
            );
          }

          if (index < homeBloc.addressList.length) {
            homeBloc.addressList[index] = AddressModel(
              orderId: '',
              address: recognizedWords,
              lat: 0,
              lng: 0,
              name: '',
              number: '',
              pickup: (index == 0),
            );
          }

          if (mounted) {
            homeBloc.add(SearchPlacesEvent(
              context: context,
              mapType: widget.arg.mapType,
              countryCode: widget.arg.userData.countryCode,
              latLng: (homeBloc.pickUpLatLng != null)
                  ? homeBloc.pickUpLatLng!
                  : homeBloc.currentLatLng,
              enbleContryRestrictMap:
                  widget.arg.userData.enableCountryRestrictOnMap,
              searchText: recognizedWords,
            ));
          }
        }
      },
      listenFor: const Duration(seconds: 30),
      pauseFor: const Duration(seconds: 3),
      partialResults: true,
      cancelOnError: true,
    );
  }

  Widget _buildMicButton(int index, HomeBloc homeBloc) {
    final isThisListening = _isListening && _listeningIndex == index;
    return InkWell(
      onTap: () => _toggleListening(index, homeBloc),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        padding: const EdgeInsets.all(4),
        decoration: BoxDecoration(
          color: isThisListening
              ? Colors.red.withOpacity(0.15)
              : Colors.transparent,
          shape: BoxShape.circle,
        ),
        child: Icon(
          isThisListening ? Icons.mic : Icons.mic_none,
          color: isThisListening ? Colors.red : Theme.of(context).primaryColor,
          size: 20,
        ),
      ),
    );
  }

  @override
  void dispose() {
    _speechToText.stop();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    return builderWidget(size);
  }

  Widget builderWidget(Size size) {
    return BlocProvider(
      create: (context) => HomeBloc()
        ..add(GetDirectionEvent())
        ..add(DesinationPageInitEvent(arg: widget.arg)),
      child: BlocListener<HomeBloc, HomeState>(
        listener: (context, state) async {
          final homeBloc = context.read<HomeBloc>();
          if (state is HomeInitialState) {
            CustomLoader.loader(context);
          } else if (state is HomeLoadingStartState) {
            CustomLoader.loader(context);
          } else if (state is HomeLoadingStopState) {
            CustomLoader.dismiss(context);
          } else if (state is LogoutState) {
            if (homeBloc.nearByVechileSubscription != null) {
              homeBloc.nearByVechileSubscription?.cancel();
              homeBloc.nearByVechileSubscription = null;
            }
            Navigator.pushNamedAndRemoveUntil(
                context, LoginPage.routeName, (route) => false);
            await AppSharedPreference.setLoginStatus(false);
          } else if (state is SelectFromMapState) {
            final targetIndex = state.selectedAddressIndex;
            Navigator.pushNamed(context, ConfirmLocationPage.routeName,
                    arguments: ConfirmLocationPageArguments(
                        userData: widget.arg.userData,
                        isPickupEdit: state.isPickUpEdit,
                        isOutstationRide: widget.arg.isOutstationRide,
                        isEditAddress: false,
                        mapType: widget.arg.mapType,
                        transportType: homeBloc.transportType))
                .then(
              (value) {
                if (value != null) {
                  if (!context.mounted) return;
                  final address = value as AddressModel;
                  if (homeBloc.transportType.toLowerCase() == 'delivery') {
                    showModalBottomSheet(
                      context: context,
                      isDismissible: true,
                      enableDrag: false,
                      isScrollControlled: true,
                      barrierColor: Theme.of(context).shadowColor,
                      builder: (_) {
                        return BlocProvider.value(
                          value: homeBloc,
                          child: LeaveInstructions(
                            cont: context,
                            address: address,
                            isSender: state.isPickUpEdit,
                            choosenAddressIndex: targetIndex,
                            name: widget.arg.userData.name,
                            number: widget.arg.userData.mobile,
                            transportType: widget.arg.transportType,
                          ),
                        );
                      },
                    );
                  } else {
                    homeBloc.add(AddOrEditStopAddressEvent(
                      isPickUpEdit: state.isPickUpEdit,
                      choosenAddressIndex: targetIndex,
                      newAddress: address,
                    ));
                  }
                }
              },
            );
          } else if (state is RecentSearchPlaceSelectState) {
            final targetIndex = homeBloc.choosenAddressIndex;
            final isPickup = targetIndex == 0;
            if (isPickup) {
              homeBloc.pickUpLatLng =
                  LatLng(state.address.lat, state.address.lng);
            }
            if (homeBloc.transportType.toLowerCase() == 'delivery') {
              showModalBottomSheet(
                context: context,
                isDismissible: true,
                enableDrag: true,
                isScrollControlled: true,
                barrierColor: Theme.of(context).shadowColor,
                builder: (_) {
                  return PopScope(
                    canPop: false,
                    child: BlocProvider.value(
                      value: homeBloc,
                      child: LeaveInstructions(
                        cont: context,
                        address: state.address,
                        isSender: isPickup,
                        choosenAddressIndex: targetIndex,
                        name: widget.arg.userData.name,
                        number: widget.arg.userData.mobile,
                        transportType: widget.arg.transportType,
                      ),
                    ),
                  );
                },
              );
            } else {
              homeBloc.addressList[targetIndex] = state.address;
              context
                  .read<HomeBloc>()
                  .addressTextControllerList[targetIndex]
                  .text = state.address.address;
              if (!context
                  .read<HomeBloc>()
                  .addressList
                  .any((element) => element.address.isEmpty)) {
                homeBloc.add(ConfirmRideAddressEvent(
                    rideType: widget.arg.transportType,
                    addressList: homeBloc.addressList));
              }
            }
          } else if (state is AddOrEditAddressState) {
            if (!context
                .read<HomeBloc>()
                .addressList
                .any((element) => element.address.isEmpty)) {
              homeBloc.add(ConfirmRideAddressEvent(
                  rideType: widget.arg.isOutstationRide
                      ? 'outstation'
                      : widget.arg.transportType,
                  addressList: homeBloc.addressList));
            }
          } else if (state is ReceiverDetailsState) {
            showModalBottomSheet(
              context: context,
              isDismissible: true,
              enableDrag: true,
              isScrollControlled: true,
              barrierColor: Theme.of(context).shadowColor,
              builder: (_) {
                return BlocProvider.value(
                  value: homeBloc,
                  child: LeaveInstructions(
                      cont: context,
                      address: state.address,
                      transportType: widget.arg.transportType,
                      isSender: homeBloc.choosenAddressIndex == 0 ||
                          homeBloc.isPickupSelect,
                      name: widget.arg.userData.name,
                      number: widget.arg.userData.mobile),
                );
              },
            );
          } else if (state is SelectContactDetailsState) {
            homeBloc.isMyself = false;
            showModalBottomSheet(
              context: context,
              isDismissible: true,
              enableDrag: true,
              useRootNavigator: true,
              isScrollControlled: true,
              builder: (_) {
                return BlocProvider.value(
                  value: homeBloc,
                  child: const SelectFromContactList(),
                );
              },
            );
          } else if (state is ConfirmRideAddressState) {
            if (homeBloc.nearByVechileSubscription != null) {
              homeBloc.nearByVechileSubscription?.cancel();
              homeBloc.nearByVechileSubscription = null;
            }
            if (widget.arg.isFromBooking == true) {
              Navigator.pop(context, {
                'pickupAddressList': homeBloc.pickupAddressList,
                'stopAddressList': homeBloc.stopAddressList,
              });
            } else {
              Navigator.pushNamed(
                context,
                BookingPage.routeName,
                arguments: BookingPageArguments(
                    picklat: homeBloc.pickupAddressList[0].lat.toString(),
                    picklng: homeBloc.pickupAddressList[0].lng.toString(),
                    droplat: homeBloc.stopAddressList.last.lat.toString(),
                    droplng: homeBloc.stopAddressList.last.lng.toString(),
                    userData: widget.arg.userData,
                    transportType: widget.arg.transportType,
                    pickupAddressList: homeBloc.pickupAddressList,
                    stopAddressList: homeBloc.stopAddressList,
                    title: widget.arg.title,
                    polyString: '',
                    distance: '',
                    duration: '',
                    isOutstationRide: widget.arg.isOutstationRide,
                    mapType: widget.arg.mapType,
                    preferenceId: widget.arg.preferenceId,
                    selectedVehicle: widget.arg.selectedVehicle,
                    isScheduledDelivery: widget.arg.isScheduledDelivery),
              );
            }
          } else if (state is RecentRouteSelectState) {
            if (homeBloc.nearByVechileSubscription != null) {
              homeBloc.nearByVechileSubscription?.cancel();
              homeBloc.nearByVechileSubscription = null;
            }
            final bookingArgs = BookingPageArguments(
                picklat: homeBloc.pickupAddressList.first.lat.toString(),
                picklng: homeBloc.pickupAddressList.first.lng.toString(),
                droplat: homeBloc.stopAddressList.last.lat.toString(),
                droplng: homeBloc.stopAddressList.last.lng.toString(),
                userData: widget.arg.userData,
                transportType: widget.arg.transportType,
                pickupAddressList: homeBloc.pickupAddressList,
                stopAddressList: homeBloc.stopAddressList,
                title: widget.arg.title,
                polyString: state.selectedRoute.polyLine,
                distance: (state.selectedRoute.totalDistance * 1000).toString(),
                duration: state.selectedRoute.totalTime.toString(),
                isOutstationRide: widget.arg.isOutstationRide,
                mapType: widget.arg.mapType,
                preferenceId: widget.arg.preferenceId,
                selectedVehicle: widget.arg.selectedVehicle,
                isScheduledDelivery: widget.arg.isScheduledDelivery);

            if (!bookingArgs.isOutstationRide) {
              Navigator.pushNamed(
                context,
                BookingPage.routeName,
                arguments: bookingArgs,
              );
            }
          } else if (state is ServiceNotAvailableState) {
            homeBloc.pickupAddressList.clear();
            homeBloc.stopAddressList.clear();
            homeBloc.add(UpdateEvent());
            showDialog(
              context: context,
              builder: (_) {
                return AlertDialog(
                  content: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Align(
                          alignment: homeBloc.textDirection == 'rtl'
                              ? Alignment.centerLeft
                              : Alignment.centerRight,
                          child: InkWell(
                              onTap: () {
                                Navigator.pop(context);
                              },
                              child: Icon(Icons.cancel_outlined,
                                  color: Theme.of(context).primaryColor))),
                      Center(
                        child: MyText(text: state.message, maxLines: 4),
                      ),
                    ],
                  ),
                  actions: [
                    Center(
                      child: CustomButton(
                        buttonName: AppLocalizations.of(context)!.okText,
                        onTap: () {
                          Navigator.pop(context);
                        },
                      ),
                    )
                  ],
                );
              },
            );
          }
        },
        child: BlocBuilder<HomeBloc, HomeState>(
          builder: (context, state) {
            final homeBloc = context.read<HomeBloc>();
            return Directionality(
              textDirection: homeBloc.textDirection == 'rtl'
                  ? TextDirection.rtl
                  : TextDirection.ltr,
              child: GestureDetector(
                onTap: () {
                  FocusScope.of(context).requestFocus(FocusNode());
                },
                child: SafeArea(
                  child: Scaffold(
                    backgroundColor: Theme.of(context).scaffoldBackgroundColor,
                    appBar: AppBar(
                      // elevation: 0,
                      backgroundColor:
                          Theme.of(context).scaffoldBackgroundColor,
                      automaticallyImplyLeading: false,
                      leading: Padding(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 16, vertical: 3),
                        child: IconButton(
                          icon: const Icon(
                            Icons.arrow_back_ios_new_rounded,
                          ),
                          onPressed: () {
                            Navigator.pop(context);
                          },
                        ),
                      ),
                      centerTitle: false,
                      title: MyText(
                          text: AppLocalizations.of(context)!.planYourTrip,
                          textStyle: Theme.of(context)
                              .textTheme
                              .bodyLarge!
                              .copyWith(fontWeight: FontWeight.bold)),
                    ),
                    body: SafeArea(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          buildLocationSelect(context, size, homeBloc),
                          Expanded(
                            child: SingleChildScrollView(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  if (context
                                      .read<HomeBloc>()
                                      .searchInfoMessage
                                      .isEmpty) ...[
                                    SizedBox(height: size.width * 0.03),
                                    if (homeBloc.userData != null)
                                      buildFavoriteLocations(
                                          context,
                                          context
                                              .read<HomeBloc>()
                                              .userData!
                                              .favouriteLocations
                                              .data,
                                          size,
                                          homeBloc),
                                    SizedBox(height: size.width * 0.03),
                                    if (context
                                        .read<HomeBloc>()
                                        .recentSearchPlaces
                                        .isNotEmpty) ...[
                                      if (context
                                              .read<HomeBloc>()
                                              .recentRoutes
                                              .isNotEmpty &&
                                          homeBloc.recentRoutes.any((element) =>
                                              element.transportType ==
                                              widget.arg.transportType))
                                        buildRecentRoutes(
                                            context, size, homeBloc),
                                      SizedBox(height: size.width * 0.02),
                                      buildRecentSearchLocations(
                                          context, size, homeBloc)
                                    ],
                                  ],
                                  if (context
                                      .read<HomeBloc>()
                                      .searchInfoMessage
                                      .isNotEmpty)
                                    Padding(
                                      padding: const EdgeInsets.only(
                                          left: 16, top: 16),
                                      child: MyText(
                                          text: context
                                              .read<HomeBloc>()
                                              .searchInfoMessage),
                                    ),
                                  if (context
                                      .read<HomeBloc>()
                                      .autoSearchPlaces
                                      .isNotEmpty) ...[
                                    SizedBox(height: size.width * 0.03),
                                    autoSearchPlacesWidget(
                                        context, size, homeBloc)
                                  ]
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    bottomSheet: buildSelectFromMap(size, context, homeBloc),
                    bottomNavigationBar: (!context
                            .read<HomeBloc>()
                            .addressList
                            .any((element) => element.address.isEmpty))
                        ? Padding(
                            padding: EdgeInsets.fromLTRB(16, 4, 16,
                                MediaQuery.of(context).viewInsets.bottom + 4),
                            child: CustomButton(
                              buttonName: AppLocalizations.of(context)!.done,
                              buttonColor: context
                                      .read<HomeBloc>()
                                      .addressList
                                      .any((element) => element.address.isEmpty)
                                  ? Theme.of(context)
                                      .primaryColor
                                      .withOpacity(0.3)
                                  : Theme.of(context).primaryColor,
                              onTap: () {
                                if (!homeBloc.addressList.any(
                                    (element) => element.address.isEmpty)) {
                                  homeBloc.add(ConfirmRideAddressEvent(
                                      rideType: widget.arg.isOutstationRide
                                          ? 'outstation'
                                          : 'taxi',
                                      addressList: context
                                          .read<HomeBloc>()
                                          .addressList));
                                }
                              },
                            ))
                        : null,
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  Widget autoSearchPlacesWidget(
      BuildContext context, Size size, HomeBloc homeBloc) {
    return GestureDetector(
      onTap: () {
        FocusScope.of(context).requestFocus(FocusNode());
      },
      child: SizedBox(
        child: GestureDetector(
          onVerticalDragStart: (details) {
            FocusScope.of(context).requestFocus(FocusNode());
          },
          child: SingleChildScrollView(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Column(
                children: [
                  ListView.separated(
                    itemCount: homeBloc.autoSearchPlaces.length,
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    padding: EdgeInsets.zero,
                    itemBuilder: (context, index) {
                      final autoAddres = context
                          .read<HomeBloc>()
                          .autoSearchPlaces
                          .elementAt(index);
                      return InkWell(
                        onTap: () {
                          FocusScope.of(context).requestFocus(FocusNode());
                          homeBloc.add(RecentSearchPlaceSelectEvent(
                              transportType: widget.arg.isOutstationRide
                                  ? 'outstation'
                                  : widget.arg.transportType,
                              address: autoAddres,
                              isPickupSelect:
                                  homeBloc.choosenAddressIndex == 0));
                        },
                        child: Row(
                          children: [
                            Container(
                              height: size.height * 0.075,
                              width: size.width * 0.075,
                              decoration: BoxDecoration(
                                  color: Theme.of(context)
                                      .disabledColor
                                      .withAlpha((0.25 * 255).toInt()),
                                  shape: BoxShape.circle),
                              alignment: Alignment.center,
                              child: Icon(
                                Icons.location_pin,
                                size: 20,
                                color: Theme.of(context)
                                    .disabledColor
                                    .withAlpha((0.75 * 255).toInt()),
                              ),
                            ),
                            SizedBox(width: size.width * 0.025),
                            SizedBox(
                              width: size.width * 0.8,
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  MyText(
                                      text: autoAddres.address,
                                      textStyle: Theme.of(context)
                                          .textTheme
                                          .bodyLarge!
                                          .copyWith(
                                              color: Theme.of(context)
                                                  .disabledColor,
                                              fontFamily: GoogleFonts.notoSans()
                                                  .fontFamily),
                                      maxLines: 3,
                                      overflow: TextOverflow.ellipsis),
                                ],
                              ),
                            )
                          ],
                        ),
                      );
                    },
                    separatorBuilder: (context, index) {
                      return Divider(color: Theme.of(context).dividerColor);
                    },
                  ),
                  SizedBox(height: size.width * 0.15),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget buildLocationSelect(
      BuildContext context, Size size, HomeBloc homeBloc) {
    final userData = homeBloc.userData ?? widget.arg.userData;
    return Container(
      margin: const EdgeInsets.symmetric(
        horizontal: 10,
      ),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: BoxDecoration(
          color: Theme.of(context).cardColor,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: Theme.of(context).dividerColor.withOpacity(0.1),
          ),
          boxShadow: [
            BoxShadow(
                color: Theme.of(context).shadowColor.withOpacity(0.05),
                offset: const Offset(0, 4),
                blurRadius: 10,
                spreadRadius: 2)
          ]),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text("${userData.name} • ${userData.mobile}",
              style: Theme.of(context).textTheme.bodyMedium),
          const SizedBox(
            height: 12,
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: List.generate(homeBloc.addressList.length, (index) {
              final isPickup = index == 0;
              final controller =
                  homeBloc.addressTextControllerList.elementAt(index);

              return Padding(
                padding: const EdgeInsets.only(bottom: 12.0),
                child: _buildPickupField(
                    homeBloc: homeBloc,
                    index: index,
                    isPickup: isPickup,
                    controller: controller),
              );
            }),
          ),

          // Select on Map Button
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            spacing: 10,
            children: [
              Expanded(
                flex: 6,
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  decoration: BoxDecoration(
                    color: Theme.of(context).primaryColor,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: InkWell(
                    onTap: () {
                      final selectedIndex = homeBloc.choosenAddressIndex
                          .clamp(0, homeBloc.addressList.length - 1);
                      homeBloc.add(SelectFromMapEvent(
                          selectedAddressIndex: selectedIndex,
                          isPickUpEdit: selectedIndex == 0));
                    },
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(Icons.map_outlined, color: Colors.white, size: 18),
                        const SizedBox(width: 8),
                        MyText(
                            text: AppLocalizations.of(context)!.selectOnMap,
                            textStyle: Theme.of(context)
                                .textTheme
                                .bodyLarge!
                                .copyWith(
                                    fontWeight: FontWeight.w600,
                                    color: Colors.white)),
                      ],
                    ),
                  ),
                ),
              ),
              if (homeBloc.addressList.length < 4 &&
                  !widget.arg.isOutstationRide)
                Expanded(
                  flex: 4,
                  child: Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                    decoration: BoxDecoration(
                      color: Theme.of(context).primaryColor,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: InkWell(
                      onTap: () {
                        context.read<HomeBloc>().add(AddStopEvent());
                      },
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(
                            Icons.add,
                            size: 18,
                            color: AppColors.white,
                          ),
                          const SizedBox(width: 4),
                          MyText(
                              text: AppLocalizations.of(context)!.addStop,
                              textStyle: Theme.of(context)
                                  .textTheme
                                  .bodyLarge!
                                  .copyWith(
                                      fontWeight: FontWeight.w600,
                                      color: Colors.white)),
                        ],
                      ),
                    ),
                  ),
                )
            ],
          ),
        ],
      ),
    );
  }

  Widget buildFavoriteLocations(BuildContext context,
      List<FavoriteLocationData> favLocations, Size size, HomeBloc homeBloc) {
    bool isHomeAvailable = false;
    bool isWorkAvailable = false;
    bool isOthersAvailable = false;
    for (var element in favLocations) {
      if (element.addressName == 'Home') {
        isHomeAvailable = true;
      } else if (element.addressName == 'Work') {
        isWorkAvailable = true;
      } else {
        isOthersAvailable = true;
      }
    }
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: [
          const SizedBox(width: 10),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: List.generate(
              favLocations.length,
              (index) {
                final location = favLocations.elementAt(index);
                return Padding(
                  padding: EdgeInsets.only(right: size.width * 0.02),
                  child: InkWell(
                    onTap: () {
                      homeBloc.add(FavLocationSelectEvent(
                          address: location,
                          isPickupSelect: homeBloc.choosenAddressIndex == 0));
                    },
                    child: Container(
                      height: size.width * 0.09,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(20),
                        color: Theme.of(context).primaryColor,
                      ),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 12, vertical: 8),
                        child: Row(
                          children: [
                            Icon(
                              (location.addressName.toLowerCase() == 'home')
                                  ? Icons.home_outlined
                                  : (location.addressName.toLowerCase() ==
                                          'work')
                                      ? Icons.business_center_outlined
                                      : Icons.star_border,
                              size: 18,
                              color: AppColors.white,
                            ),
                            const SizedBox(width: 6),
                            MyText(
                              text: location.addressName,
                              textStyle: Theme.of(context)
                                  .textTheme
                                  .bodySmall!
                                  .copyWith(
                                      fontWeight: FontWeight.w600,
                                      color: AppColors.white),
                            )
                          ],
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              if (!isHomeAvailable)
                Padding(
                  padding: EdgeInsets.only(right: size.width * 0.02),
                  child: InkWell(
                    onTap: () {
                      Navigator.pushNamed(
                              context, FavoriteLocationPage.routeName,
                              arguments: FavouriteLocationPageArguments(
                                  userData:
                                      homeBloc.userData ?? widget.arg.userData))
                          .then(
                        (value) {
                          if (!context.mounted) return;
                          if (value != null && value is UserDetail) {
                            homeBloc.userData = value;
                            homeBloc.favAddressList =
                                value.favouriteLocations.data;
                            homeBloc.add(UpdateEvent());
                          } else {
                            homeBloc.add(GetUserDetailsEvent());
                          }
                        },
                      );
                    },
                    child: Container(
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(20),
                        color: Theme.of(context).primaryColor.withOpacity(0.1),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 12, vertical: 8),
                        child: Row(
                          children: [
                            Icon(
                              Icons.home_outlined,
                              size: 18,
                              color: Theme.of(context).primaryColor,
                            ),
                            const SizedBox(width: 6),
                            MyText(
                                text: AppLocalizations.of(context)!.home,
                                textStyle: Theme.of(context)
                                    .textTheme
                                    .bodySmall!
                                    .copyWith(
                                      fontWeight: FontWeight.w600,
                                    ))
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              if (!isWorkAvailable)
                Padding(
                  padding: EdgeInsets.only(right: size.width * 0.02),
                  child: InkWell(
                    onTap: () {
                      Navigator.pushNamed(
                              context, FavoriteLocationPage.routeName,
                              arguments: FavouriteLocationPageArguments(
                                  userData:
                                      homeBloc.userData ?? widget.arg.userData))
                          .then(
                        (value) {
                          if (!context.mounted) return;
                          if (value != null && value is UserDetail) {
                            homeBloc.userData = value;
                            homeBloc.favAddressList =
                                value.favouriteLocations.data;
                            homeBloc.add(UpdateEvent());
                          } else {
                            homeBloc.add(GetUserDetailsEvent());
                          }
                        },
                      );
                    },
                    child: Container(
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(20),
                        color: Theme.of(context).primaryColor.withOpacity(0.1),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 12, vertical: 8),
                        child: Row(
                          children: [
                            Icon(
                              Icons.business_center_outlined,
                              size: 18,
                              color: Theme.of(context).primaryColor,
                            ),
                            const SizedBox(width: 6),
                            MyText(
                              text: AppLocalizations.of(context)!.work,
                              textStyle: Theme.of(context)
                                  .textTheme
                                  .bodySmall!
                                  .copyWith(fontWeight: FontWeight.w600),
                            )
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              if (!isOthersAvailable)
                Padding(
                  padding: EdgeInsets.only(right: size.width * 0.02),
                  child: InkWell(
                    onTap: () {
                      Navigator.pushNamed(
                              context, FavoriteLocationPage.routeName,
                              arguments: FavouriteLocationPageArguments(
                                  userData:
                                      homeBloc.userData ?? widget.arg.userData))
                          .then(
                        (value) {
                          if (!context.mounted) return;
                          if (value != null && value is UserDetail) {
                            homeBloc.userData = value;
                            homeBloc.favAddressList =
                                value.favouriteLocations.data;
                            homeBloc.add(UpdateEvent());
                          } else {
                            homeBloc.add(GetUserDetailsEvent());
                          }
                        },
                      );
                    },
                    child: Container(
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(20),
                        color: Theme.of(context).primaryColor.withOpacity(0.1),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 12, vertical: 8),
                        child: Row(
                          children: [
                            Icon(
                              Icons.star_border,
                              size: 18,
                              color: Theme.of(context).primaryColor,
                            ),
                            const SizedBox(width: 6),
                            MyText(
                              text: AppLocalizations.of(context)!.others,
                              textStyle: Theme.of(context)
                                  .textTheme
                                  .bodySmall!
                                  .copyWith(fontWeight: FontWeight.w600),
                            )
                          ],
                        ),
                      ),
                    ),
                  ),
                )
            ],
          ),
          const SizedBox(width: 10),
        ],
      ),
    );
  }

  Widget buildRecentRoutes(BuildContext context, Size size, HomeBloc homeBloc) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: SizedBox(
        width: size.width,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            MyText(
              text: AppLocalizations.of(context)!.recentSearchRoutes,
              textStyle: Theme.of(context).textTheme.bodyMedium!.copyWith(
                  color: Theme.of(context).disabledColor,
                  fontWeight: FontWeight.w600),
              maxLines: 1,
            ),
            SizedBox(height: size.width * 0.02),
            SizedBox(
              width: size.width,
              height: size.width * (homeBloc.recentRouteHeight),
              child: PageView.builder(
                controller: homeBloc.recentRoutesPageController,
                scrollDirection: Axis.horizontal,
                physics: const AlwaysScrollableScrollPhysics(),
                itemCount: homeBloc.recentRoutes
                    .where((element) =>
                        element.transportType == widget.arg.transportType)
                    .length,
                itemBuilder: (context, index) {
                  List data = [];
                  data.addAll(homeBloc.recentRoutes.where((element) =>
                      element.transportType == widget.arg.transportType));
                  final route = data.elementAt(index);
                  return (route.transportType == widget.arg.transportType)
                      ? InkWell(
                          onTap: () {
                            homeBloc.add(
                                RecentRouteSelectEvent(selectedRoute: route));
                          },
                          child: Container(
                            margin: const EdgeInsets.only(right: 5),
                            decoration: BoxDecoration(
                              border: Border.all(),
                              color: Theme.of(context)
                                  .disabledColor
                                  .withAlpha((0.1 * 255).toInt()),
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Padding(
                              padding: const EdgeInsets.all(8.0),
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      Padding(
                                        padding: EdgeInsets.symmetric(
                                            horizontal: size.width * 0.018),
                                        child: const PickupIcon(),
                                      ),
                                      Expanded(
                                        child: MyText(
                                          text: route.pickShortAddress,
                                          textStyle: Theme.of(context)
                                              .textTheme
                                              .bodySmall!
                                              .copyWith(fontSize: 13),
                                        ),
                                      ),
                                    ],
                                  ),
                                  if (route.searchStops.data.isNotEmpty) ...[
                                    const Padding(
                                      padding:
                                          EdgeInsets.symmetric(horizontal: 16),
                                      child: VerticalDotDividerWidget(),
                                    ),
                                    ListView.separated(
                                      itemCount: route.searchStops.data.length,
                                      physics:
                                          const NeverScrollableScrollPhysics(),
                                      padding: EdgeInsets.zero,
                                      shrinkWrap: true,
                                      itemBuilder: (context, ind) {
                                        return Row(
                                          mainAxisAlignment:
                                              MainAxisAlignment.start,
                                          children: [
                                            Padding(
                                              padding: EdgeInsets.symmetric(
                                                  horizontal:
                                                      size.width * 0.023),
                                              child: Container(
                                                height: 16,
                                                width: 16,
                                                decoration: BoxDecoration(
                                                  shape: BoxShape.circle,
                                                  color: Theme.of(context)
                                                      .primaryColor,
                                                ),
                                                child: Center(
                                                  child: MyText(
                                                    text: '${ind + 1}',
                                                    textStyle: Theme.of(context)
                                                        .textTheme
                                                        .bodySmall!
                                                        .copyWith(
                                                            color: AppColors
                                                                .white),
                                                  ),
                                                ),
                                              ),
                                            ),
                                            Expanded(
                                              child: MyText(
                                                text: route.searchStops
                                                    .data[ind].shortAddress,
                                                textStyle: Theme.of(context)
                                                    .textTheme
                                                    .bodySmall!
                                                    .copyWith(fontSize: 13),
                                              ),
                                            ),
                                          ],
                                        );
                                      },
                                      separatorBuilder: (context, index) {
                                        return const Row(
                                          mainAxisAlignment:
                                              MainAxisAlignment.start,
                                          children: [
                                            Padding(
                                              padding: EdgeInsets.symmetric(
                                                  horizontal: 16),
                                              child: VerticalDotDividerWidget(),
                                            ),
                                          ],
                                        );
                                      },
                                    ),
                                  ],
                                  const Padding(
                                    padding:
                                        EdgeInsets.symmetric(horizontal: 16),
                                    child: VerticalDotDividerWidget(),
                                  ),
                                  Row(
                                    children: [
                                      Padding(
                                        padding: EdgeInsets.symmetric(
                                            horizontal: size.width * 0.015),
                                        child: const DropIcon(),
                                      ),
                                      Expanded(
                                        child: MyText(
                                          text: route.dropShortAddress,
                                          textStyle: Theme.of(context)
                                              .textTheme
                                              .bodySmall!
                                              .copyWith(fontSize: 13),
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          ),
                        )
                      : const SizedBox();
                },
                onPageChanged: (value) {
                  context
                      .read<HomeBloc>()
                      .add(RecentRoutesChangeIndex(routesIndex: value));
                },
              ),
            ),
            SizedBox(height: size.height * 0.02),
            if (homeBloc.recentRoutes
                    .where((element) =>
                        element.transportType == widget.arg.transportType)
                    .length >
                1)
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: List.generate(
                  context
                      .read<HomeBloc>()
                      .recentRoutes
                      .where((element) =>
                          element.transportType == widget.arg.transportType)
                      .length,
                  (index) {
                    return Container(
                      margin: const EdgeInsets.only(right: 5),
                      height: homeBloc.routesIndex == index ? 10 : 8,
                      width: homeBloc.routesIndex == index ? 10 : 8,
                      decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: homeBloc.routesIndex == index
                              ? Theme.of(context).primaryColor
                              : Theme.of(context).splashColor),
                    );
                  },
                ),
              )
          ],
        ),
      ),
    );
  }

  Widget buildRecentSearchLocations(
      BuildContext context, Size size, HomeBloc homeBloc) {
    return Padding(
      padding: EdgeInsets.only(
          left: 16,
          right: 16,
          bottom: MediaQuery.of(context).viewInsets.bottom),
      child: SizedBox(
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              MyText(
                text: AppLocalizations.of(context)!.searchPlaces,
                textStyle: Theme.of(context).textTheme.bodyMedium!.copyWith(
                    color: Theme.of(context).disabledColor,
                    fontWeight: FontWeight.w600),
                maxLines: 1,
              ),
              SizedBox(height: size.width * 0.02),
              ListView.separated(
                itemCount: homeBloc.recentSearchPlaces.length,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                padding: EdgeInsets.zero,
                itemBuilder: (_, index) {
                  final recentPlace = context
                      .read<HomeBloc>()
                      .recentSearchPlaces
                      .elementAt(index);
                  return InkWell(
                    onTap: () {
                      homeBloc.add(
                        RecentSearchPlaceSelectEvent(
                            transportType: widget.arg.isOutstationRide
                                ? 'outstation'
                                : widget.arg.transportType,
                            address: recentPlace,
                            isPickupSelect: homeBloc.choosenAddressIndex == 0),
                      );
                    },
                    child: SizedBox(
                      height: size.width * 0.14,
                      child: Row(
                        children: [
                          Container(
                            height: size.height * 0.075,
                            width: size.width * 0.075,
                            decoration: BoxDecoration(
                              color: Theme.of(context)
                                  .disabledColor
                                  .withAlpha((0.1 * 255).toInt()),
                              shape: BoxShape.circle,
                            ),
                            alignment: Alignment.center,
                            child: Icon(
                              Icons.location_pin,
                              size: 20,
                              color: Theme.of(context)
                                  .disabledColor
                                  .withAlpha((0.75 * 255).toInt()),
                            ),
                          ),
                          SizedBox(width: size.width * 0.025),
                          SizedBox(
                            width: size.width * 0.75,
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                MyText(
                                  text: recentPlace.address.split(',')[0],
                                  textStyle: Theme.of(context)
                                      .textTheme
                                      .bodyMedium!
                                      .copyWith(
                                          fontSize: 14,
                                          fontWeight: FontWeight.bold),
                                  maxLines: 1,
                                ),
                                MyText(
                                  text: recentPlace.address,
                                  textStyle: Theme.of(context)
                                      .textTheme
                                      .bodySmall!
                                      .copyWith(
                                          fontSize: 13,
                                          color:
                                              Theme.of(context).disabledColor),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
                separatorBuilder: (context, index) {
                  return Divider(
                      color: Theme.of(context)
                          .dividerColor
                          .withAlpha((0.5 * 255).toInt()));
                },
              ),
              SizedBox(height: size.width * 0.15),
            ],
          ),
        ),
      ),
    );
  }

  OutlineInputBorder getBorder(bool isFocused) {
    return OutlineInputBorder(
      borderRadius: BorderRadius.circular(8),
      borderSide: BorderSide(
        width: isFocused ? 2 : 1,
        color: isFocused ? Theme.of(context).primaryColor : Colors.black,
      ),
    );
  }

  Widget _buildPickupField(
      {required HomeBloc homeBloc,
      required int index,
      required bool isPickup,
      required TextEditingController controller}) {
    final isSelected = homeBloc.choosenAddressIndex == index;
    return TextField(
      controller: controller,
      style: GoogleFonts.inter(
        fontSize: 14,
        color: Theme.of(context).primaryColorDark,
      ),
      decoration: InputDecoration(
          labelText: isPickup
              ? AppLocalizations.of(context)!.pickupLocation
              : (homeBloc.addressList.length > 2
                  ? AppLocalizations.of(context)!.dropAddress(index.toString())
                  : AppLocalizations.of(context)!.dropLocation),
          labelStyle: GoogleFonts.inter(
              fontSize: 16, color: Theme.of(context).primaryColorDark),
          floatingLabelBehavior: FloatingLabelBehavior.always,
          border: InputBorder.none,
          enabledBorder: getBorder(isSelected),
          focusedBorder: getBorder(true),
          errorBorder: getBorder(false),
          focusedErrorBorder: getBorder(true),
          disabledBorder: getBorder(false),
          filled: false,
          hintText: isPickup
              ? AppLocalizations.of(context)!.pickupAddress
              : (homeBloc.addressList.length > 2
                  ? AppLocalizations.of(context)!.dropAddress(index.toString())
                  : AppLocalizations.of(context)!.dropLocation),
          hintStyle: GoogleFonts.inter(color: Theme.of(context).hintColor),
          isDense: true,
          contentPadding: const EdgeInsets.symmetric(vertical: 12),
          prefix: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8.0),
            child: Container(
              height: 10,
              width: 10,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: isPickup ? Colors.green : Colors.red,
              ),
            ),
          ),
          suffix: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              _buildMicButton(index, homeBloc),
              const SizedBox(width: 4),
              InkWell(
                onTap: () {
                  if (_isListening && _listeningIndex == index) {
                    _speechToText.stop();
                    setState(() {
                      _isListening = false;
                      _listeningIndex = null;
                    });
                  }
                  homeBloc.addressList[index] = AddressModel.empty(isPickup);
                  homeBloc.addressTextControllerList[index].text = "";
                  homeBloc.choosenAddressIndex = index;
                  homeBloc.isPickupSelect = isPickup;
                  homeBloc.add(UpdateEvent());
                },
                child: Icon(Icons.cancel,
                    color: Theme.of(context).primaryColor, size: 20),
              ),
              const SizedBox(width: 4),
              if (index > 1) ...[
                InkWell(
                  onTap: () {
                    homeBloc.addressTextControllerList.removeAt(index);
                    homeBloc.addressList.removeAt(index);
                    if (homeBloc.choosenAddressIndex >=
                        homeBloc.addressList.length) {
                      homeBloc.choosenAddressIndex =
                          homeBloc.addressList.length - 1;
                    }
                    homeBloc.isPickupSelect =
                        (homeBloc.choosenAddressIndex == 0);
                    homeBloc.add(UpdateEvent());
                  },
                  child: Icon(Icons.remove_circle,
                      color: Theme.of(context).primaryColor, size: 20),
                ),
                const SizedBox(width: 4),
              ],
            ],
          )),
      onTap: () {
        homeBloc.isPickupSelect = isPickup;
        homeBloc.choosenAddressIndex = index;
        homeBloc.add(UpdateEvent());
      },
      onChanged: (value) {
        homeBloc.isPickupSelect = isPickup;
        homeBloc.choosenAddressIndex = index;
        homeBloc.debouncer.run(() {
          if (value.isEmpty) {
            homeBloc.addressList[index] = AddressModel.empty(isPickup);
          }
          homeBloc.add(SearchPlacesEvent(
              context: context,
              mapType: widget.arg.mapType,
              countryCode: widget.arg.userData.countryCode,
              latLng: (homeBloc.pickUpLatLng != null)
                  ? homeBloc.pickUpLatLng!
                  : homeBloc.currentLatLng,
              enbleContryRestrictMap:
                  widget.arg.userData.enableCountryRestrictOnMap,
              searchText: value));
        });
      },
    );
  }

  Widget buildSelectFromMap(
      Size size, BuildContext context, HomeBloc homeBloc) {
    return const SizedBox();
  }
}
