import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../../common/app_arguments.dart';
import '../../../../common/local_data.dart';
import '../../../../core/utils/custom_dialoges.dart';
import '../../../../core/utils/custom_loader.dart';
import '../../../../core/utils/custom_snack_bar.dart';
import '../../../../di/locator.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../account/domain/models/history_model.dart';
import '../../../account/presentation/pages/history/page/trip_summary_history.dart';
import '../../../bookingpage/presentation/page/booking/page/booking_page.dart';
import '../../../home/application/home_bloc.dart';
import '../../../home/application/usecase/home_usecases.dart';
import '../../../home/domain/models/stop_address_model.dart';
import '../../../home/domain/models/user_details_model.dart';
import '../../data/models/bulk_booking_models.dart';
import '../../data/repository/bulk_booking_api.dart';
import '../widgets/bulk_status_badge.dart';
import '../widgets/bulk_trip_card.dart';

class BulkBookingDetailPage extends StatefulWidget {
  static const String routeName = '/bulkBookingDetail';
  final BulkBookingDetailArguments arg;

  const BulkBookingDetailPage({super.key, required this.arg});

  @override
  State<BulkBookingDetailPage> createState() => _BulkBookingDetailPageState();
}

class _BulkBookingDetailPageState extends State<BulkBookingDetailPage> {
  final BulkBookingApi _bulkApi = BulkBookingApi();
  BulkBookingItem? _booking;
  bool _isLoading = true;
  String _errorMessage = '';

  @override
  void initState() {
    super.initState();
    _loadDetail();
  }

  Future<void> _loadDetail() async {
    setState(() {
      _isLoading = true;
      _errorMessage = '';
    });
    try {
      final response = await _bulkApi.getBulkBookingDetailApi(widget.arg.id);
      if (response.statusCode == 200) {
        final resData = response.data;
        Map<String, dynamic> itemMap = {};
        if (resData is Map) {
          if (resData['data'] != null && resData['data'] is Map) {
            itemMap = Map<String, dynamic>.from(resData['data']);
          } else {
            itemMap = Map<String, dynamic>.from(resData);
          }
        }
        setState(() {
          _booking = BulkBookingItem.fromJson(itemMap);
          _isLoading = false;
        });
      } else {
        setState(() {
          _errorMessage =
              response.data?['message'] ?? AppLocalizations.of(context)!.failedToLoadBookingDetails;
          _isLoading = false;
        });
      }
    } catch (e) {
      debugPrint('Error loading bulk booking detail: $e');
      setState(() {
        _errorMessage = AppLocalizations.of(context)!.errorLoadingBookingDetails;
        _isLoading = false;
      });
    }
  }

  Future<void> _cancelBooking() async {
    if (_booking == null) return;

    final bool? confirm = await showDialog<bool>(
      context: context,
      builder: (cont) {
        return CustomDoubleButtonDialoge(
          title: AppLocalizations.of(context)!.cancelBulkBookingConfirm,
          content: AppLocalizations.of(context)!.cancelBulkBookingDesc,
          yesBtnName: AppLocalizations.of(context)!.yesCancel,
          noBtnName: AppLocalizations.of(context)!.keepBooking,
          yesBtnFunc: () => Navigator.pop(cont, true),
          noBtnFunc: () => Navigator.pop(cont, false),
        );
      },
    );

    if (confirm != true || !mounted) return;

    CustomLoader.loader(context);
    try {
      final response = await _bulkApi.cancelBulkBookingApi(_booking!.id);
      CustomLoader.dismiss(context);

      if (response.statusCode == 200 || response.statusCode == 201) {
        showToast(message: AppLocalizations.of(context)!.bookingCancelledSuccessfully);
        _loadDetail();
      } else {
        final msg = response.data?['message'] ?? AppLocalizations.of(context)!.failedToCancelBooking;
        showToast(isError: true, message: msg.toString());
      }
    } catch (e) {
      CustomLoader.dismiss(context);
      debugPrint('Cancel error: $e');
      showToast(isError: true, message: AppLocalizations.of(context)!.failedToCancelBooking);
    }
  }

