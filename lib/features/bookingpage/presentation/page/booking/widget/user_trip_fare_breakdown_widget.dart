import 'package:flutter/material.dart';

class UserTripFareBreakdownWidget extends StatelessWidget {
  final Map<String, dynamic> tripFareDetails;

  const UserTripFareBreakdownWidget({
    super.key,
    required this.tripFareDetails,
  });

  /// Helper to construct a standardized `trip_fare_details` map when backend hasn't provided one
  static Map<String, dynamic> buildDefaultDetails({
    required String currency,
    required double totalFare,
    required double waitingCharge,
    double waitingChargePerMin = 3.5,
    int waitingTimeMins = 0,
    required double liveLocationCharge,
    double tips = 0.0,
  }) {
    final lines = <Map<String, dynamic>>[];

    // 1. Total Fare (Normal fare + booking drop charges + distance/time/taxes)
    lines.add({
      'key': 'total_fare',
      'label': 'Total Fare',
      'amount': totalFare,
      'is_discount': false,
    });

    // 2. Extra Waiting Time Charges (only if > 0)
    if (waitingCharge > 0) {
      String rateStr;
      if (waitingTimeMins > 0) {
        final rate = waitingCharge / waitingTimeMins;
        rateStr = (rate % 1 == 0) ? rate.toInt().toString() : rate.toStringAsFixed(1);
      } else {
        final rate = waitingChargePerMin > 0 ? waitingChargePerMin : 3.5;
        rateStr = (rate % 1 == 0) ? rate.toInt().toString() : rate.toStringAsFixed(1);
      }
      lines.add({
        'key': 'waiting_charge',
        'label': 'Extra Waiting Time Charges ($currency$rateStr/min)',
        'amount': waitingCharge,
        'is_discount': false,
      });
    }

    // 3. Add Location Charge for Live Trips (only if > 0)
    if (liveLocationCharge > 0) {
      lines.add({
        'key': 'added_location_charge',
        'label': 'Add Location Charge for Live Trips',
        'amount': liveLocationCharge,
        'is_discount': false,
      });
    }

    // 4. Tips (only if > 0)
    if (tips > 0) {
      lines.add({
        'key': 'driver_tips',
        'label': 'Tips',
        'amount': tips,
        'is_discount': false,
      });
    }

    final double finalFare = lines.fold<double>(
      0.0,
      (sum, line) {
        final amount = (line['amount'] as num?)?.toDouble() ?? 0.0;
        final isDiscount = line['is_discount'] == true;
        return isDiscount ? (sum - amount) : (sum + amount);
      },
    );

    return {
      'is_final_bill': true,
      'currency': currency,
      'lines': lines,
      'total': finalFare,
      'total_fare': totalFare,
      'final_fare': finalFare,
      'total_collected_cash': finalFare,
      'extra_waiting_time_charge': waitingCharge,
      'add_location_charge_for_live_trips': liveLocationCharge,
    };
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final currency = tripFareDetails['currency'] ?? '₹';
    final lines = List<Map<String, dynamic>>.from(tripFareDetails['lines'] ?? []);
    final double finalFare =
        ((tripFareDetails['final_fare'] ?? tripFareDetails['total'] ?? 0) as num).toDouble();

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isDark ? Theme.of(context).cardColor : Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(isDark ? 0.2 : 0.05),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
        border: isDark
            ? Border.all(color: const Color(0xFF374151), width: 1)
            : null,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Fare Breakdown',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: isDark ? Colors.white : Colors.black,
            ),
          ),
          const SizedBox(height: 12),

          // Render only applicable lines (Total Fare, Extra Waiting, Live Drop Charge)
          ...lines.map((line) {
            final isDiscount = line['is_discount'] == true;
            final amount = (line['amount'] as num?)?.toDouble() ?? 0.0;
            return Padding(
              padding: const EdgeInsets.symmetric(vertical: 4),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Text(
                      line['label'] ?? '',
                      style: TextStyle(
                        fontSize: 14,
                        color: isDark ? const Color(0xFFD1D5DB) : Colors.black87,
                      ),
                    ),
                  ),
                  Text(
                    '${isDiscount ? '-' : ''}$currency${amount % 1 == 0 ? amount.toInt().toString() : amount.toStringAsFixed(2)}',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: isDiscount
                          ? Colors.green
                          : (isDark ? Colors.white : Colors.black87),
                    ),
                  ),
                ],
              ),
            );
          }),

          Divider(
            height: 24,
            thickness: 1,
            color: isDark ? const Color(0xFF374151) : Colors.grey.shade300,
          ),

          // Final Fare
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Final Fare',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: isDark ? Colors.white : Colors.black,
                ),
              ),
              Text(
                '$currency${finalFare % 1 == 0 ? finalFare.toInt().toString() : finalFare.toStringAsFixed(2)}',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: isDark ? Colors.white : Colors.black,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
