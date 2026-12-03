import "dart:async";
import "package:audioplayers/audioplayers.dart";
import "package:cached_network_image/cached_network_image.dart";
import "package:firebase_database/firebase_database.dart";
import "package:flutter/material.dart";
import "package:flutter_bloc/flutter_bloc.dart";
import "package:intl/intl.dart";
import "package:restart_tagxi/common/pickup_icon.dart";
import "package:restart_tagxi/features/account/application/acc_bloc.dart";

import "../../../../../../common/common.dart";
import "../../../../../../core/utils/custom_appbar.dart";
import "../../../../../../core/utils/custom_button.dart";
import "../../../../../../core/utils/custom_loader.dart";
import "../../../../../../core/utils/custom_text.dart";
import "../../../../../../l10n/app_localizations.dart";
import "../../../../application/booking_bloc.dart";
import "../../review/page/review_page.dart";
import "../widget/add_tip_widget.dart";
import "../../booking/widget/user_trip_fare_breakdown_widget.dart";

import "package:restart_tagxi/features/home/domain/models/user_details_model.dart";

class InvoicePage extends StatefulWidget {
  static const String routeName = '/invoicePage';
  final InvoicePageArguments arg;

  const InvoicePage({super.key, required this.arg});

  @override
  State<InvoicePage> createState() => _InvoicePageState();
}

class _InvoicePageState extends State<InvoicePage> {
  final AudioPlayer _audioPlayer = AudioPlayer();
  bool _hasPlayedAudio = false;
  StreamSubscription<DatabaseEvent>? _invoiceFirebaseSubscription;
  bool _isPaid = false;
  String _selectedPaymentMethod = 'cash';

  @override
  void initState() {
    super.initState();
    final req = widget.arg.requestData;
    _isPaid = req.isPaid == 1;
    _selectedPaymentMethod =
        (req.paymentOpt == '1' || req.paymentType == 'cash')
            ? 'cash'
            : 'online';

    _invoiceFirebaseSubscription = FirebaseDatabase.instance
        .ref('requests/${widget.arg.requestData.id}')
        .onValue
        .listen((event) {
      if (!mounted) return;
      if (event.snapshot.value != null && event.snapshot.value is Map) {
        final map = Map<String, dynamic>.from(event.snapshot.value as Map);
        final isPaidVal = map['is_paid'] == 1 ||
            map['is_paid'] == '1' ||
            map['is_user_paid'] == true ||
            map['is_user_paid'] == 'true' ||
            map['is_payment_received'] == true;
        if (isPaidVal && !_isPaid) {
          setState(() {
            _isPaid = true;
          });
        }
        if (map['payment_method'] != null) {
          final pMethod = map['payment_method'].toString().toLowerCase();
          if (pMethod == 'cash' || pMethod == 'online') {
            setState(() {
              _selectedPaymentMethod = pMethod;
            });
          }
        }
      }
    });
  }

  Future<void> _playAudio() async {
    try {
      await _audioPlayer.play(AssetSource('audio/thank_you.mp3'));
    } catch (e) {
      debugPrint('Error playing audio: $e');
    }
  }

  @override
  void dispose() {
    _invoiceFirebaseSubscription?.cancel();
    _audioPlayer.dispose();
    super.dispose();
  }