  Future<void> _openTripDetail(BulkBookingTripItem trip) async {
    if (trip.requestId.isEmpty) {
      _showTripDetailSheet(trip);
      return;
    }

    CustomLoader.loader(context);
    try {
      final responses = await Future.wait([
        _bulkApi.getTripDetailApi(trip.requestId),
        serviceLocator<HomeUsecase>().userDetails(),
      ]);

      if (mounted) {
        CustomLoader.dismiss(context);
      }

      final tripResponse = responses[0] as dynamic;
      final userDetailsResult = responses[1] as dynamic;

      UserDetail? userData;
      if (userDetailsResult != null) {
        userDetailsResult.fold((_) {}, (UserDetailResponseModel model) {
          userData = model.data;
        });
      }
      if (userData == null && mounted) {
        try {
          userData = context.read<HomeBloc>().userData;
        } catch (_) {}
      }

      if (tripResponse.statusCode == 200 && tripResponse.data != null) {
        final resData = tripResponse.data;
        Map<String, dynamic>? tripJson;
        if (resData is Map) {
          if (resData['data'] != null && resData['data'] is Map) {
            tripJson = Map<String, dynamic>.from(resData['data']);
          } else {
            tripJson = Map<String, dynamic>.from(resData);
          }
        }

        if (tripJson != null && mounted) {
          try {
            final historyData = HistoryData.fromJson(tripJson);

            // If the trip is already completed, open the completed ride summary/invoice
            if (historyData.isCompleted == 1) {
              Navigator.pushNamed(
                context,
                HistoryTripSummaryPage.routeName,
                arguments: TripHistoryPageArguments(
                  historyData: historyData,
                  historyIndex: 0,
                  pageNumber: 1,
                  isSupportTicketEnabled: 'false',
                ),
              );
              return;
            }

            // If the trip is active/ongoing, open the live Booking tracking screen (same as active order)
            if (userData != null) {
              final pickAddress = historyData.pickAddress.isNotEmpty
                  ? historyData.pickAddress
                  : _booking?.pickAddress ?? '';
              final pickLat =
                  (historyData.pickLat.isNotEmpty && historyData.pickLat != '0')
                      ? historyData.pickLat
                      : (_booking?.pickLat.isNotEmpty == true &&
                              _booking!.pickLat != '0')
                          ? _booking!.pickLat
                          : '0';
              final pickLng =
                  (historyData.pickLng.isNotEmpty && historyData.pickLng != '0')
                      ? historyData.pickLng
                      : (_booking?.pickLng.isNotEmpty == true &&
                              _booking!.pickLng != '0')
                          ? _booking!.pickLng
                          : '0';

              final dropAddress = historyData.dropAddress.isNotEmpty
                  ? historyData.dropAddress
                  : _booking?.dropAddress ?? '';
              final dropLat =
                  (historyData.dropLat.isNotEmpty && historyData.dropLat != '0')
                      ? historyData.dropLat
                      : (_booking?.dropLat.isNotEmpty == true &&
                              _booking!.dropLat != '0')
                          ? _booking!.dropLat
                          : '0';
              final dropLng =
                  (historyData.dropLng.isNotEmpty && historyData.dropLng != '0')
                      ? historyData.dropLng
                      : (_booking?.dropLng.isNotEmpty == true &&
                              _booking!.dropLng != '0')
                          ? _booking!.dropLng
                          : '0';

              String driverName = trip.driverName;
              String driverMobile = trip.driverMobile;
              if (historyData.driverDetail != null) {
                try {
                  if (historyData.driverDetail is DriverDetails) {
                    final dd = (historyData.driverDetail as DriverDetails).data;
                    if (dd.name.isNotEmpty) driverName = dd.name;
                    if (dd.mobile.isNotEmpty) driverMobile = dd.mobile;
                  } else if (historyData.driverDetail is Map) {
                    final dataMap = historyData.driverDetail['data'];
                    if (dataMap != null && dataMap is Map) {
                      if (dataMap['name'] != null &&
                          dataMap['name'].toString().isNotEmpty) {
                        driverName = dataMap['name'].toString();
                      }
                      if (dataMap['mobile'] != null &&
                          dataMap['mobile'].toString().isNotEmpty) {
                        driverMobile = dataMap['mobile'].toString();
                      }
                    }
                  }
                } catch (_) {}
              }

              final pickupAddressList = [
                AddressModel(
                  orderId: '1',
                  address: pickAddress,
                  lat: double.tryParse(pickLat) ?? 0.0,
                  lng: double.tryParse(pickLng) ?? 0.0,
                  name: driverName,
                  number: driverMobile,
                  isAirportLocation:
                      pickAddress.toLowerCase().contains('airport'),
                  pickup: true,
                )
              ];

              final List<AddressModel> stopAddressList = [];
              if (historyData.requestStops != null &&
                  historyData.requestStops!.data.isNotEmpty) {
                for (var i = 0;
                    i < historyData.requestStops!.data.length;
                    i++) {
                  final stop = historyData.requestStops!.data[i];
                  stopAddressList.add(AddressModel(
                    orderId: '${i + 2}',
                    address: stop.address,
                    lat: stop.latitude,
                    lng: stop.longitude,
                    name: stop.pocName,
                    number: stop.pocMobile,
                    instructions: stop.pocInstruction,
                    isAirportLocation:
                        stop.address.toLowerCase().contains('airport'),
                    pickup: false,
                  ));
                }
              } else if (dropAddress.isNotEmpty) {
                stopAddressList.add(AddressModel(
                  orderId: '2',
                  address: dropAddress,
                  lat: double.tryParse(dropLat) ?? 0.0,
                  lng: double.tryParse(dropLng) ?? 0.0,
                  name: driverName,
                  number: driverMobile,
                  isAirportLocation:
                      dropAddress.toLowerCase().contains('airport'),
                  pickup: false,
                ));
              }

              final mapType = await AppSharedPreference.getMapType();

              if (!mounted) return;
              await Navigator.pushNamed(
                context,
                BookingPage.routeName,
                arguments: BookingPageArguments(
                  picklat: pickLat,
                  picklng: pickLng,
                  droplat: dropLat,
                  droplng: dropLng,
                  pickupAddressList: pickupAddressList,
                  stopAddressList: stopAddressList,
                  userData: userData!,
                  transportType: historyData.transportType.isNotEmpty
                      ? historyData.transportType
                      : 'delivery',
                  polyString: historyData.polyLine,
                  distance:
                      ((double.tryParse(historyData.totalDistance) ?? 0.0) *
                              1000)
                          .toString(),
                  duration: historyData.totalTime.toString(),
                  requestId: historyData.id.isNotEmpty
                      ? historyData.id
                      : trip.requestId,
                  isOutstationRide: historyData.isOutStation == 1,
                  mapType: mapType.isNotEmpty ? mapType : 'google_map',
                ),
              );

              if (mounted) {
                _loadDetail();
              }
              return;
            }
          } catch (modelError) {
            debugPrint('Failed to navigate to BookingPage: $modelError');
          }
        }
      }

      if (mounted) {
        _showTripDetailSheet(trip);
      }
    } catch (e) {
      if (mounted) {
        CustomLoader.dismiss(context);
        debugPrint('Error fetching trip: $e');
        _showTripDetailSheet(trip);
      }
    }
  }

