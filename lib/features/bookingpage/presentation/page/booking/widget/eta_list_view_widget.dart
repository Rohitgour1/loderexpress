import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../../common/common.dart';
import '../../../../../../core/utils/custom_loader.dart';
import '../../../../../../core/utils/custom_text.dart';
import '../../../../../../core/utils/custom_button.dart';
import '../../../../../../core/utils/custom_textfield.dart';
import '../../../../../../l10n/app_localizations.dart';
import '../../../../application/booking_bloc.dart';
import '../../../../../../core/utils/custom_snack_bar.dart';
import '../../../../domain/models/eta_details_model.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../../../bulk_booking/presentation/pages/bulk_booking_form_page.dart';
import 'bottom/apply_coupons_widget.dart';
import 'bottom/select_payment_widget.dart';
import 'bottom/select_preference_widget.dart';
import 'schedule_ride.dart';

class EtaListViewWidget extends StatefulWidget {
  final BuildContext cont;
  final BookingPageArguments arg;
  final dynamic thisValue;

  const EtaListViewWidget(
      {super.key, required this.cont, required this.arg, this.thisValue});

  @override
  State<EtaListViewWidget> createState() => _EtaListViewWidgetState();
}

class _EtaListViewWidgetState extends State<EtaListViewWidget> {
  bool _hasCheckedSelectedVehicle = false;

  @override
  void initState() {
    super.initState();

    final nameAndWeight = getNameAndWeight(widget.arg.selectedVehicle ?? '');
    widget.cont.read<BookingBloc>().vehicleName = nameAndWeight['name'] ?? '';
    widget.cont.read<BookingBloc>().weightController.text =
        nameAndWeight['weight'] ?? '';
    widget.cont.read<BookingBloc>().maxWeight =
        double.tryParse(nameAndWeight['weight'] ?? '') ?? 0;
    widget.cont.read<BookingBloc>().goodsQtyController.text = '1';
    widget.cont.read<BookingBloc>().worthController.text = '1500';
  }

  Map<String, String> getNameAndWeight(String value) {
    final match = RegExp(r'^(.*?)\s*\((\d+(?:\.\d+)?)\s*[Kk][Gg]\)\s*$')
        .firstMatch(value);

    if (match == null) {
      return {
        'name': value.trim(),
        'weight': '',
      };
    }

    return {
      'name': match.group(1)!.trim(),
      'weight': match.group(2)!.trim(),
    };
  }

  bool _isVehicleMatching(String homeVehicle, EtaDetails eta) {
    String clean(String s) => s
        .toLowerCase()
        .replaceAll(RegExp(r'[\(\)\.\-\_\,]'), ' ')
        .replaceAll(RegExp(r'\s+'), ' ')
        .trim();

    final nameAndWeight = getNameAndWeight(homeVehicle);
    final homeName = clean(nameAndWeight['name'] ?? homeVehicle);
    final etaCleanName =
        clean(eta.name.replaceAll(RegExp(r'\s*\d+\s*[kK][gG]\.?'), '').trim());
    final etaCleanFull = clean(eta.name);

    if (homeName.isEmpty) return false;

    if (homeName == etaCleanName ||
        homeName == etaCleanFull ||
        etaCleanName == homeName ||
        etaCleanFull.contains(homeName) ||
        homeName.contains(etaCleanName)) {
      return true;
    }

    // Category / synonym mappings
    final isHome2W = homeName.contains('bike') ||
        homeName.contains('2 w') ||
        homeName.contains('2w');
    final isEta2W = etaCleanFull.contains('2 wheeler') ||
        etaCleanFull.contains('2w') ||
        etaCleanFull.contains('2 w') ||
        etaCleanFull.contains('bike');
    if (isHome2W && isEta2W) return true;

    final isHomeAuto = homeName.contains('auto');
    final isEtaAuto = etaCleanFull.contains('auto');
    if (isHomeAuto && isEtaAuto) return true;

    final isHome3W = homeName.contains('3 wheeler') ||
        homeName.contains('3w') ||
        homeName.contains('3 w');
    final isEta3W = etaCleanFull.contains('3 wheeler') ||
        etaCleanFull.contains('3w') ||
        etaCleanFull.contains('3 w');
    if (isHome3W && isEta3W) return true;

    final isHomeELoader =
        homeName.contains('e loader') || homeName.contains('eloader');
    final isEtaELoader =
        etaCleanFull.contains('e loader') || etaCleanFull.contains('eloader');
    if (isHomeELoader && isEtaELoader) return true;

    final isHomeTataAce =
        homeName.contains('tata ace') || homeName.contains('ace');
    final isEtaTataAce =
        etaCleanFull.contains('tata ace') || etaCleanFull.contains('ace');
    if (isHomeTataAce && isEtaTataAce) return true;

    final isHomePickup =
        homeName.contains('pickup') || homeName.contains('pick up');
    final isEtaPickup =
        etaCleanFull.contains('pickup') || etaCleanFull.contains('pick up');
    if (isHomePickup && isEtaPickup) return true;

    final isHome407 = homeName.contains('407');
    final isEta407 = etaCleanFull.contains('407');
    if (isHome407 && isEta407) return true;

    return false;
  }

