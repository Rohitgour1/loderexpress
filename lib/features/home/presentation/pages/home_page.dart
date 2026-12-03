// ignore_for_file: deprecated_member_use

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:restart_tagxi/core/utils/custom_button.dart';
import 'package:restart_tagxi/l10n/app_localizations.dart';
import '../../../account/presentation/pages/account_page.dart';
import '../../../account/presentation/pages/wallet/page/wallet_page.dart';
import '../../../auth/presentation/pages/login_page.dart';
import '../../../bookingpage/presentation/page/booking/page/booking_page.dart';
import '../../../bookingpage/presentation/page/invoice/page/invoice_page.dart';
import '../../../loading/application/loader_bloc.dart';
import '../../application/home_bloc.dart';
import '../../../../common/common.dart';
import '../../../../core/utils/custom_text.dart';
import '../../domain/models/stop_address_model.dart';
import '../../domain/models/user_details_model.dart';
import '../widgets/get_location_permission.dart';
import '../widgets/home_body_widget.dart';
import '../widgets/home_page_shimmer.dart';
import 'confirm_location_page.dart';
import 'destination_page.dart';
import 'on_going_rides.dart';
import '../../../../core/services/in_app_update_service.dart';

class HomePage extends StatefulWidget {
  static const String routeName = '/homePage';

  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage>
    with TickerProviderStateMixin, WidgetsBindingObserver {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      InAppUpdateService().checkForUpdate(context: context);
    });
  }

  void homeBlocListener(BuildContext context, HomeState state) async {
    final homeBloc = context.read<HomeBloc>();
    if (state is VechileStreamMarkerState) {
      if (homeBloc.nearByVechileSubscription == null) {
        homeBloc.nearByVechileCheckStream(context, this);
      }
    } else if (state is UpdateZoneLocationState) {
      if (homeBloc.mapType == 'google_map') {
        context.read<LoaderBloc>().add(GoogleUpdateUserLocationEvent());
      } else {
        context.read<LoaderBloc>().add(UpdateUserLocationEvent());
      }
    } else if (state is LogoutState) {
      if (homeBloc.nearByVechileSubscription != null) {
        homeBloc.nearByVechileSubscription?.cancel();
        homeBloc.nearByVechileSubscription = null;
      }
      Navigator.pushNamedAndRemoveUntil(
          context, LoginPage.routeName, (route) => false);
      await AppSharedPreference.setLoginStatus(false);
    } else if (state is GetLocationPermissionState) {
      showDialog(
        context: context,
        builder: (_) {
          return GetLocationPermissionWidget(cont: context);
        },
      );
    } else if (state is NavigateToOnGoingRidesPageState) {
      Navigator.pushNamed(context, OnGoingRidesPage.routeName,
              arguments: OnGoingRidesPageArguments(
                  userData: homeBloc.userData!, mapType: homeBloc.mapType))
          .then(
        (value) {
          if (!context.mounted) return;
          homeBloc.add(GetUserDetailsEvent());
        },
      );
    } else if (state is UserOnTripState && state.tripData.acceptedAt == '') {
      if (homeBloc.nearByVechileSubscription != null) {
        homeBloc.nearByVechileSubscription?.cancel();
        homeBloc.nearByVechileSubscription = null;
      }
      Navigator.pushNamedAndRemoveUntil(
        context,
        BookingPage.routeName,
        (route) => false,
        arguments: BookingPageArguments(
          picklat: state.tripData.pickLat,
          picklng: state.tripData.pickLng,
          droplat: state.tripData.dropLat,
          droplng: state.tripData.dropLng,
          pickupAddressList: homeBloc.pickupAddressList,
          stopAddressList: homeBloc.stopAddressList,
          userData: homeBloc.userData!,
          transportType: state.tripData.transportType,
          polyString: state.tripData.polyLine,
          distance:
              (double.parse(state.tripData.totalDistance) * 1000).toString(),
          duration: state.tripData.totalTime.toString(),
          isRentalRide: state.tripData.isRental,
          isWithoutDestinationRide: ((state.tripData.dropLat.isEmpty &&
                      state.tripData.dropLng.isEmpty) &&
                  !state.tripData.isRental)
              ? true
              : false,
          isOutstationRide: state.tripData.isOutStation == "1",
          mapType: homeBloc.mapType,
          selectedVehicle: homeBloc.selectedVehicle,
        ),
      );
    } else if (state is DeliverySelectState) {
      Navigator.pushNamed(
        context, // Ensure we use the proper context from parent for routing if needed, or context
        DestinationPage.routeName,
        arguments: DestinationPageArguments(
            title: AppLocalizations.of(context)!.sendParcel,
            pickupAddress: context.read<HomeBloc>().currentLocation,
            pickupLatLng: context.read<HomeBloc>().currentLatLng,
            userData: context.read<HomeBloc>().userData!,
            pickUpChange: false,
            mapType: context.read<HomeBloc>().mapType,
            isOutstationRide: false,
            selectedVehicle: context.read<HomeBloc>().selectedVehicle,
            transportType: 'delivery',
            isScheduledDelivery: context.read<HomeBloc>().isScheduledDelivery),
      );
    } else if (state is DestinationSelectState) {
      Navigator.pushNamed(
        context,
        DestinationPage.routeName,
        arguments: DestinationPageArguments(
            title: 'Taxi',
            pickupAddress: homeBloc.currentLocation,
            pickupLatLng: homeBloc.currentLatLng,
            dropAddress: state.dropAddress,
            dropLatLng: state.dropLatLng,
            userData: homeBloc.userData!,
            pickUpChange: state.isPickupChange,
            // transportType:
            //     homeBloc.selectedServiceType == 0
            //         ? 'taxi'
            //         : 'delivery',
            transportType: state.transportType,
            isOutstationRide: false,
            mapType: homeBloc.mapType,
            selectedVehicle: state.selectedVehicle,
            isScheduledDelivery: state.isScheduledDelivery),
      );
    } else if (state is OutStationSelectState) {
      Navigator.pushNamed(
        context,
        DestinationPage.routeName,
        arguments: DestinationPageArguments(
          title: homeBloc.transportType == 'taxi' ? 'Taxi' : 'Delivery',
          pickupAddress: homeBloc.currentLocation,
          pickupLatLng: homeBloc.currentLatLng,
          userData: homeBloc.userData!,
          pickUpChange: false,
          // transportType:
          //     homeBloc.selectedServiceType == 0
          //         ? 'taxi'
          //         : 'delivery',
          transportType: homeBloc.transportType,
          isOutstationRide: true,
          mapType: homeBloc.mapType,
          selectedVehicle: homeBloc.selectedVehicle,
        ),
      );
    } else if (state is ConfirmRideAddressState ||
        state is RecentSearchPlaceSelectState) {
      if (homeBloc.pickupAddressList.isNotEmpty &&
          homeBloc.stopAddressList.length == 1) {
        if (homeBloc.nearByVechileSubscription != null) {
          homeBloc.nearByVechileSubscription?.cancel();
          homeBloc.nearByVechileSubscription = null;
        }
        Navigator.pushNamed(
          context,
          BookingPage.routeName,
          arguments: BookingPageArguments(
              picklat: context
                  .read<HomeBloc>()
                  .pickupAddressList
                  .first
                  .lat
                  .toString(),
              picklng: context
                  .read<HomeBloc>()
                  .pickupAddressList
                  .first
                  .lng
                  .toString(),
              droplat:
                  context.read<HomeBloc>().stopAddressList.last.lat.toString(),
              droplng:
                  context.read<HomeBloc>().stopAddressList.last.lng.toString(),
              userData: homeBloc.userData!,
              // transportType:
              //     homeBloc.selectedServiceType == 0
              //         ? 'taxi'
              //         : 'delivery',
              transportType: (state is RecentSearchPlaceSelectState)
                  ? state.transportType
                  : homeBloc.transportType,
              pickupAddressList: homeBloc.pickupAddressList,
              stopAddressList: homeBloc.stopAddressList,
              polyString: '',
              distance: '',
              duration: '',
              isOutstationRide: false,
              mapType: homeBloc.mapType,
              selectedVehicle: (state is RecentSearchPlaceSelectState)
                  ? state.selectedVehicle
                  : homeBloc.selectedVehicle),
        ).then(
          (value) {
            if (!context.mounted) return;
            homeBloc.stopAddressList.clear();
          },
        );
      } else {
        homeBloc.stopAddressList.clear();
      }
    } else if (state is RentalSelectState) {
      Navigator.pushNamed(context, ConfirmLocationPage.routeName,
          arguments: ConfirmLocationPageArguments(
            userData: homeBloc.userData!,
            isPickupEdit: true,
            isOutstationRide: false,
            isEditAddress: false,
            mapType: homeBloc.mapType,
            // transportType: '',
            transportType: homeBloc.transportType,
            selectedVehicle: homeBloc.selectedVehicle,
          )).then(
        (value) {
          if (!context.mounted) return;
          if (value != null) {
            if (homeBloc.nearByVechileSubscription != null) {
              homeBloc.nearByVechileSubscription?.cancel();
              homeBloc.nearByVechileSubscription = null;
            }
            homeBloc.pickupAddressList.clear();
            final add = value as AddressModel;
            homeBloc.pickupAddressList.add(add);
            Navigator.pushNamed(
              context,
              BookingPage.routeName,
              arguments: BookingPageArguments(
                  picklat: context
                      .read<HomeBloc>()
                      .pickupAddressList[0]
                      .lat
                      .toString(),
                  picklng: context
                      .read<HomeBloc>()
                      .pickupAddressList[0]
                      .lng
                      .toString(),
                  droplat: '',
                  droplng: '',
                  userData: homeBloc.userData!,
                  // transportType: homeBloc.userData!.showTaxiRentalRide ? 'taxi' :homeBloc.userData!.showDeliveryRentalRide ? 'delivery' : '' ,
                  transportType: homeBloc.transportType,
                  pickupAddressList: homeBloc.pickupAddressList,
                  stopAddressList: [],
                  polyString: '',
                  distance: '',
                  duration: '',
                  mapType: homeBloc.mapType,
                  isOutstationRide: false,
                  selectedVehicle: homeBloc.selectedVehicle,
                  isRentalRide: true),
            );
          }
        },
      );
    } else if (state is RideWithoutDestinationState) {
      Navigator.pushNamed(context, ConfirmLocationPage.routeName,
          arguments: ConfirmLocationPageArguments(
            userData: homeBloc.userData!,
            isPickupEdit: true,
            isEditAddress: false,
            isOutstationRide: false,
            mapType: homeBloc.mapType,
            // transportType: ''
            transportType: homeBloc.transportType,
          )).then(
        (value) {
          if (!context.mounted) return;
          if (value != null) {
            if (homeBloc.nearByVechileSubscription != null) {
              homeBloc.nearByVechileSubscription?.cancel();
              homeBloc.nearByVechileSubscription = null;
            }
            homeBloc.pickupAddressList.clear();
            final add = value as AddressModel;
            homeBloc.pickupAddressList.add(add);
            Navigator.pushNamed(
              context,
              BookingPage.routeName,
              arguments: BookingPageArguments(
                  picklat: context
                      .read<HomeBloc>()
                      .pickupAddressList[0]
                      .lat
                      .toString(),
                  picklng: context
                      .read<HomeBloc>()
                      .pickupAddressList[0]
                      .lng
                      .toString(),
                  droplat: '',
                  droplng: '',
                  userData: homeBloc.userData!,
                  transportType: 'taxi',
                  pickupAddressList: homeBloc.pickupAddressList,
                  stopAddressList: [],
                  polyString: '',
                  distance: '',
                  duration: '',
                  mapType: homeBloc.mapType,
                  isRentalRide: false,
                  isOutstationRide: false,
                  isWithoutDestinationRide: true),
            );
          }
        },
      );
    } else if (state is UserOnTripState) {
      if (homeBloc.nearByVechileSubscription != null) {
        homeBloc.nearByVechileSubscription?.cancel();
        homeBloc.nearByVechileSubscription = null;
      }
      Navigator.pushNamedAndRemoveUntil(
          context, BookingPage.routeName, (route) => false,
          arguments: BookingPageArguments(
              picklat: state.tripData.pickLat,
              picklng: state.tripData.pickLng,
              droplat: state.tripData.dropLat,
              droplng: state.tripData.dropLng,
              pickupAddressList: homeBloc.pickupAddressList,
              stopAddressList: homeBloc.stopAddressList,
              userData: homeBloc.userData!,
              transportType: state.tripData.transportType,
              polyString: state.tripData.polyLine,
              distance: (double.parse(state.tripData.totalDistance) * 1000)
                  .toString(),
              duration: state.tripData.totalTime.toString(),
              requestId: state.tripData.id,
              mapType: homeBloc.mapType,
              isOutstationRide: state.tripData.isOutStation == "1"));
    } else if (state is UserTripSummaryState) {
      if (homeBloc.nearByVechileSubscription != null) {
        homeBloc.nearByVechileSubscription?.cancel();
        homeBloc.nearByVechileSubscription = null;
      }
      Navigator.pushNamedAndRemoveUntil(
        context,
        InvoicePage.routeName,
        (route) => false,
        arguments: InvoicePageArguments(
            requestData: state.requestData,
            requestBillData: state.requestBillData,
            driverData: state.driverData,
            rideRepository: state.rideRepository),
      );
    } else if (state is ServiceNotAvailableState) {
      homeBloc.stopAddressList.clear();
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
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    try {
      context.read<HomeBloc>().googleMapController = null;
    } catch (_) {}
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.paused) {
      final homeBloc = context.read<HomeBloc>();
      if (homeBloc.nearByVechileSubscription != null) {
        homeBloc.nearByVechileSubscription?.pause();
      }
    }
    if (state == AppLifecycleState.resumed) {
      final homeBloc = context.read<HomeBloc>();
      if (homeBloc.nearByVechileSubscription != null) {
        homeBloc.nearByVechileSubscription?.resume();
      }
      homeBloc.add(GetAnnouncementsEvent());
      InAppUpdateService().checkForUpdate(context: context);
    }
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
        ..add(GetRideModulesEvent())
        ..add(GetUserDetailsEvent())
        ..add(GetAnnouncementsEvent()),
      child: BlocListener<HomeBloc, HomeState>(
        listener: homeBlocListener,
        child: BlocBuilder<HomeBloc, HomeState>(
          builder: (context, state) {
            final homeBloc = context.read<HomeBloc>();
            if (homeBloc.mapType == 'google_map') {
              if (Theme.of(context).brightness == Brightness.dark) {
                if (homeBloc.googleMapController != null) {
                  try {
                    homeBloc.googleMapController!
                        .setMapStyle(homeBloc.darkMapString);
                  } catch (e) {
                    debugPrint('GoogleMapController setMapStyle error: $e');
                  }
                }
              } else {
                if (homeBloc.googleMapController != null) {
                  try {
                    homeBloc.googleMapController!
                        .setMapStyle(homeBloc.lightMapString);
                  } catch (e) {
                    debugPrint('GoogleMapController setMapStyle error: $e');
                  }
                }
              }
            }

            return PopScope(
              canPop: true,
              child: Directionality(
                textDirection: homeBloc.textDirection == 'rtl'
                    ? TextDirection.rtl
                    : TextDirection.ltr,
                child: Scaffold(
                  body: (homeBloc.userData != null &&
                          ((homeBloc.userData!.onTripRequest == null ||
                                  homeBloc.userData!.onTripRequest == "") ||
                              (homeBloc.userData!.metaRequest == null ||
                                  homeBloc.userData!.metaRequest == "")))
                      ? HomeBodyWidget(home: homeBloc)
                      : HomePageShimmer(size: size),
                  bottomNavigationBar: bottomNavigationBar(homeBloc),
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  Widget bottomNavigationBar(HomeBloc homeBloc) {
    return BottomNavigationBar(
      currentIndex: 0,
      selectedItemColor: Theme.of(context).primaryColor,
      unselectedItemColor: Colors.grey,
      showUnselectedLabels: true,
      type: BottomNavigationBarType.fixed,
      selectedLabelStyle: const TextStyle(fontSize: 14),
      unselectedLabelStyle: const TextStyle(fontSize: 14),
      iconSize: 28,
      items: [
        BottomNavigationBarItem(
          icon: const Icon(Icons.home),
          label: AppLocalizations.of(context)!.home,
        ),
        BottomNavigationBarItem(
          icon: const Icon(Icons.receipt_long_outlined),
          label: AppLocalizations.of(context)!.orders,
        ),
        BottomNavigationBarItem(
          icon: const Icon(Icons.account_balance_wallet_outlined),
          label: AppLocalizations.of(context)!.payments,
        ),
        BottomNavigationBarItem(
          icon: const Icon(Icons.person_outline),
          label: AppLocalizations.of(context)!.myAccount,
        ),
      ],
      onTap: (index) {
        if (index == 3) {
          if (homeBloc.userData != null) {
            Navigator.pushNamed(context, AccountPage.routeName,
                    arguments:
                        AccountPageArguments(userData: homeBloc.userData!))
                .then((value) {
              if (!context.mounted) return;
              if (value != null && value is UserDetail) {
                homeBloc.userData = value;
                homeBloc.favAddressList = value.favouriteLocations.data;
                homeBloc.add(UpdateEvent());
              } else {
                homeBloc.add(GetUserDetailsEvent());
              }
            });
          }
        } else if (index == 2) {
          if (homeBloc.userData != null) {
            Navigator.pushNamed(context, WalletHistoryPage.routeName,
                arguments: WalletPageArguments(userData: homeBloc.userData!));
          }
        } else if (index == 1) {
          if (homeBloc.userData != null) {
            Navigator.pushNamed(context, OnGoingRidesPage.routeName,
                arguments: OnGoingRidesPageArguments(
                    userData: homeBloc.userData!, mapType: homeBloc.mapType));
          }
        }
      },
    );
  }
}
