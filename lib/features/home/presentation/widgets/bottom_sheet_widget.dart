import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:restart_tagxi/features/home/presentation/widgets/live_video.dart';
import 'package:restart_tagxi/l10n/app_localizations.dart';
import '../../../../common/app_images.dart';
import '../../../../common/app_colors.dart';
import '../../../../common/app_arguments.dart';
import '../../../../common/local_data.dart';
import '../../../../core/utils/functions.dart';
import '../pages/announcements_page.dart';
import '../../../bulk_booking/presentation/pages/bulk_booking_form_page.dart';
import '../../../bulk_booking/presentation/pages/my_bulk_bookings_page.dart';

import '../../application/home_bloc.dart';
import 'banner_widget.dart';

class BottomSheetWidget extends StatelessWidget {
  final HomeBloc home;

  const BottomSheetWidget({super.key, required this.home});

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.sizeOf(context);
    return Column(
      children: [
        // Stack(
        //   children: [
        //     const LiveVideo(),
        //     Padding(
        //       padding: const EdgeInsets.only(top: 230.0, left: 16, right: 16),
        //       child: _buildPickupCard(context, size),
        //     ),
        //   ],
        // ),

        const LiveVideo(),
        Expanded(
          child: SingleChildScrollView(
            child: Padding(
              padding: const EdgeInsets.only(left: 16.0, right: 16.0, top: 10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(height: size.width * 0.03),

                  // 2. Services Row
                  _buildServicesHeader(context, size),
                  const SizedBox(height: 12),
                  _buildServicesRow(context, size),
                  SizedBox(height: size.width * 0.04),

                  // GST Bulk Booking Banner (Visible only for GST registered customers)
                  // _buildBulkBookingBanner(context, size),

                  // 3. Banner
                  BannerWidget(cont: context),
                  SizedBox(height: size.width * 0.05),

                  // 4. Announcements
                  _buildAnnouncements(context, size),

                  // 5. Footer Text
                  _buildFooterText(context),
                  // Bottom Image
                  Image.asset(AppImages.bottomImage),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  // Widget _buildPickupCard(BuildContext context, Size size) {
  //   return GestureDetector(
  //     onTap: () {
  //       home.add(DestinationSelectEvent(
  //           isPickupChange: true,
  //           transportType: home.selectedServiceType != null
  //               ? home.selectedServiceType!.transportType
  //               : home.transportType));
  //     },
  //     child: Container(
  //       width: double.infinity,
  //       padding: const EdgeInsets.all(16),
  //       decoration: BoxDecoration(
  //         color: Theme.of(context).cardColor,
  //         borderRadius: BorderRadius.circular(12),
  //         border: Border.all(color: Theme.of(context).dividerColor, width: 0.8),
  //         boxShadow: [
  //           BoxShadow(
  //             color: Theme.of(context).shadowColor.withOpacity(0.05),
  //             blurRadius: 10,
  //             offset: const Offset(0, 4),
  //           ),
  //         ],
  //       ),
  //       child: Row(
  //         crossAxisAlignment: CrossAxisAlignment.start,
  //         children: [
  //           const Icon(Icons.location_on, color: Colors.green, size: 28),
  //           const SizedBox(width: 12),
  //           Expanded(
  //             child: Column(
  //               crossAxisAlignment: CrossAxisAlignment.start,
  //               children: [
  //                 Text(
  //                   AppLocalizations.of(context)!.pickUpFrom,
  //                   style: GoogleFonts.inter(
  //                     fontSize: 14,
  //                     fontWeight: FontWeight.w600,
  //                     color: Theme.of(context).primaryColorDark,
  //                   ),
  //                 ),
  //                 const SizedBox(height: 4),
  //                 Text(
  //                   home.currentLocation.isNotEmpty
  //                       ? home.currentLocation
  //                       : AppLocalizations.of(context)!.selectLocation,
  //                   style: GoogleFonts.inter(
  //                     fontSize: 13,
  //                     color: Theme.of(context).hintColor,
  //                   ),
  //                   maxLines: 1,
  //                   overflow: TextOverflow.ellipsis,
  //                 ),
  //               ],
  //             ),
  //           ),
  //           const SizedBox(width: 8),
  //           Icon(Icons.keyboard_arrow_down, color: Theme.of(context).hintColor),
  //         ],
  //       ),
  //     ),
  //   );
  // }

  Widget _buildServicesHeader(BuildContext context, Size size) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          AppLocalizations.of(context)!.services,
          style: GoogleFonts.inter(
            fontSize: 16,
            fontWeight: FontWeight.w700,
            color: Theme.of(context).primaryColorDark,
          ),
        ),
        if (home.rideModules.isNotEmpty)
          InkWell(
            onTap: () {
              _showAllServicesBottomSheet(context, size);
            },
            child: Text(
              AppLocalizations.of(context)!.viewAll,
              style: GoogleFonts.inter(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: Theme.of(context).primaryColor,
              ),
            ),
          ),
      ],
    );
  }

  Widget _buildServicesRow(BuildContext context, Size size) {
    final modules = home.rideModules.length > 6
        ? home.rideModules.take(6).toList()
        : home.rideModules;
    final itemWidth =
        (size.width - 32 - 16) / 3; // 32 for horizontal padding, 16 for gaps

    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: modules.map((module) {
        final isSelected = home.selectedServiceType != null &&
            module.name == home.selectedServiceType!.name;

        return GestureDetector(
          onTap: () {
            if (home.pickupAddressList.isNotEmpty) {
              showModalBottomSheet(
                context: context,
                isScrollControlled: true,
                backgroundColor: Colors.transparent,
                builder: (context) {
                  return _buildServiceSelectionBottomSheet(
                      context, home, module, size);
                },
              );
            }
          },
          child: SizedBox(
            width: itemWidth,
            child: Column(
              children: [
                Container(
                  // height: size.width * 0.28,
                  width: itemWidth,
                  // margin: const EdgeInsets.symmetric(horizontal: 2),
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  decoration: BoxDecoration(
                    color: isSelected
                        ? (Theme.of(context).brightness == Brightness.dark
                            ? const Color(0xFF2C254D)
                            : const Color(0xFFF0F2FF))
                        : Theme.of(context).cardColor,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                        color: isSelected
                            ? AppColors.lightPrimary
                            : Theme.of(context).dividerColor,
                        width: isSelected ? 2 : 1),
                    boxShadow: [
                      BoxShadow(
                        color: Theme.of(context).shadowColor.withOpacity(0.05),
                        blurRadius: 8,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  child: Center(
                    child: CachedNetworkImage(
                      imageUrl: module.menuIcon,
                      height: 70,
                      // width: 80,
                      fit: BoxFit.contain,
                      placeholder: (context, url) => const SizedBox(
                        height: 20,
                        width: 20,
                        child: Center(child: CircularProgressIndicator(strokeWidth: 2)),
                      ),
                      errorWidget: (context, url, error) =>
                          const Icon(Icons.airport_shuttle),
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                Builder(builder: (context) {
                  final parts = module.name.split('(');
                  final vehicleName = parts[0].trim();
                  final weight = parts.length > 1 ? '(${parts[1].trim()}' : '';
                  return Column(
                    children: [
                      Text(
                        vehicleName,
                        textAlign: TextAlign.center,
                        style: GoogleFonts.inter(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: Theme.of(context).primaryColorDark,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      if (weight.isNotEmpty)
                        Text(
                          weight,
                          textAlign: TextAlign.center,
                          style: GoogleFonts.inter(
                            fontSize: 12,
                            fontWeight: FontWeight.w400,
                            color: Theme.of(context).hintColor,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                    ],
                  );
                }),
              ],
            ),
          ),
        );
      }).toList(),
    );
  }

  Widget _buildAnnouncements(BuildContext context, Size size) {
    if (home.announcements.isEmpty) {
      return const SizedBox.shrink();
    }

    final firstAnnouncement = home.announcements.first;
    final hasMultiple = home.announcements.length > 1;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              AppLocalizations.of(context)!.announcements,
              style: GoogleFonts.inter(
                fontSize: 15,
                fontWeight: FontWeight.w600,
                color: Theme.of(context).hintColor,
              ),
            ),
            if (hasMultiple)
              InkWell(
                onTap: () {
                  Navigator.pushNamed(
                    context,
                    AnnouncementsPage.routeName,
                    arguments: AnnouncementsPageArguments(
                      announcements: home.announcements,
                    ),
                  );
                },
                child: Padding(
                  padding:
                      const EdgeInsets.symmetric(vertical: 4, horizontal: 4),
                  child: Text(
                    AppLocalizations.of(context)!.viewAll,
                    style: GoogleFonts.inter(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: Theme.of(context).primaryColor,
                    ),
                  ),
                ),
              ),
          ],
        ),
        const SizedBox(height: 12),
        Container(
          decoration: BoxDecoration(
            color: Theme.of(context).cardColor,
            borderRadius: BorderRadius.circular(12),
            border:
                Border.all(color: Theme.of(context).dividerColor, width: 0.8),
            boxShadow: [
              BoxShadow(
                color: Theme.of(context).shadowColor.withOpacity(0.05),
                blurRadius: 8,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Material(
            color: Colors.transparent,
            child: InkWell(
              borderRadius: BorderRadius.circular(12),
              onTap: () {
                if (firstAnnouncement.url != null &&
                    firstAnnouncement.url!.trim().isNotEmpty) {
                  openUrl(firstAnnouncement.url!);
                } else {
                  Navigator.pushNamed(
                    context,
                    AnnouncementsPage.routeName,
                    arguments: AnnouncementsPageArguments(
                      announcements: home.announcements,
                    ),
                  );
                }
              },
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: Colors.orange.withOpacity(0.1),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(Icons.campaign,
                          color: Colors.orange, size: 24),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        firstAnnouncement.title,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: GoogleFonts.inter(
                          fontSize: 14,
                          fontWeight: FontWeight.w500,
                          color: Theme.of(context).primaryColorDark,
                        ),
                      ),
                    ),
                    if (hasMultiple) ...[
                      const SizedBox(width: 8),
                      Icon(
                        Icons.arrow_forward_ios,
                        size: 14,
                        color: Theme.of(context).hintColor,
                      ),
                    ] else if (firstAnnouncement.url != null &&
                        firstAnnouncement.url!.trim().isNotEmpty) ...[
                      const SizedBox(width: 8),
                      Icon(
                        Icons.open_in_new,
                        size: 16,
                        color: Theme.of(context).primaryColor,
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ),
        ),
        SizedBox(height: size.width * 0.05),
      ],
    );
  }

  Widget _buildFooterText(BuildContext context) {
    return const SizedBox.shrink();
  }

  void _showAllServicesBottomSheet(BuildContext context, Size size) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return Container(
          height: size.height * 0.7,
          decoration: BoxDecoration(
            color: Theme.of(context).cardColor,
            borderRadius: const BorderRadius.only(
              topLeft: Radius.circular(20),
              topRight: Radius.circular(20),
            ),
          ),
          child: Column(
            children: [
              Container(
                margin: const EdgeInsets.symmetric(vertical: 12),
                height: 4,
                width: 40,
                decoration: BoxDecoration(
                  color: Theme.of(context).dividerColor,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      AppLocalizations.of(context)!.service,
                      style: GoogleFonts.inter(
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                        color: Theme.of(context).primaryColorDark,
                      ),
                    ),
                    IconButton(
                      icon: Icon(Icons.close,
                          color: Theme.of(context).primaryColorDark),
                      onPressed: () => Navigator.pop(context),
                    ),
                  ],
                ),
              ),
              const Divider(),
              Expanded(
                child: GridView.builder(
                  padding: const EdgeInsets.all(16),
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 3,
                    childAspectRatio: 0.75,
                    crossAxisSpacing: 16,
                    mainAxisSpacing: 16,
                  ),
                  itemCount: home.rideModules.length,
                  itemBuilder: (context, index) {
                    final module = home.rideModules[index];
                    final isSelected = home.selectedServiceType != null &&
                        module.name == home.selectedServiceType!.name;

                    return GestureDetector(
                      onTap: () {
                        Navigator.pop(context);
                        if (module.name == "Schedule Ride") {
                          home.add(ServiceTypeChangeEvent(
                              transportType: module.transportType,
                              serviceTypeIndex: 1,
                              selectedVehicle: home.rideModules.first.name,
                              isScheduledDelivery: true));
                        } else {
                          if (home.pickupAddressList.isNotEmpty) {
                            showModalBottomSheet(
                              context: context,
                              isScrollControlled: true,
                              backgroundColor: Colors.transparent,
                              builder: (context) {
                                return _buildServiceSelectionBottomSheet(
                                    context, home, module, size);
                              },
                            );
                          }
                        }
                      },
                      child: Column(
                        children: [
                          Container(
                            height: 80,
                            width: 80,
                            decoration: BoxDecoration(
                              color: isSelected
                                  ? (Theme.of(context).brightness ==
                                          Brightness.dark
                                      ? const Color(0xFF2C254D)
                                      : const Color(0xFFF0F2FF))
                                  : Theme.of(context).cardColor,
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(
                                  color: isSelected
                                      ? AppColors.lightPrimary
                                      : Theme.of(context).dividerColor,
                                  width: isSelected ? 2 : 1),
                              boxShadow: [
                                BoxShadow(
                                  color: Theme.of(context)
                                      .shadowColor
                                      .withOpacity(0.05),
                                  blurRadius: 8,
                                  offset: const Offset(0, 2),
                                ),
                              ],
                            ),
                            child: Center(
                              child: CachedNetworkImage(
                                imageUrl: module.menuIcon,
                                height: 50,
                                width: 50,
                                fit: BoxFit.contain,
                                placeholder: (context, url) => const SizedBox(
                                  height: 20,
                                  width: 20,
                                  child:
                                      CircularProgressIndicator(strokeWidth: 2),
                                ),
                                errorWidget: (context, url, error) =>
                                    const Icon(Icons.airport_shuttle),
                              ),
                            ),
                          ),
                          const SizedBox(height: 8),
                          Builder(builder: (context) {
                            final parts = module.name.split('(');
                            final vehicleName = parts[0].trim();
                            final weight =
                                parts.length > 1 ? '(${parts[1].trim()}' : '';
                            return Column(
                              children: [
                                Text(
                                  vehicleName,
                                  textAlign: TextAlign.center,
                                  style: GoogleFonts.inter(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w600,
                                    color: Theme.of(context).primaryColorDark,
                                  ),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                                if (weight.isNotEmpty)
                                  Text(
                                    weight,
                                    textAlign: TextAlign.center,
                                    style: GoogleFonts.inter(
                                      fontSize: 11,
                                      fontWeight: FontWeight.w400,
                                      color: Theme.of(context).hintColor,
                                    ),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                              ],
                            );
                          }),
                        ],
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildServiceSelectionBottomSheet(
      BuildContext context, HomeBloc homeBloc, dynamic module, Size size) {
    return Container(
      decoration: BoxDecoration(
        color: Theme.of(context).scaffoldBackgroundColor,
        borderRadius: const BorderRadius.only(
          topLeft: Radius.circular(20),
          topRight: Radius.circular(20),
        ),
      ),
      padding: EdgeInsets.all(size.width * 0.05),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                AppLocalizations.of(context)!.chooseYourService,
                style: GoogleFonts.inter(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  color: Theme.of(context).primaryColorDark,
                ),
              ),
              InkWell(
                onTap: () {
                  Navigator.pop(context);
                },
                child: Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: Theme.of(context).brightness == Brightness.dark
                        ? const Color(0xFF2C2C35)
                        : const Color(0xFFF3F4F6),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    Icons.close,
                    size: 20,
                    color: Theme.of(context).primaryColorDark,
                  ),
                ),
              ),
            ],
          ),
          SizedBox(height: size.width * 0.05),
          _buildServiceOption(
            context: context,
            title: AppLocalizations.of(context)!.withinCity,
            imagePath: AppImages.withinCity,
            onTap: () {
              Navigator.pop(context);
              homeBloc.add(ServiceTypeChangeEvent(
                  transportType: module.transportType,
                  serviceTypeIndex: module.transportType == 'delivery' ? 1 : 0,
                  selectedVehicle: module.name));

              // Navigator.pop(context);
            },
            size: size,
          ),
          SizedBox(height: size.width * 0.03),
          _buildServiceOption(
            context: context,
            title: AppLocalizations.of(context)!.outStation,
            imagePath: AppImages.outstation,
            onTap: () {
              print(module.name);
              print(module.transportType);
              Navigator.pop(context);
              homeBloc.add(ServiceTypeChangeEvent(
                  transportType: module.transportType,
                  serviceTypeIndex: 3,
                  selectedVehicle: module.name));
            },
            size: size,
          ),
          SizedBox(height: size.width * 0.03),
          _buildServiceOption(
            context: context,
            title: AppLocalizations.of(context)!.scheduleDelivery,
            imagePath: AppImages.delivery,
            onTap: () {
              Navigator.pop(context);
              homeBloc.add(ServiceTypeChangeEvent(
                  transportType: module.transportType,
                  serviceTypeIndex: 1,
                  selectedVehicle: module.name,
                  isScheduledDelivery: true));
            },
            size: size,
          ),
          SizedBox(height: size.width * 0.05),
        ],
      ),
    );
  }

  Widget _buildServiceOption({
    required BuildContext context,
    required String title,
    required String imagePath,
    required VoidCallback onTap,
    required Size size,
  }) {
    return InkWell(
      onTap: onTap,
      child: Container(
        padding: EdgeInsets.symmetric(
            horizontal: size.width * 0.04, vertical: size.width * 0.03),
        decoration: BoxDecoration(
          color: Theme.of(context).cardColor,
          borderRadius: BorderRadius.circular(15),
          border: Border.all(color: Theme.of(context).dividerColor),
        ),
        child: Row(
          children: [
            Image.asset(
              imagePath,
              width: size.width * 0.15,
              height: size.width * 0.15,
              fit: BoxFit.contain,
              errorBuilder: (context, error, stackTrace) =>
                  Icon(Icons.directions_car, size: size.width * 0.1),
            ),
            SizedBox(width: size.width * 0.04),
            Expanded(
              child: Text(
                title,
                style: GoogleFonts.inter(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: Theme.of(context).primaryColorDark,
                ),
              ),
            ),
            Icon(Icons.arrow_forward_ios,
                size: 16, color: Theme.of(context).hintColor),
          ],
        ),
      ),
    );
  }

// NOTE: Bulk booking banner is currently disabled.
// Don't delete or enable it.

// ignore: unused_element
  Widget _buildBulkBookingBanner(BuildContext context, Size size) {
    return FutureBuilder<String>(
      future: AppSharedPreference.getGstin(),
      builder: (context, snapshot) {
        final gstin =
            (home.userData?.gstin != null && home.userData!.gstin!.isNotEmpty)
                ? home.userData!.gstin!
                : (snapshot.data ?? '');

        // Rule 1: "Sirf tab dikhao jab profile mein gstin ho."
        if (gstin.isEmpty) {
          return const SizedBox.shrink();
        }

        final isDark = Theme.of(context).brightness == Brightness.dark;

        return Container(
          margin: const EdgeInsets.only(bottom: 16),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: isDark
                  ? [const Color(0xFF1E1B4B), const Color(0xFF312E81)]
                  : [const Color(0xFF4338CA), const Color(0xFF6366F1)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(16),
            boxShadow: [
              BoxShadow(
                color: const Color(0xFF4338CA).withOpacity(0.3),
                blurRadius: 12,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Material(
            color: Colors.transparent,
            child: InkWell(
              borderRadius: BorderRadius.circular(16),
              onTap: () {
                Navigator.pushNamed(
                  context,
                  BulkBookingFormPage.routeName,
                  arguments: BulkBookingFormArguments(
                    userData: home.userData,
                    pickupAddress: home.currentLocation,
                    pickLat: home.currentLatLng.latitude != 0
                        ? home.currentLatLng.latitude
                        : null,
                    pickLng: home.currentLatLng.longitude != 0
                        ? home.currentLatLng.longitude
                        : null,
                  ),
                );
              },
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  children: [
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(0.18),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: const Icon(
                            Icons.local_shipping_rounded,
                            color: Colors.white,
                            size: 28,
                          ),
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Text(
                                    AppLocalizations.of(context)!
                                        .bulkBookingGst,
                                    style: GoogleFonts.inter(
                                      color: Colors.white,
                                      fontWeight: FontWeight.bold,
                                      fontSize: 15,
                                    ),
                                  ),
                                  const SizedBox(width: 6),
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                        horizontal: 6, vertical: 2),
                                    decoration: BoxDecoration(
                                      color: Colors.amberAccent,
                                      borderRadius: BorderRadius.circular(4),
                                    ),
                                    child: Text(
                                      AppLocalizations.of(context)!
                                          .verifiedGstAccount
                                          .split(' ')
                                          .first
                                          .toUpperCase(),
                                      style: GoogleFonts.inter(
                                        color: Colors.black87,
                                        fontWeight: FontWeight.w800,
                                        fontSize: 9,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 3),
                              Text(
                                AppLocalizations.of(context)!
                                    .bulkBookingBannerSubtitle,
                                style: GoogleFonts.inter(
                                  color: Colors.white.withOpacity(0.88),
                                  fontSize: 12,
                                  height: 1.3,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        InkWell(
                          onTap: () {
                            Navigator.pushNamed(
                              context,
                              MyBulkBookingsPage.routeName,
                              arguments: MyBulkBookingsArguments(
                                userData: home.userData,
                              ),
                            );
                          },
                          child: Row(
                            children: [
                              Icon(Icons.history_rounded,
                                  size: 16,
                                  color: Colors.white.withOpacity(0.85)),
                              const SizedBox(width: 4),
                              Text(
                                AppLocalizations.of(context)!.myBulkBookings,
                                style: GoogleFonts.inter(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                  color: Colors.white.withOpacity(0.9),
                                  decoration: TextDecoration.underline,
                                  decorationColor:
                                      Colors.white.withOpacity(0.9),
                                ),
                              ),
                            ],
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 14, vertical: 7),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                AppLocalizations.of(context)!.bookFleet,
                                style: GoogleFonts.inter(
                                  color: const Color(0xFF4338CA),
                                  fontWeight: FontWeight.bold,
                                  fontSize: 12,
                                ),
                              ),
                              const SizedBox(width: 4),
                              const Icon(
                                Icons.arrow_forward_rounded,
                                size: 14,
                                color: Color(0xFF4338CA),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
