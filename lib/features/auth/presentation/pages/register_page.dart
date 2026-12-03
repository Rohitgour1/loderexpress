import 'dart:io';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:image_picker/image_picker.dart';
import '../../../../common/common.dart';
import '../../../../core/utils/custom_button.dart';
import '../../../../core/utils/custom_loader.dart';
import '../../../../core/utils/custom_textfield.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../home/presentation/pages/home_page.dart';
import '../../../loading/application/loader_bloc.dart';
import '../../application/auth_bloc.dart';
import '../widgets/select_country_widget.dart';
import 'refferal_page.dart';

import 'package:google_fonts/google_fonts.dart';

class RegisterPage extends StatelessWidget {
  static const String routeName = '/registerPage';
  final RegisterPageArguments arg;
  const RegisterPage({super.key, required this.arg});

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    return BlocProvider(
      create: (context) => AuthBloc()
        ..add(GetDirectionEvent())
        ..add(RegisterPageInitEvent(arg: arg)),
      child: BlocListener<AuthBloc, AuthState>(
        listener: (context, state) {
          if (state is AuthInitialState) {
            CustomLoader.loader(context);
          }
          if (state is AuthDataLoadingState) {
            CustomLoader.loader(context);
          }
          if (state is AuthDataLoadedState) {
            CustomLoader.dismiss(context);
          }
          if (state is AuthDataSuccessState) {
            CustomLoader.dismiss(context);
          }
          if (state is LoginSuccessState) {
            context.read<LoaderBloc>().add(UpdateUserLocationEvent());
            if (arg.isRefferalEarnings == 1) {
              Navigator.pushNamedAndRemoveUntil(
                  context, RefferalPage.routeName, (route) => false);
            } else {
              Navigator.pushNamedAndRemoveUntil(
                  context, HomePage.routeName, (route) => false);
            }
          }
        },
        child: BlocBuilder<AuthBloc, AuthState>(
          builder: (context, state) {
            return GestureDetector(
              onTap: () {
                FocusScope.of(context).requestFocus(FocusNode());
              },
              child: Directionality(
                textDirection: context.read<AuthBloc>().textDirection == 'rtl'
                    ? TextDirection.rtl
                    : TextDirection.ltr,
                child: Scaffold(
                  backgroundColor: Theme.of(context).scaffoldBackgroundColor,
                  appBar: AppBar(
                    backgroundColor: Theme.of(context).scaffoldBackgroundColor,
                    elevation: 0,
                    leading: IconButton(
                      icon: Icon(Icons.arrow_back,
                          color: Theme.of(context).primaryColorDark),
                      onPressed: () => Navigator.pop(context),
                    ),
                    title: Text(
                      AppLocalizations.of(context)!.register,
                      style: GoogleFonts.inter(
                        color: Theme.of(context).primaryColorDark,
                        fontSize: 18,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    centerTitle: true,
                  ),
                  body: SafeArea(
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 24, vertical: 16),
                      child: Form(
                        key: context.read<AuthBloc>().formKey,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              AppLocalizations.of(context)!.signUp,
                              style: GoogleFonts.inter(
                                fontSize: 28,
                                fontWeight: FontWeight.bold,
                                color: Theme.of(context).primaryColorDark,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              AppLocalizations.of(context)!.getStarted,
                              style: GoogleFonts.inter(
                                fontSize: 14,
                                color: Theme.of(context).hintColor,
                              ),
                            ),
                            const SizedBox(height: 32),

                            // Wrapper Container for Fields
                            Container(
                              padding: const EdgeInsets.all(20),
                              decoration: BoxDecoration(
                                  color: Theme.of(context).cardColor,
                                  borderRadius: BorderRadius.circular(16),
                                  border:
                                      Border.all(color: Theme.of(context).dividerColor),
                                  boxShadow: [
                                    BoxShadow(
                                      color: Theme.of(context)
                                          .shadowColor
                                          .withAlpha((0.05 * 255).toInt()),
                                      blurRadius: 10,
                                      offset: const Offset(0, 4),
                                    )
                                  ]),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    AppLocalizations.of(context)!
                                        .personalInformation,
                                    style: GoogleFonts.inter(
                                      fontSize: 18,
                                      fontWeight: FontWeight.w600,
                                      color: Theme.of(context).primaryColorDark,
                                    ),
                                  ),
                                  const SizedBox(height: 24),
                                  _buildLabel(context,
                                      AppLocalizations.of(context)!.fullName),
                                  const SizedBox(height: 8),
                                  buildUserNameField(context, size),
                                  const SizedBox(height: 16),
                                  _buildLabel(
                                      context,
                                      AppLocalizations.of(context)!
                                          .mobileNumber),
                                  const SizedBox(height: 8),
                                  buildMobileField(context, size),
                                  const SizedBox(height: 16),
                                  _buildLabel(
                                      context,
                                      AppLocalizations.of(context)!
                                          .emailAddress),
                                  const SizedBox(height: 8),
                                  buildEmailField(context, size),
                                  const SizedBox(height: 16),
                                  _buildLabel(context,
                                      AppLocalizations.of(context)!.gender),
                                  const SizedBox(height: 8),
                                  buildDropDownGenderField(context),
                                  const SizedBox(height: 16),
                                  _buildLabel(context,
                                      AppLocalizations.of(context)!.password),
                                  const SizedBox(height: 8),
                                  buildPasswordField(context, size),
                                ],
                              ),
                            ),
                            const SizedBox(height: 40),
                            buildButton(context),
                            const SizedBox(height: 30),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildLabel(BuildContext context, String label) {
    return Text(
      label,
      style: GoogleFonts.inter(
        fontSize: 14,
        fontWeight: FontWeight.w500,
        color: Theme.of(context).primaryColorDark,
      ),
    );
  }

  Widget buildProfilePick(Size size, BuildContext context) {
    // Kept in case we want to re-add it, but currently not in the main column
    // based on the previous structure being inside personal info wrapper.
    // If needed, it can be added to the column in build method.
    return Center(
      child: Stack(
        children: [
          CircleAvatar(
            radius: 50,
            backgroundColor: Theme.of(context).dividerColor,
            backgroundImage: context.read<AuthBloc>().profileImage.isNotEmpty
                ? FileImage(File(context.read<AuthBloc>().profileImage))
                : const AssetImage(AppImages.defaultProfile) as ImageProvider,
          ),
          Positioned(
            bottom: 0,
            right: 0,
            child: InkWell(
              onTap: () => _showImageSourceSheet(context),
              child: Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                    color: Theme.of(context).primaryColor,
                    shape: BoxShape.circle,
                    border: Border.all(color: Theme.of(context).cardColor, width: 2)),
                child: const Icon(Icons.edit, size: 16, color: Colors.white),
              ),
            ),
          )
        ],
      ),
    );
  }

  Widget buildButton(BuildContext context) {
    return CustomButton(
      buttonName: AppLocalizations.of(context)!.register,
      width: MediaQuery.of(context).size.width,
      isLoader: context.read<AuthBloc>().isLoading,
      onTap: () {
        if (context.read<AuthBloc>().formKey.currentState!.validate() &&
            !context.read<AuthBloc>().isLoading) {
          context.read<AuthBloc>().add(RegisterUserEvent(
              userName: context.read<AuthBloc>().rUserNameController.text,
              mobileNumber: context.read<AuthBloc>().rMobileController.text,
              emailAddress: context.read<AuthBloc>().rEmailController.text,
              password: context.read<AuthBloc>().rPasswordController.text,
              countryCode: context.read<AuthBloc>().countryCode,
              gender: context.read<AuthBloc>().selectedGender,
              profileImage: context.read<AuthBloc>().profileImage,
              context: context));
        }
      },
    );
  }

  Widget buildPasswordField(BuildContext context, Size size) {
    return CustomTextField(
      controller: context.read<AuthBloc>().rPasswordController,
      filled: true,
      fillColor: Theme.of(context).cardColor,
      borderRadius: 12,
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
      obscureText: !context.read<AuthBloc>().showPassword,
      hintText: AppLocalizations.of(context)!.enterYourPassword,
      hintTextStyle: GoogleFonts.inter(color: Theme.of(context).hintColor),
      suffixIcon: InkWell(
        onTap: () {
          context.read<AuthBloc>().add(ShowPasswordIconEvent(
              showPassword: context.read<AuthBloc>().showPassword));
        },
        child: Icon(
          !context.read<AuthBloc>().showPassword
              ? Icons.visibility_off_outlined
              : Icons.visibility_outlined,
          color: Theme.of(context).hintColor,
        ),
      ),
      validator: (value) {
        if (value!.isEmpty) {
          return AppLocalizations.of(context)!.enterPassword;
        } else if (value.length < 8) {
          return AppLocalizations.of(context)!.minPassRequired;
        } else {
          return null;
        }
      },
    );
  }

  Widget buildEmailField(BuildContext context, Size size) {
    return CustomTextField(
      controller: context.read<AuthBloc>().rEmailController,
      enabled: !context.read<AuthBloc>().isLoginByEmail,
      filled: true,
      borderRadius: 12,
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
      fillColor: context.read<AuthBloc>().isLoginByEmail
          ? Theme.of(context).disabledColor.withAlpha((0.1 * 255).toInt())
          : Theme.of(context).cardColor,
      hintText:
          '${AppLocalizations.of(context)!.enterYourEmail} (${AppLocalizations.of(context)!.optional})',
      hintTextStyle: GoogleFonts.inter(color: Theme.of(context).hintColor),
      validator: (value) {
        if (value!.isNotEmpty && !AppValidation.emailValidate(value)) {
          return AppLocalizations.of(context)!.validEmail;
        } else {
          return null;
        }
      },
    );
  }

  Widget buildMobileField(BuildContext context, Size size) {
    return CustomTextField(
      controller: context.read<AuthBloc>().rMobileController,
      filled: true,
      borderRadius: 12,
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
      fillColor: !context.read<AuthBloc>().isLoginByEmail
          ? Theme.of(context).disabledColor.withAlpha((0.1 * 255).toInt())
          : Theme.of(context).cardColor,
      enabled: context.read<AuthBloc>().isLoginByEmail,
      hintText: AppLocalizations.of(context)!.enterYourMobile,
      hintTextStyle: GoogleFonts.inter(color: Theme.of(context).hintColor),
      keyboardType: TextInputType.number,
      prefixConstraints: BoxConstraints(
          maxWidth: size.width * 0.25), // Increased width slightly
      prefixIcon: InkWell(
        onTap: () {
          showModalBottomSheet(
            isScrollControlled: true,
            enableDrag: true,
            context: context,
            builder: (cont) {
              return SelectCountryWidget(
                  countries: arg.countryList, cont: context);
            },
          );
        },
        child: Padding(
          padding: const EdgeInsets.only(left: 12, right: 8),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (context.read<AuthBloc>().flagImage.isNotEmpty)
                ClipRRect(
                  borderRadius: BorderRadius.circular(4),
                  child: CachedNetworkImage(
                    imageUrl: context.read<AuthBloc>().flagImage,
                    width: 24,
                    height: 16,
                    fit: BoxFit.cover,
                    placeholder: (context, url) =>
                        const SizedBox(width: 24, height: 16),
                    errorWidget: (context, url, error) =>
                        const Icon(Icons.error, size: 16),
                  ),
                ),
              const SizedBox(width: 6),
              Text(context.read<AuthBloc>().dialCode,
                  style: GoogleFonts.inter(
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                      color: Theme.of(context).primaryColorDark)),
              Icon(Icons.arrow_drop_down, size: 18, color: Theme.of(context).hintColor)
            ],
          ),
        ),
      ),
      validator: (value) {
        if (value == null || value.trim().isEmpty) {
          return AppLocalizations.of(context)!.enterMobile;
        } else if (!AppValidation.mobileNumberValidate(value)) {
          return AppLocalizations.of(context)!.validMobile;
        } else {
          return null;
        }
      },
    );
  }

  Widget buildUserNameField(BuildContext context, Size size) {
    return CustomTextField(
      controller: context.read<AuthBloc>().rUserNameController,
      filled: true,
      borderRadius: 12,
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
      fillColor: Theme.of(context).cardColor,
      hintText: AppLocalizations.of(context)!.enterYourName,
      hintTextStyle: GoogleFonts.inter(color: Theme.of(context).hintColor),
      validator: (value) {
        if (value == null || value.trim().isEmpty) {
          return AppLocalizations.of(context)!.enterUserName;
        } else if (value.trim().length < 2) {
          return 'Name must be at least 2 characters';
        } else if (!AppValidation.nameValidate(value)) {
          return 'Enter a valid name (letters only)';
        } else {
          return null;
        }
      },
    );
  }

  Widget buildDropDownGenderField(BuildContext context) {
    List<String> showGenderList = [
      AppLocalizations.of(context)!.male,
      AppLocalizations.of(context)!.female,
      AppLocalizations.of(context)!.preferNotSay,
    ];
    return DropdownButtonFormField(
      isExpanded: true,
      style: GoogleFonts.inter(
          color: Theme.of(context).primaryColorDark, fontSize: 16),
      dropdownColor: Theme.of(context).cardColor,
      icon: Icon(Icons.arrow_drop_down, color: Theme.of(context).hintColor),
      iconSize: 24,
      elevation: 4,
      validator: (value) {
        if (value == null || value.toString().isEmpty) {
          return AppLocalizations.of(context)!.selectGender;
        }
        return null;
      },
      decoration: InputDecoration(
        isDense: true,
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
        hintText: AppLocalizations.of(context)!.selectGender,
        hintStyle: GoogleFonts.inter(color: Theme.of(context).hintColor),
        filled: true,
        fillColor: Theme.of(context).cardColor,
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: Theme.of(context).dividerColor),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: Theme.of(context).primaryColor),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Colors.redAccent),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Colors.redAccent),
        ),
      ),
      onChanged: (newValue) {
        int index = showGenderList.indexOf(newValue.toString());
        if (index != -1) {
          String codedValue = context.read<AuthBloc>().genderList[index];
          context.read<AuthBloc>().selectedGender = codedValue;
        }
      },
      items: showGenderList.map<DropdownMenuItem>((value) {
        return DropdownMenuItem(
          value: value,
          alignment: AlignmentDirectional.centerStart,
          child: Text(value,
              style: GoogleFonts.inter(
                  fontSize: 14,
                  color: Theme.of(context).primaryColorDark)),
        );
      }).toList(),
      autovalidateMode: AutovalidateMode.onUserInteraction,
    );
  }

  void _showImageSourceSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (_) => Container(
        decoration: BoxDecoration(
          color: Theme.of(context).cardColor,
          borderRadius: const BorderRadius.only(
              topLeft: Radius.circular(25), topRight: Radius.circular(25)),
        ),
        child: SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const SizedBox(height: 10),
              Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                      color: Theme.of(context).dividerColor,
                      borderRadius: BorderRadius.circular(2))),
              ListTile(
                leading: Icon(Icons.camera_alt,
                    color: Theme.of(context).primaryColorDark),
                title: Text(AppLocalizations.of(context)!.cameraText,
                    style: GoogleFonts.inter(
                        fontSize: 16,
                        fontWeight: FontWeight.w500,
                        color: Theme.of(context).primaryColorDark)),
                onTap: () {
                  Navigator.pop(context);
                  context
                      .read<AuthBloc>()
                      .add(ImageUpdateEvent(source: ImageSource.camera));
                },
              ),
              ListTile(
                leading: Icon(Icons.photo_library,
                    color: Theme.of(context).primaryColorDark),
                title: Text(AppLocalizations.of(context)!.galleryText,
                    style: GoogleFonts.inter(
                        fontSize: 16,
                        fontWeight: FontWeight.w500,
                        color: Theme.of(context).primaryColorDark)),
                onTap: () {
                  Navigator.pop(context);
                  context
                      .read<AuthBloc>()
                      .add(ImageUpdateEvent(source: ImageSource.gallery));
                },
              ),
              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }
}
