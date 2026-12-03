import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:restart_tagxi/common/app_arguments.dart';
import 'package:restart_tagxi/core/utils/custom_snack_bar.dart';
import 'package:restart_tagxi/features/auth/presentation/pages/login_page.dart';
import 'package:restart_tagxi/features/auth/presentation/pages/otp_page.dart';
import '../../../../core/utils/custom_button.dart';
import '../../../../core/utils/custom_loader.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../account/presentation/pages/settings/page/terms_privacy_policy_view_page.dart';
import '../../application/auth_bloc.dart';
import '../widgets/select_country_widget.dart';

import 'package:google_fonts/google_fonts.dart';

class SignupMobilePage extends StatelessWidget {
  static const String routeName = '/SignupMobilePage';
  final SignupMobilePageArguments arg;

  const SignupMobilePage({super.key, required this.arg});

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.sizeOf(context);
    return BlocProvider(
      create: (context) => AuthBloc()
        ..add(GetDirectionEvent())
        ..add(CountryGetEvent())
        ..add(GetCommonModuleEvent()),
      child: BlocListener<AuthBloc, AuthState>(
        listener: (context, state) {
          if (state is AuthInitialState) {
            CustomLoader.loader(context);
          } else if (state is AuthDataLoadingState) {
            CustomLoader.loader(context);
          } else if (state is AuthDataLoadedState) {
            CustomLoader.dismiss(context);
          } else if (state is AuthDataSuccessState) {
            CustomLoader.dismiss(context);
          } else if (state is LoginLoadingState) {
            CustomLoader.loader(context);
          } else if (state is LoginFailureState) {
            CustomLoader.dismiss(context);
          } else if (state is VerifySuccessState ||
              state is UserNotExistState) {
            final authBloc = context.read<AuthBloc>();
            final mobileOrEmail = authBloc.selectLoginMethods
                ? authBloc.rEmailController.text.trim()
                : authBloc.rMobileController.text.trim();
            if (mobileOrEmail.isNotEmpty) {
              Navigator.pushNamed(context, OtpPage.routeName,
                  arguments: OtpPageArguments(
                      mobileOrEmail: mobileOrEmail,
                      dialCode: authBloc.dialCode,
                      countryCode: context.read<AuthBloc>().countryCode,
                      countryFlag: context.read<AuthBloc>().flagImage,
                      isLoginByEmail: authBloc.selectLoginMethods,
                      isOtpVerify: true,
                      userExist: context.read<AuthBloc>().userExist,
                      isDemoLogin: true,
                      countryList: context.read<AuthBloc>().countries,
                      isRefferalEarnings:
                          context.read<AuthBloc>().isRefferalEarnings));
            } else {
              showToast(
                  message:
                      AppLocalizations.of(context)!.pleaseEnterMobileNumber);
            }
          }
        },
        child: BlocBuilder<AuthBloc, AuthState>(
          builder: (context, state) {
            return Scaffold(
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
                  AppLocalizations.of(context)!.verifyPhone,
                  style: GoogleFonts.inter(
                    color: Theme.of(context).primaryColorDark,
                    fontSize: 18,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                centerTitle: true,
              ),
              body: SafeArea(
                child: SingleChildScrollView(
                  physics: const BouncingScrollPhysics(),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 24),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        SizedBox(height: size.height * 0.15),
                        Text(
                          "Verify your mobile number",
                          textAlign: TextAlign.center,
                          style: GoogleFonts.inter(
                            fontSize: 22,
                            fontWeight: FontWeight.bold,
                            color: Theme.of(context).primaryColorDark,
                          ),
                        ),
                        const SizedBox(height: 12),
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 16),
                          child: Text(
                            AppLocalizations.of(context)!.confirmOtpNumber,
                            textAlign: TextAlign.center,
                            style: GoogleFonts.inter(
                              fontSize: 14,
                              color: Theme.of(context).hintColor,
                              height: 1.5,
                            ),
                          ),
                        ),
                        const SizedBox(height: 40),
                        buildMobileField(context, size),
                        const SizedBox(height: 24),
                        RichText(
                          textAlign: TextAlign.center,
                          text: TextSpan(
                            text: "${AppLocalizations.of(context)!.byContinuing} ",
                            style: GoogleFonts.inter(
                              fontSize: 12,
                              color: Theme.of(context).hintColor,
                            ),
                            children: [
                              WidgetSpan(
                                alignment: PlaceholderAlignment.baseline,
                                baseline: TextBaseline.alphabetic,
                                child: InkWell(
                                  onTap: () {
                                    Navigator.pushNamed(context,
                                        TermsPrivacyPolicyViewPage.routeName,
                                        arguments:
                                            TermsAndPrivacyPolicyArguments(
                                                isPrivacyPolicy: false));
                                  },
                                  child: Text(
                                    AppLocalizations.of(context)!.terms,
                                    style: GoogleFonts.inter(
                                      fontSize: 12,
                                      color: Theme.of(context).primaryColorDark,
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                ),
                              ),
                              TextSpan(text: " ${AppLocalizations.of(context)!.and} "),
                              WidgetSpan(
                                alignment: PlaceholderAlignment.baseline,
                                baseline: TextBaseline.alphabetic,
                                child: InkWell(
                                  onTap: () {
                                    Navigator.pushNamed(context,
                                        TermsPrivacyPolicyViewPage.routeName,
                                        arguments:
                                            TermsAndPrivacyPolicyArguments(
                                                isPrivacyPolicy: true));
                                  },
                                  child: Text(
                                    AppLocalizations.of(context)!.privacyPolicy,
                                    style: GoogleFonts.inter(
                                      fontSize: 12,
                                      color: Theme.of(context).primaryColorDark,
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 40),
                        buildSendOtpButton(context),
                        SizedBox(
                            height: size.height *
                                0.2), // Spacer to push bottom text down
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              '${AppLocalizations.of(context)!.alreadyHaveAccount} ',
                              style: GoogleFonts.inter(
                                fontSize: 14,
                                color: Theme.of(context).hintColor,
                              ),
                            ),
                            InkWell(
                              onTap: () {
                                Navigator.pushNamedAndRemoveUntil(
                                  context,
                                  LoginPage.routeName,
                                  (route) => false,
                                );
                              },
                              child: Text(
                                AppLocalizations.of(context)!.signIn,
                                style: GoogleFonts.inter(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w600,
                                  color: Theme.of(context).primaryColor,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 20),
                      ],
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

  Widget buildMobileField(BuildContext context, Size size) {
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
                      cont: context);
                },
              );
            },
            child: Row(
              children: [
                if (context.read<AuthBloc>().flagImage.isNotEmpty)
                  ClipRRect(
                    borderRadius: BorderRadius.circular(2),
                    child: Image.network(
                      context.read<AuthBloc>().flagImage,
                      height: 20,
                      width: 28,
                      fit: BoxFit.cover,
                    ),
                  ),
                const SizedBox(width: 8),
                Text(
                  context.read<AuthBloc>().dialCode,
                  style: GoogleFonts.inter(
                    fontSize: 16,
                    color: Theme.of(context).primaryColorDark,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(width: 8),
              ],
            ),
          ),
          Container(
            height: 24,
            width: 1,
            color: Theme.of(context).dividerColor,
            margin: const EdgeInsets.only(right: 12),
          ),
          Expanded(
            child: TextField(
              controller: context.read<AuthBloc>().rMobileController,
              focusNode: context.read<AuthBloc>().mobileFocusNode,
              keyboardType: TextInputType.number,
              style: GoogleFonts.inter(
                fontSize: 16,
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
                hintText: "9XXXXXXXXX", // Or empty or localization
                hintStyle: GoogleFonts.inter(color: Theme.of(context).hintColor),
                contentPadding: const EdgeInsets.symmetric(vertical: 14),
                suffixIcon: InkWell(
                  onTap: () {
                    context.read<AuthBloc>().rMobileController.clear();
                  },
                  child: Icon(
                    Icons.cancel_outlined,
                    color: Theme.of(context).hintColor,
                    size: 20,
                  ),
                ),
              ),
              onChanged: (value) {
                // Trigger validation or state update if needed
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget buildSendOtpButton(BuildContext context) {
    return BlocBuilder<AuthBloc, AuthState>(
      builder: (context, state) {
        return CustomButton(
          width: double.infinity,
          buttonName: AppLocalizations.of(context)!.sendOtp,
          buttonColor: Theme.of(context).primaryColor,
          isLoader: context.read<AuthBloc>().isLoading,
          onTap: () {
            final mobileNumber =
                context.read<AuthBloc>().rMobileController.text.trim();
            final email = context.read<AuthBloc>().rEmailController.text;
            context.read<AuthBloc>();
            context.read<AuthBloc>().add(VerifyUserEvent(
                mobileOrEmail: (context.read<AuthBloc>().selectLoginMethods)
                    ? email
                    : mobileNumber,
                loginByMobile: (context.read<AuthBloc>().selectLoginMethods)
                    ? true
                    : false,
                forgotPassword: false));
          },
        );
      },
    );
  }
}
