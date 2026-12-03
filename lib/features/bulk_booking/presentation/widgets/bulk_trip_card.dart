import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../../../l10n/app_localizations.dart';
import '../../data/models/bulk_booking_models.dart';
import 'bulk_status_badge.dart';

class BulkTripCard extends StatelessWidget {
  final BulkBookingTripItem trip;
  final VoidCallback onTap;

  const BulkTripCard({
    super.key,
    required this.trip,
    required this.onTap,
  });

  Future<void> _makePhoneCall(String phoneNumber) async {
    final cleanNumber = phoneNumber.replaceAll(RegExp(r'\s+'), '');
    final Uri launchUri = Uri(
      scheme: 'tel',
      path: cleanNumber,
    );
    if (await canLaunchUrl(launchUri)) {
      await launchUrl(launchUri);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: Theme.of(context).dividerColor.withOpacity(0.6),
          width: 1,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(isDark ? 0.2 : 0.04),
            blurRadius: 8,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(14),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(14.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Top row: Trip Request Number + Status Badge
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(6),
                            decoration: BoxDecoration(
                              color: Theme.of(context)
                                  .primaryColor
                                  .withOpacity(0.12),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Icon(
                              Icons.local_shipping_rounded,
                              size: 18,
                              color: Theme.of(context).primaryColor,
                            ),
                          ),
                          const SizedBox(width: 8),
                          Flexible(
                            child: Text(
                              trip.requestNumber.isNotEmpty
                                  ? trip.requestNumber
                                  : 'ID: ${trip.requestId}',
                              style: GoogleFonts.inter(
                                fontSize: 13,
                                fontWeight: FontWeight.w700,
                                color: Theme.of(context).primaryColorDark,
                              ),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    BulkStatusBadge(
                      status: trip.tripStatus,
                      customLabel: trip.formattedStatus(context),
                    ),
                  ],
                ),

                const Divider(height: 18),

                // Driver details row
                Row(
                  children: [
                    CircleAvatar(
                      radius: 20,
                      backgroundColor:
                          isDark ? Colors.grey[800] : Colors.grey[200],
                      child: Text(
                        trip.driverName.isNotEmpty
                            ? trip.driverName[0].toUpperCase()
                            : '?',
                        style: GoogleFonts.inter(
                          fontWeight: FontWeight.bold,
                          color: Theme.of(context).primaryColorDark,
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            trip.driverName.isNotEmpty
                                ? trip.driverName
                                : AppLocalizations.of(context)!
                                    .driverPendingAssignment,
                            style: GoogleFonts.inter(
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                              color: Theme.of(context).primaryColorDark,
                            ),
                          ),
                          const SizedBox(height: 2),
                          if (trip.carNumber.isNotEmpty)
                            Container(
                              margin: const EdgeInsets.only(top: 2),
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 6, vertical: 2),
                              decoration: BoxDecoration(
                                color: isDark
                                    ? Colors.amber.shade900.withOpacity(0.3)
                                    : Colors.amber.shade100,
                                borderRadius: BorderRadius.circular(4),
                                border: Border.all(
                                  color: Colors.amber.shade700,
                                  width: 0.8,
                                ),
                              ),
                              child: Text(
                                trip.carNumber,
                                style: GoogleFonts.robotoMono(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w700,
                                  letterSpacing: 0.5,
                                  color: isDark
                                      ? Colors.amber.shade200
                                      : Colors.amber.shade900,
                                ),
                              ),
                            )
                          else
                            Text(
                              AppLocalizations.of(context)!
                                  .driverPendingAssignment,
                              style: GoogleFonts.inter(
                                fontSize: 12,
                                color: Theme.of(context).hintColor,
                              ),
                            ),
                        ],
                      ),
                    ),
                    if (trip.driverMobile.isNotEmpty)
                      IconButton.filledTonal(
                        icon: const Icon(Icons.call, size: 18),
                        style: IconButton.styleFrom(
                          backgroundColor: Colors.green.withOpacity(0.15),
                          foregroundColor: Colors.green.shade700,
                        ),
                        onPressed: () => _makePhoneCall(trip.driverMobile),
                        tooltip: AppLocalizations.of(context)!.callDriver,
                      ),
                  ],
                ),

                const SizedBox(height: 10),

                // Bottom row: Time, Fare & Open Details
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    if (trip.tripStartTime.isNotEmpty)
                      Row(
                        children: [
                          Icon(Icons.schedule,
                              size: 14, color: Theme.of(context).hintColor),
                          const SizedBox(width: 4),
                          Text(
                            trip.tripStartTime,
                            style: GoogleFonts.inter(
                              fontSize: 11,
                              color: Theme.of(context).hintColor,
                            ),
                          ),
                        ],
                      )
                    else
                      const SizedBox.shrink(),
                    if (trip.requestEtaAmount != null &&
                        trip.requestEtaAmount.toString() != '0')
                      Text(
                        '₹${trip.requestEtaAmount}',
                        style: GoogleFonts.inter(
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                          color: Theme.of(context).primaryColorDark,
                        ),
                      ),
                    Row(
                      children: [
                        Text(
                          AppLocalizations.of(context)!.viewRide,
                          style: GoogleFonts.inter(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: Theme.of(context).primaryColor,
                          ),
                        ),
                        Icon(
                          Icons.chevron_right_rounded,
                          size: 16,
                          color: Theme.of(context).primaryColor,
                        ),
                      ],
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
