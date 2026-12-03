// ignore_for_file: deprecated_member_use

import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:pin_code_fields/pin_code_fields.dart';
import 'package:restart_tagxi/features/auth/presentation/pages/login_page.dart';

import '../../../../common/common.dart';
import '../../../../core/utils/custom_appbar.dart';
import '../../../../core/utils/custom_button.dart';
import '../../../../core/utils/custom_loader.dart';
import '../../../../core/utils/custom_text.dart';
import '../../../../l10n/app_localizations.dart';
import '../../application/auth_bloc.dart';
import 'update_password_page.dart';
import '../../../../core/utils/otp_autofill_helper.dart';

class ForgotPasswordPage extends StatefulWidget {
  static const String routeName = '/forgotPasswordPage';
  final ForgotPasswordPageArguments arg;
  const ForgotPasswordPage({super.key, required this.arg});

  @override
  State<ForgotPasswordPage> createState() => _ForgotPasswordPageState();
}

class _ForgotPasswordPageState extends State<ForgotPasswordPage>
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
    final size = MediaQuery.of(context).size;
    return BlocProvider(
      create: (context) {
        final bloc = AuthBloc()..add(GetDirectionEvent());
        _authBloc = bloc;
        return bloc;
      },
      child: BlocListener<AuthBloc, AuthState>(
        listener: (context, state) {
          if (state is AuthInitialState) {
            CustomLoader.loader(context);
          }
          if (state is AuthDataLoadingState) {
            CustomLoader.loader(context);
          }
          if (state is AuthDataLoadedState) {
            final authBloc = context.read<AuthBloc>();
            final mobileOrEmail = authBloc.selectLoginMethods
                ? authBloc.rEmailController.text.trim()
                : authBloc.rMobileController.text.trim();
            CustomLoader.dismiss(context);
            authBloc.isOtpVerify = true;
            authBloc.add(
              SignInWithOTPEvent(
                isOtpVerify: true,
                isForgotPassword: true,
                dialCode: authBloc.dialCode,
                mobileOrEmail: mobileOrEmail,
                isLoginByEmail: authBloc.selectLoginMethods,
                context: context,
              ),
            );
            timerCount(context, duration: 60);
          }
          if (state is AuthDataSuccessState) {
            CustomLoader.dismiss(context);
          }
          if (state is ForgotPasswordOTPVerifyState) {
            Navigator.pushNamed(context, UpdatePasswordPage.routeName,
                arguments: UpdatePasswordPageArguments(
                    isLoginByEmail: widget.arg.isLoginByEmail,
                    emailOrMobile: widget.arg.emailOrMobile));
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
                  appBar: CustomAppBar(
                    title: AppLocalizations.of(context)!.forgetPassword,
                    automaticallyImplyLeading: true,
                    titleFontSize: 18,
                    textColor: Theme.of(context).primaryColorDark,
                  ),
                  body: SafeArea(
                    child: SingleChildScrollView(
                      child: Padding(
                        padding: const EdgeInsets.all(20),
                        child: Form(
                          key: context.read<AuthBloc>().formKey,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Container(
                                padding: EdgeInsets.fromLTRB(
                                    size.width * 0.025,
                                    size.width * 0.05,
                                    size.width * 0.025,
                                    size.width * 0.05),
                                width: MediaQuery.sizeOf(context).width,
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(10),
                                  border: Border.all(
                                      width: 1.2,
                                      color: Theme.of(context).dividerColor),
                                ),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    MyText(
                                      text: AppLocalizations.of(context)!
                                          .sendCode,
                                      textAlign: TextAlign.center,
                                      textStyle: Theme.of(context)
                                          .textTheme
                                          .bodySmall!
                                          .copyWith(
                                              color:
                                                  Theme.of(context).hintColor,
                                              fontSize: 14),
                                    ),
                                    SizedBox(
                                      height: size.width * 0.05,
                                    ),
                                    Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.spaceBetween,
                                      children: [
                                        Row(
                                          children: [
                                            MyText(
                                              text: widget.arg.contryCode,
                                              textStyle: Theme.of(context)
                                                  .textTheme
                                                  .bodyMedium!
                                                  .copyWith(
                                                      color: Theme.of(context)
                                                          .primaryColorDark,
                                                      fontSize: 18),
                                            ),
                                            MyText(
                                              text: widget.arg.emailOrMobile,
                                              textStyle: Theme.of(context)
                                                  .textTheme
                                                  .bodyMedium!
                                                  .copyWith(
                                                      color: Theme.of(context)
                                                          .primaryColorDark,
                                                      fontSize: 18),
                                            ),
                                          ],
                                        ),
                                        InkWell(
                                          onTap: () {
                                            Navigator.pushNamedAndRemoveUntil(
                                                context,
                                                LoginPage.routeName,
                                                (route) => false);
                                          },
                                          child: MyText(
                                            text: AppLocalizations.of(context)!
                                                .changeNumber,
                                            textStyle: Theme.of(context)
                                                .textTheme
                                                .bodyMedium!
                                                .copyWith(
                                                    color:
                                                       Theme.of(context).primaryColor,
                                                    fontSize: 12),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                              SizedBox(height: size.width * 0.1),
                              Container(
                                  padding: EdgeInsets.all(size.width * 0.025),
                                  decoration: BoxDecoration(
                                      borderRadius: BorderRadius.circular(10),
                                      color: Theme.of(context).cardColor),
                                  child: buildPinField(context)),
                              SizedBox(height: size.width * 0.02),
                              SizedBox(height: size.width * 0.1),
                              buildButton(context),
                              SizedBox(height: size.width * 0.3),
                            ],
                          ),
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

  Widget buildButton(BuildContext context) {
    return Center(
      child: CustomButton(
        buttonName: AppLocalizations.of(context)!.confirm,
        width: MediaQuery.sizeOf(context).width,
        isLoader: context.read<AuthBloc>().isLoading,
        onTap: () {
          context.read<AuthBloc>().add(
                ConfirmOrVerifyOTPEvent(
                  isUserExist: true,
                  isLoginByEmail: widget.arg.isLoginByEmail,
                  isOtpVerify: true,
                  isForgotPasswordVerify: true,
                  mobileOrEmail: widget.arg.emailOrMobile,
                  otp: context.read<AuthBloc>().otpController.text,
                  password: '',
                  firebaseVerificationId:
                      context.read<AuthBloc>().firebaseVerificationId,
                  context: context,
                ),
              );
        },
      ),
    );
  }

  Widget buildPinField(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        MyText(
          text: AppLocalizations.of(context)!.enterOtp,
          textStyle: Theme.of(context).textTheme.bodyMedium!.copyWith(
                fontSize: 16,
                color: Theme.of(context).primaryColorDark,
              ),
        ),
        const SizedBox(height: 10),
        AutofillGroup(
          child: PinCodeTextField(
            appContext: context,
            controller: context.read<AuthBloc>().otpController,
            textStyle: Theme.of(context).textTheme.bodyLarge,
            length: 6,
            obscureText: false,
            blinkWhenObscuring: false,
            autoFocus: true,
            animationType: AnimationType.fade,
            pinTheme: PinTheme(
              shape: PinCodeFieldShape.box,
              borderRadius: BorderRadius.circular(12),
              fieldHeight: 45,
              fieldWidth: 45,
              activeFillColor: Theme.of(context).cardColor,
              inactiveFillColor: Theme.of(context).cardColor,
              inactiveColor: Theme.of(context).dividerColor,
              selectedFillColor: Theme.of(context).cardColor,
              selectedColor: Theme.of(context).primaryColor,
              selectedBorderWidth: 1,
              inactiveBorderWidth: 1,
              activeBorderWidth: 1,
              activeColor: Theme.of(context).dividerColor,
            ),
            cursorColor: Theme.of(context).dividerColor,
            animationDuration: const Duration(milliseconds: 300),
            enableActiveFill: true,
            enablePinAutofill: true,
            autoDisposeControllers: false,
            keyboardType: TextInputType.number,
            boxShadows: [
              BoxShadow(
                offset: const Offset(0, 1),
                color: Theme.of(context).shadowColor.withAlpha((0.05 * 255).toInt()),
                blurRadius: 10,
              )
            ],
            beforeTextPaste: (text) => true,
            onChanged: (_) => context.read<AuthBloc>().add(OTPOnChangeEvent()),
            inputFormatters: [
              FilteringTextInputFormatter.digitsOnly,
            ],
          ),
        ),
        const SizedBox(height: 10),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            MyText(
              text: context.read<AuthBloc>().timerDuration != 0
                  ? '${AppLocalizations.of(context)!.resendOtp}  00:${context.read<AuthBloc>().timerDuration}'
                  : '${AppLocalizations.of(context)!.resendOtp} 00:00',
              textStyle: Theme.of(context).textTheme.bodyMedium!.copyWith(
                    color: context.read<AuthBloc>().timerDuration != 0
                        ? Theme.of(context).hintColor
                        : Theme.of(context).primaryColorDark,
                  ),
            ),
            InkWell(
              onTap: context.read<AuthBloc>().timerDuration != 0
                  ? null
                  : () {
                      _listenForOtp();
                      context.read<AuthBloc>().add(
                            SignInWithOTPEvent(
                              isOtpVerify: true,
                              isForgotPassword: true,
                              dialCode: widget.arg.contryCode,
                              mobileOrEmail: widget.arg.emailOrMobile,
                              isLoginByEmail: widget.arg.isLoginByEmail,
                              context: context,
                            ),
                          );
                      timerCount(context, duration: 60);
                    },
              child: Container(
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(6),
                    color: Theme.of(context).cardColor,
                    border:
                        Border.all(width: 1.1, color: context.read<AuthBloc>().timerDuration != 0
                            ? Theme.of(context).primaryColor.withAlpha((0.5 * 255).toInt())
                            : Theme.of(context).primaryColor)),
                child: MyText(
                  text: AppLocalizations.of(context)!.resendOtp,
                  textStyle: Theme.of(context).textTheme.bodyMedium!.copyWith(
                        fontSize: 14,
                        color: context.read<AuthBloc>().timerDuration != 0
                            ? Theme.of(context).primaryColor.withOpacity(0.5)
                            : Theme.of(context).primaryColor,
                      ),
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }
}
