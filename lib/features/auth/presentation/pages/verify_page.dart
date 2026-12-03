import 'dart:async';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:pin_code_fields/pin_code_fields.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../../common/common.dart';
import '../../../../core/utils/custom_button.dart';
import '../../../../core/utils/custom_loader.dart';
import '../../../../core/utils/custom_textfield.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../home/presentation/pages/home_page.dart';
import '../../../loading/application/loader_bloc.dart';
import '../../application/auth_bloc.dart';
import 'forgot_password_page.dart';
import 'register_page.dart';
import '../../../../core/utils/otp_autofill_helper.dart';

class VerifyPage extends StatefulWidget {
  static const String routeName = '/verifyPage';
  final VerifyArguments arg;
  const VerifyPage({super.key, required this.arg});

  @override
  State<VerifyPage> createState() => _VerifyPageState();
}

class _VerifyPageState extends State<VerifyPage>
    with SingleTickerProviderStateMixin {
  final OtpAutoFillHelper _otpAutoFillHelper = OtpAutoFillHelper();
  AuthBloc? _authBloc;
  Timer? timer;
  Future<void> timerCount(BuildContext cont,
      {required int duration, bool? isCloseTimer}) async {
    int count = duration;

    if (isCloseTimer == null) {
      timer = Timer.periodic(const Duration(seconds: 1), (t) {
        count--;
        if (count <= 0) {
          timer?.cancel();
        }
        cont.read<AuthBloc>().add(VerifyTimerEvent(duration: count));
      });
    }

    if (isCloseTimer != null && isCloseTimer) {
      timer?.cancel();
      cont.read<AuthBloc>().add(VerifyTimerEvent(duration: 0));
    }
  }

  @override
  void initState() {
    super.initState();
    _listenForOtp();
  }

  void _listenForOtp() {
    _otpAutoFillHelper.listenForCode(onCodeReceived: (code) {
      if (mounted && _authBloc != null) {
        _authBloc!.otpController.text = code;
        _authBloc!.add(OTPOnChangeEvent());
      }
    });
  }

  @override
  void dispose() {
    _otpAutoFillHelper.unregisterListener();
    if (timer != null) {
      timer?.cancel();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) {
        final bloc = AuthBloc()
          ..add(GetDirectionEvent())
          ..add(GetCommonModuleEvent());
        _authBloc = bloc;
        return bloc;
      },
      child: BlocListener<AuthBloc, AuthState>(
        listener: (context, state) {
          if (state is AuthInitialState) {
            CustomLoader.loader(context);
          } else if (state is AuthDataLoadingState) {
            CustomLoader.loader(context);
          } else if (state is AuthDataSuccessState) {
            CustomLoader.dismiss(context);
            if (!widget.arg.userExist && widget.arg.isOtpVerify) {
              context.read<AuthBloc>().add(
                    SignInWithOTPEvent(
                      isOtpVerify: widget.arg.isOtpVerify,
                      isForgotPassword: false,
                      mobileOrEmail: widget.arg.mobileOrEmail,
                      dialCode: widget.arg.dialCode,
                      isLoginByEmail: widget.arg.isLoginByEmail,
                      context: context,
                    ),
                  );
              timerCount(context, duration: 60);
            }
          } else if (state is ForgotPasswordOTPSendState) {
            Navigator.pushNamed(
              context,
              ForgotPasswordPage.routeName,
              arguments: ForgotPasswordPageArguments(
                isLoginByEmail: widget.arg.isLoginByEmail,
                contryCode: widget.arg.dialCode,
                countryFlag: widget.arg.countryFlag,
                emailOrMobile: widget.arg.mobileOrEmail,
              ),
            );
          } else if (state is NewUserRegisterState) {
            Navigator.pushNamed(context, RegisterPage.routeName,
                arguments: RegisterPageArguments(
                  isLoginByEmail: widget.arg.isLoginByEmail,
                  dialCode: widget.arg.dialCode,
                  contryCode: widget.arg.countryCode,
                  countryFlag: widget.arg.countryFlag,
                  emailOrMobile: widget.arg.mobileOrEmail,
                  countryList: widget.arg.countryList,
                  isRefferalEarnings: widget.arg.isRefferalEarnings,
                ));
          } else if (state is LoginSuccessState ||
              state is ConfirmMobileOrEmailState) {
            context.read<LoaderBloc>().add(UpdateUserLocationEvent());
            Navigator.pushNamedAndRemoveUntil(
                context, HomePage.routeName, (route) => false);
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
                      icon: Icon(Icons.arrow_back_ios,
                          color: Theme.of(context).primaryColorDark),
                      onPressed: () => Navigator.pop(context),
                    ),
                  ),
                  body: SafeArea(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 24),
                      child: SingleChildScrollView(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const SizedBox(height: 20),
                            Text(
                              context.read<AuthBloc>().isOtpVerify
                                  ? "Verify your number"
                                  : "Enter Password",
                              style: GoogleFonts.inter(
                                fontSize: 24,
                                fontWeight: FontWeight.bold,
                                color: Theme.of(context).primaryColorDark,
                              ),
                            ),
                            const SizedBox(height: 8),
                            context.read<AuthBloc>().isOtpVerify
                                ? Text(
                                    widget.arg.isLoginByEmail
                                        ? AppLocalizations.of(context)!
                                            .otpSendContent
                                        : "${AppLocalizations.of(context)!.testOtp.replaceAll('***', '')} ${widget.arg.mobileOrEmail}",
                                    style: GoogleFonts.inter(
                                        fontSize: 14,
                                        color: Theme.of(context).hintColor,
                                        height: 1.5),
                                  )
                                : Text(
                                    AppLocalizations.of(context)!
                                        .passwordContent,
                                    style: GoogleFonts.inter(
                                        fontSize: 14,
                                        color: Theme.of(context).hintColor,
                                        height: 1.5),
                                  ),
                            const SizedBox(height: 30),

                            // Phone/Email Display Row
                            Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 16, vertical: 12),
                              decoration: BoxDecoration(
                                  color: Theme.of(context).cardColor,
                                  borderRadius: BorderRadius.circular(12),
                                  border:
                                      Border.all(color: Theme.of(context).dividerColor)),
                              child: Row(
                                children: [
                                  if (!widget.arg.isLoginByEmail) ...[
                                    Container(
                                      height: 24,
                                      width: 32,
                                      clipBehavior: Clip.antiAlias,
                                      decoration: BoxDecoration(
                                          borderRadius:
                                              BorderRadius.circular(4)),
                                      child: CachedNetworkImage(
                                        imageUrl: widget.arg.countryFlag,
                                        fit: BoxFit.cover,
                                        placeholder: (context, url) =>
                                            const Loader(),
                                        errorWidget: (context, url, error) =>
                                            const Icon(Icons.error, size: 16),
                                      ),
                                    ),
                                    const SizedBox(width: 12),
                                  ],
                                  Text(
                                    widget.arg.mobileOrEmail,
                                    style: GoogleFonts.inter(
                                        fontSize: 16,
                                        fontWeight: FontWeight.w600,
                                        color: Theme.of(context).primaryColorDark),
                                  ),
                                  const Spacer(),
                                  InkWell(
                                    onTap: () {
                                      Navigator.pop(context);
                                    },
                                    child: Text(
                                      AppLocalizations.of(context)!.change,
                                      style: GoogleFonts.inter(
                                          fontSize: 14,
                                          fontWeight: FontWeight.w600,
                                          color:
                                              Theme.of(context).primaryColor),
                                    ),
                                  )
                                ],
                              ),
                            ),

                            const SizedBox(height: 40),
                            if (widget.arg.userExist &&
                                !context.read<AuthBloc>().isOtpVerify)
                              passwordField(context),
                            if (!widget.arg.userExist ||
                                context.read<AuthBloc>().isOtpVerify)
                              buildPinField(context),
                            const SizedBox(height: 40),
                            buildLoginButton(context),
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

  Widget passwordField(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              AppLocalizations.of(context)!.password,
              style: GoogleFonts.inter(
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                  color: Theme.of(context).primaryColorDark),
            ),
            InkWell(
              onTap: () {
                context.read<AuthBloc>().isOtpVerify = true;
                context.read<AuthBloc>().add(SignInWithOTPEvent(
                      isOtpVerify: true,
                      isForgotPassword: false,
                      dialCode: widget.arg.dialCode,
                      mobileOrEmail: widget.arg.mobileOrEmail,
                      isLoginByEmail: widget.arg.isLoginByEmail,
                      context: context,
                    ));

                timerCount(context, duration: 60);
              },
              child: Text(
                AppLocalizations.of(context)!.signInUsingOtp,
                style: GoogleFonts.inter(
                    color: Theme.of(context).primaryColor,
                    fontWeight: FontWeight.w600,
                    fontSize: 14),
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        Container(
          decoration: BoxDecoration(
              color: Theme.of(context).cardColor,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: Theme.of(context).dividerColor),
              boxShadow: [
                BoxShadow(
                    color: Theme.of(context).shadowColor.withAlpha((0.05 * 255).toInt()),
                    offset: const Offset(0, 2),
                    blurRadius: 4)
              ]),
          padding: const EdgeInsets.symmetric(vertical: 4),
          child: CustomTextField(
            controller: context.read<AuthBloc>().passwordController,
            filled: true,
            fillColor: Colors.transparent,
            enabledBorder: InputBorder.none,
            focusedBorder: InputBorder.none,
            obscureText: !context.read<AuthBloc>().showPassword,
            hintText: AppLocalizations.of(context)!.enterYourPassword,
            hintTextStyle: GoogleFonts.inter(color: Theme.of(context).hintColor),
            suffixIcon: InkWell(
              onTap: () {
                context.read<AuthBloc>().add(ShowPasswordIconEvent(
                    showPassword: context.read<AuthBloc>().showPassword));
              },
              child: !context.read<AuthBloc>().showPassword
                  ? Icon(Icons.visibility_off_outlined,
                      color: Theme.of(context).hintColor)
                  : Icon(Icons.visibility_outlined, color: Theme.of(context).hintColor),
            ),
          ),
        ),
        const SizedBox(height: 16),
        Align(
          alignment: Alignment.centerRight,
          child: InkWell(
            onTap: () {
              context.read<AuthBloc>().add(
                    SignInWithOTPEvent(
                      isOtpVerify: true,
                      isForgotPassword: true,
                      mobileOrEmail: widget.arg.mobileOrEmail,
                      dialCode: widget.arg.dialCode,
                      isLoginByEmail: widget.arg.isLoginByEmail,
                      context: context,
                    ),
                  );
            },
            child: Text(
              '${AppLocalizations.of(context)!.forgetPassword} ?',
              style: GoogleFonts.inter(
                  color: Theme.of(context).hintColor,
                  fontSize: 14,
                  fontWeight: FontWeight.w500),
            ),
          ),
        ),
      ],
    );
  }

  Widget buildPinField(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              AppLocalizations.of(context)!.enterOtp,
              style: GoogleFonts.inter(
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                  color: Theme.of(context).primaryColorDark),
            ),
            if (widget.arg.userExist &&
                context.read<AuthBloc>().timerDuration == 0)
              InkWell(
                onTap: () {
                  context.read<AuthBloc>().isOtpVerify = false;
                  timerCount(context, duration: 0, isCloseTimer: true);
                },
                child: Text(
                  AppLocalizations.of(context)!.signInUsingPass,
                  style: GoogleFonts.inter(
                      color: Theme.of(context).primaryColor,
                      fontWeight: FontWeight.w600,
                      fontSize: 14),
                ),
              ),
          ],
        ),
        const SizedBox(height: 16),
        AutofillGroup(
          child: PinCodeTextField(
            appContext: context,
            controller: context.read<AuthBloc>().otpController,
            textStyle:
                GoogleFonts.inter(fontSize: 20, fontWeight: FontWeight.bold, color: Theme.of(context).primaryColorDark),
            length: 6,
            obscureText: false,
            autoFocus: true,
            blinkWhenObscuring: false,
            animationType: AnimationType.fade,
            pinTheme: PinTheme(
              shape: PinCodeFieldShape.box,
              borderRadius: BorderRadius.circular(12),
              fieldHeight: 50,
              fieldWidth: 45,
              activeFillColor: Theme.of(context).cardColor,
              inactiveFillColor: Theme.of(context).cardColor,
              selectedFillColor: Theme.of(context).cardColor,
              errorBorderColor: Colors.redAccent,
              inactiveColor: Theme.of(context).dividerColor,
              activeColor: Theme.of(context).primaryColor,
              selectedColor: Theme.of(context).primaryColor,
              selectedBorderWidth: 1.5,
              inactiveBorderWidth: 1,
              activeBorderWidth: 1.5,
            ),
            cursorColor: Theme.of(context).primaryColor,
            animationDuration: const Duration(milliseconds: 300),
            enableActiveFill: true,
            enablePinAutofill: true,
            autoDisposeControllers: false,
            keyboardType: TextInputType.number,
            boxShadows: [
              BoxShadow(
                offset: const Offset(0, 1),
                color: Theme.of(context).shadowColor.withAlpha((0.05 * 255).toInt()),
                blurRadius: 5,
              )
            ],
            beforeTextPaste: (text) => true,
            onChanged: (_) => context.read<AuthBloc>().add(OTPOnChangeEvent()),
            inputFormatters: [
              FilteringTextInputFormatter.digitsOnly,
            ],
          ),
        ),
        const SizedBox(height: 16),
        Center(
          child: InkWell(
              onTap: context.read<AuthBloc>().timerDuration != 0
                  ? null
                  : () {
                      context.read<AuthBloc>().add(
                            SignInWithOTPEvent(
                              isOtpVerify: true,
                              isForgotPassword: false,
                              dialCode: widget.arg.dialCode,
                              mobileOrEmail: widget.arg.mobileOrEmail,
                              isLoginByEmail: widget.arg.isLoginByEmail,
                              context: context,
                            ),
                          );
                      timerCount(context, duration: 60);
                    },
              child: RichText(
                text: TextSpan(children: [
                  TextSpan(
                      text: context.read<AuthBloc>().timerDuration != 0
                          ? "Resend OTP in "
                          : "Didn't receive the OTP? ",
                      style:
                          GoogleFonts.inter(color: Theme.of(context).hintColor, fontSize: 14)),
                  TextSpan(
                      text: context.read<AuthBloc>().timerDuration != 0
                          ? "00:${context.read<AuthBloc>().timerDuration.toString().padLeft(2, '0')}"
                          : "Resend",
                      style: GoogleFonts.inter(
                          color: context.read<AuthBloc>().timerDuration != 0
                              ? Theme.of(context).primaryColorDark
                              : Theme.of(context).primaryColor,
                          fontSize: 14,
                          fontWeight: FontWeight.bold))
                ]),
              )),
        ),
      ],
    );
  }

  Widget buildLoginButton(BuildContext context) {
    return BlocBuilder<AuthBloc, AuthState>(
      builder: (context, state) {
        return CustomButton(
          buttonName: (!widget.arg.userExist)
              ? AppLocalizations.of(context)!.confirm
              : AppLocalizations.of(context)!.login,
          isLoader: context.read<AuthBloc>().isLoading,
          onTap: () {
            if (widget.arg.isOtpVerify ||
                context.read<AuthBloc>().isOtpVerify) {
              // OTPverify
              context.read<AuthBloc>().add(
                    ConfirmOrVerifyOTPEvent(
                      isUserExist: widget.arg.userExist,
                      isLoginByEmail: widget.arg.isLoginByEmail,
                      isOtpVerify: context.read<AuthBloc>().isOtpVerify,
                      isForgotPasswordVerify: false,
                      mobileOrEmail: widget.arg.mobileOrEmail,
                      otp: context.read<AuthBloc>().otpController.text,
                      password:
                          context.read<AuthBloc>().passwordController.text,
                      firebaseVerificationId:
                          context.read<AuthBloc>().firebaseVerificationId,
                      context: context,
                    ),
                  );
            } else {
              // PasswordLogin
              context.read<AuthBloc>().add(LoginUserEvent(
                    emailOrMobile: widget.arg.mobileOrEmail,
                    otp: context.read<AuthBloc>().otpController.text,
                    password: context.read<AuthBloc>().passwordController.text,
                    isOtpLogin: context.read<AuthBloc>().isOtpVerify,
                    isLoginByEmail: widget.arg.isLoginByEmail,
                    context: context,
                  ));
            }
          },
        );
      },
    );
  }
}
