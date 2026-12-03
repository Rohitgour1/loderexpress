// ignore_for_file: deprecated_member_use

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:restart_tagxi/common/app_colors.dart';
import 'package:restart_tagxi/l10n/app_localizations.dart';
import '../../../../core/utils/custom_loader.dart';
import '../../../../core/utils/custom_text.dart';
import '../../../../common/app_images.dart';
import '../../application/home_bloc.dart';

class ServicesModuleWidget extends StatelessWidget {
  final HomeBloc home;

  const ServicesModuleWidget({super.key, required this.home});

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.sizeOf(context);
    return BlocProvider.value(
      value: home,
      child: BlocBuilder<HomeBloc, HomeState>(
        builder: (context, state) {
          final homeBloc = context.read<HomeBloc>();
          return Column(
            children: [
              SizedBox(height: size.width * 0.03),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  if (homeBloc.rideModules.length > 1)
                    Row(
                      children: [
                        const Icon(Icons.grid_view_rounded, size: 20),
                        const SizedBox(width: 5),
                        MyText(
                          text: AppLocalizations.of(context)!.service,
                          textStyle: Theme.of(context).textTheme.bodyLarge,
                        ),
                      ],
                    ),
                  if (homeBloc.rideModules.length > 4)
                    InkWell(
                      onTap: () {
                        showModalBottomSheet(
                          context: context,
                          isScrollControlled: true,
                          builder: (context) {
                            return BlocProvider.value(
                                value: homeBloc,
                                child:
                                    viewAllServices(size, context, homeBloc));
                          },
                        );
                      },
                      child: MyText(
                        text: AppLocalizations.of(context)!.viewAll,
                        textStyle: Theme.of(context)
                            .textTheme
                            .bodySmall!
                            .copyWith(
                                fontSize: 14,
                                color: Theme.of(context).primaryColor,
                                fontWeight: FontWeight.bold),
                      ),
                    ),
                ],
              ),
              SizedBox(height: size.width * 0.025),
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: List.generate(
                    homeBloc.rideModules.length > 4
                        ? 4
                        : homeBloc.rideModules.length,
                    (index) {
                      final module = homeBloc.rideModules.elementAt(index);
                      final isSelected = homeBloc.selectedServiceType != null &&
                          module.name == homeBloc.selectedServiceType!.name;

                      return InkWell(
                        onTap: () {
                          if (homeBloc.pickupAddressList.isNotEmpty) {
                            showModalBottomSheet(
                              context: context,
                              isScrollControlled: true,
                              backgroundColor: Colors.transparent,
                              builder: (context) {
                                return _buildServiceSelectionBottomSheet(
                                    context, homeBloc, module, size);
                              },
                            );
                          }
                        },
                        child: Container(
                          height: size.width * 0.225,
                          width: size.width * 0.225,
                          decoration: BoxDecoration(
                            color: isSelected
                                ? (Theme.of(context).brightness ==
                                        Brightness.dark
                                    ? const Color(0xFF2C254D)
                                    : const Color(0xFFF0F2FF))
                                : Theme.of(context).cardColor,
                            borderRadius: BorderRadius.circular(15),
                            border: Border.all(
                              width: isSelected ? 2 : 1,
                              color: isSelected
                                  ? AppColors.lightPrimary
                                  : Theme.of(context).dividerColor,
                            ),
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
                          padding: EdgeInsets.all(size.width * 0.01),
                          margin: EdgeInsets.only(right: size.width * 0.02),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.center,
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Center(
                                child: CachedNetworkImage(
                                  imageUrl: module.menuIcon,
                                  fit: BoxFit.contain,
                                  height: size.width * 0.08,
                                  width: size.width * 0.08,
                                  placeholder: (context, url) => const Center(
                                    child: Loader(),
                                  ),
                                  errorWidget: (context, url, error) => Icon(
                                    Icons.directions_car,
                                    size: size.width * 0.08,
                                    color: Theme.of(context).primaryColorDark,
                                  ),
                                ),
                              ),
                              SizedBox(
                                height: size.width * 0.01,
                              ),
                              MyText(
                                text: module.name,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                textStyle: Theme.of(context)
                                    .textTheme
                                    .bodySmall!
                                    .copyWith(
                                      color: Theme.of(context).primaryColorDark,
                                      fontWeight: FontWeight.w600,
                                      fontSize: 13,
                                    ),
                              )
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget viewAllServices(Size size, BuildContext context, HomeBloc homeBloc) {
    return Container(
      width: size.width,
      decoration: BoxDecoration(
        color: Theme.of(context).scaffoldBackgroundColor,
        borderRadius: const BorderRadius.only(
          topLeft: Radius.circular(20),
          topRight: Radius.circular(20),
        ),
      ),
      child: Padding(
        padding: EdgeInsets.all(size.width * 0.05),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Header
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                MyText(
                  text: AppLocalizations.of(context)!.service,
                  textStyle: Theme.of(context).textTheme.titleLarge!.copyWith(
                        fontWeight: FontWeight.bold,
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

            // Services Grid
            Wrap(
              spacing: size.width * 0.03,
              runSpacing: size.width * 0.03,
              children: List.generate(
                homeBloc.rideModules.length,
                (index) {
                  final module = homeBloc.rideModules.elementAt(index);
                  final isSelected = homeBloc.selectedServiceType != null &&
                      module.name == homeBloc.selectedServiceType!.name;

                  return InkWell(
                    onTap: () {
                      Navigator.pop(context);
                      if (homeBloc.pickupAddressList.isNotEmpty) {
                        showModalBottomSheet(
                          context: context,
                          isScrollControlled: true,
                          backgroundColor: Colors.transparent,
                          builder: (context) {
                            return _buildServiceSelectionBottomSheet(
                                context, homeBloc, module, size);
                          },
                        );
                      }
                    },
                    child: Container(
                      width: size.width * 0.25,
                      height: size.width * 0.25,
                      decoration: BoxDecoration(
                        color: isSelected
                            ? (Theme.of(context).brightness == Brightness.dark
                                ? const Color(0xFF2C254D)
                                : const Color(0xFFF0F2FF))
                            : Theme.of(context).cardColor,
                        borderRadius: BorderRadius.circular(15),
                        border: Border.all(
                          width: isSelected ? 2 : 1,
                          color: isSelected
                              ? AppColors.lightPrimary
                              : Theme.of(context).dividerColor,
                        ),
                        boxShadow: [
                          BoxShadow(
                            color:
                                Theme.of(context).shadowColor.withOpacity(0.05),
                            blurRadius: 8,
                            offset: const Offset(0, 2),
                          ),
                        ],
                      ),
                      padding: EdgeInsets.all(size.width * 0.01),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.center,
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Center(
                            child: CachedNetworkImage(
                              imageUrl: module.menuIcon,
                              fit: BoxFit.contain,
                              height: size.width * 0.1,
                              width: size.width * 0.1,
                              placeholder: (context, url) => const Center(
                                child: Loader(),
                              ),
                              errorWidget: (context, url, error) => Icon(
                                Icons.directions_car,
                                size: size.width * 0.1,
                                color: Theme.of(context).primaryColorDark,
                              ),
                            ),
                          ),
                          SizedBox(
                            height: size.width * 0.01,
                          ),
                          Center(
                            child: MyText(
                              text: module.name,
                              maxLines: 2,
                              textStyle: Theme.of(context)
                                  .textTheme
                                  .bodySmall!
                                  .copyWith(
                                    color: Theme.of(context).primaryColorDark,
                                    fontWeight: FontWeight.w600,
                                    fontSize: 12,
                                  ),
                              textAlign: TextAlign.center,
                            ),
                          )
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
            SizedBox(height: size.width * 0.1),
          ],
        ),
      ),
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
              MyText(
                text: AppLocalizations.of(context)!.chooseYourService,
                textStyle: Theme.of(context).textTheme.titleLarge!.copyWith(
                      fontWeight: FontWeight.bold,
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
            imagePath: AppImages.taxi,
            onTap: () {
              Navigator.pop(context);
              homeBloc.add(ServiceTypeChangeEvent(
                  transportType: module.transportType,
                  serviceTypeIndex:
                      module.transportType == 'delivery' ? 1 : 0));
            },
            size: size,
          ),
          SizedBox(height: size.width * 0.03),
          _buildServiceOption(
            context: context,
            title: AppLocalizations.of(context)!.outStation,
            imagePath: AppImages.outstation,
            onTap: () {
              Navigator.pop(context);
              homeBloc.add(ServiceTypeChangeEvent(
                  transportType: module.transportType, serviceTypeIndex: 3));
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
              child: MyText(
                text: title,
                textStyle: Theme.of(context).textTheme.bodyLarge!.copyWith(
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
}
