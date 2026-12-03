import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../../l10n/app_localizations.dart';

class BulkStatusBadge extends StatelessWidget {
  final String status;
  final String? customLabel;
  final bool isLarge;

  const BulkStatusBadge({
    super.key,
    required this.status,
    this.customLabel,
    this.isLarge = false,
  });

  @override
  Widget build(BuildContext context) {
    Color bg;
    Color fg;
    IconData icon;
    String label = customLabel ?? '';

    switch (status.toLowerCase()) {
      case 'pending':
        bg = const Color(0xFFFFF3E0);
        fg = const Color(0xFFE65100);
        icon = Icons.hourglass_top_rounded;
        if (label.isEmpty) label = AppLocalizations.of(context)!.statusPending;
        break;
      case 'in_progress':
        bg = const Color(0xFFE3F2FD);
        fg = const Color(0xFF1565C0);
        icon = Icons.sync_rounded;
        if (label.isEmpty) label = AppLocalizations.of(context)!.statusInProgress;
        break;
      case 'confirmed':
        bg = const Color(0xFFE8F5E9);
        fg = const Color(0xFF2E7D32);
        icon = Icons.check_circle_outline_rounded;
        if (label.isEmpty) label = AppLocalizations.of(context)!.statusConfirmed;
        break;
      case 'completed':
        bg = const Color(0xFFE8F5E9);
        fg = const Color(0xFF1B5E20);
        icon = Icons.task_alt_rounded;
        if (label.isEmpty) label = AppLocalizations.of(context)!.statusCompleted;
        break;
      case 'cancelled':
        bg = const Color(0xFFFFEBEE);
        fg = const Color(0xFFC62828);
        icon = Icons.cancel_outlined;
        if (label.isEmpty) label = AppLocalizations.of(context)!.statusCancelled;
        break;
      case 'searching_driver':
        bg = const Color(0xFFFFF8E1);
        fg = const Color(0xFFF57F17);
        icon = Icons.search_rounded;
        if (label.isEmpty) label = AppLocalizations.of(context)!.searchingDriver;
        break;
      case 'driver_assigned':
        bg = const Color(0xFFE1F5FE);
        fg = const Color(0xFF0277BD);
        icon = Icons.person_pin_circle_outlined;
        if (label.isEmpty) label = AppLocalizations.of(context)!.driverAssigned;
        break;
      case 'driver_arrived':
        bg = const Color(0xFFEDE7F6);
        fg = const Color(0xFF512DA8);
        icon = Icons.location_on_outlined;
        if (label.isEmpty) label = AppLocalizations.of(context)!.driverArrived;
        break;
      case 'trip_started':
        bg = const Color(0xFFE0F7FA);
        fg = const Color(0xFF00838F);
        icon = Icons.local_shipping_outlined;
        if (label.isEmpty) label = AppLocalizations.of(context)!.statusInProgress;
        break;
      default:
        bg = Colors.grey.shade200;
        fg = Colors.grey.shade800;
        icon = Icons.info_outline;
        if (label.isEmpty) label = status.replaceAll('_', ' ').toUpperCase();
    }

    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: isLarge ? 12 : 8,
        vertical: isLarge ? 6 : 4,
      ),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: fg.withOpacity(0.3), width: 1),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: isLarge ? 16 : 13, color: fg),
          const SizedBox(width: 4),
          Text(
            label,
            style: GoogleFonts.inter(
              fontSize: isLarge ? 13 : 11,
              fontWeight: FontWeight.w600,
              color: fg,
            ),
          ),
        ],
      ),
    );
  }
}
