import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../../../../common/common.dart';
import '../../../../common/pickup_icon.dart';

import '../../../../core/utils/custom_loader.dart';
import '../../../../core/utils/custom_text.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../auth/presentation/pages/login_page.dart';
import '../../../bookingpage/presentation/page/booking/page/booking_page.dart';
import '../../../bookingpage/presentation/page/invoice/page/invoice_page.dart';
import '../../application/home_bloc.dart';
import '../../../account/presentation/pages/account_page.dart';
import '../../../account/presentation/pages/history/page/history_page.dart';
import '../../../account/presentation/pages/wallet/page/wallet_page.dart';

class OnGoingRidesPage extends StatelessWidget {
  static const String routeName = '/onGoingRidesPage';
  final OnGoingRidesPageArguments arg;

  const OnGoingRidesPage({super.key, required this.arg});

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;

    return BlocProvider(
      create: (context) => HomeBloc()
        ..add(GetDirectionEvent())
        ..add(GetOnGoingRidesEvent()),
      child: BlocListener<HomeBloc, HomeState>(
        listener: (context, state) async {
          if (state is HomeInitialState) {
            CustomLoader.loader(context);
          } else if (state is HomeLoadingStartState) {
            CustomLoader.loader(context);
          } else if (state is HomeLoadingStopState) {
            CustomLoader.dismiss(context);
          } else if (state is LogoutState) {
            if (context.read<HomeBloc>().nearByVechileSubscription != null) {
              context.read<HomeBloc>().nearByVechileSubscription?.cancel();
              context.read<HomeBloc>().nearByVechileSubscription = null;
            }
            Navigator.pushNamedAndRemoveUntil(
                context, LoginPage.routeName, (route) => false);
            await AppSharedPreference.setLoginStatus(false);
          } else if (state is UserOnTripState) {
            if (context.read<HomeBloc>().nearByVechileSubscription != null) {
              context.read<HomeBloc>().nearByVechileSubscription?.cancel();
              context.read<HomeBloc>().nearByVechileSubscription = null;
            }
            Navigator.pushNamedAndRemoveUntil(
                context, BookingPage.routeName, (route) => false,
                arguments: BookingPageArguments(
                    picklat: state.tripData.pickLat,
                    picklng: state.tripData.pickLng,
                    droplat: state.tripData.dropLat,
                    droplng: state.tripData.dropLng,
                    pickupAddressList:
                        context.read<HomeBloc>().pickupAddressList,
                    stopAddressList: context.read<HomeBloc>().stopAddressList,
                    userData: arg.userData,
                    transportType: state.tripData.transportType,
                    polyString: state.tripData.polyLine,
                    distance:
                        (double.parse(state.tripData.totalDistance) * 1000)
                            .toString(),
                    duration: state.tripData.totalTime.toString(),
                    requestId: state.tripData.id,
                    isOutstationRide: state.tripData.isOutStation == "1",
                    mapType: arg.mapType));
          } else if (state is UserTripSummaryState) {
            if (context.read<HomeBloc>().nearByVechileSubscription != null) {
              context.read<HomeBloc>().nearByVechileSubscription?.cancel();
              context.read<HomeBloc>().nearByVechileSubscription = null;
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
          }
        },
        child: BlocBuilder<HomeBloc, HomeState>(
          builder: (context, state) {
            return Directionality(
              textDirection: context.read<HomeBloc>().textDirection == 'rtl'
                  ? TextDirection.rtl
                  : TextDirection.ltr,
              child: Scaffold(
                appBar: AppBar(
                  elevation: 0,
                  title: Text(
                    AppLocalizations.of(context)!.orders,
                  ),
                  actions: [
                    IconButton(
                      icon: const Icon(Icons.history_rounded),
                      tooltip: AppLocalizations.of(context)!.history,
                      onPressed: () {
                        Navigator.pushNamed(
                          context,
                          HistoryPage.routeName,
                          arguments: HistoryPageArguments(
                            isSupportTicketEnabled:
                                arg.userData.enableSupportTicketFeature,
                          ),
                        );
                      },
                    ),
                  ],
                ),
                body: Padding(
                  padding: const EdgeInsets.all(16),
                  child: context.read<HomeBloc>().isLoading
                      ? const Loader()
                      : (context.read<HomeBloc>().onGoingRideList.isEmpty)
                          ? Center(
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.start,
                                children: [
                                  SizedBox(height: size.height * 0.15),
                                  Container(
                                    width: 250,
                                    height: 250,
                                    decoration: BoxDecoration(
                                      shape: BoxShape.circle,
                                      color: Theme.of(context).cardColor,
                                    ),
                                    padding: const EdgeInsets.all(30),
                                    child: Image.asset(
                                      AppImages.order, // Using order image
                                      fit: BoxFit.contain,
                                      errorBuilder:
                                          (context, error, stackTrace) => Icon(
                                              Icons.inventory_2_outlined,
                                              size: 60,
                                              color: Theme.of(context).hintColor),
                                    ),
                                  ),
                                  const SizedBox(height: 24),
                                  Text(
                                    AppLocalizations.of(context)!.noOrders,
                                    style: TextStyle(
                                      fontSize: 20,
                                      fontWeight: FontWeight.bold,
                                      color: Theme.of(context).primaryColorDark,
                                    ),
                                  ),
                                  const SizedBox(height: 12),
                                  Padding(
                                    padding: const EdgeInsets.symmetric(
                                        horizontal: 32),
                                    child: Text(
                                      AppLocalizations.of(context)!.orderHistoryLimited,
                                      textAlign: TextAlign.center,
                                      style: TextStyle(
                                        fontSize: 14,
                                        color: Theme.of(context).hintColor,
                                        height: 1.5,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(height: 32),
                                  ElevatedButton(
                                    onPressed: () {
                                      Navigator.pop(context);
                                    },
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: Theme.of(context).primaryColor,
                                      foregroundColor: AppColors.white,
                                      padding: const EdgeInsets.symmetric(
                                          horizontal: 48, vertical: 16),
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(8),
                                      ),
                                      minimumSize: const Size(200, 60),
                                    ),
                                    child: Text(
                                      AppLocalizations.of(context)!.bookNow,
                                      style: const TextStyle(
                                        fontSize: 16,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            )
                          : ListView.builder(
                              itemCount: context
                                  .read<HomeBloc>()
                                  .onGoingRideList
                                  .length,
                              shrinkWrap: true,
                              padding: EdgeInsets.zero,
                              physics:
                                  const AlwaysScrollableScrollPhysics(), // Allow refresh if needed
                              itemBuilder: (_, index) {
                                final ride = context
                                    .read<HomeBloc>()
                                    .onGoingRideList
                                    .elementAt(index);
                                return InkWell(
                                  onTap: () {
                                    context.read<HomeBloc>().add(
                                        OnGoingRideOnTapEvent(
                                            selectedIndex: index));
                                  },
                                  child: SizedBox(
                                    child: Column(
                                      children: [
                                        Container(
                                          padding:
                                              EdgeInsets.all(size.width * 0.02),
                                          width: size.width * 0.9,
                                          decoration: BoxDecoration(
                                              color: Theme.of(context)
                                                  .primaryColorDark
                                                  .withAlpha(
                                                      (0.1 * 255).toInt()),
                                              borderRadius: BorderRadius.only(
                                                  topLeft: Radius.circular(
                                                      size.width * 0.02),
                                                  topRight: Radius.circular(
                                                      size.width * 0.02)),
                                              border: Border.all(
                                                  color: Theme.of(context)
                                                      .dividerColor)),
                                          child: Column(
                                            children: [
                                              Row(
                                                mainAxisAlignment:
                                                    MainAxisAlignment
                                                        .spaceBetween,
                                                children: [
                                                  Column(
                                                    crossAxisAlignment:
                                                        CrossAxisAlignment
                                                            .start,
                                                    children: [
                                                      MyText(
                                                          text: ride
                                                              .requestNumber
                                                              .toString(),
                                                          textStyle: Theme.of(
                                                                  context)
                                                              .textTheme
                                                              .bodyLarge!
                                                              .copyWith(
                                                                  fontWeight:
                                                                      FontWeight
                                                                          .bold)),
                                                      MyText(
                                                          text: (ride.acceptedAt !=
                                                                      "" &&
                                                                  ride.isDriverArrived ==
                                                                      0)
                                                              ? AppLocalizations.of(
                                                                      context)!
                                                                  .accepted
                                                              : (ride.isDriverArrived ==
                                                                          1 &&
                                                                      ride.isTripStart ==
                                                                          0)
                                                                  ? AppLocalizations.of(
                                                                          context)!
                                                                      .arrived
                                                                  : (ride.isCompleted ==
                                                                          1)
                                                                      ? AppLocalizations.of(context)!
                                                                          .completed
                                                                      : AppLocalizations.of(
                                                                              context)!
                                                                          .tripStarted,
                                                          textStyle:
                                                              Theme.of(context)
                                                                  .textTheme
                                                                  .bodyMedium!
                                                                  .copyWith(
                                                                    fontSize:
                                                                        14,
                                                                    fontWeight:
                                                                        FontWeight
                                                                            .w400,
                                                                    color: (ride.acceptedAt !=
                                                                                "" &&
                                                                            ride.isDriverArrived ==
                                                                                0)
                                                                        ? Theme.of(context)
                                                                            .primaryColorLight
                                                                        : (ride.isDriverArrived == 1 &&
                                                                                ride.isTripStart == 0)
                                                                            ? Theme.of(context).primaryColor
                                                                            : AppColors.green,
                                                                  )),
                                                      MyText(
                                                          text: ride
                                                              .paymentTypeString
                                                              .toString(),
                                                          textStyle: Theme.of(
                                                                  context)
                                                              .textTheme
                                                              .bodySmall!
                                                              .copyWith(
                                                                  fontWeight:
                                                                      FontWeight
                                                                          .bold)),
                                                    ],
                                                  ),
                                                  Column(
                                                    crossAxisAlignment:
                                                        CrossAxisAlignment.end,
                                                    children: [
                                                      MyText(
                                                          text:
                                                              '',
                                                          textStyle: Theme.of(
                                                                  context)
                                                              .textTheme
                                                              .bodyMedium!
                                                              .copyWith(
                                                                  fontWeight:
                                                                      FontWeight
                                                                          .w400)),
                                                      MyText(
                                                          text:
                                                              '${ride.creatededAtWithDate} ${ride.cvCreatedAt}'
                                                                  .toString(),
                                                          textStyle: Theme.of(
                                                                  context)
                                                              .textTheme
                                                              .bodySmall!
                                                              .copyWith(
                                                                  fontSize: 14,
                                                                  color: Theme.of(
                                                                          context)
                                                                      .disabledColor
                                                                      .withAlpha((0.5 *
                                                                              255)
                                                                          .toInt()))),
                                                    ],
                                                  )
                                                ],
                                              ),
                                              SizedBox(
                                                  height: size.width * 0.02),
                                              Row(
                                                mainAxisAlignment:
                                                    MainAxisAlignment.start,
                                                children: [
                                                  const PickupIcon(),
                                                  Expanded(
                                                    child: MyText(
                                                      text: ride.pickAddress,
                                                      overflow:
                                                          TextOverflow.ellipsis,
                                                    ),
                                                  )
                                                ],
                                              ),
                                              SizedBox(
                                                  height: size.height * 0.02),
                                              if (ride.dropAddress.isNotEmpty)
                                                Row(
                                                  mainAxisAlignment:
                                                      MainAxisAlignment.start,
                                                  children: [
                                                    const DropIcon(),
                                                    Expanded(
                                                      child: MyText(
                                                        text: ride.dropAddress,
                                                        overflow: TextOverflow
                                                            .ellipsis,
                                                      ),
                                                    )
                                                  ],
                                                ),
                                            ],
                                          ),
                                        ),
                                        Container(
                                          padding:
                                              EdgeInsets.all(size.width * 0.02),
                                          width: size.width * 0.9,
                                          decoration: BoxDecoration(
                                              border: Border.all(
                                                  color: Theme.of(context)
                                                      .dividerColor),
                                              color: Theme.of(context)
                                                  .scaffoldBackgroundColor,
                                              borderRadius: BorderRadius.only(
                                                  bottomLeft: Radius.circular(
                                                      size.width * 0.02),
                                                  bottomRight: Radius.circular(
                                                      size.width * 0.02))),
                                          child: Row(
                                            children: [
                                              Expanded(
                                                child: Row(
                                                  children: [
                                                    CachedNetworkImage(
                                                      imageUrl: ride
                                                          .driverDetail
                                                          .data
                                                          .profilePicture,
                                                      height: size.width * 0.11,
                                                      width: size.width * 0.11,
                                                      fit: BoxFit.cover,
                                                      placeholder:
                                                          (context, url) =>
                                                              const Center(
                                                        child: Loader(),
                                                      ),
                                                      errorWidget: (context,
                                                              url, error) =>
                                                          const Center(
                                                              child: Icon(
                                                        Icons.person,
                                                        size: 25,
                                                      )),
                                                    ),
                                                    SizedBox(
                                                        width:
                                                            size.width * 0.03),
                                                    Expanded(
                                                      child: MyText(
                                                        text: ride.driverDetail
                                                            .data.name,
                                                        textStyle:
                                                            Theme.of(context)
                                                                .textTheme
                                                                .bodyLarge,
                                                      ),
                                                    ),
                                                  ],
                                                ),
                                              ),
                                              Expanded(
                                                  child: Column(
                                                crossAxisAlignment:
                                                    CrossAxisAlignment.end,
                                                children: [
                                                  MyText(
                                                    text: ride.driverDetail.data
                                                        .carNumber,
                                                    textStyle: Theme.of(context)
                                                        .textTheme
                                                        .bodySmall,
                                                  ),
                                                  MyText(
                                                    text: ride.driverDetail.data
                                                        .vehicleTypeName
                                                        .toString(),
                                                    textStyle: Theme.of(context)
                                                        .textTheme
                                                        .bodySmall,
                                                  ),
                                                ],
                                              )),
                                              SizedBox(
                                                  width: size.width * 0.02),
                                            ],
                                          ),
                                        ),
                                        SizedBox(height: size.width * 0.03)
                                      ],
                                    ),
                                  ),
                                );
                              }),
                ),
                bottomNavigationBar: BottomNavigationBar(
                  currentIndex: 1, // Orders selected
                  selectedItemColor: Theme.of(context).primaryColor,
                  unselectedItemColor: Colors.grey,
                  showUnselectedLabels: true,
                  type: BottomNavigationBarType.fixed,
                  selectedLabelStyle: const TextStyle(fontSize: 14),
                  unselectedLabelStyle: const TextStyle(fontSize: 14),
                  iconSize: 28,
                  items: [
                    BottomNavigationBarItem(
                      icon: const Icon(Icons.home_outlined),
                      label: AppLocalizations.of(context)!.home,

                    ),
                    BottomNavigationBarItem(
                      icon: const Icon(Icons.receipt_long),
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
                    if (index == 0) {
                      Navigator.pop(context); // Go back to Home
                    } else if (index == 2) {
                      Navigator.pushNamed(
                          context, WalletHistoryPage.routeName,
                          arguments:
                              WalletPageArguments(userData: arg.userData));
                    } else if (index == 3) {
                      Navigator.pushNamed(context, AccountPage.routeName,
                          arguments:
                              AccountPageArguments(userData: arg.userData));
                    }
                  },
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