  void _showTripDetailSheet(BulkBookingTripItem trip) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (cont) {
        return Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: Theme.of(context).scaffoldBackgroundColor,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: Colors.grey[400],
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    trip.requestNumber.isNotEmpty
                        ? trip.requestNumber
                        : 'Trip ID: ${trip.requestId}',
                    style: GoogleFonts.inter(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: Theme.of(context).primaryColorDark,
                    ),
                  ),
                  BulkStatusBadge(
                    status: trip.tripStatus,
                    customLabel: trip.formattedStatus(context),
                  ),
                ],
              ),
              const Divider(height: 24),
              _buildDetailRow('Driver Name',
                  trip.driverName.isNotEmpty ? trip.driverName : 'Unassigned'),
              _buildDetailRow('Contact',
                  trip.driverMobile.isNotEmpty ? trip.driverMobile : 'N/A'),
              _buildDetailRow('Vehicle Plate',
                  trip.carNumber.isNotEmpty ? trip.carNumber : 'Pending'),
              _buildDetailRow('Start Time',
                  trip.tripStartTime.isNotEmpty ? trip.tripStartTime : 'Now'),
              _buildDetailRow(
                  'ETA Fare',
                  trip.requestEtaAmount != null
                      ? '₹${trip.requestEtaAmount}'
                      : 'Calculated upon trip completion'),
              const SizedBox(height: 20),
              if (trip.requestId.isNotEmpty) ...[
                SizedBox(
                  width: double.infinity,
                  height: 46,
                  child: ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Theme.of(context).primaryColor,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                    icon: const Icon(Icons.navigation_rounded, size: 18),
                    label: Text(AppLocalizations.of(context)!.viewRide,
                        style: const TextStyle(fontWeight: FontWeight.bold)),
                    onPressed: () {
                      Navigator.pop(cont);
                      _openTripDetail(trip);
                    },
                  ),
                ),
                const SizedBox(height: 10),
              ],
              SizedBox(
                width: double.infinity,
                child: OutlinedButton(
                  style: OutlinedButton.styleFrom(
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                  onPressed: () => Navigator.pop(cont),
                  child: Text(AppLocalizations.of(context)!.done),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildDetailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            child: Text(
              label,
              style: GoogleFonts.inter(
                fontSize: 13,
                color: Theme.of(context).hintColor,
              ),
            ),
          ),
          Flexible(
            child: Text(
              value,
              style: GoogleFonts.inter(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: Theme.of(context).primaryColorDark,
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          _booking != null ? _booking!.bookingNumber : AppLocalizations.of(context)!.bulkBookingDetails,
          style: GoogleFonts.inter(fontWeight: FontWeight.bold, fontSize: 17),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh_rounded),
            tooltip: 'Refresh',
            onPressed: _loadDetail,
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _errorMessage.isNotEmpty
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(Icons.error_outline,
                          size: 45, color: Colors.red),
                      const SizedBox(height: 12),
                      Text(_errorMessage,
                          style: GoogleFonts.inter(fontSize: 14)),
                      const SizedBox(height: 16),
                      ElevatedButton(
                        onPressed: _loadDetail,
                        child: Text(AppLocalizations.of(context)!.retryLoadingVehicles),
                      ),
                    ],
                  ),
                )
              : _booking == null
                  ? Center(child: Text(AppLocalizations.of(context)!.bookingDetailsNotAvailable))
                  : SafeArea(
                    child: RefreshIndicator(
                        onRefresh: _loadDetail,
                        child: SingleChildScrollView(
                          padding: const EdgeInsets.all(16),
                          physics: const AlwaysScrollableScrollPhysics(),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              // 1. Status & Fleet Assignment Progress
                              _buildProgressCard(isDark),
                              const SizedBox(height: 16),
                    
                              // 2. Route details
                              _buildRouteCard(isDark),
                              const SizedBox(height: 16),
                    
                              // 3. Booking specs & metadata
                              _buildBookingMetaCard(isDark),
                              const SizedBox(height: 20),
                    
                              // 4. Trips list
                              _buildTripsHeader(),
                              const SizedBox(height: 10),
                              _buildTripsList(),
                              const SizedBox(height: 24),
                    
                              // 5. Cancel Button (Only if pending)
                              if (_booking!.isPending) _buildCancelButton(),
                              const SizedBox(height: 30),
                            ],
                          ),
                        ),
                      ),
                  ),
    );
  }

  Widget _buildProgressCard(bool isDark) {
    final b = _booking!;
    final total = b.noOfVehicles > 0 ? b.noOfVehicles : 1;
    final assigned = b.driversAssigned;
    final progress = (assigned / total).clamp(0.0, 1.0);

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(16),
        border:
            Border.all(color: Theme.of(context).dividerColor.withOpacity(0.6)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(isDark ? 0.2 : 0.04),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header row with Booking number and Status
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Flexible(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${AppLocalizations.of(context)!.booking} #${b.bookingNumber}',
                      style: GoogleFonts.inter(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: Theme.of(context).primaryColorDark,
                      ),
                    ),
                    if (b.createdAt.isNotEmpty)
                      Text(
                        b.createdAt,
                        style: GoogleFonts.inter(
                          fontSize: 12,
                          color: Theme.of(context).hintColor,
                        ),
                      ),
                  ],
                ),
              ),
              BulkStatusBadge(
                status: b.status,
                customLabel: b.statusLabel,
                isLarge: true,
              ),
            ],
          ),

          const Divider(height: 24),

          // Progress visualizer
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Icon(Icons.person_pin,
                      size: 18, color: Theme.of(context).primaryColor),
                  const SizedBox(width: 6),
                  Text(
                    AppLocalizations.of(context)!.driversAssigned,
                    style: GoogleFonts.inter(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
              Text(
                '$assigned / $total',
                style: GoogleFonts.inter(
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                  color: Theme.of(context).primaryColor,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: LinearProgressIndicator(
              value: progress,
              minHeight: 10,
              backgroundColor: isDark ? Colors.grey[800] : Colors.grey[200],
              valueColor: AlwaysStoppedAnimation<Color>(
                assigned == total
                    ? Colors.green
                    : Theme.of(context).primaryColor,
              ),
            ),
          ),
          const SizedBox(height: 12),

          // Trips created info
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                '${AppLocalizations.of(context)!.tripsCreated}:',
                style: GoogleFonts.inter(
                  fontSize: 12,
                  color: Theme.of(context).hintColor,
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: isDark ? Colors.grey[800] : Colors.grey[200],
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(
                  '${b.tripsCreated} / $total ${AppLocalizations.of(context)!.tripsCreated}',
                  style: GoogleFonts.inter(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: Theme.of(context).primaryColorDark,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildRouteCard(bool isDark) {
    final b = _booking!;
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(14),
        border:
            Border.all(color: Theme.of(context).dividerColor.withOpacity(0.6)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            AppLocalizations.of(context)!.routeDetails,
            style: GoogleFonts.inter(
              fontSize: 14,
              fontWeight: FontWeight.bold,
              color: Theme.of(context).primaryColorDark,
            ),
          ),
          const SizedBox(height: 12),
          // Pickup
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Icon(Icons.location_on, color: Colors.green, size: 20),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      AppLocalizations.of(context)!.pickupAddressRequired.replaceAll('*', '').trim(),
                      style: GoogleFonts.inter(
                        fontSize: 11,
                        color: Theme.of(context).hintColor,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    Text(
                      b.pickAddress.isNotEmpty
                          ? b.pickAddress
                          : 'Location specified',
                      style: GoogleFonts.inter(
                        fontSize: 13,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          if (b.dropAddress.isNotEmpty) ...[
            Padding(
              padding: const EdgeInsets.only(left: 10.0),
              child: Container(
                width: 1.5,
                height: 20,
                color: Colors.grey[400],
              ),
            ),
            // Drop
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Icon(Icons.flag_rounded, color: Colors.red, size: 20),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        AppLocalizations.of(context)!.dropAddressRequired.replaceAll('*', '').trim(),
                        style: GoogleFonts.inter(
                          fontSize: 11,
                          color: Theme.of(context).hintColor,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      Text(
                        b.dropAddress,
                        style: GoogleFonts.inter(
                          fontSize: 13,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ],
          if (b.drops.isNotEmpty) ...[
            const Divider(height: 24),
            Text(
              '${AppLocalizations.of(context)!.specificDropsForVehicles} (${b.drops.length}):',
              style: GoogleFonts.inter(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: Theme.of(context).primaryColorDark,
              ),
            ),
            const SizedBox(height: 8),
            ...b.drops.asMap().entries.map((entry) {
              final idx = entry.key + 1;
              final drop = entry.value;
              return Padding(
                padding: const EdgeInsets.only(bottom: 6.0),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 6, vertical: 2),
                      decoration: BoxDecoration(
                        color: Theme.of(context)
                            .primaryColor
                            .withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: Text(
                        '#$idx',
                        style: GoogleFonts.inter(
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                          color: Theme.of(context).primaryColor,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        drop.dropAddress,
                        style: GoogleFonts.inter(
                          fontSize: 12,
                          color: Theme.of(context).primaryColorDark,
                        ),
                      ),
                    ),
                  ],
                ),
              );
            }),
          ],
        ],
      ),
    );
  }

  Widget _buildBookingMetaCard(bool isDark) {
    final b = _booking!;
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(14),
        border:
            Border.all(color: Theme.of(context).dividerColor.withOpacity(0.6)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            AppLocalizations.of(context)!.bookingSpecifications,
            style: GoogleFonts.inter(
              fontSize: 14,
              fontWeight: FontWeight.bold,
              color: Theme.of(context).primaryColorDark,
            ),
          ),
          const SizedBox(height: 10),
          _buildDetailRow(
              AppLocalizations.of(context)!.vehicleType,
              b.vehicleTypeName.isNotEmpty ? b.vehicleTypeName : b.vehicleType),
          _buildDetailRow(
              AppLocalizations.of(context)!.fleetSize,
              '${b.noOfVehicles} ${AppLocalizations.of(context)!.vehicles}'),
          if (b.tripStartTime.isNotEmpty)
            _buildDetailRow(AppLocalizations.of(context)!.scheduledStartTime, b.tripStartTime),
          _buildDetailRow(
            AppLocalizations.of(context)!.paymentMethod.replaceAll('5. ', ''),
            b.paymentOpt == 0
                ? AppLocalizations.of(context)!.onlineCardNetBanking
                : b.paymentOpt == 2
                    ? 'Wallet'
                    : AppLocalizations.of(context)!.cashOnDeliverySettlement,
          ),
          if (b.goodsTypeName.isNotEmpty)
            _buildDetailRow(
              AppLocalizations.of(context)!.goodsQuantity,
              '${b.goodsTypeName} ${b.goodsTypeQuantity.isNotEmpty ? '(${b.goodsTypeQuantity})' : ''}',
            ),
          if (b.gstin.isNotEmpty) _buildDetailRow(AppLocalizations.of(context)!.gstinLabel, b.gstin),
          if (b.note.isNotEmpty) ...[
            const Divider(height: 16),
            Text(
              '${AppLocalizations.of(context)!.adminNote}:',
              style: GoogleFonts.inter(
                fontSize: 12,
                color: Theme.of(context).hintColor,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              b.note,
              style:
                  GoogleFonts.inter(fontSize: 13, fontStyle: FontStyle.italic),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildTripsHeader() {
    final tripsCount = _booking?.trips.length ?? 0;
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Row(
          children: [
            Icon(Icons.local_shipping,
                size: 20, color: Theme.of(context).primaryColor),
            const SizedBox(width: 8),
            Text(
              '${AppLocalizations.of(context)!.tripsAndDrivers} ($tripsCount)',
              style: GoogleFonts.inter(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: Theme.of(context).primaryColorDark,
              ),
            ),
          ],
        ),
        if (tripsCount > 0)
          Text(
            AppLocalizations.of(context)!.viewRide,
            style: GoogleFonts.inter(
              fontSize: 11,
              color: Theme.of(context).hintColor,
            ),
          ),
      ],
    );
  }

  Widget _buildTripsList() {
    final trips = _booking?.trips ?? [];

    if (trips.isEmpty) {
      return Container(
        width: double.infinity,
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          color: Theme.of(context).cardColor,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
              color: Theme.of(context).dividerColor.withOpacity(0.6)),
        ),
        child: Column(
          children: [
            Icon(Icons.hourglass_empty_rounded,
                size: 38, color: Theme.of(context).hintColor),
            const SizedBox(height: 10),
            Text(
              AppLocalizations.of(context)!.noTripsCreatedYet,
              style: GoogleFonts.inter(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: Theme.of(context).primaryColorDark,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              AppLocalizations.of(context)!.adminReviewingSoon,
              textAlign: TextAlign.center,
              style: GoogleFonts.inter(
                fontSize: 12,
                color: Theme.of(context).hintColor,
              ),
            ),
          ],
        ),
      );
    }

    return Column(
      children: trips.map((trip) {
        return BulkTripCard(
          trip: trip,
          onTap: () => _openTripDetail(trip),
        );
      }).toList(),
    );
  }

  Widget _buildCancelButton() {
    return SizedBox(
      width: double.infinity,
      height: 48,
      child: OutlinedButton.icon(
        style: OutlinedButton.styleFrom(
          foregroundColor: Colors.red,
          side: const BorderSide(color: Colors.red, width: 1.5),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
        icon: const Icon(Icons.cancel_outlined, size: 20),
        label: Text(
          AppLocalizations.of(context)!.cancelBooking,
          style: GoogleFonts.inter(fontWeight: FontWeight.bold, fontSize: 14),
        ),
        onPressed: _cancelBooking,
      ),
    );
  }
}