  String _formatTripDateTime(OnTripRequestData data) {
    DateTime? dt;
    final candidates = [
      data.tripStartTime,
      data.convertedTripStartTime?.toString(),
      data.arrivedAt,
      data.acceptedAt,
      data.convertedCreatedAt,
    ];
    for (final c in candidates) {
      if (c != null && c.isNotEmpty && c != 'null') {
        try {
          dt = DateTime.tryParse(c);
          if (dt != null) break;
        } catch (_) {}
      }
    }
    dt ??= DateTime.now();

    final day = dt.day;
    String suffix = 'th';
    if (day >= 11 && day <= 13) {
      suffix = 'th';
    } else {
      switch (day % 10) {
        case 1:
          suffix = 'st';
          break;
        case 2:
          suffix = 'nd';
          break;
        case 3:
          suffix = 'rd';
          break;
        default:
          suffix = 'th';
          break;
      }
    }
    final month = DateFormat('MMM').format(dt);
    final time = DateFormat('hh:mm a').format(dt);
    return '$day$suffix $month $time';
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return BlocProvider(
      create: (context) =>
          BookingBloc()..add(InvoiceInitEvent(arg: widget.arg)),
      child: BlocListener<BookingBloc, BookingState>(
        listener: (context, state) {
          final bookingBloc = context.read<BookingBloc>();

          if (!_hasPlayedAudio &&
              bookingBloc.requestBillData != null &&
              bookingBloc.requestData != null) {
            _hasPlayedAudio = true;
            _playAudio();
          }

          if (state is ShowAddTipState) {
            WidgetsBinding.instance.addPostFrameCallback(
              (timeStamp) {
                if (bookingBloc.requestData!.paymentOpt != '2') {
                  showDialog(
                    context: context,
                    barrierDismissible: false,
                    builder: (_) {
                      return AddTipWidget(
                        cont: context,
                        requestId: bookingBloc.requestData!.id,
                        minimumTipAmount:
                            bookingBloc.requestData!.minimumTipAmount,
                        currencySymbol: bookingBloc
                            .requestBillData!.requestedCurrencySymbol,
                        totalAmount: bookingBloc.requestBillData!.totalAmount,
                        rideRepository: widget.arg.rideRepository,
                      );
                    },
                  );
                }
              },
            );
          } else if (state is TipsAddedState) {
            widget.arg.requestBillData = state.requestBillData;
          }
        },
        child: BlocBuilder<BookingBloc, BookingState>(
          builder: (context, state) {
            final bookingBloc = context.read<BookingBloc>();
            final requestBillData = bookingBloc.requestBillData;

            if (!_hasPlayedAudio &&
                requestBillData != null &&
                bookingBloc.requestData != null) {
              _hasPlayedAudio = true;
              _playAudio();
            }

            return (requestBillData != null && bookingBloc.requestData != null)
                ? SafeArea(
                    child: Scaffold(
                      resizeToAvoidBottomInset: false,
                      appBar: CustomAppBar(
                        automaticallyImplyLeading: false,
                        centerTitle: true,
                        title: AppLocalizations.of(context)!.tripDetails,
                      ),
                      body: SingleChildScrollView(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 16, vertical: 12),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // Section 1: Fare Details Heading
                            Text(
                              AppLocalizations.of(context)!.fareDetails,
                              style: Theme.of(context)
                                  .textTheme
                                  .titleMedium
                                  ?.copyWith(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 16,
                                    color: Theme.of(context).primaryColorDark,
                                  ),
                            ),
                            const SizedBox(height: 8),

                            // Fare Ledger Card + Breakdown + RCM GST Box
                            FareLedgerWidget(
                              requestBillData: requestBillData,
                              requestData: bookingBloc.requestData!,
                              gstin: widget.arg.gstin ??
                                  bookingBloc.requestData!.gstin ??
                                  bookingBloc.gstin,
                              gstFirmName: widget.arg.gstFirmName ??
                                  bookingBloc.requestData!.gstFirmName ??
                                  bookingBloc.gstFirmName,
                              selectedPaymentMethod: _selectedPaymentMethod,
                            ),

                            const SizedBox(height: 16),

                            // Section 2: Payment Method Selection (Prominent & Easy to switch)
                            _buildPaymentMethodCard(
                                context, bookingBloc, isDark),

                            const SizedBox(height: 20),

                            // Section 3: Trip Summary Heading
                            Text(
                              AppLocalizations.of(context)!.tripSummary,
                              style: Theme.of(context)
                                  .textTheme
                                  .titleMedium
                                  ?.copyWith(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 16,
                                    color: Theme.of(context).primaryColorDark,
                                  ),
                            ),
                            const SizedBox(height: 8),

                            // Card A: Driver & Locations
                            _buildDriverAndLocationsCard(
                                context, bookingBloc, isDark),

                            const SizedBox(height: 12),

                            // Card B: Vehicle, Trip Type & Stats
                            _buildVehicleAndStatsCard(
                                context, bookingBloc, isDark),

                            const SizedBox(height: 12),

                            // Card C: Trip ID & Ratings
                            _buildTripIdAndRatingsCard(
                                context, bookingBloc, isDark),

                            const SizedBox(height: 24),
                          ],
                        ),
                      ),
                      bottomNavigationBar: SafeArea(
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 16, vertical: 10),
                          child: Builder(
                            builder: (context) {
                              final bill = bookingBloc.requestBillData ??
                                  widget.arg.requestBillData;
                              final requestData = bookingBloc.requestData ??
                                  widget.arg.requestData;
                              final symbol = bill.requestedCurrencySymbol.isNotEmpty
                                  ? bill.requestedCurrencySymbol
                                  : '₹';
                              final double addedLocationCharge = bill.addedLocationCharge > 0
                                  ? bill.addedLocationCharge
                                  : requestData.calculatedAddedLocationCharge;
                              final double rawTotal = double.tryParse(bill.totalAmount) ?? 0.0;
                              final double totalAmount =
                                  (bill.addedLocationCharge <= 0 && addedLocationCharge > 0)
                                      ? rawTotal + addedLocationCharge
                                      : rawTotal;
                              final double tips = double.tryParse(bill.driverTips) ?? 0.0;
                              final double finalTotal = totalAmount + tips;

                              final double payableFare = (bill.tripFareDetails != null &&
                                      bill.tripFareDetails!['final_fare'] != null)
                                  ? ((bill.tripFareDetails!['final_fare'] as num).toDouble())
                                  : (bill.tripFareDetails != null &&
                                          bill.tripFareDetails!['total'] != null)
                                      ? ((bill.tripFareDetails!['total'] as num).toDouble())
                                      : finalTotal;

                              final String rideFare = (payableFare % 1 == 0)
                                  ? payableFare.toInt().toString()
                                  : payableFare.toStringAsFixed(2);

                              if (_isPaid) {
                                return CustomButton(
                                  width: double.infinity,
                                  buttonName: AppLocalizations.of(context)!
                                      .paymentCompletedProceedReview,
                                  buttonColor: AppColors.green,
                                  onTap: () {
                                    Navigator.pushNamed(
                                      context,
                                      ReviewPage.routeName,
                                      arguments: ReviewPageArguments(
                                        requestId:
                                            bookingBloc.requestData?.id ??
                                                widget.arg.requestData.id,
                                        orderNo: bookingBloc
                                                .requestData?.requestNumber ??
                                            widget
                                                .arg.requestData.requestNumber,
                                        driverData: widget.arg.driverData,
                                      ),
                                    );
                                  },
                                );
                              }

                              if (_selectedPaymentMethod == 'online') {
                                return CustomButton(
                                  width: double.infinity,
                                  buttonName: "Pay Online ($symbol $rideFare)",
                                  onTap: () {
                                    _handleOnlinePayment(
                                        context, bookingBloc, rideFare);
                                  },
                                );
                              }

                              return CustomButton(
                                width: double.infinity,
                                buttonName:
                                    "Pay Cash to Driver ($symbol $rideFare)",
                                onTap: () {
                                  Navigator.pushNamed(
                                    context,
                                    ReviewPage.routeName,
                                    arguments: ReviewPageArguments(
                                      requestId: bookingBloc.requestData?.id ??
                                          widget.arg.requestData.id,
                                      orderNo: bookingBloc
                                              .requestData?.requestNumber ??
                                          widget.arg.requestData.requestNumber,
                                      driverData: widget.arg.driverData,
                                    ),
                                  );
                                },
                              );
                            },
                          ),
                        ),
                      ),
                    ),
                  )
                : Scaffold(
                    body: Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Loader(),
                          const SizedBox(height: 20),
                          MyText(
                            text: AppLocalizations.of(context)!.loading,
                            textStyle: Theme.of(context)
                                .textTheme
                                .bodyMedium!
                                .copyWith(
                                  fontSize: 14,
                                  color: Theme.of(context).primaryColorDark,
                                ),
                          )
                        ],
                      ),
                    ),
                  );
          },
        ),
      ),
    );
  }

  // Card A: Driver Name + Pickup & Drop Locations
  Widget _buildDriverAndLocationsCard(
      BuildContext context, BookingBloc bookingBloc, bool isDark) {
    final driver = widget.arg.driverData;
    final request = bookingBloc.requestData!;
    final size = MediaQuery.of(context).size;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          width: 1,
          color: isDark ? const Color(0xFF374151) : AppColors.borderColors,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Driver Row
          Row(
            children: [
              Container(
                height: 46,
                width: 46,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: isDark
                        ? const Color(0xFF4B5563)
                        : const Color(0xFFD1D5DB),
                    width: 1,
                  ),
                  color: isDark
                      ? const Color(0xFF374151)
                      : const Color(0xFFF3F4F6),
                ),
                child: driver.profilePicture.isNotEmpty
                    ? ClipRRect(
                        borderRadius: BorderRadius.circular(23),
                        child: CachedNetworkImage(
                          imageUrl: driver.profilePicture,
                          fit: BoxFit.cover,
                          errorWidget: (_, __, ___) => const Icon(
                            Icons.person,
                            size: 26,
                            color: Colors.grey,
                          ),
                        ),
                      )
                    : const Icon(
                        Icons.person,
                        size: 26,
                        color: Colors.grey,
                      ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Text(
                  driver.name.isNotEmpty
                      ? driver.name
                      : AppLocalizations.of(context)!.driver,
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontSize: 18,
                        fontWeight: FontWeight.w600,
                        color: Theme.of(context).primaryColorDark,
                      ),
                ),
              ),
            ],
          ),

          const SizedBox(height: 18),

          // Pickup Location
          Container(
            padding: EdgeInsets.symmetric(
              horizontal: size.width * 0.03,
              vertical: size.height * 0.015,
            ),
            decoration: BoxDecoration(
              color: Colors.green.withOpacity(0.05),
              borderRadius: BorderRadius.circular(8),
              border: Border.all(
                color: Colors.green.withOpacity(0.2),
                width: 1,
              ),
            ),
            child: Row(
              children: [
                const PickupIcon(),
                SizedBox(width: size.width * 0.03),
                Expanded(
                  child: Text(
                    request.pickAddress.isNotEmpty
                        ? request.pickAddress
                        : AppLocalizations.of(context)!.pickupLocation,
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          fontSize: 14,
                          color: Theme.of(context).primaryColorDark,
                        ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
          ),

          // Stops if any
          if (request.requestStops.data.isNotEmpty) ...[
            SizedBox(height: size.height * 0.01),
            ...request.requestStops.data.map(
              (stop) => Padding(
                padding: EdgeInsets.only(bottom: size.height * 0.01),
                child: Container(
                  padding: EdgeInsets.symmetric(
                    horizontal: size.width * 0.03,
                    vertical: size.height * 0.015,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.orange.withOpacity(0.05),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(
                      color: Colors.orange.withOpacity(0.2),
                      width: 1,
                    ),
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const DropIcon(),
                      SizedBox(width: size.width * 0.03),
                      Expanded(
                        child: Text(
                          stop.address,
                          style:
                              Theme.of(context).textTheme.bodyMedium?.copyWith(
                                    fontSize: 14,
                                    color: Theme.of(context).primaryColorDark,
                                  ),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],

          // Drop Location
          if (request.requestStops.data.isEmpty ||
              request.requestStops.data.last.address.trim().toLowerCase() !=
                  request.dropAddress.trim().toLowerCase())
            Container(
              padding: EdgeInsets.symmetric(
                horizontal: size.width * 0.03,
                vertical: size.height * 0.015,
              ),
              decoration: BoxDecoration(
                color: Colors.orange.withOpacity(0.05),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(
                  color: Colors.orange.withOpacity(0.2),
                  width: 1,
                ),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const DropIcon(),
                  SizedBox(width: size.width * 0.03),
                  Expanded(
                    child: Text(
                      request.dropAddress.isNotEmpty
                          ? request.dropAddress
                          : AppLocalizations.of(context)!.dropLocation,
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                            fontSize: 14,
                            color: Theme.of(context).primaryColorDark,
                          ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }

  // Card B: Vehicle Image & Type + Type of Trip & Date + Duration & Distance Stats
  Widget _buildVehicleAndStatsCard(
      BuildContext context, BookingBloc bookingBloc, bool isDark) {
    final request = bookingBloc.requestData!;
    final secondaryTextColor =
        isDark ? const Color(0xFF9CA3AF) : const Color(0xFF4B5563);

    String tripType = AppLocalizations.of(context)!.regular;
    if (request.isOutStation == '1') {
      tripType = AppLocalizations.of(context)!.outStation;
    } else if (request.isRental) {
      tripType = AppLocalizations.of(context)!.rental;
    }

    final formattedDate = _formatTripDateTime(request);

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          width: 1,
          color: isDark ? const Color(0xFF374151) : AppColors.borderColors,
        ),
      ),
      child: Column(
        children: [
          // Top Row: Vehicle on Left | Type of Trip on Right
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              // Vehicle Image & Label
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(
                    width: 90,
                    height: 52,
                    child: request.vehicleTypeImage.isNotEmpty
                        ? CachedNetworkImage(
                            imageUrl: request.vehicleTypeImage,
                            fit: BoxFit.contain,
                            errorWidget: (_, __, ___) => const Icon(
                              Icons.two_wheeler,
                              size: 40,
                              color: Color(0xFF1D4ED8),
                            ),
                          )
                        : const Icon(
                            Icons.two_wheeler,
                            size: 40,
                            color: Color(0xFF1D4ED8),
                          ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    request.vehicleTypeName.isNotEmpty
                        ? request.vehicleTypeName
                        : '2 Wheeler',
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          fontSize: 13,
                          fontWeight: FontWeight.bold,
                          color: Theme.of(context).primaryColorDark,
                        ),
                  ),
                ],
              ),

              // Type of Trip & Date
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    AppLocalizations.of(context)!.typeOfTrip,
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: Theme.of(context).primaryColorDark,
                        ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    tripType,
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                          color: Theme.of(context).primaryColorDark,
                        ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    formattedDate,
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          fontSize: 12.5,
                          color: secondaryTextColor,
                        ),
                  ),
                ],
              ),
            ],
          ),

          const SizedBox(height: 20),

          // Bottom Stats: Duration & Distance
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              // Duration
              Row(
                children: [
                  Icon(
                    Icons.adjust,
                    size: 18,
                    color: Theme.of(context).primaryColorDark,
                  ),
                  const SizedBox(width: 8),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        AppLocalizations.of(context)!.duration,
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                              fontSize: 13,
                              fontWeight: FontWeight.bold,
                              color: Theme.of(context).primaryColorDark,
                            ),
                      ),
                      Text(
                        '${request.totalTime} ${AppLocalizations.of(context)!.mins}',
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                              fontSize: 12,
                              color: secondaryTextColor,
                            ),
                      ),
                    ],
                  ),
                ],
              ),

              // Distance
              Row(
                children: [
                  Icon(
                    Icons.alt_route,
                    size: 18,
                    color: Theme.of(context).primaryColorDark,
                  ),
                  const SizedBox(width: 8),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        AppLocalizations.of(context)!.distance,
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                              fontSize: 13,
                              fontWeight: FontWeight.bold,
                              color: Theme.of(context).primaryColorDark,
                            ),
                      ),
                      Text(
                        '${request.totalDistance}${request.unit}',
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                              fontSize: 12,
                              color: secondaryTextColor,
                            ),
                      ),
                    ],
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }

  // Card C: Trip ID & Ratings
  Widget _buildTripIdAndRatingsCard(
      BuildContext context, BookingBloc bookingBloc, bool isDark) {
    final request = bookingBloc.requestData!;
    final driver = widget.arg.driverData;

    double ratingVal = double.tryParse(driver.rating) ?? 4.5;
    if (ratingVal <= 0) ratingVal = 4.5;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          width: 1,
          color: isDark ? const Color(0xFF374151) : AppColors.borderColors,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            AppLocalizations.of(context)!.tripId.toUpperCase(),
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                  color: Theme.of(context).primaryColorDark,
                ),
          ),
          const SizedBox(height: 2),
          Text(
            request.requestNumber.isNotEmpty
                ? request.requestNumber
                : 'TRIP_123456',
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                  color: Theme.of(context).primaryColorDark,
                ),
          ),
          const SizedBox(height: 16),
          Text(
            AppLocalizations.of(context)!.ratings,
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: Theme.of(context).primaryColorDark,
                ),
          ),
          const SizedBox(height: 6),
          Row(
            children: List.generate(5, (index) {
              IconData iconData;
              if (ratingVal >= index + 1) {
                iconData = Icons.star;
              } else if (ratingVal >= index + 0.5) {
                iconData = Icons.star_half;
              } else {
                iconData = Icons.star_border;
              }
              return Padding(
                padding: const EdgeInsets.only(right: 3),
                child: Icon(
                  iconData,
                  size: 20,
                  color: const Color(0xFF0284C7), // Sky blue as in mockup
                ),
              );
            }),
          ),
        ],
      ),
    );
  }

  Widget _buildPaymentMethodCard(
      BuildContext context, BookingBloc bookingBloc, bool isDark) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          width: 1,
          color: isDark ? const Color(0xFF374151) : AppColors.borderColors,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                AppLocalizations.of(context)!.paymentMethod,
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                      color: Theme.of(context).primaryColorDark,
                    ),
              ),
              if (_isPaid)
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: Colors.green.withAlpha((0.15 * 255).toInt()),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child:  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                   const   Icon(Icons.check_circle, size: 14, color: Colors.green),
                     const SizedBox(width: 4),
                      Text(
                        AppLocalizations.of(context)!.paid,
                        style:const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                          color: Colors.green,
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          ),
          const SizedBox(height: 12),
          // Option 1: Cash
          InkWell(
            onTap: _isPaid
                ? null
                : () {
                    if (_selectedPaymentMethod != 'cash') {
                      setState(() {
                        _selectedPaymentMethod = 'cash';
                      });
                      bookingBloc.add(ChangePaymentMethodEvent(
                        paymentMethod: 'cash',
                        requestData:
                            bookingBloc.requestData ?? widget.arg.requestData,
                      ));
                    }
                  },
            child: Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(10),
                border: Border.all(
                  color: _selectedPaymentMethod == 'cash'
                      ? Theme.of(context).primaryColor
                      : (isDark
                          ? const Color(0xFF374151)
                          : const Color(0xFFE5E7EB)),
                  width: _selectedPaymentMethod == 'cash' ? 1.5 : 1,
                ),
                color: _selectedPaymentMethod == 'cash'
                    ? Theme.of(context)
                        .primaryColor
                        .withAlpha((0.08 * 255).toInt())
                    : Colors.transparent,
              ),
              child: Row(
                children: [
                  Icon(
                    Icons.payments_outlined,
                    color: _selectedPaymentMethod == 'cash'
                        ? Theme.of(context).primaryColor
                        : Colors.grey,
                    size: 24,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          AppLocalizations.of(context)!.cashToDriver,
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                            color: Theme.of(context).primaryColorDark,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          AppLocalizations.of(context)!.payCashDirectlyDriver,
                          style: const TextStyle(
                            fontSize: 12,
                            color: AppColors.hintColor,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Icon(
                    _selectedPaymentMethod == 'cash'
                        ? Icons.radio_button_checked
                        : Icons.radio_button_off,
                    color: _selectedPaymentMethod == 'cash'
                        ? Theme.of(context).primaryColor
                        : Colors.grey,
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 10),
          // Option 2: Online
          InkWell(
            onTap: _isPaid
                ? null
                : () {
                    if (_selectedPaymentMethod != 'online') {
                      setState(() {
                        _selectedPaymentMethod = 'online';
                      });
                      bookingBloc.add(ChangePaymentMethodEvent(
                        paymentMethod: 'online',
                        requestData:
                            bookingBloc.requestData ?? widget.arg.requestData,
                      ));
                    }
                  },
            child: Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(10),
                border: Border.all(
                  color: _selectedPaymentMethod == 'online'
                      ? Theme.of(context).primaryColor
                      : (isDark
                          ? const Color(0xFF374151)
                          : const Color(0xFFE5E7EB)),
                  width: _selectedPaymentMethod == 'online' ? 1.5 : 1,
                ),
                color: _selectedPaymentMethod == 'online'
                    ? Theme.of(context)
                        .primaryColor
                        .withAlpha((0.08 * 255).toInt())
                    : Colors.transparent,
              ),
              child: Row(
                children: [
                  Icon(
                    Icons.credit_card,
                    color: _selectedPaymentMethod == 'online'
                        ? Theme.of(context).primaryColor
                        : Colors.grey,
                    size: 24,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          AppLocalizations.of(context)!.onlinePayment,
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                            color: Theme.of(context).primaryColorDark,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          AppLocalizations.of(context)!.payViaUpiCards,
                          style: const TextStyle(
                            fontSize: 12,
                            color: AppColors.hintColor,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Icon(
                    _selectedPaymentMethod == 'online'
                        ? Icons.radio_button_checked
                        : Icons.radio_button_off,
                    color: _selectedPaymentMethod == 'online'
                        ? Theme.of(context).primaryColor
                        : Colors.grey,
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _handleOnlinePayment(
      BuildContext context, BookingBloc bookingBloc, String totalAmount) {
    final accBloc = context.read<AccBloc>();
    final requestId = bookingBloc.requestData?.id ?? widget.arg.requestData.id;

    accBloc.add(
      RazorpayPayNowEventTrip(
        amount: totalAmount,
        requestId: requestId,
      ),
    );
  }
}

class FareLedgerWidget extends StatefulWidget {
  final RequestBillData requestBillData;
  final OnTripRequestData requestData;
  final String? gstin;
  final String? gstFirmName;
  final String? selectedPaymentMethod;

  const FareLedgerWidget({
    super.key,
    required this.requestBillData,
    required this.requestData,
    this.gstin,
    this.gstFirmName,
    this.selectedPaymentMethod,
  });

  static double calculateRideFare({
    required RequestBillData bill,
    required OnTripRequestData requestData,
  }) {
    final double addedLocationCharge = bill.addedLocationCharge > 0
        ? bill.addedLocationCharge
        : requestData.calculatedAddedLocationCharge;
    final double rawTotal = double.tryParse(bill.totalAmount) ?? 0.0;
    final double totalAmount =
        (bill.addedLocationCharge <= 0 && addedLocationCharge > 0)
            ? rawTotal + addedLocationCharge
            : rawTotal;

    final double serviceTax = bill.serviceTax;
    final double basePrice = bill.basePrice;
    final double distancePrice = bill.distancePrice;
    final double timePrice = bill.timePrice;
    final double waitingCharge = bill.waitingCharge;
    final double additionalChargesAmount = bill.additionalChargesAmount;
    final double airportSurgeFee = bill.airportSurgeFee;
    final double cancellationFee = bill.cancellationFee;
    final double adminCommision = bill.adminCommision;
    final double preferencePriceTotal = bill.preferencePriceTotal;
    final double promoDiscount = bill.promoDiscount;

    double rideFare = basePrice +
        distancePrice +
        timePrice +
        waitingCharge +
        additionalChargesAmount +
        airportSurgeFee +
        cancellationFee +
        preferencePriceTotal;

    if (rideFare <= 0) {
      rideFare = (totalAmount -
                  addedLocationCharge -
                  serviceTax -
                  adminCommision +
                  promoDiscount) >
              0
          ? (totalAmount -
              addedLocationCharge -
              serviceTax -
              adminCommision +
              promoDiscount)
          : (totalAmount - addedLocationCharge > 0
              ? totalAmount - addedLocationCharge
              : totalAmount);
    }

    return rideFare;
  }

  @override
  State<FareLedgerWidget> createState() => _FareLedgerWidgetState();
}

class _FareLedgerWidgetState extends State<FareLedgerWidget> {
  bool _isExpanded = false;

  @override
  Widget build(BuildContext context) {
    final bill = widget.requestBillData;
    final bookingBloc = context.read<BookingBloc>();
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final String symbol = bill.requestedCurrencySymbol.isNotEmpty
        ? bill.requestedCurrencySymbol
        : '₹';
    final double addedLocationCharge = bill.addedLocationCharge > 0
        ? bill.addedLocationCharge
        : widget.requestData.calculatedAddedLocationCharge;
    final int addedLocationCount = bill.addedLocationCount > 0
        ? bill.addedLocationCount
        : widget.requestData.calculatedAddedLocationCount;
    final double rawTotal = double.tryParse(bill.totalAmount) ?? 0.0;
    final double totalAmount =
        (bill.addedLocationCharge <= 0 && addedLocationCharge > 0)
            ? rawTotal + addedLocationCharge
            : rawTotal;
    final double tips = double.tryParse(bill.driverTips) ?? 0.0;
    final double finalTotal = totalAmount + tips;

    final double serviceTax = bill.serviceTax;
    final double waitingCharge = bill.waitingCharge;
    final double adminCommision = bill.adminCommision;
    final double promoDiscount = bill.promoDiscount;

    final double rideFare = FareLedgerWidget.calculateRideFare(
      bill: bill,
      requestData: widget.requestData,
    );

    final double convenienceFee = adminCommision;
    final double fareWithoutTax = rideFare + convenienceFee - promoDiscount;

    double rounding = finalTotal - (fareWithoutTax + serviceTax);
    if (rounding.abs() < 0.005) {
      rounding = 0.0;
    }

    String paymentTypeTitle = AppLocalizations.of(context)!.cash;
    if (widget.selectedPaymentMethod != null) {
      paymentTypeTitle = (widget.selectedPaymentMethod == 'online')
          ? '${AppLocalizations.of(context)!.online[0].toUpperCase()}${AppLocalizations.of(context)!.online.substring(1)}'
          : AppLocalizations.of(context)!.cash;
    } else if (widget.requestData.paymentOpt == '2' ||
        widget.requestData.paymentType.toLowerCase().contains('wallet') ||
        bookingBloc.selectedPaymentType == 'wallet') {
      paymentTypeTitle = AppLocalizations.of(context)!.wallet;
    } else if (widget.requestData.paymentOpt == '0' ||
        widget.requestData.paymentOpt == 'card' ||
        widget.requestData.paymentOpt == 'online' ||
        widget.requestData.paymentType.toLowerCase().contains('card') ||
        widget.requestData.paymentType.toLowerCase().contains('online') ||
        bookingBloc.selectedPaymentType == 'card' ||
        bookingBloc.selectedPaymentType == 'online') {
      paymentTypeTitle = '${AppLocalizations.of(context)!.online[0].toUpperCase()}${AppLocalizations.of(context)!.online.substring(1)}';
    } else if (widget.requestData.paymentTypeString.isNotEmpty &&
        widget.requestData.paymentTypeString.toLowerCase() != 'null') {
      paymentTypeTitle = widget.requestData.paymentTypeString;
    }

    // Check if user has added GSTIN
    final String effectiveGstin =
        (widget.gstin ?? widget.requestData.gstin ?? bookingBloc.gstin).trim();
    final bool hasGstin = effectiveGstin.isNotEmpty &&
        effectiveGstin.toLowerCase() != 'null' &&
        effectiveGstin != '0';

    final String effectiveFirmName = (widget.gstFirmName ??
            widget.requestData.gstFirmName ??
            bookingBloc.gstFirmName)
        .trim();
    final String firmName = (effectiveFirmName.isNotEmpty &&
            effectiveFirmName.toLowerCase() != 'null')
        ? effectiveFirmName
        : (widget.requestData.userDetail?.data.name ?? 'Zovez Shopping World');

    final tripFareDetails = bill.tripFareDetails ??
        widget.requestData.tripFareDetails ??
        UserTripFareBreakdownWidget.buildDefaultDetails(
          currency: symbol,
          totalFare: (totalAmount - waitingCharge - addedLocationCharge).clamp(0.0, double.infinity),
          waitingCharge: waitingCharge,
          waitingChargePerMin: bill.waitingChargePerMin > 0 ? bill.waitingChargePerMin : 3.5,
          waitingTimeMins: bill.calculatedWaitingTime,
          liveLocationCharge: addedLocationCharge,
          tips: tips,
        );

    return Column(
      children: [
        // Main Simplified Fare Breakdown
        UserTripFareBreakdownWidget(tripFareDetails: tripFareDetails),

        const SizedBox(height: 12),

        // Payment Details Box
        Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          decoration: BoxDecoration(
            color: Theme.of(context).cardColor,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(
              width: 1,
              color: isDark ? const Color(0xFF374151) : AppColors.borderColors,
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                AppLocalizations.of(context)!.paymentDetails,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      fontSize: 15,
                      fontWeight: FontWeight.bold,
                      color: Theme.of(context).primaryColorDark,
                    ),
              ),
              const SizedBox(height: 6),
              _buildFareRow(
                title: paymentTypeTitle,
                amount:
                    '$symbol ${(finalTotal % 1 == 0) ? finalTotal.toInt().toString() : finalTotal.toStringAsFixed(2)}',
                fontSize: 14,
              ),
            ],
          ),
        ),

        // Break Down Toggle Button
        const SizedBox(height: 8),
        Center(
          child: InkWell(
            onTap: () {
              setState(() {
                _isExpanded = !_isExpanded;
              });
            },
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 4, horizontal: 8),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Flexible(
                    child: Text(
                      _isExpanded
                          ? AppLocalizations.of(context)!.hideBreakdown
                          : AppLocalizations.of(context)!.breakDown,
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            color: isDark
                                ? const Color(0xFF9CA3AF)
                                : const Color(0xFF4B5563),
                          ),
                    ),
                  ),
                  const SizedBox(width: 5),
                  Icon(
                    _isExpanded ? Icons.arrow_drop_up : Icons.arrow_drop_down,
                    color: isDark
                        ? const Color(0xFF9CA3AF)
                        : const Color(0xFF4B5563),
                  )
                ],
              ),
            ),
          ),
        ),

        // Expanded Break Down Items
        if (_isExpanded) ...[
          const SizedBox(height: 8),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4),
            child: Column(
              children: [
                if (addedLocationCharge > 0) ...[
                  Builder(
                    builder: (context) {
                      final chargePerStop = (addedLocationCount > 0)
                          ? (addedLocationCharge / addedLocationCount)
                              .toStringAsFixed(0)
                          : '50';
                      final label = (addedLocationCount > 0)
                          ? '${AppLocalizations.of(context)!.addLocationChargeLiveTrips} ($addedLocationCount × $symbol$chargePerStop)'
                          : AppLocalizations.of(context)!.addLocationChargeLiveTrips;
                      return _buildFareRow(
                        title: label,
                        amount:
                            '$symbol ${addedLocationCharge.toStringAsFixed(1)}',
                        fontSize: 14,
                      );
                    },
                  ),
                  const SizedBox(height: 6),
                ],
                // _buildFareRow(
                //   title: AppLocalizations.of(context)!.locationChangeCharges,
                //   amount:
                //       '$symbol ${(additionalChargesAmount > 0 ? additionalChargesAmount : 0.0).toStringAsFixed(1)}',
                //   fontSize: 14,
                // ),
                // const SizedBox(height: 6),
                Builder(
                  builder: (context) {
                    final int waitTime = bill.calculatedWaitingTime;
                    String waitTitle = AppLocalizations.of(context)!.extraWaitingTimeCharges;
                    if (waitTime > 0) {
                      if (waitingCharge > 0) {
                        final double rate = waitingCharge / waitTime;
                        final String rateStr = (rate % 1 == 0)
                            ? rate.toInt().toString()
                            : rate.toStringAsFixed(1);
                        waitTitle =
                            '${AppLocalizations.of(context)!.extraWaitingTimeCharges} ($waitTime ${AppLocalizations.of(context)!.mins} × $symbol$rateStr)';
                      } else {
                        waitTitle =
                            '${AppLocalizations.of(context)!.extraWaitingTimeCharges} ($waitTime ${AppLocalizations.of(context)!.mins})';
                      }
                    }
                    return _buildFareRow(
                      title: waitTitle,
                      amount: '$symbol ${waitingCharge.toStringAsFixed(1)}',
                      fontSize: 14,
                    );
                  },
                ),
                // if (timePrice != 0) ...[
                //   const SizedBox(height: 6),
                //   _buildFareRow(
                //     title:
                //         '${AppLocalizations.of(context)!.timePrice} (${bill.totalTime.contains('min') ? bill.totalTime : '${bill.totalTime} mins'})',
                //     amount: '$symbol ${timePrice.toStringAsFixed(1)}',
                //     fontSize: 14,
                //   ),
                // ],
                // if (convenienceFee != 0) ...[
                //   const SizedBox(height: 6),
                //   _buildFareRow(
                //     title: AppLocalizations.of(context)!.convenienceFee,
                //     amount: '$symbol ${convenienceFee.toStringAsFixed(1)}',
                //     fontSize: 14,
                //   ),
                // ],
                // if (airportSurgeFee != 0) ...[
                //   const SizedBox(height: 6),
                //   _buildFareRow(
                //     title: AppLocalizations.of(context)!.airportSurgefee,
                //     amount: '$symbol ${airportSurgeFee.toStringAsFixed(1)}',
                //     fontSize: 14,
                //   ),
                // ],
                // if (cancellationFee != 0) ...[
                //   const SizedBox(height: 6),
                //   _buildFareRow(
                //     title: AppLocalizations.of(context)!.cancellationFee,
                //     amount: '$symbol ${cancellationFee.toStringAsFixed(1)}',
                //     fontSize: 14,
                //   ),
                // ],
                // if (preferencePriceTotal != 0) ...[
                //   const SizedBox(height: 6),
                //   _buildFareRow(
                //     title: AppLocalizations.of(context)!.preferenceTotal,
                //     amount: '$symbol ${preferencePriceTotal.toStringAsFixed(1)}',
                //     fontSize: 14,
                //   ),
                // ],
                if (tips > 0) ...[
                  const SizedBox(height: 6),
                  _buildFareRow(
                    title: AppLocalizations.of(context)!.tips,
                    amount: '$symbol ${tips.toStringAsFixed(1)}',
                    fontSize: 14,
                  ),
                ],
                if (promoDiscount != 0) ...[
                  const SizedBox(height: 6),
                  _buildFareRow(
                    title: AppLocalizations.of(context)!.discount,
                    amount: '-$symbol ${promoDiscount.toStringAsFixed(1)}',
                    fontSize: 14,
                  ),
                ],
                const SizedBox(height: 10),
                // Center(
                //   child: InkWell(
                //     onTap: () {
                //       setState(() {
                //         _isExpanded = false;
                //       });
                //     },
                //     child: Padding(
                //       padding: const EdgeInsets.symmetric(
                //           vertical: 4, horizontal: 8),
                //       child: Text(
                //         'Hide Break Down ^',
                //         style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                //               fontSize: 13,
                //               fontWeight: FontWeight.w600,
                //               color: isDark
                //                   ? const Color(0xFF9CA3AF)
                //                   : const Color(0xFF4B5563),
                //             ),
                //       ),
                //     ),
                //   ),
                // ),
              ],
            ),
          ),
        ],

        // RCM GST Declaration (if GSTIN was added)
        if (hasGstin)
          _buildRcmGstDisclaimerCard(
              context, firmName, finalTotal, symbol, isDark),
      ],
    );
  }

  Widget _buildFareRow({
    required String title,
    required String amount,
    bool isBold = false,
    double fontSize = 14,
  }) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          title,
          style: Theme.of(context).textTheme.bodyMedium!.copyWith(
                fontSize: fontSize,
                fontWeight: isBold ? FontWeight.w700 : FontWeight.w500,
                color: isBold
                    ? Theme.of(context).primaryColorDark
                    : (isDark
                        ? const Color(0xFFD1D5DB)
                        : const Color(0xFF374151)),
              ),
        ),
        Text(
          amount,
          style: Theme.of(context).textTheme.bodyMedium!.copyWith(
                fontSize: fontSize,
                fontWeight: isBold ? FontWeight.w700 : FontWeight.w500,
                color: isBold
                    ? Theme.of(context).primaryColorDark
                    : (isDark
                        ? const Color(0xFFD1D5DB)
                        : const Color(0xFF374151)),
              ),
        ),
      ],
    );
  }

  Widget _buildRcmGstDisclaimerCard(BuildContext context, String firmName,
      double finalTotal, String symbol, bool isDark) {
    final double gst5Percent = finalTotal * 0.05;
    final String formattedGst5 =
        '$symbol${gst5Percent.toStringAsFixed(2).padLeft(5, '0')}';

    return Container(
      margin: const EdgeInsets.only(top: 14),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF262010) : const Color(0xFFFFFDF5),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(
          color: const Color(0xFFFDB022),
          width: 1.2,
        ),
      ),
      child: IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Left Document Icon with Checkmark Badge
            Padding(
              padding: const EdgeInsets.only(top: 2, right: 10),
              child: Stack(
                clipBehavior: Clip.none,
                children: [
                  Container(
                    width: 38,
                    height: 44,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(6),
                      border: Border.all(
                        color: const Color(0xFF0091FF),
                        width: 2,
                      ),
                    ),
                    padding:
                        const EdgeInsets.symmetric(horizontal: 5, vertical: 6),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          width: 24,
                          height: 2,
                          color: const Color(0xFF0091FF),
                        ),
                        Container(
                          width: 24,
                          height: 2,
                          color: const Color(0xFF0091FF),
                        ),
                        Container(
                          width: 14,
                          height: 2,
                          color: const Color(0xFF0091FF),
                        ),
                      ],
                    ),
                  ),
                  Positioned(
                    bottom: -3,
                    right: -4,
                    child: Container(
                      decoration: BoxDecoration(
                        color: isDark
                            ? const Color(0xFF262010)
                            : const Color(0xFFFFFDF5),
                        shape: BoxShape.circle,
                      ),
                      padding: const EdgeInsets.all(1),
                      child: const Icon(
                        Icons.check_circle,
                        size: 16,
                        color: Color(0xFF0091FF),
                      ),
                    ),
                  ),
                ],
              ),
            ),

            // Vertical Amber Divider Line
            Container(
              width: 1.2,
              color: const Color(0xFFFDB022),
              margin: const EdgeInsets.only(right: 10),
            ),

            // Text Declaration
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    AppLocalizations.of(context)!
                        .reverseChargeMechanismGstDeclaration,
                    style: Theme.of(context).textTheme.bodySmall!.copyWith(
                          color: const Color(0xFF0091FF),
                          fontWeight: FontWeight.bold,
                          fontSize: 11.5,
                          height: 1.25,
                        ),
                  ),
                  const SizedBox(height: 5),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        '* ',
                        style: TextStyle(
                          color: Color(0xFF0091FF),
                          fontWeight: FontWeight.bold,
                          fontSize: 12,
                        ),
                      ),
                      Expanded(
                        child: RichText(
                          text: TextSpan(
                            style:
                                Theme.of(context).textTheme.bodySmall!.copyWith(
                                      color: isDark
                                          ? const Color(0xFFD1D5DB)
                                          : const Color(0xFF344054),
                                      fontSize: 11,
                                      height: 1.3,
                                    ),
                            children: [
                              TextSpan(
                                text: AppLocalizations.of(context)!
                                    .whetherGstIsPayableOnReverseChargeBasis,
                              ),
                              TextSpan(
                                text: AppLocalizations.of(context)!.yes,
                                style: const TextStyle(
                                  color: Color(0xFF0091FF),
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 5),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        '* ',
                        style: TextStyle(
                          color: Color(0xFF0091FF),
                          fontWeight: FontWeight.bold,
                          fontSize: 12,
                        ),
                      ),
                      Expanded(
                        child: _buildLiableToPayGstText(
                            context, firmName, formattedGst5, isDark),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLiableToPayGstText(
    BuildContext context,
    String firmName,
    String formattedGst5,
    bool isDark,
  ) {
    const firmMarker = '###FIRM###';
    const gstMarker = '###GST###';
    final rawText = AppLocalizations.of(context)!
        .theReceiptIsLiableToPayGst(firmMarker, gstMarker);
    final pattern = RegExp('(###FIRM###|###GST###)');
    final spans = <InlineSpan>[];
    int currentIndex = 0;

    for (final match in pattern.allMatches(rawText)) {
      if (match.start > currentIndex) {
        spans.add(TextSpan(
          text: rawText.substring(currentIndex, match.start),
        ));
      }
      if (match.group(0) == firmMarker) {
        spans.add(TextSpan(
          text: firmName,
          style: const TextStyle(fontWeight: FontWeight.bold),
        ));
      } else if (match.group(0) == gstMarker) {
        spans.add(TextSpan(
          text: formattedGst5,
          style: const TextStyle(fontWeight: FontWeight.bold),
        ));
      }
      currentIndex = match.end;
    }

    if (currentIndex < rawText.length) {
      spans.add(TextSpan(
        text: rawText.substring(currentIndex),
      ));
    }

    return Text.rich(
      TextSpan(
        style: Theme.of(context).textTheme.bodySmall!.copyWith(
              color: isDark ? const Color(0xFFD1D5DB) : const Color(0xFF344054),
              fontSize: 11,
              height: 1.3,
            ),
        children: spans,
      ),
    );
  }
}
