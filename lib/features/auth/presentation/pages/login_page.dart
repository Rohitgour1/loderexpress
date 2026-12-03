// ignore_for_file: use_build_context_synchronously

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../../common/app_arguments.dart';
import '../../../../common/app_images.dart';
import '../../../../core/utils/custom_button.dart';
import '../../../../core/utils/custom_loader.dart';
import '../../../../core/utils/custom_snack_bar.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../account/presentation/pages/settings/page/terms_privacy_policy_view_page.dart';
import '../../../home/presentation/pages/home_page.dart';
import '../../../loading/application/loader_bloc.dart';
import '../../application/auth_bloc.dart';
import '../widgets/select_country_widget.dart';
import 'otp_page.dart';

class LoginPage extends StatefulWidget {
  static const String routeName = '/loginPage';
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  late final TextEditingController _mobileController;

  @override
  void initState() {
    super.initState();
    _mobileController = TextEditingController();
  }

  @override
  void dispose() {
    _mobileController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.sizeOf(context);
    return BlocProvider(
      create: (context) => AuthBloc()
        ..add(GetDirectionEvent())
        ..add(CountryGetEvent())
        ..add(GetCommonModuleEvent())
        ..add(TermsAcceptEvent(isAccepted: true)),
      child: BlocListener<AuthBloc, AuthState>(
        listener: (context, state) {
          if (state is AuthInitialState ||
              state is AuthDataLoadingState ||
              state is VerifyLoadingState) {
            CustomLoader.loader(context);
          } else if (state is AuthDataLoadedState ||
              state is AuthDataSuccessState) {
            CustomLoader.dismiss(context);
          } else if (state is VerifyFailureState) {
            CustomLoader.dismiss(context);
          } else if (state is VerifySuccessState ||
              state is UserNotExistState) {
            CustomLoader.dismiss(context);
            final authBloc = context.read<AuthBloc>();
            final mobile = _mobileController.text.trim();
            if (mobile.isNotEmpty) {
              Navigator.pushNamed(
                context,
                OtpPage.routeName,
                arguments: OtpPageArguments(
                  mobileOrEmail: mobile,
                  dialCode: authBloc.dialCode,
                  countryCode: authBloc.countryCode,
                  countryFlag: authBloc.flagImage,
                  isLoginByEmail: false,
                  isOtpVerify: true,
                  userExist: authBloc.userExist,
                  isDemoLogin: true,
                  countryList: authBloc.countries,
                  isRefferalEarnings: authBloc.isRefferalEarnings,
                ),
              );
            } else {
              showToast(
                message: AppLocalizations.of(context)!.pleaseEnterMobileNumber,
              );
            }
          } else if (state is LoginSuccessState ||
              state is ConfirmMobileOrEmailState) {
            context.read<LoaderBloc>().add(UpdateUserLocationEvent());
            Navigator.pushNamedAndRemoveUntil(
                context, HomePage.routeName, (route) => false);
          }
        },
        child: BlocBuilder<AuthBloc, AuthState>(
          builder: (context, state) {
            return Scaffold(
              backgroundColor: Theme.of(context).scaffoldBackgroundColor,
              resizeToAvoidBottomInset: true,
              body: SafeArea(
                top: false,
                child: Stack(
                  children: [
                    // 1. Background Image Section (Top)
                    Positioned(
                      top: 0,
                      left: 0,
                      right: 0,
                      height: size.height * 0.55,
                      child: Image.asset(
                        AppImages.loginImage,
                        fit: BoxFit.cover,
                        alignment: Alignment.topCenter,
                      ),
                    ),

                    // 2. Signup Content / Bottom Sheet Card Section
                    Align(
                      alignment: Alignment.bottomCenter,
                      child: SafeArea(
                        bottom: false,
                        child: Container(
                          width: size.width,
                          padding: const EdgeInsets.symmetric(
                              horizontal: 24, vertical: 20),
                          decoration: BoxDecoration(
                            color: Theme.of(context).cardColor,
                            borderRadius: const BorderRadius.only(
                              topLeft: Radius.circular(24),
                              topRight: Radius.circular(24),
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: Theme.of(context)
                                    .shadowColor
                                    .withAlpha((0.1 * 255).toInt()),
                                blurRadius: 20,
                                offset: const Offset(0, -5),
                              ),
                            ],
                          ),
                          child: SingleChildScrollView(
                            physics: const BouncingScrollPhysics(),
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const SizedBox(height: 10),
                                Text(
                                  AppLocalizations.of(context)!
                                      .verifyMobileNumber,
                                  style: GoogleFonts.inter(
                                    fontSize: 22,
                                    fontWeight: FontWeight.bold,
                                    color: Theme.of(context).primaryColorDark,
                                  ),
                                ),
                                const SizedBox(height: 10),
                                Text(
                                  AppLocalizations.of(context)!
                                      .confirmOtpNumber,
                                  style: GoogleFonts.inter(
                                    fontSize: 14,
                                    color: Theme.of(context).hintColor,
                                    height: 1.5,
                                  ),
                                ),
                                const SizedBox(height: 24),
                                buildMobileField(context, size),
                                const SizedBox(height: 20),
                                Center(
                                  child: RichText(
                                    textAlign: TextAlign.center,
                                    text: TextSpan(
                                      text:
                                          "${AppLocalizations.of(context)!.byContinuing} ",
                                      style: GoogleFonts.inter(
                                        fontSize: 12,
                                        color: Theme.of(context).hintColor,
                                      ),
                                      children: [
                                        WidgetSpan(
                                          alignment:
                                              PlaceholderAlignment.baseline,
                                          baseline: TextBaseline.alphabetic,
                                          child: InkWell(
                                            onTap: () {
                                              Navigator.pushNamed(
                                                context,
                                                TermsPrivacyPolicyViewPage
                                                    .routeName,
                                                arguments:
                                                    TermsAndPrivacyPolicyArguments(
                                                        isPrivacyPolicy: false),
                                              );
                                            },
                                            child: Text(
                                              AppLocalizations.of(context)!
                                                  .terms,
                                              style: GoogleFonts.inter(
                                                fontSize: 12,
                                                color: Theme.of(context)
                                                    .primaryColorDark,
                                                fontWeight: FontWeight.w600,
                                              ),
                                            ),
                                          ),
                                        ),
                                        TextSpan(
                                            text:
                                                " ${AppLocalizations.of(context)!.and} "),
                                        WidgetSpan(
                                          alignment:
                                              PlaceholderAlignment.baseline,
                                          baseline: TextBaseline.alphabetic,
                                          child: InkWell(
                                            onTap: () {
                                              Navigator.pushNamed(
                                                context,
                                                TermsPrivacyPolicyViewPage
                                                    .routeName,
                                                arguments:
                                                    TermsAndPrivacyPolicyArguments(
                                                        isPrivacyPolicy: true),
                                              );
                                            },
                                            child: Text(
                                              AppLocalizations.of(context)!
                                                  .privacyPolicy,
                                              style: GoogleFonts.inter(
                                                fontSize: 12,
                                                color: Theme.of(context)
                                                    .primaryColorDark,
                                                fontWeight: FontWeight.w600,
                                              ),
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                                const SizedBox(height: 24),
                                buildSendOtpButton(context),
                                SizedBox(
                                  height:
                                      MediaQuery.of(context).viewInsets.bottom +
                                          16,
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  Widget buildMobileField(BuildContext context, Size size) {
    final authBloc = context.watch<AuthBloc>();
    return Container(
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Theme.of(context).dividerColor),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 12),
      child: Row(
        children: [
          InkWell(
            onTap: () {
              showModalBottomSheet(
                isScrollControlled: true,
                enableDrag: true,
                context: context,
                builder: (cont) {
                  return SelectCountryWidget(
                    countries: context.read<AuthBloc>().countries,
                    cont: context,
                  );
                },
              );
            },
            child: Row(
              children: [
                SizedBox(
                  height: 20,
                  width: 25,
                  child: authBloc.flagImage.isNotEmpty
                      ? Image.network(
                          authBloc.flagImage,
                          fit: BoxFit.cover,
                          errorBuilder: (context, error, stackTrace) =>
                              const Icon(Icons.flag, size: 20),
                        )
                      : const Icon(Icons.flag, size: 20),
                ),
                const SizedBox(width: 8),
                Text(
                  authBloc.dialCode,
                  style: GoogleFonts.inter(
                    fontWeight: FontWeight.w600,
                    color: Theme.of(context).primaryColorDark,
                  ),
                ),
                const SizedBox(width: 4),
                Icon(
                  Icons.keyboard_arrow_down,
                  size: 18,
                  color: Theme.of(context).hintColor,
                ),
              ],
            ),
          ),
          Container(
            height: 24,
            width: 1,
            color: Theme.of(context).dividerColor,
            margin: const EdgeInsets.symmetric(horizontal: 12),
          ),
          Expanded(
            child: TextField(
              controller: _mobileController,
              keyboardType: TextInputType.phone,
              inputFormatters: [
                FilteringTextInputFormatter.digitsOnly,
                LengthLimitingTextInputFormatter(authBloc.dialMaxLength),
              ],
              style: GoogleFonts.inter(
                fontWeight: FontWeight.w600,
                color: Theme.of(context).primaryColorDark,
              ),
              decoration: InputDecoration(
                border: InputBorder.none,
                enabledBorder: InputBorder.none,
                focusedBorder: InputBorder.none,
                disabledBorder: InputBorder.none,
                errorBorder: InputBorder.none,
                focusedErrorBorder: InputBorder.none,
                filled: false,
                fillColor: Colors.transparent,
                hintText: "9XXXXXXXXX",
                hintStyle:
                    GoogleFonts.inter(color: Theme.of(context).hintColor),
                contentPadding: const EdgeInsets.symmetric(vertical: 14),
                suffixIcon: _mobileController.text.isNotEmpty
                    ? InkWell(
                        onTap: () {
                          setState(() {
                            _mobileController.clear();
                          });
                          context
                              .read<AuthBloc>()
                              .add(EmailorMobileOnChangeEvent(value: ''));
                        },
                        child: Icon(
                          Icons.cancel_outlined,
                          color: Theme.of(context).hintColor,
                          size: 20,
                        ),
                      )
                    : null,
              ),
              onChanged: (value) {
                setState(() {});
                context
                    .read<AuthBloc>()
                    .add(EmailorMobileOnChangeEvent(value: value));
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget buildSendOtpButton(BuildContext context) {
    return CustomButton(
      width: double.infinity,
      buttonName: AppLocalizations.of(context)!.sendOtp,
      buttonColor: Theme.of(context).primaryColor,
      isLoader: context.watch<AuthBloc>().isLoading,
      onTap: () {
        FocusScope.of(context).unfocus();
        final mobileNumber = _mobileController.text.trim();
        if (mobileNumber.isEmpty) {
          showToast(
              message: AppLocalizations.of(context)!.pleaseEnterMobileNumber);
          return;
        }
        context.read<AuthBloc>().rMobileController.text = mobileNumber;
        context.read<AuthBloc>().add(
              VerifyUserEvent(
                mobileOrEmail: mobileNumber,
                loginByMobile: false,
                forgotPassword: false,
              ),
            );
      },
    );
  }
}
