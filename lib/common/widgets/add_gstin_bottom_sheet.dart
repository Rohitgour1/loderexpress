import 'package:flutter/material.dart';
import '../../common/common.dart';
import '../../core/utils/custom_button.dart';
import '../../core/utils/custom_text.dart';
import '../../core/utils/custom_snack_bar.dart';
import '../../l10n/app_localizations.dart';
import '../../features/bookingpage/application/booking_bloc.dart';
import '../../features/bookingpage/application/usecases/booking_usecase.dart';
import '../../di/locator.dart';

class AddGSTINBottomSheet extends StatefulWidget {
  final BookingBloc? bookingBloc;
  final BookingPageArguments? arg;
  final String? initialGstin;
  final String? initialFirmName;
  final bool? initialIsVerified;
  final Function(String gstin, String firmName)? onConfirm;
  final VoidCallback? onDelete;

  const AddGSTINBottomSheet({
    super.key,
    this.bookingBloc,
    this.arg,
    this.initialGstin,
    this.initialFirmName,
    this.initialIsVerified,
    this.onConfirm,
    this.onDelete,
  });

  @override
  State<AddGSTINBottomSheet> createState() => _AddGSTINBottomSheetState();
}

class _AddGSTINBottomSheetState extends State<AddGSTINBottomSheet> {
  late final TextEditingController _gstinController;
  late final TextEditingController _firmNameController;
  bool _isValidGSTIN = false;
  bool _isSaving = false;
  bool _isDeleting = false;
  bool _isVerified = false;
  bool _isSavedSuccess = false;
  String? _serverErrorMessage;

  @override
  void initState() {
    super.initState();
    final initialG = widget.initialGstin ?? widget.bookingBloc?.gstin ?? '';
    final initialF =
        widget.initialFirmName ?? widget.bookingBloc?.gstFirmName ?? '';
    _gstinController = TextEditingController(text: initialG);
    _firmNameController = TextEditingController(text: initialF);
    _isVerified = widget.initialIsVerified ??
        widget.bookingBloc?.isGstinVerified ??
        false;
    _validateGstin(_gstinController.text);
    if (!_isVerified && initialG.isNotEmpty) {
      _checkLocalVerification();
    }
  }

  Future<void> _checkLocalVerification() async {
    final v = await AppSharedPreference.getGstVerified();
    if (mounted && v) {
      setState(() {
        _isVerified = true;
      });
    }
  }

  void _validateGstin(String value) {
    final gstin = value.trim().toUpperCase();
    _isValidGSTIN = RegExp(
      r'^[0-9]{2}[A-Z]{5}[0-9]{4}[A-Z]{1}[1-9A-Z]{1}Z[0-9A-Z]{1}$',
    ).hasMatch(gstin);
  }

  @override
  void dispose() {
    _gstinController.dispose();
    _firmNameController.dispose();
    super.dispose();
  }

