import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:pin_code_fields/pin_code_fields.dart';
import 'package:restart_tagxi/common/app_arguments.dart';
import 'package:restart_tagxi/core/utils/custom_text.dart';
import 'package:restart_tagxi/features/auth/presentation/pages/register_page.dart';
import '../../../../core/utils/custom_appbar.dart';
import '../../../../core/utils/custom_button.dart';
import '../../../../core/utils/custom_loader.dart';
import '../../../../core/utils/custom_snack_bar.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../home/presentation/pages/home_page.dart';
import '../../../loading/application/loader_bloc.dart';
import '../../application/auth_bloc.dart';
import '../../../../core/utils/otp_autofill_helper.dart';

class OtpPage extends StatefulWidget {
  static const String routeName = '/otpPage';
  final OtpPageArguments arg;

  const OtpPage({super.key, required this.arg});

  @override
  State<OtpPage> createState() => _OtpPageState();
}

class _OtpPageState extends State<OtpPage> with SingleTickerProviderStateMixin {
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
    final size = MediaQuery.sizeOf(context);
    return BlocProvider(
      create: (context) {
        final bloc = AuthBloc()
          ..add(GetDirectionEvent())
          ..add(CountryGetEvent())
          ..add(GetCommonModuleEvent());
        _authBloc = bloc;
        return bloc;
      },
      child: BlocListener<AuthBloc, AuthState>(
        listener: (context, state) {
          if (state is AuthInitialState ||
              state is AuthDataLoadingState ||
              state is LoginLoadingState) {
            CustomLoader.loader(context);
          } else if (state is AuthDataLoadedState) {
            CustomLoader.dismiss(context);
            final authBloc = context.read<AuthBloc>();
            authBloc.isOtpVerify = true;
            authBloc.add(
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
          } else if (state is AuthDataSuccessState ||
              state is LoginFailureState ||
              state is ConfirmOrOTPVerifyFailureState ||
              state is SignInWithOTPFailureState ||
              state is VerifyFailureState) {
            CustomLoader.dismiss(context);
          } else if (state is NewUserRegisterState) {
            if (mounted) {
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
              resizeToAvoidBottomInset: true,
              appBar: CustomAppBar(
                title: AppLocalizations.of(context)!.verifyYourAccount,
                automaticallyImplyLeading: true,
                titleFontSize: 18,
                textColor: Theme.of(context).primaryColorDark,
              ),
              body: SafeArea(
                child: SingleChildScrollView(
                  physics: const BouncingScrollPhysics(),
                  child: Padding(
                    padding: EdgeInsets.all(size.width * 0.05),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Container(
                          // padding: EdgeInsets.all(size.width*0.05),
                          padding: EdgeInsets.fromLTRB(
                              size.width * 0.025,
                              size.width * 0.05,
                              size.width * 0.025,
                              size.width * 0.05),
                          width: MediaQuery.sizeOf(context).width,
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(
                                width: 1.2, color: Theme.of(context).dividerColor),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              MyText(
                                text: AppLocalizations.of(context)!.sendCode,
                                textAlign: TextAlign.center,
                                textStyle: Theme.of(context)
                                    .textTheme
                                    .bodySmall!
                                    .copyWith(
                                        color: Theme.of(context).hintColor,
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
                                        text: widget.arg.dialCode,
                                        textStyle: Theme.of(context)
                                            .textTheme
                                            .bodyMedium!
                                            .copyWith(
                                                color: Theme.of(context)
                                                    .primaryColorDark,
                                                fontSize: 18),
                                      ),
                                      MyText(
                                        text: widget.arg.mobileOrEmail,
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
                                      Navigator.pop(context);
                                    },
                                    child: MyText(
                                      text: AppLocalizations.of(context)!
                                          .changeNumber,
                                      textStyle: Theme.of(context)
                                          .textTheme
                                          .bodyMedium!
                                          .copyWith(
                                              color: Theme.of(context).primaryColor,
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
                        SizedBox(
                          height: size.width * 0.1,
                        ),
                        buildSendOtpButton(context),
                        SizedBox(
                          height: size.width * 0.1,
                        ),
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
                  ? '${AppLocalizations.of(context)!.resendOtp} 00:${context.read<AuthBloc>().timerDuration}'
                  : '${AppLocalizations.of(context)!.resendOtp} 00:00',
              textStyle: Theme.of(context).textTheme.bodyMedium!.copyWith(
                    color: context.read<AuthBloc>().timerDuration != 0
                        ? Theme.of(context).hintColor
                        : Theme.of(context).primaryColorDark,
                    // : AppColors.blackText,
                  ),
            ),
            InkWell(
              onTap: context.read<AuthBloc>().timerDuration != 0
                  ? null
                  : () {
                      _listenForOtp();
                      final authBloc = context.read<AuthBloc>();
                      authBloc.isOtpVerify = true;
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
                        color: context.read<AuthBloc>().timerDuration != 0
                            ? Theme.of(context).primaryColor.withAlpha((0.5 * 255).toInt())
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

  Widget buildSendOtpButton(BuildContext context) {
    return BlocBuilder<AuthBloc, AuthState>(
      builder: (context, state) {
        final isFailure = state is ConfirmOrOTPVerifyFailureState ||
            state is SignInWithOTPFailureState ||
            state is VerifyFailureState ||
            state is LoginFailureState;
        final isVerifying = !isFailure &&
            (state is VerifyLoadingState ||
                state is LoginLoadingState ||
                (context.watch<AuthBloc>().isLoading &&
                    state is! ConfirmOrOTPVerifySuccessState));
        return Padding(
          padding: const EdgeInsets.symmetric(horizontal: 0, vertical: 8),
          child: CustomButton(
            width: MediaQuery.sizeOf(context).width,
            buttonName: AppLocalizations.of(context)!.verifyOtp,
            isLoader: isVerifying,
            onTap: () {
              if (context.read<AuthBloc>().otpController.text.trim().isEmpty) {
                showToast(
                  isError: true,
                  message: AppLocalizations.of(context)!.enterOtp,
                  context: context,
                );
                return;
              }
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
            },
          ),
        );
      },
    );
  }
}
