// ignore_for_file: deprecated_member_use

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../../../common/app_colors.dart';
import '../../../../../../core/utils/custom_button.dart';
import '../../../../../../core/utils/custom_snack_bar.dart';
import '../../../../../../core/utils/custom_text.dart';
import '../../../../../../core/utils/custom_textfield.dart';
import '../../../../application/acc_bloc.dart';
import '../../../../../../l10n/app_localizations.dart';

class CreateCallRequestSheet extends StatefulWidget {
  final BuildContext parentContext;

  const CreateCallRequestSheet({
    super.key,
    required this.parentContext,
  });

  @override
  State<CreateCallRequestSheet> createState() => _CreateCallRequestSheetState();
}

class _CreateCallRequestSheetState extends State<CreateCallRequestSheet> {
  late TextEditingController _nameController;
  late TextEditingController _mobileController;
  late TextEditingController _noteController;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    final accBloc = widget.parentContext.read<AccBloc>();
    final userData = accBloc.userData;

    _nameController = TextEditingController(text: userData?.name ?? '');
    _mobileController = TextEditingController(text: userData?.mobile ?? '');
    _noteController = TextEditingController();
  }

  @override
  void dispose() {
    _nameController.dispose();
    _mobileController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  void _submit() {
    final mobile = _mobileController.text.trim();
    if (mobile.isEmpty) {
      showToast(message: AppLocalizations.of(context)!.validMobile);
      return;
    }

    widget.parentContext.read<AccBloc>().add(
          CreateCallRequestEvent(
            name: _nameController.text.trim(),
            mobile: mobile,
            note: _noteController.text.trim(),
          ),
        );
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    final theme = Theme.of(context);

    return BlocProvider.value(
      value: widget.parentContext.read<AccBloc>(),
      child: BlocListener<AccBloc, AccState>(
        listener: (context, state) {
          if (state is CreateCallRequestLoadingState) {
            setState(() {
              _isLoading = true;
            });
          } else if (state is CreateCallRequestSuccessState) {
            setState(() {
              _isLoading = false;
            });
            Navigator.pop(context, true);
            showToast(message: state.message);
          } else if (state is CreateCallRequestFailureState) {
            setState(() {
              _isLoading = false;
            });
            showToast(message: state.errorMessage);
          }
        },
        child: SafeArea(
          top: false,
          child: Container(
            width: size.width,
            padding: EdgeInsets.only(
              left: 20,
              right: 20,
              top: 20,
              bottom: MediaQuery.of(context).viewInsets.bottom + 20,
            ),
            decoration: BoxDecoration(
              color: theme.scaffoldBackgroundColor,
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(24),
                topRight: Radius.circular(24),
              ),
            ),
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Top drag handle
                  Center(
                    child: Container(
                      width: 40,
                      height: 4,
                      decoration: BoxDecoration(
                        color: Colors.grey.withOpacity(0.3),
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
          
                  // Title & Subtitle
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: theme.primaryColor.withOpacity(0.1),
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          Icons.call,
                          color: theme.primaryColor,
                          size: 24,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            MyText(
                              text: AppLocalizations.of(context)!.weWillCallYou,
                              textStyle: theme.textTheme.titleMedium?.copyWith(
                                fontWeight: FontWeight.bold,
                                fontSize: 18,
                              ),
                            ),
                            const SizedBox(height: 2),
                            MyText(
                              text: AppLocalizations.of(context)!.enterDetailsCallback,
                              textStyle: TextStyle(
                                fontSize: 12,
                                color: theme.hintColor,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),
          
                  // Name field
                  MyText(
                    text: AppLocalizations.of(context)!.fullName,
                    textStyle: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: theme.primaryColorDark,
                    ),
                  ),
                  const SizedBox(height: 6),
                  CustomTextField(
                    controller: _nameController,
                    hintText: AppLocalizations.of(context)!.enterYourName,
                    maxLine: 1,
                    borderRadius: 10,
                  ),
                  const SizedBox(height: 16),
          
                  // Mobile number field
                  Row(
                    children: [
                      MyText(
                        text: AppLocalizations.of(context)!.phoneNumber,
                        textStyle: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: theme.primaryColorDark,
                        ),
                      ),
                      const Text(
                        ' *',
                        style: TextStyle(
                          color: AppColors.red,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  CustomTextField(
                    controller: _mobileController,
                    hintText: AppLocalizations.of(context)!.enterMobileNumber,
                    keyboardType: TextInputType.phone,
                    maxLine: 1,
                    borderRadius: 10,
                  ),
                  const SizedBox(height: 16),
          
                  // Note field (optional)
                  Row(
                    children: [
                      MyText(
                        text: 'Reason / Note',
                        textStyle: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: theme.primaryColorDark,
                        ),
                      ),
                      MyText(
                        text: ' (Optional)',
                        textStyle: TextStyle(
                          fontSize: 12,
                          color: theme.hintColor,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  CustomTextField(
                    controller: _noteController,
                    hintText: AppLocalizations.of(context)!.tellUsWhyCallOptional,
                    maxLine: 3,
                    maxLength: 1000,
                    borderRadius: 10,
                  ),
                  const SizedBox(height: 20),
          
                  // Submit Button
                  CustomButton(
                    buttonName: AppLocalizations.of(context)!.submit,
                    width: size.width,
                    isLoader: _isLoading,
                    onTap: _submit,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