  Future<void> _handleSave() async {
    FocusScope.of(context).unfocus();
    final enteredGSTIN = _gstinController.text.trim().toUpperCase();
    final enteredFirmName = _firmNameController.text.trim();

    setState(() {
      _isSaving = true;
      _serverErrorMessage = null;
    });

    final res = await serviceLocator<BookingUsecase>().addGstin(
      gstin: enteredGSTIN,
      gstFirmName: enteredFirmName.isNotEmpty ? enteredFirmName : null,
    );

    if (!mounted) return;

    res.fold(
      (failure) {
        setState(() {
          _isSaving = false;
          _serverErrorMessage = failure.message ??
              'Invalid GSTIN. Please enter a valid GST number.';
        });
      },
      (success) async {
        String returnedGstin = enteredGSTIN;
        String returnedFirmName = enteredFirmName;
        bool isVerified = false;

        if (success is Map && success['data'] != null && success['data'] is Map) {
          final data = success['data'] as Map;
          returnedFirmName = (data['gst_firm_name'] ??
                  data['firm_name'] ??
                  returnedFirmName)
              .toString();
          returnedGstin = (data['gstin'] ??
                  data['gst_number'] ??
                  returnedGstin)
              .toString();
          isVerified = data['is_gstin_verified'] == true;
        }

        await AppSharedPreference.setGstin(returnedGstin);
        await AppSharedPreference.setGstFirmName(returnedFirmName);
        await AppSharedPreference.setGstVerified(isVerified);

        if (widget.bookingBloc != null) {
          widget.bookingBloc!.gstin = returnedGstin;
          widget.bookingBloc!.gstFirmName = returnedFirmName;
          widget.bookingBloc!.isGstinVerified = isVerified;
          widget.bookingBloc!.isGstinLoaded = true;
          widget.bookingBloc!
              .emit(GstinSuccessState(gstin: returnedGstin, gstFirmName: returnedFirmName));
          widget.bookingBloc!.emit(BookingUpdateState());
        }

        if (widget.arg != null) {
          widget.arg!.gstin = returnedGstin;
          widget.arg!.gstFirmName = returnedFirmName;
        }

        if (widget.onConfirm != null) {
          widget.onConfirm!(returnedGstin, returnedFirmName);
        }

        setState(() {
          _isSaving = false;
          _isSavedSuccess = true;
          _isVerified = isVerified;
          _serverErrorMessage = null;
          _firmNameController.text = returnedFirmName;
        });

        String message = isVerified
            ? 'GSTIN verified and saved successfully!'
            : 'GSTIN updated successfully';
        if (success is Map &&
            success['message'] != null &&
            success['message'] != 'gstin_updated') {
          message = success['message'].toString();
        }
        showToast(message: message);
      },
    );
  }

