import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';
import '../../common/app_themes.dart';
import '../../l10n/app_localizations.dart';
import 'custom_loader.dart';

String _localizeToastMessage(String message, BuildContext? context) {
  if (context == null) return message;
  final loc = AppLocalizations.of(context);
  if (loc == null) return message;

  switch (message.trim()) {
    case 'Type of Trip':
      return loc.typeOfTrip;
    case 'Fare Details':
      return loc.fareDetails;
    case 'Service Tax':
      return loc.serviceTax;
    case 'Please select a payment method':
    case 'Please select payment method':
      return loc.pleaseSelectPaymentMethod;
    case 'allow location permission to get your current location':
      return loc.locationPermissionAllow;
    case 'Microphone permission is required for voice search':
      return loc.micPermissionRequired;
    case 'Speech recognition not available on this device':
      return loc.speechRecognitionNotAvailable;
    case 'Please choose address for all stops':
      return loc.pleaseChooseAddressForAllStops;
    case 'Schedule Delivery Service is available only from 9:00 AM to 11:59 PM':
      return loc.scheduleDeliveryServiceTime;
    case 'Please select a future time':
      return loc.pleaseSelectFutureTime;
    case 'Please enter a valid mobile number':
    case 'Please enter valid mobile number':
      return loc.validMobile;
    case 'Failed to add favourite location':
      return loc.failedToAddFavLocation;
    case 'Registered Successfully':
      return loc.registeredSuccessfully;
    case 'Failed to create payment order':
    case 'Failed to create order':
      return loc.failedToCreateOrder;
    case 'Order information not found':
      return loc.orderInfoNotFound;
    case 'Payment successful! Money added to wallet':
      return loc.paymentSuccessWallet;
    case 'Payment successful! Trip payment completed':
      return loc.paymentSuccessTrip;
    case 'Payment verification failed':
      return loc.paymentVerificationFailed;
    case 'Failed to verify payment':
      return loc.failedToVerifyPayment;
    case 'Please enter the valid data':
      return loc.pleaseEnterValidData;
    case 'Some files were not supported and skipped.':
      return loc.unsupportedFilesSkipped;
    case 'Failed to pick files':
      return loc.failedToPickFiles;
    case 'Failed to update GSTIN':
      return loc.failedToUpdateGstin;
    case 'Failed to delete GSTIN':
      return loc.failedToDeleteGstin;
    case 'No payment methods available':
      return loc.noPaymentMethodsAvailable;
    case 'Razorpay configuration is missing. Please contact support.':
      return loc.razorpayConfigMissing;
    case 'Failed to load bulk bookings':
      return loc.failedToLoadBulkBookings;
    case 'An error occurred while fetching bulk bookings':
      return loc.errorFetchingBulkBookings;
    default:
      return message;
  }
}

void showToast({
  bool isError = false,
  required String message,
  BuildContext? context,
}) {
  final ctx = context ?? navigatorKey.currentContext;
  final displayMessage = _localizeToastMessage(message, ctx);
  final bgColor = AppThemes.toastBackgroundColor(ctx, isError: isError);
  Fluttertoast.showToast(
    msg: displayMessage,
    toastLength: Toast.LENGTH_SHORT,
    gravity: ToastGravity.BOTTOM,
    timeInSecForIosWeb: 1,
    backgroundColor: bgColor,
    textColor: AppThemes.toastTextColor,
    fontSize: 16.0,
  );
}
