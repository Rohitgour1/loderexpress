import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:image_picker/image_picker.dart';
import 'package:restart_tagxi/common/widgets/add_gstin_bottom_sheet.dart';
import 'package:restart_tagxi/core/network/extensions.dart';
import 'package:restart_tagxi/core/utils/custom_appbar.dart';
import 'package:restart_tagxi/core/utils/custom_button.dart';
import 'package:restart_tagxi/core/utils/custom_dialoges.dart';
import 'package:restart_tagxi/features/account/presentation/pages/profile/update_phonenumer.dart';
import '../../../../../../common/common.dart';
import '../../../../../../core/utils/custom_loader.dart';
import '../../../../../../core/utils/custom_text.dart';
import '../../../../../../l10n/app_localizations.dart';
import '../../../../application/acc_bloc.dart';
import '../../../widgets/edit_options.dart';
import 'update_details.dart';

class ProfileInfoPage extends StatelessWidget {
  static const String routeName = '/profileInfoPage';
  final ProfileInfoPageArguments arg;
  const ProfileInfoPage({super.key, required this.arg});

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.sizeOf(context);

    return BlocProvider(
      create: (context) => AccBloc()
        ..add(AccGetDirectionEvent())
        ..add(AccGetUserDetailsEvent())
        ..add(AccGetGstinEvent())
        ..add(UserDataInitEvent(userDetails: arg.userData)),
      child: BlocListener<AccBloc, AccState>(
        listener: (context, state) {
          if (state is UserProfileDetailsLoadingState) {
            CustomLoader.loader(context);
          } else if (state is UpdateUserDetailsFailureState) {
            context.showSnackBar(
                message: AppLocalizations.of(context)!.failedUpdateDetails);
          } else if (state is UserDetailsButtonSuccess) {
            context.read<AccBloc>().add(AccGetUserDetailsEvent());
          } else if (state is UserDetailsUpdatedState) {
            context.read<AccBloc>().userData!.name = state.name;
            context.read<AccBloc>().userData!.email = state.email;
            context.read<AccBloc>().userData!.gender = state.gender;
            context.read<AccBloc>().userData!.profilePicture =
                state.profileImage;
          } else if (state is UserDetailEditState) {
            final mobileLabel = AppLocalizations.of(context)!.mobile;
            if (state.header == mobileLabel) {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => const UpdatePhoneNumberPage(),
                ),
              ).then((_) {
                if (!context.mounted) return;
                context.read<AccBloc>().add(AccGetUserDetailsEvent());
              });
            } else {
              Navigator.pushNamed(
                context,
                UpdateDetails.routeName,
                arguments: UpdateDetailsArguments(
                    header: state.header,
                    text: state.text,
                    userData: context.read<AccBloc>().userData!),
              ).then(
                (value) {
                  if (!context.mounted) return;
                  if (value != null) {
                    final data = value as UserDetailsUpdatedState;
                    context.read<AccBloc>().userData!.name = data.name;
                    context.read<AccBloc>().userData!.email = data.email;
                    context.read<AccBloc>().userData!.gender = data.gender;
                    context.read<AccBloc>().userData!.profilePicture =
                        data.profileImage;
                    context.read<AccBloc>().add(AccUpdateEvent());
                  } else {
                    context.read<AccBloc>().add(AccUpdateEvent());
                  }
                },
              );
            }
          }
        },
        child: BlocBuilder<AccBloc, AccState>(
          builder: (context, state) {
            return (context.read<AccBloc>().userData != null)
                ? Directionality(
                    textDirection:
                        context.read<AccBloc>().textDirection == 'rtl'
                            ? TextDirection.rtl
                            : TextDirection.ltr,
                    child: SafeArea(
                      child: Scaffold(
                        appBar: CustomAppBar(
                          title:
                              AppLocalizations.of(context)!.personalInformation,
                          automaticallyImplyLeading: true,
                          titleFontSize: 18,
                          onBackTap: () {
                            Navigator.pop(context, arg.userData);
                          },
                        ),
                        body: SizedBox(
                          width: size.width,
                          height: size.height,
                          child: Column(
                            children: [
                              // Main content
                              Expanded(
                                child: SingleChildScrollView(
                                  child: Padding(
                                    padding: const EdgeInsets.symmetric(
                                        horizontal: 16),
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        SizedBox(height: size.width * 0.1),
                                        Container(
                                          padding:
                                              EdgeInsets.all(size.width * 0.05),
                                          decoration: BoxDecoration(
                                              border: Border.all(
                                                  width: 1,
                                                  color: AppColors.borderColor),
                                              borderRadius:
                                                  BorderRadius.circular(10)),
                                          child: Column(
                                            mainAxisAlignment:
                                                MainAxisAlignment.center,
                                            crossAxisAlignment:
                                                CrossAxisAlignment.center,
                                            children: [
                                              Center(
                                                child: CircleAvatar(
                                                  radius: size.width * 0.1,
                                                  backgroundColor:
                                                      Theme.of(context)
                                                          .dividerColor,
                                                  backgroundImage: context
                                                          .read<AccBloc>()
                                                          .userData!
                                                          .profilePicture
                                                          .isNotEmpty
                                                      ? NetworkImage(context
                                                          .read<AccBloc>()
                                                          .userData!
                                                          .profilePicture)
                                                      : null,
                                                  child: Column(
                                                    mainAxisAlignment:
                                                        MainAxisAlignment.end,
                                                    children: [
                                                      Row(
                                                        mainAxisAlignment:
                                                            MainAxisAlignment
                                                                .end,
                                                        children: [
                                                          InkWell(
                                                            onTap: () =>
                                                                _showImageSourceSheet(
                                                                    context),
                                                            child: Container(
                                                              height:
                                                                  size.width *
                                                                      0.085,
                                                              width:
                                                                  size.width *
                                                                      0.085,
                                                              decoration:
                                                                  const BoxDecoration(
                                                                shape: BoxShape
                                                                    .circle,
                                                                color: AppColors
                                                                    .white,
                                                              ),
                                                              alignment:
                                                                  Alignment
                                                                      .center,
                                                              child: Container(
                                                                height:
                                                                    size.width *
                                                                        0.075,
                                                                width:
                                                                    size.width *
                                                                        0.075,
                                                                decoration:
                                                                    const BoxDecoration(
                                                                  shape: BoxShape
                                                                      .circle,
                                                                  color: AppColors
                                                                      .lightPrimary,
                                                                ),
                                                                child:
                                                                    const Center(
                                                                  child: Icon(
                                                                    Icons.add,
                                                                    size: 18,
                                                                    color: AppColors
                                                                        .white,
                                                                  ),
                                                                ),
                                                              ),
                                                            ),
                                                          ),
                                                        ],
                                                      ),
                                                    ],
                                                  ),
                                                ),
                                              ),
                                              SizedBox(
                                                  height: size.width * 0.05),
                                              SizedBox(
                                                  width: size.width * 0.8,
                                                  child: MyText(
                                                    text: AppLocalizations.of(
                                                            context)!
                                                        .addProfilePhoto,
                                                    textStyle: Theme.of(context)
                                                        .textTheme
                                                        .bodySmall!
                                                        .copyWith(
                                                            fontSize: 16,
                                                            color: Theme.of(
                                                                    context)
                                                                .primaryColorDark),
                                                    maxLines: 2,
                                                    textAlign: TextAlign.center,
                                                  ))
                                            ],
                                          ),
                                        ),

                                        SizedBox(height: size.width * 0.05),

                                        // Personal information section
                                        Container(
                                          padding: EdgeInsets.all(
                                              size.width * 0.025),
                                          decoration: BoxDecoration(
                                              border: Border.all(
                                                  width: 1,
                                                  color: AppColors.borderColor),
                                              borderRadius:
                                                  BorderRadius.circular(10)),
                                          child: Column(
                                            children: [
                                              // Name
                                              EditOptions(
                                                text: context
                                                    .read<AccBloc>()
                                                    .userData!
                                                    .name,
                                                header: AppLocalizations.of(
                                                        context)!
                                                    .name,
                                                imagePath: AppImages.user,
                                                showEditIcon: true,
                                                showUnderLine: true,
                                                onTap: () {
                                                  context.read<AccBloc>().add(
                                                      UserDetailEditEvent(
                                                          header:
                                                              AppLocalizations.of(
                                                                      context)!
                                                                  .name,
                                                          text: context
                                                              .read<AccBloc>()
                                                              .userData!
                                                              .name));
                                                },
                                              ),
                                              // Mobile
                                              EditOptions(
                                                text: context
                                                    .read<AccBloc>()
                                                    .userData!
                                                    .mobile,
                                                header: AppLocalizations.of(
                                                        context)!
                                                    .mobile,
                                                imagePath: AppImages.phone,
                                                showEditIcon: true,
                                                showUnderLine: true,
                                                onTap: () {
                                                  final accBloc =
                                                      context.read<AccBloc>();
                                                  accBloc.add(
                                                    UserDetailEditEvent(
                                                      header:
                                                          AppLocalizations.of(
                                                                  context)!
                                                              .mobile,
                                                      text: accBloc
                                                          .userData!.mobile,
                                                    ),
                                                  );
                                                },
                                              ),

                                              // Email
                                              EditOptions(
                                                text: context
                                                    .read<AccBloc>()
                                                    .userData!
                                                    .email,
                                                header: AppLocalizations.of(
                                                        context)!
                                                    .email,
                                                imagePath: AppImages.gmail,
                                                showEditIcon: true,
                                                showUnderLine: true,
                                                onTap: () {
                                                  final accBloc =
                                                      context.read<AccBloc>();
                                                  accBloc.add(
                                                    UserDetailEditEvent(
                                                      header:
                                                          AppLocalizations.of(
                                                                  context)!
                                                              .email,
                                                      text: accBloc
                                                          .userData!.email,
                                                    ),
                                                  );
                                                },
                                              ),
                                            ],
                                          ),
                                        ),

                                        SizedBox(height: size.width * 0.04),

                                        // GST Details section
                                        Container(
                                          decoration: BoxDecoration(
                                              borderRadius:
                                                  BorderRadius.circular(10),
                                              border: Border.all(
                                                  width: 1,
                                                  color:
                                                      AppColors.borderColor)),
                                          child: Padding(
                                            padding: const EdgeInsets.all(12.0),
                                            child: Row(
                                              children: [
                                                Image.asset(
                                                  AppImages.gst,
                                                  width: 32,
                                                ),
                                                SizedBox(
                                                    width: size.width * 0.03),
                                                Expanded(
                                                  child: Column(
                                                    crossAxisAlignment:
                                                        CrossAxisAlignment
                                                            .start,
                                                    children: [
                                                      MyText(
                                                        text: context
                                                                .read<AccBloc>()
                                                                .gstin
                                                                .isNotEmpty
                                                            ? (context
                                                                    .read<
                                                                        AccBloc>()
                                                                    .gstFirmName
                                                                    .isNotEmpty
                                                                ? context
                                                                    .read<
                                                                        AccBloc>()
                                                                    .gstFirmName
                                                                : context
                                                                    .read<
                                                                        AccBloc>()
                                                                    .gstin)
                                                            : AppLocalizations
                                                                    .of(context)!
                                                                .haveGSTNumber,
                                                        textStyle:
                                                            Theme.of(context)
                                                                .textTheme
                                                                .bodyMedium!
                                                                .copyWith(
                                                                  fontWeight: context
                                                                          .read<
                                                                              AccBloc>()
                                                                          .gstin
                                                                          .isNotEmpty
                                                                      ? FontWeight
                                                                          .w600
                                                                      : FontWeight
                                                                          .normal,
                                                                ),
                                                        maxLines: 1,
                                                      ),
                                                      const SizedBox(height: 2),
                                                      MyText(
                                                        text: context
                                                                .read<AccBloc>()
                                                                .gstin
                                                                .isNotEmpty
                                                            ? (context
                                                                    .read<
                                                                        AccBloc>()
                                                                    .gstFirmName
                                                                    .isNotEmpty
                                                                ? 'GSTIN: ${context.read<AccBloc>().gstin}'
                                                                : AppLocalizations.of(
                                                                        context)!
                                                                    .haveGSTNumber)
                                                            : AppLocalizations
                                                                    .of(context)!
                                                                .updateInEasySteps,
                                                        textStyle: Theme.of(
                                                                context)
                                                            .textTheme
                                                            .bodySmall!
                                                            .copyWith(
                                                                color: Theme.of(
                                                                        context)
                                                                    .disabledColor),
                                                        maxLines: 1,
                                                      ),
                                                    ],
                                                  ),
                                                ),
                                                if (context
                                                    .read<AccBloc>()
                                                    .gstin
                                                    .isNotEmpty) ...[
                                                  InkWell(
                                                    onTap: () {
                                                      _showDeleteGSTINDialog(
                                                          context);
                                                    },
                                                    borderRadius:
                                                        BorderRadius.circular(
                                                            8),
                                                    child: Container(
                                                      padding:
                                                          const EdgeInsets.all(
                                                              7),
                                                      decoration: BoxDecoration(
                                                        color: AppColors
                                                            .errorLight
                                                            .withAlpha(
                                                                (0.1 * 255)
                                                                    .toInt()),
                                                        borderRadius:
                                                            BorderRadius
                                                                .circular(8),
                                                      ),
                                                      child: const Icon(
                                                        Icons.delete_outline,
                                                        color: AppColors
                                                            .errorLight,
                                                        size: 20,
                                                      ),
                                                    ),
                                                  ),
                                                  const SizedBox(width: 8),
                                                ],
                                                CustomButton(
                                                  height: 40,
                                                  borderRadius: 12,
                                                  buttonName: context
                                                          .read<AccBloc>()
                                                          .gstin
                                                          .isNotEmpty
                                                      ? AppLocalizations.of(
                                                              context)!
                                                          .edit
                                                      : AppLocalizations.of(
                                                              context)!
                                                          .addGSTIn,
                                                  border: Border.all(
                                                      color: Theme.of(context)
                                                          .primaryColor),
                                                  buttonColor:
                                                      Colors.transparent,
                                                  textColor: Theme.of(context)
                                                      .primaryColor,
                                                  onTap: () {
                                                    _showAddGSTINBottomSheet(
                                                        context);
                                                  },
                                                ),
                                              ],
                                            ),
                                          ),
                                        ),

                                        SizedBox(height: size.width * 0.1),
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  )
                : const Scaffold(
                    body: Loader(),
                  );
          },
        ),
      ),
    );
  }

  void _showImageSourceSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      builder: (_) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: Icon(
                Icons.camera_alt,
                size: 20,
                color: Theme.of(context)
                    .primaryColorDark
                    .withAlpha((0.5 * 255).toInt()),
              ),
              title: MyText(
                text: AppLocalizations.of(context)!.cameraText,
                textStyle: Theme.of(context).textTheme.titleLarge!.copyWith(
                    color: Theme.of(context)
                        .primaryColorDark
                        .withAlpha((0.5 * 255).toInt())),
              ),
              onTap: () {
                Navigator.pop(context);
                _updateProfileImage(context, ImageSource.camera);
              },
            ),
            ListTile(
              leading: Icon(
                Icons.photo_library,
                size: 20,
                color: Theme.of(context)
                    .primaryColorDark
                    .withAlpha((0.5 * 255).toInt()),
              ),
              title: MyText(
                text: AppLocalizations.of(context)!.galleryText,
                textStyle: Theme.of(context).textTheme.titleLarge!.copyWith(
                    color: Theme.of(context)
                        .primaryColorDark
                        .withAlpha((0.5 * 255).toInt())),
              ),
              onTap: () {
                Navigator.pop(context);
                _updateProfileImage(context, ImageSource.gallery);
              },
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _updateProfileImage(
      BuildContext context, ImageSource source) async {
    final AccBloc accBloc = context.read<AccBloc>();

    accBloc.add(UpdateImageEvent(
      name: accBloc.userData!.name,
      email: accBloc.userData!.email,
      gender: accBloc.userData!.gender,
      source: source,
    ));
    accBloc.add(AccUpdateEvent());
  }

  void _showAddGSTINBottomSheet(BuildContext context) {
    final accBloc = context.read<AccBloc>();
    
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      useSafeArea: false,
      builder: (modalContext) {
        return AddGSTINBottomSheet(
          initialGstin: accBloc.gstin,
          initialFirmName: accBloc.gstFirmName,
          initialIsVerified: accBloc.isGstinVerified,
          onConfirm: (gstin, firmName) {
            accBloc.gstin = gstin;
            accBloc.gstFirmName = firmName;
            accBloc.add(AccGetGstinEvent());
          },
          onDelete: () {
            _showDeleteGSTINDialog(context);
          },
        );
      },
    );
  }

  void _showDeleteGSTINDialog(BuildContext context) {
    final accBloc = context.read<AccBloc>();
    showDialog(
      context: context,
      barrierColor: Theme.of(context).shadowColor,
      builder: (cont) {
        return CustomDoubleButtonDialoge(
          title: '${AppLocalizations.of(context)!.delete} GSTIN',
          content: AppLocalizations.of(context)!.deleteGstinConfirmation,
          yesBtnName: AppLocalizations.of(context)!.yes,
          noBtnName: AppLocalizations.of(context)!.no,
          yesBtnColor: AppColors.errorLight,
          yesBtnFunc: () {
            Navigator.pop(cont);
            accBloc.add(AccDeleteGstinEvent());
          },
        );
      },
    );
  }
}