  Future<void> _handleDelete() async {
    FocusScope.of(context).unfocus();

    if (widget.onDelete != null) {
      Navigator.pop(context);
      widget.onDelete!();
      return;
    }

    setState(() {
      _isDeleting = true;
    });

    final res = await serviceLocator<BookingUsecase>().deleteGstin();

    if (!mounted) return;

    setState(() {
      _isDeleting = false;
    });

    res.fold(
      (failure) {
        showToast(
            isError: true,
            message: failure.message ?? 'Failed to delete GSTIN');
      },
      (success) async {
        await AppSharedPreference.setGstin('');
        await AppSharedPreference.setGstFirmName('');
        await AppSharedPreference.setGstVerified(false);

        if (widget.bookingBloc != null) {
          widget.bookingBloc!.gstin = '';
          widget.bookingBloc!.gstFirmName = '';
          widget.bookingBloc!.isGstinVerified = false;
          widget.bookingBloc!.isGstinLoaded = true;
          widget.bookingBloc!.emit(GstinSuccessState(gstin: '', gstFirmName: ''));
          widget.bookingBloc!.emit(BookingUpdateState());
        }

        if (widget.arg != null) {
          widget.arg!.gstin = '';
          widget.arg!.gstFirmName = '';
        }

        showToast(message: AppLocalizations.of(context)!.gstinDeletedSuccess);
        Navigator.pop(context, {
          'gstin': '',
          'gst_firm_name': '',
          'is_gstin_verified': false,
        });
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final gstin = _gstinController.text.trim();
    final currentGstin =
        widget.initialGstin ?? widget.bookingBloc?.gstin ?? '';
    final isFormValid = _isValidGSTIN;

    return DraggableScrollableSheet(
      initialChildSize: 0.72,
      minChildSize: 0.45,
      maxChildSize: 0.95,
      expand: false,
      snap: true,
      snapSizes: const [
        0.72,
        0.95,
      ],
      builder: (context, scrollController) {
        return Container(
          width: double.infinity,
          decoration: BoxDecoration(
            color: Theme.of(context).scaffoldBackgroundColor,
            borderRadius: const BorderRadius.vertical(
              top: Radius.circular(28),
            ),
          ),
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              /// ----------------------------------------------------------
              /// SCROLLABLE CONTENT
              /// ----------------------------------------------------------
              SingleChildScrollView(
                controller: scrollController,
                keyboardDismissBehavior:
                    ScrollViewKeyboardDismissBehavior.onDrag,
                padding: EdgeInsets.fromLTRB(
                  24,
                  28,
                  24,
                  MediaQuery.of(context).viewInsets.bottom + 24,
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // ----------------------------------------------------
                    // GST ICON
                    // ----------------------------------------------------
                    Container(
                      width: 90,
                      height: 90,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: Theme.of(context)
                            .primaryColorLight
                            .withValues(alpha: 0.35),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.all(18),
                        child: Image.asset(
                          AppImages.gst,
                          fit: BoxFit.contain,
                        ),
                      ),
                    ),

                    const SizedBox(height: 18),

                    // ----------------------------------------------------
                    // TITLE
                    // ----------------------------------------------------
                    MyText(
                      text: currentGstin.isNotEmpty
                          ? '${AppLocalizations.of(context)!.edit} GSTIN'
                          : AppLocalizations.of(context)!.addGSTIn,
                      textStyle:
                          Theme.of(context).textTheme.headlineSmall!.copyWith(
                                fontWeight: FontWeight.w700,
                              ),
                      maxLines: 1,
                    ),

                    const SizedBox(height: 8),

                    // ----------------------------------------------------
                    // DESCRIPTION
                    // ----------------------------------------------------
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 8),
                      child: MyText(
                        text: AppLocalizations.of(context)!
                            .getInvoicesWithGSTIN,
                        textStyle:
                            Theme.of(context).textTheme.bodyMedium!.copyWith(
                                  color: const Color(0xFF8492A6),
                                  height: 1.45,
                                ),
                        textAlign: TextAlign.center,
                        maxLines: 3,
                      ),
                    ),

                    const SizedBox(height: 18),

                    // ----------------------------------------------------
                    // VERIFIED BADGE BANNER (if verified)
                    // ----------------------------------------------------
                    if (_isVerified) ...[
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.symmetric(
                            horizontal: 14, vertical: 10),
                        decoration: BoxDecoration(
                          color: const Color(0xFFE8F5E9),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: const Color(0xFFA5D6A7),
                            width: 1.2,
                          ),
                        ),
                        child: Row(
                          children: [
                            const Icon(
                              Icons.verified_rounded,
                              color: Color(0xFF2E7D32),
                              size: 20,
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Text(
                                'GSTIN Verified on Government Portal',
                                style: Theme.of(context)
                                    .textTheme
                                    .bodySmall!
                                    .copyWith(
                                      color: const Color(0xFF1B5E20),
                                      fontWeight: FontWeight.w700,
                                    ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 14),
                    ],

                    // ----------------------------------------------------
                    // GSTIN INPUT (FIRST, REQUIRED)
                    // ----------------------------------------------------
                    TextField(
                      controller: _gstinController,
                      textCapitalization: TextCapitalization.characters,
                      maxLength: 15,
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                            fontWeight: FontWeight.w600,
                            letterSpacing: 1.2,
                          ),
                      onChanged: (value) {
                        final upperCaseValue =
                            value.toUpperCase().replaceAll(' ', '');
                        if (_gstinController.text != upperCaseValue) {
                          _gstinController.value =
                              _gstinController.value.copyWith(
                            text: upperCaseValue,
                            selection: TextSelection.collapsed(
                              offset: upperCaseValue.length,
                            ),
                          );
                        }
                        setState(() {
                          _serverErrorMessage = null;
                          _isSavedSuccess = false;
                          _validateGstin(upperCaseValue);
                        });
                      },
                      decoration: InputDecoration(
                        counterText: '',
                        labelText: 'GSTIN *',
                        labelStyle: Theme.of(context)
                            .textTheme
                            .bodyMedium
                            ?.copyWith(color: const Color(0xFF8492A6)),
                        hintText: AppLocalizations.of(context)!.enterGstinPlaceholder,
                        hintStyle: Theme.of(context)
                            .textTheme
                            .bodyMedium!
                            .copyWith(
                              color: const Color(0xFF8492A6),
                              letterSpacing: 0,
                            ),
                        suffixIcon: _isSaving
                            ? const Padding(
                                padding: EdgeInsets.all(12),
                                child: SizedBox(
                                  width: 20,
                                  height: 20,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                  ),
                                ),
                              )
                            : _isVerified
                                ? const Padding(
                                    padding: EdgeInsets.all(12),
                                    child: Icon(
                                      Icons.verified_rounded,
                                      color: Color(0xFF2E7D32),
                                      size: 22,
                                    ),
                                  )
                                : null,
                        filled: true,
                        fillColor: Theme.of(context)
                            .disabledColor
                            .withValues(alpha: 0.05),
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 18,
                          vertical: 18,
                        ),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(14),
                          borderSide: BorderSide.none,
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(14),
                          borderSide: _serverErrorMessage != null
                              ? const BorderSide(color: AppColors.red, width: 1.2)
                              : BorderSide.none,
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(14),
                          borderSide: BorderSide(
                            color: _serverErrorMessage != null
                                ? AppColors.red
                                : Theme.of(context).primaryColor,
                            width: 1.3,
                          ),
                        ),
                      ),
                    ),

                    // ----------------------------------------------------
                    // SERVER 422 ERROR OR FORMAT VALIDATION MESSAGE
                    // ----------------------------------------------------
                    if (_serverErrorMessage != null)
                      Align(
                        alignment: Alignment.centerLeft,
                        child: Padding(
                          padding: const EdgeInsets.only(left: 4, top: 6),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Icon(Icons.error_outline_rounded,
                                  color: AppColors.red, size: 16),
                              const SizedBox(width: 6),
                              Expanded(
                                child: Text(
                                  _serverErrorMessage!,
                                  style: Theme.of(context)
                                      .textTheme
                                      .bodySmall!
                                      .copyWith(
                                        color: AppColors.red,
                                        fontWeight: FontWeight.w600,
                                      ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      )
                    else if (gstin.isNotEmpty &&
                        !_isValidGSTIN &&
                        gstin.length == 15)
                      Align(
                        alignment: Alignment.centerLeft,
                        child: Padding(
                          padding: const EdgeInsets.only(left: 4, top: 6),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Icon(Icons.error_outline_rounded,
                                  color: AppColors.red, size: 16),
                              const SizedBox(width: 6),
                              Expanded(
                                child: Text(
                                  AppLocalizations.of(context)!
                                      .pleaseEnterValidGSTIN,
                                  style: Theme.of(context)
                                      .textTheme
                                      .bodySmall!
                                      .copyWith(
                                        color: AppColors.red,
                                      ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),

                    const SizedBox(height: 16),

                    // ----------------------------------------------------
                    // FIRM NAME INPUT (SECOND, OPTIONAL / AUTO-FILLED)
                    // ----------------------------------------------------
                    TextField(
                      controller: _firmNameController,
                      textCapitalization: TextCapitalization.words,
                      style: Theme.of(context).textTheme.bodyMedium,
                      onChanged: (value) {
                        setState(() {
                          _isSavedSuccess = false;
                        });
                      },
                      decoration: InputDecoration(
                        labelText: 'Firm Name (Optional)',
                        labelStyle: Theme.of(context)
                            .textTheme
                            .bodyMedium
                            ?.copyWith(color: const Color(0xFF8492A6)),
                        hintText: AppLocalizations.of(context)!.autoFilledGstPortal,
                        hintStyle:
                            Theme.of(context).textTheme.bodyMedium!.copyWith(
                                  color: const Color(0xFF8492A6),
                                ),
                        helperText:
                            'Auto-filled from GST portal upon verification',
                        helperStyle: Theme.of(context)
                            .textTheme
                            .bodySmall
                            ?.copyWith(color: const Color(0xFF8492A6)),
                        filled: true,
                        fillColor: Theme.of(context)
                            .disabledColor
                            .withValues(alpha: 0.05),
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 18,
                          vertical: 18,
                        ),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(14),
                          borderSide: BorderSide.none,
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(14),
                          borderSide: BorderSide.none,
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(14),
                          borderSide: BorderSide(
                            color: Theme.of(context).primaryColor,
                            width: 1.3,
                          ),
                        ),
                      ),
                    ),

                    const SizedBox(height: 22),

                    // ----------------------------------------------------
                    // SAVE / DONE BUTTON
                    // ----------------------------------------------------
                    SizedBox(
                      width: double.infinity,
                      height: 54,
                      child: _isSavedSuccess
                          ? CustomButton(
                              width: double.infinity,
                              buttonName: 'Done',
                              buttonColor: const Color(0xFF2E7D32),
                              textColor: Colors.white,
                              onTap: () {
                                Navigator.pop(context, {
                                  'gstin': _gstinController.text
                                      .trim()
                                      .toUpperCase(),
                                  'gst_firm_name':
                                      _firmNameController.text.trim(),
                                  'is_gstin_verified': _isVerified,
                                });
                              },
                            )
                          : _isSaving
                              ? Container(
                                  alignment: Alignment.center,
                                  decoration: BoxDecoration(
                                    color: Theme.of(context).primaryColor,
                                    borderRadius: BorderRadius.circular(14),
                                  ),
                                  child: const Row(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      SizedBox(
                                        width: 20,
                                        height: 20,
                                        child: CircularProgressIndicator(
                                          strokeWidth: 2.2,
                                          valueColor:
                                              AlwaysStoppedAnimation<Color>(
                                                  Colors.white),
                                        ),
                                      ),
                                      SizedBox(width: 12),
                                      Text(
                                        'Verifying GSTIN...',
                                        style: TextStyle(
                                          color: Colors.white,
                                          fontWeight: FontWeight.w600,
                                          fontSize: 16,
                                        ),
                                      ),
                                    ],
                                  ),
                                )
                              : CustomButton(
                                  width: double.infinity,
                                  buttonName: currentGstin.isNotEmpty
                                      ? 'Update GSTIN'
                                      : 'Verify & Save GSTIN',
                                  buttonColor: isFormValid
                                      ? Theme.of(context).primaryColor
                                      : const Color(0xFFDDE5EF),
                                  textColor: isFormValid
                                      ? Colors.white
                                      : const Color(0xFF9AAAC0),
                                  onTap: isFormValid ? _handleSave : null,
                                ),
                    ),

                    // ----------------------------------------------------
                    // DELETE BUTTON
                    // ----------------------------------------------------
                    if (currentGstin.isNotEmpty &&
                        (widget.onDelete != null ||
                            widget.bookingBloc != null)) ...[
                      const SizedBox(height: 12),

                      SizedBox(
                        width: double.infinity,
                        height: 48,
                        child: OutlinedButton.icon(
                          style: OutlinedButton.styleFrom(
                            side: const BorderSide(
                              color: AppColors.errorLight,
                              width: 1.2,
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          onPressed: _isDeleting ? null : _handleDelete,
                          icon: _isDeleting
                              ? const SizedBox(
                                  width: 16,
                                  height: 16,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    valueColor: AlwaysStoppedAnimation<Color>(
                                        AppColors.errorLight),
                                  ),
                                )
                              : const Icon(
                                  Icons.delete_outline,
                                  color: AppColors.errorLight,
                                  size: 20,
                                ),
                          label: MyText(
                            text: AppLocalizations.of(context)!.delete,
                            textStyle: Theme.of(context)
                                .textTheme
                                .bodyMedium!
                                .copyWith(
                                  color: AppColors.errorLight,
                                  fontWeight: FontWeight.w600,
                                ),
                          ),
                        ),
                      ),
                    ],

                    // Bottom safe area
                    SizedBox(
                      height: MediaQuery.of(context).padding.bottom + 12,
                    ),
                  ],
                ),
              ),

              // ----------------------------------------------------------
              // CLOSE BUTTON
              // ----------------------------------------------------------
              Positioned(
                right: 28,
                top: -50,
                child: GestureDetector(
                  onTap: () {
                    FocusScope.of(context).unfocus();
                    Navigator.pop(context);
                  },
                  child: Container(
                    width: 52,
                    height: 52,
                    decoration: const BoxDecoration(
                      color: Colors.white,
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.close_rounded,
                      size: 28,
                      color: Color(0xFF26364D),
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