  void _checkAndSyncSelectedVehicle(
    BookingBloc bookingBloc,
    List<EtaDetails> displayList,
    List<EtaDetails> baseList,
  ) {
    if (_hasCheckedSelectedVehicle || displayList.isEmpty) return;
    _hasCheckedSelectedVehicle = true;

    final String homeSelectedVehicle = widget.arg.selectedVehicle?.trim() ?? '';
    if (homeSelectedVehicle.isEmpty) return;

    final int matchedDisplayIndex = displayList.indexWhere(
      (eta) => _isVehicleMatching(homeSelectedVehicle, eta),
    );

    if (matchedDisplayIndex != -1) {
      // The selected vehicle from home screen was found in available list
      final matchedEta = displayList[matchedDisplayIndex];
      final originalIndex = baseList.indexOf(matchedEta);
      final effectiveIndex = originalIndex != -1 ? originalIndex : 0;

      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        if (bookingBloc.selectedVehicleIndex != effectiveIndex) {
          bookingBloc.add(BookingEtaSelectEvent(
            selectedVehicleIndex: effectiveIndex,
            isOutstationRide: bookingBloc.isOutstationRide,
          ));
        }
        final String vehicleName = matchedEta.name
            .replaceAll(RegExp(r'\s*\d+\s*[kK][gG]\.?'), '')
            .trim();
        bookingBloc.vehicleName = vehicleName;
        bookingBloc.weightController.text = matchedEta.capacity.toString();
        bookingBloc.maxWeight = matchedEta.capacity.toDouble();
      });
    } else {
      // The selected vehicle from home screen didn't come in all vehicle list!
      final firstVehicle = displayList.first;
      final originalIndex = baseList.indexOf(firstVehicle);
      final effectiveIndex = originalIndex != -1 ? originalIndex : 0;

      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;

        bookingBloc.selectedVehicleIndex = effectiveIndex;
        final String newVehicleName = firstVehicle.name
            .replaceAll(RegExp(r'\s*\d+\s*[kK][gG]\.?'), '')
            .trim();
        bookingBloc.vehicleName = newVehicleName;
        bookingBloc.weightController.text = firstVehicle.capacity.toString();
        bookingBloc.maxWeight = firstVehicle.capacity.toDouble();
        bookingBloc.goodsQtyController.text = '1';
        bookingBloc.worthController.text = '1500';
        bookingBloc.selectedVehicle = firstVehicle.name;

        bookingBloc.add(BookingEtaSelectEvent(
          selectedVehicleIndex: effectiveIndex,
          isOutstationRide: bookingBloc.isOutstationRide,
        ));

        showToast(
          message: AppLocalizations.of(context)!.selectedVehicleNotAvailable,
        );
      });
    }
  }

  Widget _buildBulkBookingButton(
    BuildContext context,
    BookingBloc bookingBloc,
    List<EtaDetails> displayList,
    List<EtaDetails> baseList,
  ) {
    return FutureBuilder<String>(
      future: AppSharedPreference.getGstin(),
      builder: (context, snapshot) {
        final gstin = (bookingBloc.userData?.gstin != null &&
                bookingBloc.userData!.gstin!.isNotEmpty)
            ? bookingBloc.userData!.gstin!
            : (bookingBloc.gstin.isNotEmpty
                ? bookingBloc.gstin
                : (snapshot.data ?? ''));

        // Rule 1: Only show when user has GSTIN in profile
        if (gstin.isEmpty) {
          return const SizedBox.shrink();
        }

        return InkWell(
          borderRadius: BorderRadius.circular(20),
          onTap: () {
            EtaDetails? selectedEta;
            if (displayList.isNotEmpty &&
                bookingBloc.selectedVehicleIndex < displayList.length) {
              selectedEta = displayList[bookingBloc.selectedVehicleIndex];
            } else if (baseList.isNotEmpty) {
              selectedEta = baseList.first;
            }

            Navigator.pushNamed(
              context,
              BulkBookingFormPage.routeName,
              arguments: BulkBookingFormArguments(
                selectedVehicleType: selectedEta?.zoneTypeId,
                selectedVehicleName: selectedEta?.name,
                selectedVehicleImage: selectedEta != null
                    ? (selectedEta.vehicleIcon.isNotEmpty
                        ? selectedEta.vehicleIcon
                        : selectedEta.icon)
                    : null,
                pickupAddress: widget.arg.pickupAddressList.isNotEmpty
                    ? widget.arg.pickupAddressList.first.address
                    : '',
                pickLat: double.tryParse(widget.arg.picklat),
                pickLng: double.tryParse(widget.arg.picklng),
                dropAddress: widget.arg.stopAddressList.isNotEmpty
                    ? widget.arg.stopAddressList.last.address
                    : '',
                dropLat: double.tryParse(widget.arg.droplat),
                dropLng: double.tryParse(widget.arg.droplng),
                distance: bookingBloc.distance,
                duration: bookingBloc.duration,
                userData: bookingBloc.userData,
                etaVehicleList: baseList,
              ),
            );
          },
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFF4338CA), Color(0xFF6366F1)],
              ),
              borderRadius: BorderRadius.circular(20),
              boxShadow: [
                BoxShadow(
                  color: const Color(0xFF4338CA).withOpacity(0.25),
                  blurRadius: 4,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(
                  Icons.local_shipping_rounded,
                  size: 14,
                  color: Colors.white,
                ),
                const SizedBox(width: 5),
                Text(
                  AppLocalizations.of(context)!.bulkBookingGst,
                  style: GoogleFonts.inter(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 11,
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.sizeOf(context);
    return BlocProvider.value(
      value: widget.cont.read<BookingBloc>(),
      child: BlocBuilder<BookingBloc, BookingState>(
        builder: (context, state) {
          final bookingBloc = context.read<BookingBloc>();

          final baseList = bookingBloc.isMultiTypeVechiles
              ? bookingBloc.sortedEtaDetailsList
              : bookingBloc.etaDetailsList;
          final isSchedule = bookingBloc.isScheduledDelivery ||
              bookingBloc.scheduleDateTime.isNotEmpty;
          final displayList = bookingBloc.showSharedRide
              ? baseList.where((e) => e.enableSharedRide == true).toList()
              : isSchedule
                  ? baseList.where((e) => e.enableScheduleRide == true).toList()
                  : baseList;

          if (!_hasCheckedSelectedVehicle && displayList.isNotEmpty) {
            _checkAndSyncSelectedVehicle(bookingBloc, displayList, baseList);
          } else if (displayList.isNotEmpty) {
            final isCurrentSelectedInDisplay = displayList.any(
              (item) =>
                  baseList.indexOf(item) == bookingBloc.selectedVehicleIndex,
            );
            if (!isCurrentSelectedInDisplay) {
              final firstVehicle = displayList.first;
              final newIndex = baseList.indexOf(firstVehicle);
              WidgetsBinding.instance.addPostFrameCallback((_) {
                if (mounted && bookingBloc.selectedVehicleIndex != newIndex) {
                  bookingBloc.add(BookingEtaSelectEvent(
                    selectedVehicleIndex: newIndex,
                    isOutstationRide: bookingBloc.isOutstationRide,
                  ));
                  final String vehicleName = firstVehicle.name
                      .replaceAll(RegExp(r'\s*\d+\s*[kK][gG]\.?'), '')
                      .trim();
                  bookingBloc.vehicleName = vehicleName;
                  bookingBloc.weightController.text =
                      firstVehicle.capacity.toString();
                  bookingBloc.maxWeight = firstVehicle.capacity.toDouble();
                }
              });
            }
          }
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // On Demand and Bidding removed
              // One Way and round trip removed

              Padding(
                padding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    MyText(
                      text: AppLocalizations.of(context)!.tripDetails,
                      textStyle:
                          Theme.of(context).textTheme.bodyMedium!.copyWith(
                              // fontWeight: FontWeight.bold
                              ),
                    ),


                    // NOTE: Bulk booking banner is currently disabled.
                    // Don't delete or enable it.

                    // _buildBulkBookingButton(
                    //     context, bookingBloc, displayList, baseList),
                    // In Shared mode, show seat selection control instead of calendar
                    if (bookingBloc.showSharedRide)
                      InkWell(
                        onTap: () {
                          showModalBottomSheet(
                            context: context,
                            isScrollControlled: false,
                            enableDrag: true,
                            isDismissible: true,
                            barrierColor: Theme.of(context).shadowColor,
                            backgroundColor:
                                Theme.of(context).scaffoldBackgroundColor,
                            builder: (ctx) {
                              return BlocProvider.value(
                                value: context.read<BookingBloc>(),
                                child: BlocBuilder<BookingBloc, BookingState>(
                                    builder: (context, state) {
                                  final b = context.read<BookingBloc>();
                                  // Local state for temporary seat selection
                                  int tempSelectedSeats = b.selectedSharedSeats;

                                  return StatefulBuilder(
                                    builder: (context, setState) {
                                      return SafeArea(
                                        child: Padding(
                                          padding: const EdgeInsets.all(16.0),
                                          child: Column(
                                            mainAxisSize: MainAxisSize.min,
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            children: [
                                              MyText(
                                                text: AppLocalizations.of(
                                                        context)!
                                                    .selectSeats,
                                                textStyle: Theme.of(context)
                                                    .textTheme
                                                    .bodyLarge!
                                                    .copyWith(
                                                      fontWeight:
                                                          FontWeight.bold,
                                                    ),
                                              ),
                                              const SizedBox(height: 12),
                                              Column(
                                                mainAxisSize: MainAxisSize.min,
                                                children: [
                                                  Builder(
                                                    builder: (context) {
                                                      // Get the selected vehicle's capacity
                                                      final selectedVehicle = b
                                                              .isMultiTypeVechiles
                                                          ? b.sortedEtaDetailsList
                                                                  .isNotEmpty
                                                              ? b.sortedEtaDetailsList[b
                                                                  .selectedVehicleIndex]
                                                              : null
                                                          : b.etaDetailsList
                                                                  .isNotEmpty
                                                              ? b.etaDetailsList[
                                                                  b.selectedVehicleIndex]
                                                              : null;

                                                      final maxCapacity =
                                                          (selectedVehicle
                                                                      ?.capacity ??
                                                                  10)
                                                              .toDouble();
                                                      final divisions =
                                                          (maxCapacity - 1)
                                                              .toInt();

                                                      // Ensure tempSelectedSeats doesn't exceed capacity
                                                      tempSelectedSeats =
                                                          tempSelectedSeats >
                                                                  maxCapacity
                                                                      .toInt()
                                                              ? maxCapacity
                                                                  .toInt()
                                                              : tempSelectedSeats;

                                                      return Column(
                                                        children: [
                                                          // Add tick marks with numbers below the slider
                                                          Padding(
                                                            padding:
                                                                const EdgeInsets
                                                                    .only(
                                                                    top: 8.0),
                                                            child: Row(
                                                              mainAxisAlignment:
                                                                  MainAxisAlignment
                                                                      .spaceEvenly,
                                                              children:
                                                                  List.generate(
                                                                maxCapacity
                                                                    .toInt(),
                                                                (index) => Text(
                                                                  '${index + 1}',
                                                                  style: Theme.of(
                                                                          context)
                                                                      .textTheme
                                                                      .bodySmall!
                                                                      .copyWith(
                                                                        color: Theme.of(context)
                                                                            .primaryColorDark,
                                                                        fontWeight:
                                                                            FontWeight.bold,
                                                                      ),
                                                                ),
                                                              ),
                                                            ),
                                                          ),
                                                          Slider(
                                                            value:
                                                                tempSelectedSeats
                                                                    .toDouble(),
                                                            min: 1.0,
                                                            max: maxCapacity,
                                                            divisions:
                                                                divisions > 0
                                                                    ? divisions
                                                                    : 1,
                                                            label:
                                                                '$tempSelectedSeats',
                                                            activeColor: Theme
                                                                    .of(context)
                                                                .primaryColor,
                                                            inactiveColor: Theme
                                                                    .of(context)
                                                                .dividerColor
                                                                .withAlpha((0.4 *
                                                                        255)
                                                                    .toInt()),
                                                            onChanged: (val) {
                                                              setState(() {
                                                                tempSelectedSeats =
                                                                    val.round();
                                                              });
                                                            },
                                                          ),
                                                        ],
                                                      );
                                                    },
                                                  ),
                                                ],
                                              ),
                                              const SizedBox(height: 8),
                                              Align(
                                                alignment: Alignment.center,
                                                child: CustomButton(
                                                  isBorder: false,
                                                  buttonColor: Theme.of(context)
                                                      .primaryColor,
                                                  textColor: AppColors.white,
                                                  buttonName:
                                                      AppLocalizations.of(
                                                              context)!
                                                          .confirm,
                                                  onTap: () {
                                                    // Update the bloc with the temporary selected seats
                                                    b.add(SelectSharedSeatsEvent(
                                                        seats:
                                                            tempSelectedSeats));

                                                    final baseBloc = context
                                                        .read<BookingBloc>();
                                                    baseBloc.add(
                                                        BookingEtaRequestEvent(
                                                      picklat:
                                                          widget.arg.picklat,
                                                      picklng:
                                                          widget.arg.picklng,
                                                      droplat:
                                                          widget.arg.droplat,
                                                      droplng:
                                                          widget.arg.droplng,
                                                      ridetype: 1,
                                                      transporttype: widget
                                                          .arg.transportType,
                                                      distance:
                                                          baseBloc.distance,
                                                      duration:
                                                          baseBloc.duration,
                                                      polyLine:
                                                          baseBloc.polyLine,
                                                      pickupAddressList: widget
                                                          .arg
                                                          .pickupAddressList,
                                                      dropAddressList: widget
                                                          .arg.stopAddressList,
                                                      isOutstationRide: widget
                                                          .arg.isOutstationRide,
                                                      isWithoutDestinationRide:
                                                          widget.arg
                                                                  .isWithoutDestinationRide ??
                                                              false,
                                                      preferenceId: baseBloc
                                                              .selectedPreferenceDetailsList
                                                              .isNotEmpty
                                                          ? baseBloc
                                                              .selectedPreferenceDetailsList
                                                          : null,
                                                      sharedRide: 1,
                                                      seatsTaken:
                                                          tempSelectedSeats,
                                                    ));
                                                    Navigator.pop(ctx);
                                                  },
                                                ),
                                              )
                                            ],
                                          ),
                                        ),
                                      );
                                    },
                                  );
                                }),
                              );
                            },
                          );
                        },
                        child: Padding(
                          padding: const EdgeInsets.fromLTRB(8.0, 8.0, 8.0, 0),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              MyText(
                                text:
                                    '${AppLocalizations.of(context)!.selectSeats}:  ',
                                textStyle: Theme.of(context)
                                    .textTheme
                                    .bodyMedium!
                                    .copyWith(
                                        color:
                                            Theme.of(context).primaryColorDark,
                                        fontWeight: FontWeight.bold),
                              ),
                              MyText(
                                text: '${bookingBloc.selectedSharedSeats}',
                                textStyle: Theme.of(context)
                                    .textTheme
                                    .bodyMedium!
                                    .copyWith(
                                        color:
                                            Theme.of(context).primaryColorDark,
                                        fontWeight: FontWeight.bold),
                              ),
                            ],
                          ),
                        ),
                      ),
                    if ((!bookingBloc.showBiddingVehicles ||
                            !bookingBloc.isMultiTypeVechiles) &&
                        !bookingBloc.showSharedRide &&
                        widget.arg.userData.showRideLaterFeature)
                      InkWell(
                        onTap: () {
                          showModalBottomSheet(
                              context: context,
                              isScrollControlled: false,
                              enableDrag: false,
                              isDismissible: true,
                              barrierColor: Theme.of(context).shadowColor,
                              backgroundColor:
                                  Theme.of(context).scaffoldBackgroundColor,
                              builder: (_) {
                                return scheduleRide(
                                    context, size, widget.arg, false);
                              });
                        },
                        child: Padding(
                          padding: const EdgeInsets.fromLTRB(8.0, 8.0, 8.0, 0),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              if (bookingBloc.showDateTime.isEmpty) ...[
                                MyText(
                                  text: AppLocalizations.of(context)!.now,
                                  textStyle: Theme.of(context)
                                      .textTheme
                                      .bodyMedium!
                                      .copyWith(
                                        color:
                                            Theme.of(context).primaryColorDark,
                                        // fontWeight: FontWeight.bold
                                      ),
                                ),
                                SizedBox(width: size.width * 0.02),
                                Icon(Icons.calendar_month,
                                    size: size.width * 0.05,
                                    color: Theme.of(context).primaryColorDark),
                              ],
                              if (bookingBloc.showDateTime.isNotEmpty) ...[
                                MyText(
                                  text: bookingBloc.showDateTime,
                                  textStyle: Theme.of(context)
                                      .textTheme
                                      .bodySmall!
                                      .copyWith(
                                          color: Theme.of(context)
                                              .primaryColorDark),
                                ),
                                SizedBox(
                                  width: size.width * 0.01,
                                ),
                                Icon(Icons.cancel_outlined,
                                    size: size.width * 0.05,
                                    color: Theme.of(context).primaryColorDark)
                              ]
                            ],
                          ),
                        ),
                      ),
                  ],
                ),
              ),
              SizedBox(height: size.width * 0.02),
              ((bookingBloc.isEtaFilter && !bookingBloc.filterSuccess) ||
                      ((bookingBloc.isMultiTypeVechiles &&
                              bookingBloc.sortedEtaDetailsList.isEmpty) ||
                          bookingBloc.etaDetailsList.isEmpty))
                  ? SizedBox(
                      height: size.height * 0.49,
                      child: Center(child: Image.asset(AppImages.noDataFound)))
                  : RawScrollbar(
                      child: ListView.builder(
                        shrinkWrap: true,
                        controller: bookingBloc.etaScrollController,
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        physics: const NeverScrollableScrollPhysics(),
                        itemCount: displayList.length,
                        itemBuilder: (context, index) {
                          final eta = displayList.elementAt(index);
                          // Map back to the original index in the base list to keep bloc selection consistent
                          final originalIndex = baseList.indexOf(eta);
                          return InkWell(
                            onTap: () {
                              bookingBloc.add(BookingEtaSelectEvent(
                                  selectedVehicleIndex: originalIndex,
                                  isOutstationRide:
                                      bookingBloc.isOutstationRide));
                              final selectedSize =
                                  bookingBloc.dropAddressList.length == 1
                                      ? bookingBloc.currentSize
                                      : bookingBloc.dropAddressList.length == 2
                                          ? bookingBloc.currentSizeTwo
                                          : bookingBloc.currentSizeThree;
                              bookingBloc.updateScrollHeight(selectedSize);
                              bookingBloc.scrollToBottomFunction(context
                                  .read<BookingBloc>()
                                  .dropAddressList
                                  .length);

                              // Jump to the selected size position in the scroll controller
                              bookingBloc.etaScrollController
                                  .jumpTo(selectedSize);

                              // For Check near ETA
                              bookingBloc.checkNearByEta(
                                  bookingBloc.nearByDriversData,
                                  widget.thisValue);

                              final String vehicleName = eta.name
                                  .replaceAll(
                                      RegExp(r'\s*\d+\s*[kK][gG]\.?'), '')
                                  .trim();
                              context.read<BookingBloc>().vehicleName =
                                  vehicleName;

                              context
                                  .read<BookingBloc>()
                                  .weightController
                                  .text = eta.capacity.toString();
                              context.read<BookingBloc>().maxWeight =
                                  eta.capacity.toDouble();
                              context
                                  .read<BookingBloc>()
                                  .goodsQtyController
                                  .text = '1';
                              context.read<BookingBloc>().worthController.text =
                                  '1500';
                            },
                            child: Container(
                              width: size.width * 0.99,
                              height: (originalIndex ==
                                      bookingBloc.selectedVehicleIndex)
                                  ? (
                                          // eta.name
                                          //     .toLowerCase()
                                          //     .contains('3w') ||
                                          // eta.name
                                          //     .toLowerCase()
                                          //     .contains('eloader') ||
                                          // eta.name
                                          //     .toLowerCase()
                                          //     .contains('pick up') ||
                                          //     ||
                                          // eta.name.toLowerCase().contains('2w')
                                          eta.name
                                                  .toLowerCase()
                                                  .contains('3 wheeler') ||
                                              eta.name
                                                  .toLowerCase()
                                                  .contains('e loader') ||
                                              eta.name
                                                  .toLowerCase()
                                                  .contains('tata ace') ||
                                              eta.name
                                                  .toLowerCase()
                                                  .contains('mini 3w') ||
                                              eta.name
                                                  .toLowerCase()
                                                  .contains('pickup') ||
                                              eta.name
                                                  .toLowerCase()
                                                  .contains('2 wheeler'))
                                      ? size.width * 0.6
                                      : size.width * 0.35
                                  : size.width * 0.2,
                              padding:
                                  const EdgeInsets.symmetric(horizontal: 8),
                              margin: const EdgeInsets.only(bottom: 10),
                              decoration: BoxDecoration(
                                border: Border.all(
                                    width: 1.5,
                                    color: (originalIndex ==
                                            bookingBloc.selectedVehicleIndex)
                                        ? Theme.of(context).primaryColor
                                        : Theme.of(context).cardColor),
                                borderRadius: BorderRadius.circular(5),
                              ),
                              child: Padding(
                                padding: EdgeInsets.all(size.width * 0.01),
                                child: (originalIndex ==
                                        bookingBloc.selectedVehicleIndex)
                                    ? Column(
                                        children: [
                                          Expanded(
                                            child: (eta.name
                                                    .toLowerCase()
                                                    .contains('mini 3w'))
                                                ? _buildMini3WDimensions(
                                                    context, size, eta)
                                                : (eta.name.toLowerCase().contains(
                                                            '3 wheeler') ||
                                                        eta.name
                                                            .toLowerCase()
                                                            .contains('3w'))
                                                    ? _buildThreeWheelerDimensions(
                                                        context, size, eta)
                                                    : (eta.name.toLowerCase().contains('e loader') ||
                                                            eta.name.toLowerCase().contains(
                                                                'eloader'))
                                                        ? _buildELoaderDimensions(
                                                            context, size, eta)
                                                        : (eta.name
                                                                .toLowerCase()
                                                                .contains('auto'))
                                                            ? _buildAutoDimensions(context, size, eta)
                                                            : (eta.name.toLowerCase().contains('pick up') || eta.name.toLowerCase().contains('pickup'))
                                                                ? _buildPickUpDimensions(context, size, eta)
                                                                : (eta.name.toLowerCase().contains('tata ace'))
                                                                    ? _buildTataAceDimensions(context, size, eta)
                                                                    : (eta.name.toLowerCase().contains('2 wheeler') || eta.name.toLowerCase().contains('2w'))
                                                                        ? _buildBikeDimensions(context, size, eta)
                                                                        : CachedNetworkImage(
                                                                            imageUrl:
                                                                                eta.vehicleIcon,
                                                                            fit:
                                                                                BoxFit.contain,
                                                                            placeholder: (context, url) =>
                                                                                const Center(
                                                                              child: Loader(),
                                                                            ),
                                                                            errorWidget: (context, url, error) =>
                                                                                const Center(
                                                                              child: Text(""),
                                                                            ),
                                                                          ),
                                          ),
                                          Row(
                                            mainAxisAlignment:
                                                MainAxisAlignment.spaceBetween,
                                            children: [
                                              _buildVehicleInfo(
                                                  context,
                                                  size,
                                                  bookingBloc,
                                                  eta,
                                                  originalIndex),
                                              _buildVehiclePrice(
                                                  context, bookingBloc, eta),
                                            ],
                                          )
                                        ],
                                      )
                                    : Row(
                                        mainAxisAlignment:
                                            MainAxisAlignment.spaceBetween,
                                        children: [
                                          Row(
                                            mainAxisAlignment:
                                                MainAxisAlignment.start,
                                            children: [
                                              CachedNetworkImage(
                                                imageUrl: eta.vehicleIcon,
                                                height: 45,
                                                width: 45,
                                                fit: BoxFit.cover,
                                                placeholder: (context, url) =>
                                                    const Center(
                                                  child: Loader(),
                                                ),
                                                errorWidget:
                                                    (context, url, error) =>
                                                        const Center(
                                                  child: Text(""),
                                                ),
                                              ),
                                              SizedBox(
                                                  width: size.width * 0.03),
                                              _buildVehicleInfo(
                                                  context,
                                                  size,
                                                  bookingBloc,
                                                  eta,
                                                  originalIndex),
                                            ],
                                          ),
                                          _buildVehiclePrice(
                                              context, bookingBloc, eta),
                                        ],
                                      ),
                              ),
                            ),
                          );
                        },
                      ),
                    ),

              // payment
              if (context.read<BookingBloc>().transportType == 'taxi')
                InkWell(
                  onTap: () {
                    showModalBottomSheet(
                        context: context,
                        barrierColor: Theme.of(context).shadowColor,
                        backgroundColor:
                            Theme.of(context).scaffoldBackgroundColor,
                        shape: const RoundedRectangleBorder(
                          borderRadius: BorderRadius.vertical(
                            top: Radius.circular(20.0),
                          ),
                        ),
                        builder: (_) {
                          return SelectPaymentMethodWidget(cont: context);
                        });
                  },
                  child: Padding(
                    padding: EdgeInsets.only(
                        right: size.width * 0.05,
                        left: size.width * 0.05,
                        bottom: size.width * 0.025,
                        top: size.width * 0.05),
                    child: Container(
                      width: size.width,
                      padding: EdgeInsets.fromLTRB(
                          size.width * 0.05,
                          size.width * 0.025,
                          size.width * 0.05,
                          size.width * 0.025),
                      decoration: BoxDecoration(
                          border: Border.all(
                              width: 1, color: AppColors.borderColor),
                          borderRadius: BorderRadius.circular(10)),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Row(
                            children: [
                              Icon(
                                  context.read<BookingBloc>().isSavedCardChoose
                                      ? Icons.credit_card_rounded
                                      : context
                                                  .read<BookingBloc>()
                                                  .selectedPaymentType ==
                                              'cash'
                                          ? Icons.payments_outlined
                                          : context
                                                      .read<BookingBloc>()
                                                      .selectedPaymentType ==
                                                  'card'
                                              ? Icons.credit_card_rounded
                                              : Icons
                                                  .account_balance_wallet_outlined,
                                  size: size.width * 0.05,
                                  color: (context
                                                  .read<BookingBloc>()
                                                  .selectedPaymentType ==
                                              'wallet' &&
                                          context
                                                  .read<BookingBloc>()
                                                  .userData!
                                                  .wallet
                                                  .data
                                                  .amountBalance <
                                              context
                                                  .read<BookingBloc>()
                                                  .selectedEtaAmount)
                                      ? AppColors.red
                                      : Theme.of(context).primaryColorDark),
                              SizedBox(width: size.width * 0.025),
                              MyText(
                                  text: context
                                          .read<BookingBloc>()
                                          .isSavedCardChoose
                                      ? AppLocalizations.of(context)!.card
                                      : (context
                                                  .read<BookingBloc>()
                                                  .selectedPaymentType ==
                                              'cash')
                                          ? AppLocalizations.of(context)!.cash
                                          : (context
                                                      .read<BookingBloc>()
                                                      .selectedPaymentType ==
                                                  'wallet')
                                              ? AppLocalizations.of(context)!
                                                  .wallet
                                              : context
                                                  .read<BookingBloc>()
                                                  .selectedPaymentType,
                                  textStyle: Theme.of(context)
                                      .textTheme
                                      .bodyMedium!
                                      .copyWith(
                                          // fontWeight: FontWeight.bold,
                                          color: (context
                                                          .read<BookingBloc>()
                                                          .selectedPaymentType ==
                                                      'wallet' &&
                                                  context
                                                          .read<BookingBloc>()
                                                          .userData!
                                                          .wallet
                                                          .data
                                                          .amountBalance <
                                                      context
                                                          .read<BookingBloc>()
                                                          .selectedEtaAmount)
                                              ? AppColors.red
                                              : null)),
                            ],
                          ),
                          Icon(
                            Icons.arrow_forward,
                            size: size.width * 0.06,
                            color: AppColors.hintColor,
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              Builder(builder: (context) {
                final disableCoupons = bookingBloc.showBiddingVehicles;
                return InkWell(
                  onTap: disableCoupons
                      ? null
                      : () {
                          context.read<BookingBloc>().promoErrorText = '';
                          context.read<BookingBloc>().add(UpdateEvent());
                          showModalBottomSheet(
                            context: context,
                            isScrollControlled: true,
                            barrierColor: Theme.of(context).shadowColor,
                            backgroundColor:
                                Theme.of(context).scaffoldBackgroundColor,
                            shape: const RoundedRectangleBorder(
                              borderRadius: BorderRadius.vertical(
                                top: Radius.circular(20.0),
                              ),
                            ),
                            builder: (_) {
                              return BlocProvider.value(
                                value: context.read<BookingBloc>(),
                                child: ApplyCouponWidget(
                                  arg: widget.arg,
                                  cont: context,
                                ),
                              );
                            },
                          );
                        },
                  child: Padding(
                    padding: EdgeInsets.only(
                        left: size.width * 0.05,
                        right: size.width * 0.05,
                        bottom: size.width * 0.025),
                    child: Container(
                      width: size.width,
                      padding: EdgeInsets.fromLTRB(
                          size.width * 0.05,
                          size.width * 0.025,
                          size.width * 0.05,
                          size.width * 0.025),
                      decoration: BoxDecoration(
                          border: Border.all(
                              width: 1, color: AppColors.borderColor),
                          borderRadius: BorderRadius.circular(10)),
                      child: Opacity(
                        opacity: disableCoupons ? 0.4 : 1,
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Row(children: [
                              Image.asset(
                                AppImages.ticketImage,
                                width: size.width * 0.05,
                              ),
                              SizedBox(width: size.width * 0.025),
                              MyText(
                                  text: AppLocalizations.of(context)!.coupon,
                                  textStyle: Theme.of(context)
                                      .textTheme
                                      .bodyMedium!
                                      .copyWith())
                            ]),
                            Icon(
                              Icons.arrow_forward,
                              size: size.width * 0.06,
                              color: AppColors.hintColor,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                );
              }),

              // instructions
              Padding(
                padding: EdgeInsets.only(
                    left: size.width * 0.05,
                    right: size.width * 0.05,
                    bottom: MediaQuery.of(context).viewInsets.bottom),
                child: CustomTextField(
                  controller:
                      context.read<BookingBloc>().instructionsController,
                  borderRadius: 10,
                  filled: true,
                  hintText:
                      '${AppLocalizations.of(context)!.instructions}(${AppLocalizations.of(context)!.optional})',
                  maxLine: 3,
                  keyboardType: TextInputType.text,
                  onChange: (p0) {
                    context.read<BookingBloc>().add(UpdateEvent());
                  },
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildVehicleInfo(BuildContext context, Size size,
      BookingBloc bookingBloc, dynamic eta, int originalIndex) {
    // Extract weight like '300 kg', '750kg' etc from name
    // final weightMatch = RegExp(r'(\d+\s*[kK][gG])').firstMatch(eta.name);
    // final String? extractedWeight = weightMatch?.group(0);

    // // Clean name by removing the weight part
    // final String cleanName =
    //     eta.name.replaceAll(RegExp(r'\s*\d+\s*[kK][gG]\.?'), '').trim();

    // Determine weight text for the brown section
    String weightText;
    final nameAndWeight = getNameAndWeight(eta.name ?? '');
    weightText = '${eta.capacity ?? 0.0} kg';

    if ((originalIndex == bookingBloc.selectedVehicleIndex) &&
        (eta.name.toLowerCase().contains('mini'))) {
      weightText = '$weightText • 1.5ft x 3.5ft x 4ft';
    } else if ((originalIndex == bookingBloc.selectedVehicleIndex) &&
        (eta.name.toLowerCase().contains('3 wheeler') ||
            eta.name.toLowerCase().contains('3w'))) {
      weightText = '$weightText • 5.5ft x 4.5ft x 5ft';
    } else if ((originalIndex == bookingBloc.selectedVehicleIndex) &&
        (eta.name.toLowerCase().contains('e loader') ||
            eta.name.toLowerCase().contains('eloader'))) {
      weightText = '$weightText • 4.2ft x 3.5ft x 1ft';
    } else if ((originalIndex == bookingBloc.selectedVehicleIndex) &&
        (eta.name.toLowerCase().contains('tata ace'))) {
      weightText = '$weightText • 7ft x 4.5ft x 5.5ft';
    } else if ((originalIndex == bookingBloc.selectedVehicleIndex) &&
        (eta.name.toLowerCase().contains('auto'))) {
      weightText = '$weightText • 1.5ft x 3.5ft x 4ft';
    } else if ((originalIndex == bookingBloc.selectedVehicleIndex) &&
        (eta.name.toLowerCase().contains('pick up') ||
            eta.name.toLowerCase().contains('pickup'))) {
      weightText = '1300 kg • 8.5ft x 5ft x 5.5ft';
    } else if ((originalIndex == bookingBloc.selectedVehicleIndex) &&
        (eta.name.toLowerCase().contains('2 wheeler') ||
            eta.name.toLowerCase().contains('2w'))) {
      weightText = '$weightText • 40cm x 40cm x 40cm';
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        MyText(
          text: nameAndWeight['name'] ?? '',
          textStyle: Theme.of(context).textTheme.bodySmall!.copyWith(
                fontWeight: FontWeight.bold,
                fontSize: 15,
              ),
          overflow: TextOverflow.clip,
          maxLines: 1,
        ),
        Row(
          mainAxisAlignment: MainAxisAlignment.start,
          children: [
            MyText(
              text: weightText,
              textStyle: Theme.of(context).textTheme.bodySmall!.copyWith(
                    color: AppColors.hintColor,
                    fontSize: 14,
                  ),
            ),
            if (eta.hasDiscount && !bookingBloc.showBiddingVehicles) ...[
              SizedBox(width: size.width * 0.02),
              Image(
                image: const AssetImage(AppImages.discount),
                height: size.width * 0.04,
                width: size.width * 0.04,
              ),
            ],
          ],
        ),
        Row(
          children: [
            const Icon(
              Icons.access_time,
              color: AppColors.hintColor,
              size: 14,
            ),
            SizedBox(width: size.width * 0.005),
            MyText(
              text: (bookingBloc.nearByEtaVechileList.isNotEmpty &&
                      bookingBloc.nearByEtaVechileList.indexWhere(
                              (element) => element.typeId == eta.typeId) !=
                          -1 &&
                      bookingBloc.nearByEtaVechileList
                          .elementAt(bookingBloc.nearByEtaVechileList
                              .indexWhere(
                                  (element) => element.typeId == eta.typeId))
                          .duration
                          .isNotEmpty)
                  ? bookingBloc.nearByEtaVechileList
                      .elementAt(bookingBloc.nearByEtaVechileList.indexWhere(
                          (element) => element.typeId == eta.typeId))
                      .duration
                  : '--',
              textStyle: Theme.of(context).textTheme.bodySmall!.copyWith(
                    fontSize: 14,
                    color: AppColors.hintColor,
                  ),
            ),
            SizedBox(width: size.width * 0.005),
            InkWell(
              onTap: () {
                bookingBloc.add(ShowEtaInfoEvent(infoIndex: originalIndex));
              },
              child: const Icon(
                Icons.info_outline,
                color: AppColors.hintColor,
                size: 14,
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildVehiclePrice(
      BuildContext context, BookingBloc bookingBloc, dynamic eta) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        MyText(
          text: (bookingBloc.isRoundTrip)
              ? '${eta.currency.toString()} ${eta.pricePerDistance.toStringAsFixed(2)}/${eta.unitInWords}'
              : '${eta.currency.toString()} ${eta.total.toStringAsFixed(2)}',
          textStyle: Theme.of(context).textTheme.bodySmall!.copyWith(
              fontSize: (eta.hasDiscount && !bookingBloc.showBiddingVehicles)
                  ? 14
                  : 16,
              fontWeight: (eta.hasDiscount && !bookingBloc.showBiddingVehicles)
                  ? FontWeight.normal
                  : FontWeight.bold,
              color: (eta.hasDiscount && !bookingBloc.showBiddingVehicles)
                  ? Theme.of(context).hintColor
                  : Theme.of(context).primaryColorDark,
              decoration: (eta.hasDiscount && !bookingBloc.showBiddingVehicles)
                  ? TextDecoration.lineThrough
                  : null,
              decorationColor: Theme.of(context).primaryColorDark,
              decorationThickness: 2),
        ),
        if (eta.hasDiscount && !bookingBloc.showBiddingVehicles)
          MyText(
            text:
                '${eta.currency.toString()} ${eta.discountTotal.toStringAsFixed(2)}',
            textStyle: Theme.of(context).textTheme.bodySmall!.copyWith(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: Theme.of(context).primaryColorDark,
                ),
          ),
        if (eta.tollAmount != null && eta.tollAmount > 0)
          Padding(
            padding: const EdgeInsets.only(top: 2.0),
            child: Text(
              AppLocalizations.of(context)!.tollInc,
              style: const TextStyle(
                fontSize: 10,
                fontWeight: FontWeight.w600,
                color: AppColors.green,
              ),
            ),
          ),
      ],
    );
  }

  Widget _buildThreeWheelerDimensions(
      BuildContext context, Size size, dynamic eta) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        SizedBox(height: size.width * 0.02),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            // Front View Label & Image
            Column(
              children: [
                MyText(
                  text: 'Width: 4.5 ft',
                  textStyle: Theme.of(context).textTheme.bodySmall!.copyWith(
                        color: Colors.brown,
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                      ),
                ),
                Container(
                  height: 2,
                  width: 30,
                  color: Colors.brown.withOpacity(0.5),
                ),
                const SizedBox(height: 4),
                CachedNetworkImage(
                  imageUrl: eta.vehicleIcon,
                  height: size.width * 0.15,
                  width: size.width * 0.15,
                  fit: BoxFit.contain,
                ),
              ],
            ),
            SizedBox(width: size.width * 0.15),
            // Side View Labels & Image
            Stack(
              clipBehavior: Clip.none,
              children: [
                Column(
                  children: [
                    MyText(
                      text: 'Length: 5.5 ft',
                      textStyle:
                          Theme.of(context).textTheme.bodySmall!.copyWith(
                                color: Colors.brown,
                                fontSize: 10,
                                fontWeight: FontWeight.bold,
                              ),
                    ),
                    Container(
                      height: 2,
                      width: 60,
                      color: Colors.brown.withOpacity(0.5),
                    ),
                    const SizedBox(height: 4),
                    CachedNetworkImage(
                      imageUrl: eta.vehicleIcon,
                      height: size.width * 0.2,
                      width: size.width * 0.3,
                      fit: BoxFit.contain,
                    ),
                  ],
                ),
                Positioned(
                  left: -10,
                  top: 0,
                  bottom: 0,
                  child: Row(
                    children: [
                      RotatedBox(
                        quarterTurns: 3,
                        child: MyText(
                          text: 'Height: 5 ft',
                          textStyle:
                              Theme.of(context).textTheme.bodySmall!.copyWith(
                                    color: Colors.brown,
                                    fontSize: 10,
                                    fontWeight: FontWeight.bold,
                                  ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Container(
                        width: 2,
                        height: 40,
                        color: Colors.brown.withOpacity(0.5),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildMini3WDimensions(BuildContext context, Size size, dynamic eta) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        SizedBox(height: size.width * 0.02),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            // Front View Label & Image
            Column(
              children: [
                MyText(
                  text: 'Width: 3.5 ft',
                  textStyle: Theme.of(context).textTheme.bodySmall!.copyWith(
                        color: Colors.brown,
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                      ),
                ),
                Container(
                  height: 2,
                  width: 30,
                  color: Colors.brown.withOpacity(0.5),
                ),
                const SizedBox(height: 4),
                CachedNetworkImage(
                  imageUrl: eta.vehicleIcon,
                  height: size.width * 0.15,
                  width: size.width * 0.15,
                  fit: BoxFit.contain,
                ),
              ],
            ),
            SizedBox(width: size.width * 0.15),
            // Side View Labels & Image
            Stack(
              clipBehavior: Clip.none,
              children: [
                Column(
                  children: [
                    MyText(
                      text: 'Length: 1.5 ft',
                      textStyle:
                          Theme.of(context).textTheme.bodySmall!.copyWith(
                                color: Colors.brown,
                                fontSize: 10,
                                fontWeight: FontWeight.bold,
                              ),
                    ),
                    // const SizedBox(height: 4),
                    Container(
                      height: 2,
                      width: 60,
                      color: Colors.brown.withOpacity(0.5),
                    ),
                    const SizedBox(height: 4),
                    CachedNetworkImage(
                      imageUrl: eta.vehicleIcon,
                      height: size.width * 0.2,
                      width: size.width * 0.3,
                      fit: BoxFit.contain,
                    ),
                  ],
                ),
                Positioned(
                  left: -10,
                  top: 0,
                  bottom: 0,
                  child: Row(
                    children: [
                      RotatedBox(
                        quarterTurns: 3,
                        child: MyText(
                          text: 'Height: 4 ft',
                          textStyle:
                              Theme.of(context).textTheme.bodySmall!.copyWith(
                                    color: Colors.brown,
                                    fontSize: 10,
                                    fontWeight: FontWeight.bold,
                                  ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Container(
                        width: 2,
                        height: 40,
                        color: Colors.brown.withOpacity(0.5),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildBikeDimensions(BuildContext context, Size size, dynamic eta) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        SizedBox(height: size.width * 0.02),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            // Front View (Width)
            Column(
              children: [
                MyText(
                  text: 'Width: 40cm',
                  textStyle: Theme.of(context).textTheme.bodySmall!.copyWith(
                        color: Colors.brown,
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                      ),
                ),
                Container(
                  height: 2,
                  width: 30,
                  color: Colors.brown.withOpacity(0.5),
                ),
                const SizedBox(height: 4),
                CachedNetworkImage(
                  imageUrl: eta.vehicleIcon,
                  height: size.width * 0.15,
                  width: size.width * 0.15,
                  fit: BoxFit.contain,
                ),
              ],
            ),
            SizedBox(width: size.width * 0.15),
            // Side View (Length & Height)
            Stack(
              clipBehavior: Clip.none,
              children: [
                Column(
                  children: [
                    MyText(
                      text: 'Length: 40cm',
                      textStyle:
                          Theme.of(context).textTheme.bodySmall!.copyWith(
                                color: Colors.brown,
                                fontSize: 10,
                                fontWeight: FontWeight.bold,
                              ),
                    ),
                    Container(
                      height: 2,
                      width: 60,
                      color: Colors.brown.withOpacity(0.5),
                    ),
                    const SizedBox(height: 4),
                    CachedNetworkImage(
                      imageUrl: eta.vehicleIcon,
                      height: size.width * 0.2,
                      width: size.width * 0.3,
                      fit: BoxFit.contain,
                    ),
                  ],
                ),
                Positioned(
                  left: -10,
                  top: 0,
                  bottom: 0,
                  child: Row(
                    children: [
                      RotatedBox(
                        quarterTurns: 3,
                        child: MyText(
                          text: 'Height: 40cm',
                          textStyle:
                              Theme.of(context).textTheme.bodySmall!.copyWith(
                                    color: Colors.brown,
                                    fontSize: 10,
                                    fontWeight: FontWeight.bold,
                                  ),
                        ),
                      ),
                      const SizedBox(width: 4),
                      Container(
                        width: 2,
                        height: 40,
                        color: Colors.brown.withOpacity(0.5),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildTataAceDimensions(BuildContext context, Size size, dynamic eta) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        SizedBox(height: size.width * 0.02),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            // Front View (Width)
            Column(
              children: [
                MyText(
                  text: 'Width: 4.5 ft',
                  textStyle: Theme.of(context).textTheme.bodySmall!.copyWith(
                        color: Colors.brown,
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                      ),
                ),
                Container(
                  height: 2,
                  width: 30,
                  color: Colors.brown.withOpacity(0.5),
                ),
                const SizedBox(height: 4),
                CachedNetworkImage(
                  imageUrl: eta.vehicleIcon,
                  height: size.width * 0.15,
                  width: size.width * 0.15,
                  fit: BoxFit.contain,
                ),
              ],
            ),
            SizedBox(width: size.width * 0.15),
            // Side View (Length & Height)
            Stack(
              clipBehavior: Clip.none,
              children: [
                Column(
                  children: [
                    MyText(
                      text: 'Length: 7 ft',
                      textStyle:
                          Theme.of(context).textTheme.bodySmall!.copyWith(
                                color: Colors.brown,
                                fontSize: 10,
                                fontWeight: FontWeight.bold,
                              ),
                    ),
                    Container(
                      height: 2,
                      width: 60,
                      color: Colors.brown.withOpacity(0.5),
                    ),
                    const SizedBox(height: 4),
                    CachedNetworkImage(
                      imageUrl: eta.vehicleIcon,
                      height: size.width * 0.2,
                      width: size.width * 0.3,
                      fit: BoxFit.contain,
                    ),
                  ],
                ),
                Positioned(
                  left: -10,
                  top: 0,
                  bottom: 0,
                  child: Row(
                    children: [
                      RotatedBox(
                        quarterTurns: 3,
                        child: MyText(
                          text: 'Height: 5.5 ft',
                          textStyle:
                              Theme.of(context).textTheme.bodySmall!.copyWith(
                                    color: Colors.brown,
                                    fontSize: 10,
                                    fontWeight: FontWeight.bold,
                                  ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Container(
                        width: 2,
                        height: 40,
                        color: Colors.brown.withOpacity(0.5),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildAutoDimensions(BuildContext context, Size size, dynamic eta) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        SizedBox(height: size.width * 0.02),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            // Front View (Width)
            Column(
              children: [
                MyText(
                  text: 'Width: 3.5 ft',
                  textStyle: Theme.of(context).textTheme.bodySmall!.copyWith(
                        color: Colors.brown,
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                      ),
                ),
                Container(
                  height: 2,
                  width: 30,
                  color: Colors.brown.withOpacity(0.5),
                ),
                const SizedBox(height: 4),
                CachedNetworkImage(
                  imageUrl: eta.vehicleIcon,
                  height: size.width * 0.15,
                  width: size.width * 0.15,
                  fit: BoxFit.contain,
                ),
              ],
            ),
            SizedBox(width: size.width * 0.15),
            // Side View (Length & Height)
            Stack(
              clipBehavior: Clip.none,
              children: [
                Column(
                  children: [
                    MyText(
                      text: 'Length: 1.5 ft',
                      textStyle:
                          Theme.of(context).textTheme.bodySmall!.copyWith(
                                color: Colors.brown,
                                fontSize: 10,
                                fontWeight: FontWeight.bold,
                              ),
                    ),
                    Container(
                      height: 2,
                      width: 60,
                      color: Colors.brown.withOpacity(0.5),
                    ),
                    const SizedBox(height: 4),
                    CachedNetworkImage(
                      imageUrl: eta.vehicleIcon,
                      height: size.width * 0.2,
                      width: size.width * 0.3,
                      fit: BoxFit.contain,
                    ),
                  ],
                ),
                Positioned(
                  left: -10,
                  top: 0,
                  bottom: 0,
                  child: Row(
                    children: [
                      RotatedBox(
                        quarterTurns: 3,
                        child: MyText(
                          text: 'Height: 4 ft',
                          textStyle:
                              Theme.of(context).textTheme.bodySmall!.copyWith(
                                    color: Colors.brown,
                                    fontSize: 10,
                                    fontWeight: FontWeight.bold,
                                  ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Container(
                        width: 2,
                        height: 40,
                        color: Colors.brown.withOpacity(0.5),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildPickUpDimensions(BuildContext context, Size size, dynamic eta) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        SizedBox(height: size.width * 0.02),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            // Front View (Width)
            Column(
              children: [
                MyText(
                  text: 'Width: 5 ft',
                  textStyle: Theme.of(context).textTheme.bodySmall!.copyWith(
                        color: Colors.brown,
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                      ),
                ),
                Container(
                  height: 2,
                  width: 30,
                  color: Colors.brown.withOpacity(0.5),
                ),
                const SizedBox(height: 4),
                CachedNetworkImage(
                  imageUrl: eta.vehicleIcon,
                  height: size.width * 0.15,
                  width: size.width * 0.15,
                  fit: BoxFit.contain,
                ),
              ],
            ),
            SizedBox(width: size.width * 0.15),
            // Side View (Length & Height)
            Stack(
              clipBehavior: Clip.none,
              children: [
                Column(
                  children: [
                    MyText(
                      text: 'Length: 8.5 ft',
                      textStyle:
                          Theme.of(context).textTheme.bodySmall!.copyWith(
                                color: Colors.brown,
                                fontSize: 10,
                                fontWeight: FontWeight.bold,
                              ),
                    ),
                    Container(
                      height: 2,
                      width: 60,
                      color: Colors.brown.withOpacity(0.5),
                    ),
                    const SizedBox(height: 4),
                    CachedNetworkImage(
                      imageUrl: eta.vehicleIcon,
                      height: size.width * 0.2,
                      width: size.width * 0.3,
                      fit: BoxFit.contain,
                    ),
                  ],
                ),
                Positioned(
                  left: -10,
                  top: 0,
                  bottom: 0,
                  child: Row(
                    children: [
                      RotatedBox(
                        quarterTurns: 3,
                        child: MyText(
                          text: 'Height: 5.5 ft',
                          textStyle:
                              Theme.of(context).textTheme.bodySmall!.copyWith(
                                    color: Colors.brown,
                                    fontSize: 10,
                                    fontWeight: FontWeight.bold,
                                  ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Container(
                        width: 2,
                        height: 40,
                        color: Colors.brown.withOpacity(0.5),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildELoaderDimensions(BuildContext context, Size size, dynamic eta) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        SizedBox(height: size.width * 0.02),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            // Front View Label & Image
            Column(
              children: [
                MyText(
                  text: 'Width: 3.5 ft',
                  textStyle: Theme.of(context).textTheme.bodySmall!.copyWith(
                        color: Colors.brown,
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                      ),
                ),
                Container(
                  height: 2,
                  width: 30,
                  color: Colors.brown.withOpacity(0.5),
                ),
                const SizedBox(height: 4),
                CachedNetworkImage(
                  imageUrl: eta.vehicleIcon,
                  height: size.width * 0.15,
                  width: size.width * 0.15,
                  fit: BoxFit.contain,
                ),
              ],
            ),
            SizedBox(width: size.width * 0.15),
            // Side View Labels & Image
            Stack(
              clipBehavior: Clip.none,
              children: [
                Column(
                  children: [
                    MyText(
                      text: 'Length: 4.2 ft',
                      textStyle:
                          Theme.of(context).textTheme.bodySmall!.copyWith(
                                color: Colors.brown,
                                fontSize: 10,
                                fontWeight: FontWeight.bold,
                              ),
                    ),
                    Container(
                      height: 2,
                      width: 60,
                      color: Colors.brown.withOpacity(0.5),
                    ),
                    const SizedBox(height: 4),
                    CachedNetworkImage(
                      imageUrl: eta.vehicleIcon,
                      height: size.width * 0.2,
                      width: size.width * 0.3,
                      fit: BoxFit.contain,
                    ),
                  ],
                ),
                Positioned(
                  left: -10,
                  top: 0,
                  bottom: 0,
                  child: Row(
                    children: [
                      RotatedBox(
                        quarterTurns: 3,
                        child: MyText(
                          text: 'Height: 1 ft',
                          textStyle:
                              Theme.of(context).textTheme.bodySmall!.copyWith(
                                    color: Colors.brown,
                                    fontSize: 10,
                                    fontWeight: FontWeight.bold,
                                  ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Container(
                        width: 2,
                        height: 40,
                        color: Colors.brown.withOpacity(0.5),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ],
        ),
      ],
    );
  }
}

// ignore: unused_element
class _AddPreferenceButton extends StatelessWidget {
  final Size size;
  final BookingPageArguments arg;

  const _AddPreferenceButton({
    required this.size,
    required this.arg,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(top: size.width * 0.01),
      child: InkWell(
        onTap: () {
          final bookingBloc = context.read<BookingBloc>();
          final userData = bookingBloc.userData;
          final canSelectPreference = bookingBloc.transportType == 'taxi' &&
              userData != null &&
              (userData.enablePetPreferenceForUser == '1' ||
                  userData.enableLuggagePreferenceForUser == '1');

          if (canSelectPreference) {
            showModalBottomSheet(
                context: context,
                isScrollControlled: false,
                enableDrag: false,
                isDismissible: false,
                barrierColor: Theme.of(context).shadowColor,
                backgroundColor: Theme.of(context).scaffoldBackgroundColor,
                shape: const RoundedRectangleBorder(
                  borderRadius: BorderRadius.only(
                    topLeft: Radius.circular(20.0),
                    topRight: Radius.circular(20.0),
                  ),
                ),
                builder: (_) {
                  return SelectPreferenceWidget(
                    cont: context,
                    arg: arg,
                  );
                });
          } else {
            // showToast(message: 'Unavailable');
          }
        },
        child: MyText(text: AppLocalizations.of(context)!.addPrefrence),
      ),
    );
  }
}

// InkWell(
//                 onTap: () {
//                   if ((context
//                       .read<BookingBloc>()
//                       .preferenceDetailsList!
//                       .isNotEmpty)) {
//                     context.read<BookingBloc>().add(UpdateEvent());
//                     showModalBottomSheet(
//                         context: context,
//                         isScrollControlled: false,
//                         enableDrag: false,
//                         isDismissible: false,
//                         barrierColor: Theme.of(context).shadowColor,
//                         backgroundColor:
//                             Theme.of(context).scaffoldBackgroundColor,
//                         shape: const RoundedRectangleBorder(
//                           borderRadius: BorderRadius.only(
//                             topLeft: Radius.circular(20.0),
//                             topRight: Radius.circular(
//                                 20.0), // Adjust the radius to your liking
//                           ),
//                         ),
//                         builder: (_) {
//                           return SelectPreferenceWidget(
//                             cont: context,
//                             arg: widget.arg,
//                           );
//                         });
//                   } else {}
//                 },
//                 child: Padding(
//                   padding: EdgeInsets.only(
//                       left: size.width * 0.05,
//                       right: size.width * 0.05,
//                       bottom: size.width * 0.025),
//                   child: Container(
//                     width: size.width,
//                     padding: EdgeInsets.fromLTRB(
//                         size.width * 0.05,
//                         size.width * 0.025,
//                         size.width * 0.05,
//                         size.width * 0.025),
//                     decoration: BoxDecoration(
//                         border:
//                             Border.all(width: 1, color: AppColors.borderColor),
//                         borderRadius: BorderRadius.circular(10)),
//                     child: Row(
//                       mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                       children: [
//                         Row(children: [
// Icon(Icons.percent,
//     size: 20,
//     color: Theme.of(context).primaryColorDark),
// Icon(Icons.tune,
//     size: 20,
//     color: (context
//             .read<BookingBloc>()
//             .preferenceDetailsList!
//             .isEmpty)
//         ? AppColors.greyHeader
//         : Theme.of(context).primaryColorDark),
// SizedBox(width: size.width * 0.025),
// Column(
//   crossAxisAlignment: CrossAxisAlignment.start,
//   children: [
// MyText(
//     text:
//         AppLocalizations.of(context)!.preferences,
//     textStyle: Theme.of(context)
//         .textTheme
//         .bodyMedium!
//         .copyWith(
//             color: (context
//                     .read<BookingBloc>()
//                     .preferenceDetailsList!
//                     .isEmpty)
//                 ? AppColors.greyHeader
//                 : Theme.of(context)
//                     .primaryColorDark)),
// (context.read<BookingBloc>().isRentalRide ==
//                         false)
//                     ? Row(
//                         children: List.generate(
//                             context
//                                 .read<BookingBloc>()
//                                 .selectedPreferenceDetailsList
//                                 .length, (index) {
//                           try {
//                             final prefId = context
//                                     .read<BookingBloc>()
//                                     .selectedPreferenceDetailsList[
//                                 index];
//                             final prefList = context
//                                     .read<BookingBloc>()
//                                     .preferenceDetailsList ??
//                                 [];
//                             final pref = prefList.firstWhere(
//                               (e) => e.preferenceId == prefId,
//                             );
//                             return CachedNetworkImage(
//                               imageUrl: pref.icon,
//                               fit: BoxFit.cover,
//                               width: 12,
//                               height: 12,
//                               errorWidget:
//                                   (context, url, error) =>
//                                       const SizedBox.shrink(),
//                             );
//                           } catch (e) {
//                             return const SizedBox.shrink();
//                           }
//                         }),
//                       )
//                     : Row(
//                         children: List.generate(
//                             context
//                                 .read<BookingBloc>()
//                                 .selectedPreferenceDetailsList
//                                 .length, (index) {
//                           try {
//                             final prefId = context
//                                     .read<BookingBloc>()
//                                     .selectedPreferenceDetailsList[
//                                 index];
//                             final prefList = context
//                                     .read<BookingBloc>()
//                                     .rentalPreferenceDetailsList ??
//                                 [];
//                             final pref = prefList.firstWhere(
//                               (e) => e.preferenceId == prefId,
//                             );
//                             return CachedNetworkImage(
//                               imageUrl: pref.icon,
//                               fit: BoxFit.cover,
//                               width: 12,
//                               height: 12,
//                               errorWidget:
//                                   (context, url, error) =>
//                                       const SizedBox.shrink(),
//                             );
//                           } catch (e) {
//                             return const SizedBox.shrink();
//                           }
//                         }),
//                       )
//               ],
//             )
//           ]),
//           Icon(
//             Icons.arrow_forward,
//             size: size.width * 0.06,
//             color: (context
//                     .read<BookingBloc>()
//                     .preferenceDetailsList!
//                     .isEmpty)
//                 ? AppColors.greyHeader
//                 : AppColors.hintColor,
//           ),
//         ],
//       ),
//     ),
//   ),
// ),

// Ondemand and Bidding removed + One Way and round trip removed
// if (bookingBloc.isMultiTypeVechiles &&
//     // !arg.isOutstationRide &&
//     !bookingBloc.isOutstationRide &&
//     (widget.arg.isWithoutDestinationRide == null ||
//         (widget.arg.isWithoutDestinationRide != null &&
//             !widget.arg.isWithoutDestinationRide!))) ...[
//   SizedBox(height: size.width * 0.04),
// Padding(
//   padding: (context.read<BookingBloc>().textDirection == 'ltr')
//       ? EdgeInsetsGeometry.only(
//           left: size.width * 0.035, right: size.width * 0.04)
//       : EdgeInsetsGeometry.only(
//           left: size.width * 0.04, right: size.width * 0.035),
//   child: Container(
//     decoration: BoxDecoration(
//       color: AppColors.borderColor,
//       borderRadius: BorderRadius.circular(50),
//     ),
//     padding: EdgeInsets.all(size.width * 0.0125),
//     child: Row(
//       mainAxisAlignment: MainAxisAlignment.spaceBetween,
//       children: [
//         InkWell(
//           onTap: () {
//             // Switch to On Demand if currently in Bidding or Shared
//             if (bookingBloc.showBiddingVehicles ||
//                 bookingBloc.showSharedRide) {
//               bookingBloc.add(SelectBiddingOrDemandEvent(
//                   selectedTypeEta: 'On Demand',
//                   isBidding: false));
//               // For Check near ETA
//               bookingBloc.checkNearByEta(
//                   bookingBloc.nearByDriversData,
//                   widget.thisValue);
//               // Refresh ETA for On Demand (no shared parameters)
//               final baseBloc = context.read<BookingBloc>();
//               baseBloc.add(BookingEtaRequestEvent(
//                 picklat: widget.arg.picklat,
//                 picklng: widget.arg.picklng,
//                 droplat: widget.arg.droplat,
//                 droplng: widget.arg.droplng,
//                 ridetype: 1,
//                 transporttype: widget.arg.transportType,
//                 distance: baseBloc.distance,
//                 duration: baseBloc.duration,
//                 polyLine: baseBloc.polyLine,
//                 pickupAddressList: widget.arg.pickupAddressList,
//                 dropAddressList: widget.arg.stopAddressList,
//                 isOutstationRide: widget.arg.isOutstationRide,
//                 isWithoutDestinationRide:
//                     widget.arg.isWithoutDestinationRide ??
//                         false,
//                 preferenceId: baseBloc
//                         .selectedPreferenceDetailsList
//                         .isNotEmpty
//                     ? baseBloc.selectedPreferenceDetailsList
//                     : null,
//               ));
//             }
//           },
//           child: Container(
//             // height: size.width * 0.08,
//             // width: arg.transportType == 'taxi' ? size.width * 0.24 : size.width * 0.38,
//             // width: size.width * 0.275,
//             width: widget.arg.transportType == 'taxi'
//                 ? size.width * 0.3
//                 : size.width * 0.38,
//             padding: EdgeInsets.fromLTRB(
//                 size.width * 0.025,
//                 size.width * 0.015,
//                 size.width * 0.025,
//                 size.width * 0.015),
//             decoration: BoxDecoration(
//               borderRadius: BorderRadius.circular(50),
//               color: (!bookingBloc.showBiddingVehicles &&
//                       !bookingBloc.showSharedRide)
//                   ? AppColors.secondary
//                   : Colors.transparent,
//             ),
//             child: Center(
//               child: MyText(
//                 text: AppLocalizations.of(context)!.onDemand,
//                 textStyle: Theme.of(context)
//                     .textTheme
//                     .bodyMedium!
//                     .copyWith(
//                         color:
//                             (!bookingBloc.showBiddingVehicles &&
//                                     !bookingBloc.showSharedRide)
//                                 ? AppColors.white
//                                 : AppColors.hintColor),
//               ),
//             ),
//           ),
//         ),
//         if (widget.arg.isWithoutDestinationRide == null ||
//             !widget.arg.isWithoutDestinationRide!) ...[
//           SizedBox(width: size.width * 0.02),
//           InkWell(
//             onTap: () {
//               if (!bookingBloc.showBiddingVehicles) {
//                 bookingBloc.add(SelectBiddingOrDemandEvent(
//                     selectedTypeEta: 'Bidding',
//                     isBidding: true));
//                 // For Check near ETA
//                 bookingBloc.checkNearByEta(
//                     bookingBloc.nearByDriversData,
//                     widget.thisValue);
//                 // If switching from Shared, refresh ETA without shared params to isolate Bidding list
//                 if (bookingBloc.showSharedRide) {
//                   final baseBloc = context.read<BookingBloc>();
//                   baseBloc.add(BookingEtaRequestEvent(
//                     picklat: widget.arg.picklat,
//                     picklng: widget.arg.picklng,
//                     droplat: widget.arg.droplat,
//                     droplng: widget.arg.droplng,
//                     ridetype: 1,
//                     transporttype: widget.arg.transportType,
//                     distance: baseBloc.distance,
//                     duration: baseBloc.duration,
//                     polyLine: baseBloc.polyLine,
//                     pickupAddressList:
//                         widget.arg.pickupAddressList,
//                     dropAddressList: widget.arg.stopAddressList,
//                     isOutstationRide:
//                         widget.arg.isOutstationRide,
//                     isWithoutDestinationRide:
//                         widget.arg.isWithoutDestinationRide ??
//                             false,
//                     preferenceId: baseBloc
//                             .selectedPreferenceDetailsList
//                             .isNotEmpty
//                         ? baseBloc.selectedPreferenceDetailsList
//                         : null,
//                   ));
//                 }
//               }
//             },
//             child: Container(
//               // height: size.width * 0.08,
//               width: widget.arg.transportType == 'taxi'
//                   ? size.width * 0.24
//                   : size.width * 0.48,
//               // width: size.width * 0.275,
//               padding: EdgeInsets.fromLTRB(
//                   size.width * 0.025,
//                   size.width * 0.015,
//                   size.width * 0.025,
//                   size.width * 0.015),
//               decoration: BoxDecoration(
//                 borderRadius: BorderRadius.circular(50),
//                 color: bookingBloc.showBiddingVehicles
//                     ? AppColors.secondary
//                     : Colors.transparent,
//               ),
//               child: Center(
//                 child: MyText(
//                   text: AppLocalizations.of(context)!.bidding,
//                   textStyle: Theme.of(context)
//                       .textTheme
//                       .bodyMedium!
//                       .copyWith(
//                           color: bookingBloc.showBiddingVehicles
//                               ? AppColors.white
//                               : AppColors.hintColor),
//                 ),
//               ),
//             ),
//           ),
//           if (widget.arg.transportType == 'taxi' &&
//               (widget.arg.isWithoutDestinationRide == null ||
//                   !widget.arg.isWithoutDestinationRide!) &&
//               (widget.arg.isRentalRide == null ||
//                   !widget.arg.isRentalRide!)) ...[
//             SizedBox(width: size.width * 0.02),
//             InkWell(
//               onTap: () {
//                 // Switch to Shared rides if not already selected, or if currently in Bidding
//                 if (bookingBloc.showBiddingVehicles ||
//                     !bookingBloc.showSharedRide) {
//                   bookingBloc.add(SelectBiddingOrDemandEvent(
//                       selectedTypeEta: 'Shared',
//                       isBidding: false));
//                   // For Check near ETA
//                   bookingBloc.checkNearByEta(
//                       bookingBloc.nearByDriversData,
//                       widget.thisValue);
//                   final baseBloc = context.read<BookingBloc>();
//                   baseBloc.add(BookingEtaRequestEvent(
//                     picklat: widget.arg.picklat,
//                     picklng: widget.arg.picklng,
//                     droplat: widget.arg.droplat,
//                     droplng: widget.arg.droplng,
//                     ridetype: 1,
//                     transporttype: widget.arg.transportType,
//                     distance: baseBloc.distance,
//                     duration: baseBloc.duration,
//                     polyLine: baseBloc.polyLine,
//                     pickupAddressList:
//                         widget.arg.pickupAddressList,
//                     dropAddressList: widget.arg.stopAddressList,
//                     isOutstationRide:
//                         widget.arg.isOutstationRide,
//                     isWithoutDestinationRide:
//                         widget.arg.isWithoutDestinationRide ??
//                             false,
//                     preferenceId: baseBloc
//                             .selectedPreferenceDetailsList
//                             .isNotEmpty
//                         ? baseBloc.selectedPreferenceDetailsList
//                         : null,
//                     sharedRide: 1,
//                     seatsTaken: baseBloc.selectedSharedSeats,
//                   ));
//                 }
//               },
//               child: Container(
//                 // height: size.width * 0.08,
//                 width: size.width * 0.275,
//                 padding: EdgeInsets.fromLTRB(
//                     size.width * 0.025,
//                     size.width * 0.015,
//                     size.width * 0.025,
//                     size.width * 0.015),
//                 decoration: BoxDecoration(
//                   borderRadius: BorderRadius.circular(50),
//                   color: bookingBloc.showSharedRide
//                       ? AppColors.secondary
//                       : Colors.transparent,
//                 ),
//                 child: Center(
//                   child: MyText(
//                     text:
//                         AppLocalizations.of(context)!.shareTrip,
//                     textStyle: Theme.of(context)
//                         .textTheme
//                         .bodyMedium!
//                         .copyWith(
//                             color: bookingBloc.showSharedRide
//                                 ? AppColors.white
//                                 : AppColors.hintColor),
//                   ),
//                 ),
//               ),
//             ),
//           ]
//         ]
//       ],
//     ),
//   ),
// ),
//   SizedBox(height: size.width * 0.04),
// ],
//
// if (widget.arg.isWithoutDestinationRide != null &&
//     widget.arg.isWithoutDestinationRide!)
//   SizedBox(height: size.width * 0.04),
//
// One Way and round trip removed
// if (bookingBloc.isOutstationRide) ...[
//   Padding(
//     padding: const EdgeInsets.symmetric(horizontal: 16),
//     child: Column(
//       children: [
//         SizedBox(height: size.width * 0.025),
//         Container(
//           width: size.width,
//           // height: size.width * 0.15,
//           decoration: BoxDecoration(
//             color: AppColors.borderColor,
//             borderRadius: BorderRadius.circular(10),
//           ),
//           padding: EdgeInsets.all(size.width * 0.0125),
//           child: Row(
//             mainAxisAlignment: MainAxisAlignment.spaceBetween,
//             children: [
//               InkWell(
//                 onTap: () {
//                   bookingBloc.isRoundTrip = false;
//                   bookingBloc.showReturnDateTime = '';
//                   bookingBloc.scheduleDateTimeForReturn = '';
//                   bookingBloc.add(UpdateEvent());
//                 },
//                 child: Container(
//                   height: size.width * 0.22,
//                   width: size.width * 0.425,
//                   decoration: BoxDecoration(
//                     color: (!bookingBloc.isRoundTrip)
//                         ? Theme.of(context).primaryColor
//                         : Colors.transparent,
//                     borderRadius: BorderRadius.circular(10),
//                   ),
//                   padding: EdgeInsets.all(size.width * 0.025),
//                   child: Padding(
//                     padding: const EdgeInsets.all(3.0),
//                     child: Column(
//                       crossAxisAlignment:
//                           CrossAxisAlignment.start,
//                       children: [
//                         Row(
//                           mainAxisAlignment:
//                               MainAxisAlignment.spaceBetween,
//                           crossAxisAlignment:
//                               CrossAxisAlignment.start,
//                           children: [
//                             SizedBox(
//                               width: size.width * 0.27,
//                               child: MyText(
//                                 text:
//                                     AppLocalizations.of(context)!
//                                         .oneWayTrip,
//                                 textStyle: Theme.of(context)
//                                     .textTheme
//                                     .bodyMedium!
//                                     .copyWith(
//                                         color: (!bookingBloc
//                                                 .isRoundTrip)
//                                             ? AppColors.white
//                                             : AppColors.black,
//                                         fontWeight:
//                                             FontWeight.bold),
//                                 maxLines: 2,
//                               ),
//                             ),
//                             if (!bookingBloc.isRoundTrip &&
//                                 widget.arg.userData
//                                         .enableOutstationRoundTripFeature ==
//                                     '1')
//                               // Icon(Icons.check_circle,
//                               //     size: 20,
//                               //     color: AppColors.white)
//                               Image.asset(
//                                 AppImages.circleCheckImage,
//                                 width: size.width * 0.05,
//                                 color: AppColors.white,
//                               )
//                           ],
//                         ),
//                         SizedBox(
//                           width: size.width * 0.3,
//                           child: MyText(
//                             text: AppLocalizations.of(context)!
//                                 .getDropOff,
//                             textStyle: Theme.of(context)
//                                 .textTheme
//                                 .bodySmall!
//                                 .copyWith(
//                                     color: (!bookingBloc
//                                             .isRoundTrip)
//                                         ? AppColors.white
//                                         : AppColors.hintColor),
//                             maxLines: 2,
//                           ),
//                         ),
//                       ],
//                     ),
//                   ),
//                 ),
//               ),
//               if (widget.arg.userData
//                       .enableOutstationRoundTripFeature ==
//                   '1')
//                 InkWell(
//                   onTap: () {
//                     bookingBloc.isRoundTrip = true;
//                     bookingBloc.add(UpdateEvent());
//                     // showModalBottomSheet(
//                     //     context: context,
//                     //     isScrollControlled: false,
//                     //     enableDrag: false,
//                     //     isDismissible: true,
//                     //     barrierColor:
//                     //         Theme.of(context).shadowColor,
//                     //     backgroundColor: Theme.of(context)
//                     //         .scaffoldBackgroundColor,
//                     //     builder: (_) {
//                     //       return scheduleRide(
//                     //           context, size, arg, true);
//                     //     });
//                   },
//                   child: Container(
//                     height: size.width * 0.22,
//                     width: size.width * 0.425,
//                     decoration: BoxDecoration(
//                       color: (bookingBloc.isRoundTrip)
//                           ? Theme.of(context).primaryColor
//                           : Colors.transparent,
//                       borderRadius: BorderRadius.circular(10),
//                     ),
//                     padding: EdgeInsets.all(size.width * 0.025),
//                     child: Padding(
//                       padding: const EdgeInsets.all(3.0),
//                       child: Column(
//                         crossAxisAlignment:
//                             CrossAxisAlignment.start,
//                         children: [
//                           Row(
//                             mainAxisAlignment:
//                                 MainAxisAlignment.spaceBetween,
//                             crossAxisAlignment:
//                                 CrossAxisAlignment.start,
//                             children: [
//                               SizedBox(
//                                 width: size.width * 0.27,
//                                 child: MyText(
//                                   text: AppLocalizations.of(
//                                           context)!
//                                       .roundTrip,
//                                   textStyle: Theme.of(context)
//                                       .textTheme
//                                       .bodyMedium!
//                                       .copyWith(
//                                           color: (bookingBloc
//                                                   .isRoundTrip)
//                                               ? AppColors.white
//                                               : AppColors.black,
//                                           fontWeight:
//                                               FontWeight.bold),
//                                 ),
//                               ),
//                               if (bookingBloc.isRoundTrip)
//                                 Image.asset(
//                                   AppImages.circleCheckImage,
//                                   width: size.width * 0.05,
//                                   color: AppColors.white,
//                                 )
//                             ],
//                           ),
//                           SizedBox(
//                             width: size.width * 0.3,
//                             child: MyText(
//                               text: AppLocalizations.of(context)!
//                                   .keepTheCarTillReturn,
//                               textStyle: Theme.of(context)
//                                   .textTheme
//                                   .bodySmall!
//                                   .copyWith(
//                                       color: (bookingBloc
//                                               .isRoundTrip)
//                                           ? AppColors.white
//                                           : AppColors.hintColor),
//                               maxLines: 2,
//                             ),
//                           ),
//                         ],
//                       ),
//                     ),
//                   ),
//                 ),
//             ],
//           ),
//         ),
//         SizedBox(height: size.width * 0.02),
//         Container(
//           decoration: BoxDecoration(
//               border: Border.all(
//                   width: 1, color: AppColors.borderColor),
//               borderRadius: BorderRadius.circular(10)),
//           padding: EdgeInsets.all(size.width * 0.025),
//           child: Column(
//             children: [
//               InkWell(
//                 onTap: () {
//                   showModalBottomSheet(
//                       context: context,
//                       isScrollControlled: false,
//                       enableDrag: false,
//                       isDismissible: true,
//                       barrierColor: Theme.of(context).shadowColor,
//                       backgroundColor: Theme.of(context)
//                           .scaffoldBackgroundColor,
//                       builder: (_) {
//                         return scheduleRide(
//                             context, size, widget.arg, false);
//                       });
//                 },
//                 child: Row(
//                   mainAxisAlignment:
//                       MainAxisAlignment.spaceBetween,
//                   children: [
//                     MyText(
//                         text:
//                             '${AppLocalizations.of(context)!.leaveOn} : ',
//                         textStyle: Theme.of(context)
//                             .textTheme
//                             .bodySmall!
//                             .copyWith(
//                                 fontSize: 14,
//                                 color: AppColors.hintColor)),
//                     if (bookingBloc.showDateTime.isNotEmpty) ...[
//                       Row(
//                         children: [
//                           MyText(
//                             text: bookingBloc.showDateTime,
//                             textStyle: Theme.of(context)
//                                 .textTheme
//                                 .bodySmall!
//                                 .copyWith(
//                                     fontSize: 14,
//                                     color: Theme.of(context)
//                                         .primaryColorDark,
//                                     fontWeight: FontWeight.w600),
//                           ),
//                           SizedBox(
//                             width: size.width * 0.01,
//                           ),
//                           Icon(
//                             Icons.edit,
//                             size: size.width * 0.05,
//                           )
//                         ],
//                       ),
//                     ]
//                   ],
//                 ),
//               ),
//               if (bookingBloc.isRoundTrip)
//                 SizedBox(height: size.width * 0.025),
//               if (bookingBloc.isRoundTrip)
//                 InkWell(
//                   onTap: () {
//                     showModalBottomSheet(
//                         context: context,
//                         isScrollControlled: false,
//                         enableDrag: false,
//                         isDismissible: true,
//                         barrierColor:
//                             Theme.of(context).shadowColor,
//                         backgroundColor: Theme.of(context)
//                             .scaffoldBackgroundColor,
//                         builder: (_) {
//                           return scheduleRide(
//                               context, size, widget.arg, true);
//                         });
//                   },
//                   child: Row(
//                     mainAxisAlignment:
//                         MainAxisAlignment.spaceBetween,
//                     children: [
//                       MyText(
//                         text:
//                             '${AppLocalizations.of(context)!.returnBy} : ',
//                         textStyle: Theme.of(context)
//                             .textTheme
//                             .bodySmall!
//                             .copyWith(
//                                 fontSize: 14,
//                                 color: AppColors.hintColor),
//                       ),
//                       if (bookingBloc
//                           .showReturnDateTime.isNotEmpty) ...[
//                         Row(
//                           children: [
//                             MyText(
//                               text:
//                                   bookingBloc.showReturnDateTime,
//                               textStyle: Theme.of(context)
//                                   .textTheme
//                                   .bodySmall!
//                                   .copyWith(
//                                       fontSize: 14,
//                                       color: Theme.of(context)
//                                           .primaryColorDark,
//                                       fontWeight:
//                                           FontWeight.w600),
//                             ),
//                             SizedBox(
//                               width: size.width * 0.01,
//                             ),
//                             Icon(
//                               Icons.edit,
//                               size: size.width * 0.05,
//                             )
//                           ],
//                         ),
//                       ],
//                       if (bookingBloc
//                           .showReturnDateTime.isEmpty) ...[
//                         Row(
//                           children: [
//                             Icon(
//                               Icons.calendar_month,
//                               size: size.width * 0.05,
//                             ),
//                             SizedBox(
//                               width: size.width * 0.01,
//                             ),
//                             MyText(
//                               text: AppLocalizations.of(context)!
//                                   .selectDate,
//                               textStyle: Theme.of(context)
//                                   .textTheme
//                                   .bodySmall!
//                                   .copyWith(
//                                       fontSize: 14,
//                                       color: Theme.of(context)
//                                           .primaryColorDark,
//                                       fontWeight:
//                                           FontWeight.w600),
//                             ),
//                           ],
//                         ),
//                       ]
//                     ],
//                   ),
//                 ),
//             ],
//           ),
//         ),
//         SizedBox(height: size.width * 0.03),
//       ],
//     ),
//   ),
// ],
