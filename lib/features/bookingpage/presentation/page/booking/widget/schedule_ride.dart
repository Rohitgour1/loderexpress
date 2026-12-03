import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart' as intel;
import '../../../../../../common/common.dart';
import '../../../../../../core/utils/custom_button.dart';
import '../../../../../../core/utils/custom_text.dart';
import '../../../../../../core/utils/custom_snack_bar.dart';
import '../../../../../../l10n/app_localizations.dart';
import '../../../../application/booking_bloc.dart';

const int kScheduleStartHour = 9; // 9:00 AM

bool isScheduleTimeAllowed(DateTime dt) {
  return dt.hour >= kScheduleStartHour; // 09:00 to 23:59
}

DateTime defaultScheduleTime(int bufferMinutes) {
  final now = DateTime.now();
  final withBuffer = now.add(Duration(minutes: bufferMinutes));
  
  if (withBuffer.day != now.day && withBuffer.isAfter(now)) {
    // Went past midnight
    return DateTime(withBuffer.year, withBuffer.month, withBuffer.day, kScheduleStartHour, 0);
  }
  if (now.hour < kScheduleStartHour) {
    return DateTime(now.year, now.month, now.day, kScheduleStartHour, 0);
  }
  return withBuffer;
}

Widget scheduleRide(BuildContext context, Size size, BookingPageArguments arg,
    bool isReturnTime) {
  // Initialize selected date
  DateTime initialDate;
  int bufferMinutes = int.tryParse(arg.userData.userCanMakeARideAfterXMiniutes) ?? 30;
  DateTime fallbackStartDateTime = defaultScheduleTime(bufferMinutes);
  
  DateTime startDateTime = DateTime.tryParse(context.read<BookingBloc>().scheduleDateTime) ?? fallbackStartDateTime;
  
  if (!isReturnTime && context.read<BookingBloc>().scheduleDateTime.isNotEmpty) {
    initialDate = DateTime.tryParse(context.read<BookingBloc>().scheduleDateTime) ?? fallbackStartDateTime;
  } else if (isReturnTime && context.read<BookingBloc>().scheduleDateTimeForReturn.isNotEmpty) {
    initialDate = DateTime.tryParse(context.read<BookingBloc>().scheduleDateTimeForReturn) ?? fallbackStartDateTime;
  } else {
    initialDate = fallbackStartDateTime;
  }
  
  final selectedDateNotifier = ValueNotifier<DateTime>(initialDate);
  
  return SafeArea(
    top: false,
    child: ValueListenableBuilder<DateTime>(
      valueListenable: selectedDateNotifier,
      builder: (ctx, selectedDate, _) {
        return Container(
        width: size.width,
        height: size.width + 40,
        padding: EdgeInsets.all(size.width * 0.05),
        decoration: BoxDecoration(
            color: Theme.of(ctx).scaffoldBackgroundColor,
            borderRadius: BorderRadius.circular(10)),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                MyText(
                  text: AppLocalizations.of(ctx)!.scheduleRide,
                  textStyle: Theme.of(ctx).textTheme.bodyLarge!.copyWith(
                        color: Theme.of(ctx).primaryColorDark,
                      ),
                ),
                if (context.read<BookingBloc>().scheduleDateTime.isNotEmpty &&
                    !arg.isOutstationRide)
                  InkWell(
                    onTap: () {
                      Navigator.pop(ctx);
                      final b = context.read<BookingBloc>();
                      b.showDateTime = '';
                      b.scheduleDateTime = '';
                      b.showReturnDateTime = '';
                      b.scheduleDateTimeForReturn = '';
                      b.isScheduledDelivery = false;
                      b.reFetchEta(isSchedule: false);
                      b.add(UpdateEvent());
                    },
                    child: MyText(
                      text: AppLocalizations.of(ctx)!.reset,
                      textStyle: Theme.of(ctx).textTheme.bodyLarge!.copyWith(
                            color: Theme.of(ctx).primaryColorDark,
                          ),
                    ),
                  ),
              ],
            ),
            SizedBox(height: size.width * 0.05),
            // Display selected date with year prominently
            Container(
              padding: EdgeInsets.symmetric(vertical: size.width * 0.02),
              alignment: Alignment.center,
              child: MyText(
                text: '${intel.DateFormat('EEEE, ').format(selectedDate)}${intel.DateFormat('dd MMM yyyy').format(selectedDate)}',
                textStyle: Theme.of(ctx).textTheme.titleMedium!.copyWith(
                      color: Theme.of(ctx).primaryColor,
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
              ),
            ),
            Container(
              height: size.width * 0.45,
              width: size.width * 0.9,
              decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(width: 1, color: AppColors.borderColors)
                  // color: Theme.of(context).disabledColor.withAlpha((0.3 * 255).toInt())
                  ),
              child: CupertinoDatePicker(
                  key: const ValueKey('date_picker'),
                  mode: CupertinoDatePickerMode.dateAndTime,
                  minimumDate: isReturnTime
                      ? fallbackStartDateTime.add(const Duration(days: 1))
                      : DateTime.now().subtract(const Duration(days: 90)), // Last 3 months
                  initialDateTime: initialDate,
                  maximumDate: isReturnTime
                      ? fallbackStartDateTime.add(const Duration(days: 5))
                      : DateTime.now().add(const Duration(days: 4)),
                  onDateTimeChanged: (val) {
                    selectedDateNotifier.value = val;
                  }),
            ),
            SizedBox(height: size.width * 0.02),
            Center(
              child: MyText(
                text: AppLocalizations.of(ctx)!.scheduleDeliveryAvailableWindow,
                textStyle: Theme.of(ctx).textTheme.bodySmall!.copyWith(
                  color: Theme.of(ctx).hintColor,
                  fontStyle: FontStyle.italic,
                ),
              ),
            ),
            SizedBox(height: size.width * 0.04),
            Center(
              child: CustomButton(
                width: size.width,
                buttonColor: Theme.of(ctx).primaryColor,
                buttonName: AppLocalizations.of(ctx)!.confirm,
                onTap: () {
    
                  final val = selectedDateNotifier.value;

                  if (!isScheduleTimeAllowed(val)) {
                    showToast(message: AppLocalizations.of(ctx)!.scheduleDeliveryServiceTime);
                    return;
                  }

                  if (val.isBefore(DateTime.now())) {
                    showToast(message: AppLocalizations.of(ctx)!.pleaseSelectFutureTime);
                    return;
                  }

                  final date =
                      intel.DateFormat('dd/MM/yyyy (hh:mm a)').format(val);
                  if (!isReturnTime) {
                    final b = context.read<BookingBloc>();
                    b.showDateTime = date;
                    b.scheduleDateTime = val.toString();
                    b.isScheduledDelivery = true;
                    b.reFetchEta(isSchedule: true, scheduleTime: val);
                  } else {
                    context.read<BookingBloc>().showReturnDateTime = date;
                    context.read<BookingBloc>().scheduleDateTimeForReturn = val.toString();
                  }
                  context.read<BookingBloc>().add(UpdateEvent());
                  Navigator.pop(ctx);
                },
              ),
            ),
          ],
        ),
      );
      },
    ),
  );
}
