import 'dart:async';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:geolocator/geolocator.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:intl/intl.dart';
import '../../../../common/app_arguments.dart';
import '../../../../common/app_constants.dart';
import '../../../../common/local_data.dart';
import '../../../../common/widgets/add_gstin_bottom_sheet.dart';
import '../../../../core/network/endpoints.dart';
import '../../../../core/network/dio_provider_impl.dart';
import '../../../../core/utils/custom_loader.dart';
import '../../../../core/utils/custom_snack_bar.dart';
import '../../../../core/utils/functions.dart';
import '../../../../di/locator.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../bookingpage/data/repository/booking_api.dart';
import '../../../bookingpage/domain/models/eta_details_model.dart';
import '../../../bookingpage/domain/models/goods_type_model.dart';
import '../../../home/application/home_bloc.dart';
import '../../../home/application/usecase/home_usecases.dart';
import '../../data/models/bulk_booking_models.dart';
import '../../data/repository/bulk_booking_api.dart';
import 'bulk_booking_detail_page.dart';
import 'my_bulk_bookings_page.dart';

class VehicleDropEntry {
  final TextEditingController controller = TextEditingController();
  final FocusNode focusNode = FocusNode();
  double lat = 0.0;
  double lng = 0.0;
  List<dynamic> suggestions = [];
  bool isSearching = false;
  Timer? debounceTimer;

  void dispose() {
    controller.dispose();
    focusNode.dispose();
    debounceTimer?.cancel();
  }
}

class BulkBookingFormPage extends StatefulWidget {
  static const String routeName = '/bulkBookingForm';
  final BulkBookingFormArguments? arg;

  const BulkBookingFormPage({super.key, this.arg});

  @override
  State<BulkBookingFormPage> createState() => _BulkBookingFormPageState();
}

class _BulkBookingFormPageState extends State<BulkBookingFormPage> {
  final _formKey = GlobalKey<FormState>();
  final BulkBookingApi _bulkApi = BulkBookingApi();
  final BookingApi _bookingApi = BookingApi();

  // Controllers
  final TextEditingController _vehicleCountController =
      TextEditingController(text: '2');
  final TextEditingController _pickupController = TextEditingController();
  final TextEditingController _dropController = TextEditingController();
  final TextEditingController _goodsQtyController = TextEditingController();
  final TextEditingController _noteController = TextEditingController();

  // FocusNodes for Places Autocomplete
  final FocusNode _pickupFocusNode = FocusNode();
  final FocusNode _dropFocusNode = FocusNode();

  // Places Autocomplete State
  Timer? _debounceTimer;
  List<dynamic> _pickupSuggestions = [];
  List<dynamic> _dropSuggestions = [];
  bool _isSearchingPickup = false;
  bool _isSearchingDrop = false;

  // Different drop per vehicle state
  bool _useDifferentDrops = false;
  final List<VehicleDropEntry> _vehicleDrops = [];

  // Selected State
  String? _selectedZoneTypeId;
  String? _selectedVehicleName;
  String? _selectedVehicleImage;
  List<EtaDetails> _vehicleTypes = [];
  bool _isLoadingVehicles = false;

  double _pickLat = 0.0;
  double _pickLng = 0.0;
  double? _dropLat;
  double? _dropLng;
  String? _distance;
  String? _duration;

  // Schedule
  bool _isScheduleLater = false;
  DateTime? _scheduledDateTime;

  // Payment: 0 = online, 1 = cash (default), 2 = wallet
  int _paymentOpt = 1;

  // Goods
  List<GoodsTypeData> _goodsTypes = [];
  GoodsTypeData? _selectedGoodsType;
  bool _isLoadingGoods = false;

  // GST
  String _savedGstin = '';
  String _savedGstFirmName = '';
  bool _isLoadingGst = false;

  @override
  void initState() {
    super.initState();
    _initValuesFromArgs();
    _loadGstin();
    _loadGoodsTypes();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _checkAndInitCoordinatesFromBloc();
    });
  }

  Future<void> _checkAndInitCoordinatesFromBloc() async {
    try {
      final homeBloc = context.read<HomeBloc>();
      if (_pickLat == 0.0 && homeBloc.currentLatLng.latitude != 0.0) {
        _pickLat = homeBloc.currentLatLng.latitude;
        _pickLng = homeBloc.currentLatLng.longitude;
      }
      if (_pickupController.text.trim().isEmpty &&
          homeBloc.currentLocation.isNotEmpty) {
        _pickupController.text = homeBloc.currentLocation;
      }
    } catch (_) {}

    // Ensure current user location is used as default pickup if still empty or coordinates are 0.0
    if (_pickupController.text.trim().isEmpty || _pickLat == 0.0) {
      await _fetchAndSetCurrentUserLocationAsPickup();
    }

    if (_vehicleTypes.isEmpty && _pickLat != 0.0) {
      _loadVehicleTypes();
    }
  }

  Future<void> _fetchAndSetCurrentUserLocationAsPickup() async {
    try {
      double lat = 0.0;
      double lng = 0.0;

      // 1. Check AppConstants.currentLocations
      if (AppConstants.currentLocations.latitude != 0.0 &&
          AppConstants.currentLocations.longitude != 0.0) {
        lat = AppConstants.currentLocations.latitude;
        lng = AppConstants.currentLocations.longitude;
      }

      // 2. Fallback to Geolocator
      if (lat == 0.0 || lng == 0.0) {
        try {
          Position? pos = await Geolocator.getLastKnownPosition();
          pos ??= await Geolocator.getCurrentPosition(
            desiredAccuracy: LocationAccuracy.medium,
            timeLimit: const Duration(seconds: 4),
          );
          lat = pos.latitude;
          lng = pos.longitude;
        } catch (_) {}
      }

      if (lat != 0.0 && lng != 0.0) {
        if (mounted) {
          setState(() {
            _pickLat = lat;
            _pickLng = lng;
          });
        }

        // Reverse geocode to get human-readable street address
        final mapType = await AppSharedPreference.getMapType();
        final result = await serviceLocator<HomeUsecase>().getAddressFromLatLng(
          lat: lat,
          lng: lng,
          mapType: mapType.isNotEmpty ? mapType : 'google_map',
        );

        result.fold((_) {}, (address) {
          if (mounted &&
              address != null &&
              address.toString().trim().isNotEmpty) {
            setState(() {
              _pickupController.text = address.toString().trim();
            });
          }
        });
      }
    } catch (e) {
      debugPrint('Error getting current user location for pickup: $e');
    }
  }

  @override
  void dispose() {
    _debounceTimer?.cancel();
    _pickupFocusNode.dispose();
    _dropFocusNode.dispose();
    _vehicleCountController.dispose();
    _pickupController.dispose();
    _dropController.dispose();
    _goodsQtyController.dispose();
    _noteController.dispose();
    for (var entry in _vehicleDrops) {
      entry.dispose();
    }
    super.dispose();
  }

  void _initValuesFromArgs() {
    final arg = widget.arg;
    if (arg != null) {
      _selectedZoneTypeId = arg.selectedVehicleType;
      _selectedVehicleName = arg.selectedVehicleName;
      _selectedVehicleImage = arg.selectedVehicleImage;
      if (arg.pickupAddress != null) {
        _pickupController.text = arg.pickupAddress!;
      }
      if (arg.pickLat != null) _pickLat = arg.pickLat!;
      if (arg.pickLng != null) _pickLng = arg.pickLng!;
      if (arg.dropAddress != null) {
        _dropController.text = arg.dropAddress!;
      }
      _dropLat = arg.dropLat;
      _dropLng = arg.dropLng;
      _distance = arg.distance;
      _duration = arg.duration;

      if (arg.etaVehicleList != null && arg.etaVehicleList!.isNotEmpty) {
        try {
          _vehicleTypes = arg.etaVehicleList!.whereType<EtaDetails>().toList();
        } catch (_) {}
      }
    }
  }

  Future<void> _loadGstin() async {
    setState(() => _isLoadingGst = true);
    // Check local pref first
    String gstin = await AppSharedPreference.getGstin();
    String firmName = await AppSharedPreference.getGstFirmName();

    // Check user profile args
    if (gstin.isEmpty && widget.arg?.userData?.gstin != null) {
      gstin = widget.arg!.userData!.gstin!;
      firmName = widget.arg!.userData!.gstFirmName ?? '';
    }

    // If still empty, fetch from API
    if (gstin.isEmpty) {
      try {
        final res = await _bookingApi.getGstinApi();
        if (res.data != null && res.data['data'] != null) {
          final data = res.data['data'];
          if (data is Map) {
            gstin = (data['gstin'] ?? data['gst_number'] ?? '').toString();
            firmName =
                (data['gst_firm_name'] ?? data['firm_name'] ?? '').toString();
          } else if (data is String) {
            gstin = data;
          }
        }
        if (gstin.isNotEmpty) {
          await AppSharedPreference.setGstin(gstin);
          await AppSharedPreference.setGstFirmName(firmName);
        }
      } catch (e) {
        debugPrint('Error fetching GSTIN in bulk form: $e');
      }
    }

    if (mounted) {
      setState(() {
        _savedGstin = gstin;
        _savedGstFirmName = firmName;
        _isLoadingGst = false;
      });
    }
  }

  Future<void> _loadVehicleTypes() async {
    if (_pickLat == 0.0 || _pickLng == 0.0) return;
    setState(() => _isLoadingVehicles = true);
    try {
      final token = await AppSharedPreference.getToken();
      final authHeader = token.startsWith('Bearer ') ? token : 'Bearer $token';

      double? effectiveDropLat = _dropLat;
      double? effectiveDropLng = _dropLng;
      String effectiveDropAddress = _dropController.text;
      if (_useDifferentDrops && _vehicleDrops.isNotEmpty) {
        if (_vehicleDrops.first.lat != 0.0) {
          effectiveDropLat = _vehicleDrops.first.lat;
          effectiveDropLng = _vehicleDrops.first.lng;
        }
        if (_vehicleDrops.first.controller.text.isNotEmpty) {
          effectiveDropAddress = _vehicleDrops.first.controller.text;
        }
      }

      String distanceVal = _distance ?? '';
      String durationVal = _duration ?? '';
      if ((distanceVal.isEmpty || distanceVal == '0') &&
          effectiveDropLat != null &&
          effectiveDropLng != null) {
        final dist = calculateDistance(
          lat1: _pickLat,
          lon1: _pickLng,
          lat2: effectiveDropLat,
          lon2: effectiveDropLng,
        );
        distanceVal = dist.toStringAsFixed(2);
        durationVal = (dist * 2.5).ceil().toString();
        _distance = distanceVal;
        _duration = durationVal;
      }
      if (distanceVal.isEmpty) distanceVal = '1';
      if (durationVal.isEmpty) durationVal = '5';

      final response = await DioProviderImpl().post(
        ApiEndpoints.etaDetails,
        headers: {'Authorization': authHeader},
        body: FormData.fromMap({
          'pick_lat': _pickLat.toString(),
          'pick_lng': _pickLng.toString(),
          if (effectiveDropLat != null) 'drop_lat': effectiveDropLat.toString(),
          if (effectiveDropLng != null) 'drop_lng': effectiveDropLng.toString(),
          'ride_type': 1,
          'transport_type': 'delivery',
          'distance': distanceVal,
          'duration': durationVal,
          'polyline': '',
          'pick_address': _pickupController.text.isNotEmpty
              ? _pickupController.text
              : 'Pickup Location',
          'pick_short_address': _pickupController.text.isNotEmpty
              ? _pickupController.text.split(',')[0]
              : 'Pickup',
          'drop_address': effectiveDropAddress.isNotEmpty
              ? effectiveDropAddress
              : 'Drop Location',
          'drop_short_address': effectiveDropAddress.isNotEmpty
              ? effectiveDropAddress.split(',')[0]
              : 'Drop',
        }),
      );

      if (response.data != null && response.data['data'] != null) {
        final list = (response.data['data'] as List)
            .map((e) => EtaDetails.fromJson(e as Map<String, dynamic>))
            .toList();
        if (mounted) {
          setState(() {
            _vehicleTypes = list;
            if (list.isNotEmpty) {
              final exists =
                  list.any((e) => e.zoneTypeId == _selectedZoneTypeId);
              if (!exists ||
                  _selectedZoneTypeId == null ||
                  _selectedZoneTypeId!.isEmpty) {
                _selectedZoneTypeId = list.first.zoneTypeId;
                _selectedVehicleName = list.first.name;
                _selectedVehicleImage = list.first.vehicleIcon.isNotEmpty
                    ? list.first.vehicleIcon
                    : list.first.icon;
              }
            }
          });
        }
      }
    } catch (e) {
      debugPrint('Error loading vehicles for bulk: $e');
    } finally {
      if (mounted) setState(() => _isLoadingVehicles = false);
    }
  }

  void _onAddressChanged(String query, bool isPickup) {
    _debounceTimer?.cancel();
    _debounceTimer = Timer(const Duration(milliseconds: 350), () {
      if (query.trim().length >= 3) {
        _searchPlaces(query.trim(), isPickup);
      } else {
        setState(() {
          if (isPickup) {
            _pickupSuggestions.clear();
            _isSearchingPickup = false;
          } else {
            _dropSuggestions.clear();
            _isSearchingDrop = false;
          }
        });
      }
    });
  }

  Future<void> _searchPlaces(String query, bool isPickup) async {
    setState(() {
      if (isPickup) {
        _isSearchingPickup = true;
      } else {
        _isSearchingDrop = true;
      }
    });

    try {
      final mapType = await AppSharedPreference.getMapType();
      final currentLatLng = LatLng(
        _pickLat != 0.0 ? _pickLat : 19.0760,
        _pickLng != 0.0 ? _pickLng : 72.8777,
      );

      final result = await serviceLocator<HomeUsecase>().getAutoCompletePlaces(
        input: query,
        mapType: mapType.isNotEmpty ? mapType : 'google_map',
        countryCode: null,
        enbleContryRestrictMap: '0',
        currentLatLng: currentLatLng,
      );

      result.fold(
        (failure) {
          debugPrint('Places autocomplete error: ${failure.message}');
          if (mounted) {
            setState(() {
              if (isPickup) {
                _pickupSuggestions.clear();
                _isSearchingPickup = false;
              } else {
                _dropSuggestions.clear();
                _isSearchingDrop = false;
              }
            });
          }
        },
        (places) {
          if (mounted) {
            setState(() {
              if (isPickup) {
                _pickupSuggestions = places is List ? List.from(places) : [];
                _isSearchingPickup = false;
              } else {
                _dropSuggestions = places is List ? List.from(places) : [];
                _isSearchingDrop = false;
              }
            });
          }
        },
      );
    } catch (e) {
      debugPrint('Places search exception: $e');
      if (mounted) {
        setState(() {
          if (isPickup) {
            _pickupSuggestions.clear();
            _isSearchingPickup = false;
          } else {
            _dropSuggestions.clear();
            _isSearchingDrop = false;
          }
        });
      }
    }
  }

  Future<void> _onSelectPlace(dynamic suggestion, bool isPickup) async {
    final String fullAddress = suggestion['description']?.toString() ??
        suggestion['display_name']?.toString() ??
        '';

    setState(() {
      if (isPickup) {
        _pickupController.text = fullAddress;
        _pickupSuggestions.clear();
        _isSearchingPickup = false;
      } else {
        _dropController.text = fullAddress;
        _dropSuggestions.clear();
        _isSearchingDrop = false;
      }
    });

    FocusScope.of(context).unfocus();

    double? lat;
    double? lng;

    if (suggestion['lat'] != null &&
        suggestion['lat'].toString().isNotEmpty &&
        suggestion['lat'].toString() != '0') {
      lat = double.tryParse(suggestion['lat'].toString());
      lng = double.tryParse(
          suggestion['lon']?.toString() ?? suggestion['lng']?.toString() ?? '');
    }

    if ((lat == null || lng == null) && suggestion['place_id'] != null) {
      try {
        final res = await serviceLocator<HomeUsecase>()
            .getAutoCompletePlaceLatLng(
                placeId: suggestion['place_id'].toString());
        res.fold(
          (err) => debugPrint('Error fetching LatLng for placeId: $err'),
          (latLng) {
            if (latLng is LatLng) {
              lat = latLng.latitude;
              lng = latLng.longitude;
            }
          },
        );
      } catch (e) {
        debugPrint('Exception in place LatLng: $e');
      }
    }

    if (mounted) {
      setState(() {
        if (isPickup && lat != null && lng != null) {
          _pickLat = lat!;
          _pickLng = lng!;
        } else if (!isPickup && lat != null && lng != null) {
          _dropLat = lat;
          _dropLng = lng;
          if (_pickLat != 0.0) {
            final dist = calculateDistance(
              lat1: _pickLat,
              lon1: _pickLng,
              lat2: lat!,
              lon2: lng!,
            );
            if (dist < 0.1) {
              showToast(
                isError: true,
                message: AppLocalizations.of(context)!.dropLocationSameAsPickup,
              );
            }
          }
        }
      });

      if (_pickLat != 0.0) {
        _loadVehicleTypes();
      }
    }
  }

  void _toggleDifferentDrops(bool value) {
    setState(() {
      _useDifferentDrops = value;
      if (_useDifferentDrops) {
        _syncVehicleDropsCount();
      }
    });
  }

  void _syncVehicleDropsCount() {
    if (!_useDifferentDrops) return;
    final count =
        (int.tryParse(_vehicleCountController.text) ?? 2).clamp(2, 100);
    while (_vehicleDrops.length < count) {
      _vehicleDrops.add(VehicleDropEntry());
    }
    while (_vehicleDrops.length > count) {
      final removed = _vehicleDrops.removeLast();
      removed.dispose();
    }
  }

  void _onVehicleDropChanged(int index, String query) {
    if (index >= _vehicleDrops.length) return;
    final entry = _vehicleDrops[index];
    entry.debounceTimer?.cancel();
    entry.debounceTimer = Timer(const Duration(milliseconds: 350), () {
      if (query.trim().length >= 3) {
        _searchVehicleDropPlaces(index, query.trim());
      } else {
        setState(() {
          entry.suggestions.clear();
          entry.isSearching = false;
        });
      }
    });
  }

  Future<void> _searchVehicleDropPlaces(int index, String query) async {
    if (index >= _vehicleDrops.length) return;
    final entry = _vehicleDrops[index];
    setState(() => entry.isSearching = true);

    try {
      final mapType = await AppSharedPreference.getMapType();
      final currentLatLng = LatLng(
        _pickLat != 0.0 ? _pickLat : 19.0760,
        _pickLng != 0.0 ? _pickLng : 72.8777,
      );

      final result = await serviceLocator<HomeUsecase>().getAutoCompletePlaces(
        input: query,
        mapType: mapType.isNotEmpty ? mapType : 'google_map',
        countryCode: null,
        enbleContryRestrictMap: '0',
        currentLatLng: currentLatLng,
      );

      result.fold(
        (failure) {
          if (mounted) {
            setState(() {
              entry.suggestions.clear();
              entry.isSearching = false;
            });
          }
        },
        (places) {
          if (mounted) {
            setState(() {
              entry.suggestions = places is List ? List.from(places) : [];
              entry.isSearching = false;
            });
          }
        },
      );
    } catch (_) {
      if (mounted) {
        setState(() {
          entry.suggestions.clear();
          entry.isSearching = false;
        });
      }
    }
  }

  Future<void> _onSelectVehicleDropPlace(int index, dynamic suggestion) async {
    if (index >= _vehicleDrops.length) return;
    final entry = _vehicleDrops[index];
    final String fullAddress = suggestion['description']?.toString() ??
        suggestion['display_name']?.toString() ??
        '';

    setState(() {
      entry.controller.text = fullAddress;
      entry.suggestions.clear();
      entry.isSearching = false;
    });

    FocusScope.of(context).unfocus();

    double? lat;
    double? lng;

    if (suggestion['lat'] != null &&
        suggestion['lat'].toString().isNotEmpty &&
        suggestion['lat'].toString() != '0') {
      lat = double.tryParse(suggestion['lat'].toString());
      lng = double.tryParse(
          suggestion['lon']?.toString() ?? suggestion['lng']?.toString() ?? '');
    }

    if ((lat == null || lng == null) && suggestion['place_id'] != null) {
      try {
        final res = await serviceLocator<HomeUsecase>()
            .getAutoCompletePlaceLatLng(
                placeId: suggestion['place_id'].toString());
        res.fold(
          (err) {},
          (point) {
            if (point is LatLng) {
              lat = point.latitude;
              lng = point.longitude;
            } else if (point != null && point is Map && point['lat'] != null && point['lng'] != null) {
              lat = double.tryParse(point['lat'].toString());
              lng = double.tryParse(point['lng'].toString());
            }
          },
        );
      } catch (_) {}
    }

    if (lat != null && lng != null) {
      setState(() {
        entry.lat = lat!;
        entry.lng = lng!;
      });
      if (_pickLat != 0.0) {
        final dist = calculateDistance(
          lat1: _pickLat,
          lon1: _pickLng,
          lat2: lat!,
          lon2: lng!,
        );
        if (dist < 0.1) {
          showToast(
            isError: true,
            message:
                '${AppLocalizations.of(context)!.dropLocationSameAsPickup} (${AppLocalizations.of(context)!.vehicle} #${index + 1})',
          );
        }
      }
    }
  }

  Future<void> _loadGoodsTypes() async {
    setState(() => _isLoadingGoods = true);
    try {
      final res = await _bookingApi.goodsTypeApi();
      if (res.data != null && res.data['data'] != null) {
        final list = (res.data['data'] as List)
            .map((e) => GoodsTypeData.fromJson(e as Map<String, dynamic>))
            .toList();
        if (mounted) {
          setState(() {
            _goodsTypes = list;
          });
        }
      }
    } catch (e) {
      debugPrint('Error loading goods types: $e');
    } finally {
      if (mounted) setState(() => _isLoadingGoods = false);
    }
  }

  void _showAddGstinSheet() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (modalContext) {
        return AddGSTINBottomSheet(
          initialGstin: _savedGstin,
          initialFirmName: _savedGstFirmName,
          onConfirm: (gstin, firmName) {
            setState(() {
              _savedGstin = gstin;
              _savedGstFirmName = firmName;
            });
          },
          onDelete: () {
            setState(() {
              _savedGstin = '';
              _savedGstFirmName = '';
            });
          },
        );
      },
    );
  }

  void _incrementVehicles() {
    int current = int.tryParse(_vehicleCountController.text) ?? 2;
    if (current < 100) {
      setState(() {
        _vehicleCountController.text = (current + 1).toString();
        _syncVehicleDropsCount();
      });
    }
  }

  void _decrementVehicles() {
    int current = int.tryParse(_vehicleCountController.text) ?? 2;
    if (current > 2) {
      setState(() {
        _vehicleCountController.text = (current - 1).toString();
        _syncVehicleDropsCount();
      });
    }
  }

  Future<void> _pickDateTime() async {
    final now = DateTime.now();
    final pickedDate = await showDatePicker(
      context: context,
      initialDate: now,
      firstDate: now,
      lastDate: now.add(const Duration(days: 30)),
    );
    if (pickedDate == null || !mounted) return;

    final pickedTime = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(now.add(const Duration(minutes: 30))),
    );
    if (pickedTime == null || !mounted) return;

    setState(() {
      _scheduledDateTime = DateTime(
        pickedDate.year,
        pickedDate.month,
        pickedDate.day,
        pickedTime.hour,
        pickedTime.minute,
      );
      _isScheduleLater = true;
    });
  }

  Future<void> _submitBulkBooking() async {
    if (_pickupController.text.trim().isEmpty) {
      showToast(isError: true, message: AppLocalizations.of(context)!.pleaseSpecifyPickupAddress);
      return;
    }

    if (!_useDifferentDrops && _dropController.text.trim().isEmpty) {
      showToast(isError: true, message: AppLocalizations.of(context)!.pleaseSpecifyDropAddress);
      return;
    }

    if (_useDifferentDrops) {
      for (int i = 0; i < _vehicleDrops.length; i++) {
        if (_vehicleDrops[i].controller.text.trim().isEmpty) {
          showToast(
            isError: true,
            message: '${AppLocalizations.of(context)!.dropAddressForVehicleRequired} ${AppLocalizations.of(context)!.vehicle} #${i + 1}',
          );
          return;
        }
      }
    }

    if (_selectedZoneTypeId == null || _selectedZoneTypeId!.isEmpty) {
      if (_vehicleTypes.isNotEmpty) {
        setState(() {
          _selectedZoneTypeId = _vehicleTypes.first.zoneTypeId;
          _selectedVehicleName = _vehicleTypes.first.name;
          _selectedVehicleImage = _vehicleTypes.first.vehicleIcon.isNotEmpty
              ? _vehicleTypes.first.vehicleIcon
              : _vehicleTypes.first.icon;
        });
      } else {
        showToast(
          isError: true,
          message:
              AppLocalizations.of(context)!.enterPickupDropToLoadVehicles,
        );
        return;
      }
    }

    final int count = int.tryParse(_vehicleCountController.text) ?? 0;
    if (count < 2 || count > 100) {
      showToast(
          isError: true, message: AppLocalizations.of(context)!.pleaseEnterBetween2And100);
      return;
    }

    if (_savedGstin.isEmpty) {
      _showGstinMissingDialog();
      return;
    }

    String? tripStartTime;
    if (_isScheduleLater && _scheduledDateTime != null) {
      tripStartTime =
          DateFormat('yyyy-MM-dd HH:mm:ss').format(_scheduledDateTime!);
    }

    List<BulkBookingDropItem>? dropsList;
    if (_useDifferentDrops && _vehicleDrops.isNotEmpty) {
      dropsList = [];
      for (int i = 0; i < _vehicleDrops.length; i++) {
        final entry = _vehicleDrops[i];
        final address = entry.controller.text.trim();
        if (address.isEmpty) {
          showToast(
            isError: true,
            message:
                '${AppLocalizations.of(context)!.dropAddressForVehicleRequired} ${AppLocalizations.of(context)!.vehicle} #${i + 1}',
          );
          return;
        }

        double dLat = entry.lat;
        double dLng = entry.lng;
        if ((dLat == 0.0 || dLng == 0.0) && entry.suggestions.isNotEmpty) {
          final firstSug = entry.suggestions.first;
          dLat = double.tryParse(firstSug['lat']?.toString() ?? '') ?? 0.0;
          dLng = double.tryParse(firstSug['lon']?.toString() ??
                  firstSug['lng']?.toString() ??
                  '') ??
              0.0;
        }

        if (dLat == 0.0 || dLng == 0.0) {
          showToast(
            isError: true,
            message:
                '${AppLocalizations.of(context)!.pleaseSelectDropFromSuggestions} ${AppLocalizations.of(context)!.vehicle} #${i + 1}',
          );
          return;
        }

        final distToPick = calculateDistance(
          lat1: _pickLat,
          lon1: _pickLng,
          lat2: dLat,
          lon2: dLng,
        );
        if (distToPick < 0.1) {
          showToast(
            isError: true,
            message:
                '${AppLocalizations.of(context)!.dropLocationSameAsPickup} (${AppLocalizations.of(context)!.vehicle} #${i + 1})',
          );
          return;
        }

        dropsList.add(BulkBookingDropItem(
          dropLat: dLat,
          dropLng: dLng,
          dropAddress: address,
        ));
      }
    } else {
      if (_dropLat == null ||
          _dropLng == null ||
          _dropLat == 0.0 ||
          _dropLng == 0.0) {
        showToast(
          isError: true,
          message: AppLocalizations.of(context)!.pleaseSelectValidDropLocation,
        );
        return;
      }
      final distToPick = calculateDistance(
        lat1: _pickLat,
        lon1: _pickLng,
        lat2: _dropLat!,
        lon2: _dropLng!,
      );
      if (distToPick < 0.1) {
        showToast(
          isError: true,
          message: AppLocalizations.of(context)!.dropLocationSameAsPickup,
        );
        return;
      }
    }

    final double? finalDropLat = _useDifferentDrops
        ? (dropsList != null && dropsList.isNotEmpty
            ? dropsList.first.dropLat
            : null)
        : _dropLat;
    final double? finalDropLng = _useDifferentDrops
        ? (dropsList != null && dropsList.isNotEmpty
            ? dropsList.first.dropLng
            : null)
        : _dropLng;
    final String? finalDropAddress = _useDifferentDrops
        ? (dropsList != null && dropsList.isNotEmpty
            ? dropsList.first.dropAddress
            : null)
        : _dropController.text.trim();

    if ((_distance == null || _distance!.isEmpty) &&
        _pickLat != 0.0 &&
        finalDropLat != null &&
        finalDropLng != null) {
      final dist = calculateDistance(
        lat1: _pickLat,
        lon1: _pickLng,
        lat2: finalDropLat,
        lon2: finalDropLng,
      );
      _distance = dist.toStringAsFixed(2);
      _duration = (dist * 2.5).ceil().toString();
    }

    final request = BulkBookingCreateRequest(
      vehicleType: _selectedZoneTypeId!,
      noOfVehicles: count,
      pickLat: _pickLat != 0.0 ? _pickLat : 19.0760,
      pickLng: _pickLng != 0.0 ? _pickLng : 72.8777,
      pickAddress: _pickupController.text.trim(),
      dropLat: finalDropLat,
      dropLng: finalDropLng,
      dropAddress: finalDropAddress,
      drops: dropsList != null && dropsList.isNotEmpty ? dropsList : null,
      distance: _distance,
      duration: _duration,
      tripStartTime: tripStartTime,
      paymentOpt: _paymentOpt,
      goodsTypeId: _selectedGoodsType?.id.toString(),
      goodsTypeQuantity: _goodsQtyController.text.trim().isNotEmpty
          ? _goodsQtyController.text.trim()
          : null,
      gstin: _savedGstin.isNotEmpty ? _savedGstin : null,
      gstFirmName: _savedGstFirmName.isNotEmpty ? _savedGstFirmName : null,
      note: _noteController.text.trim().isNotEmpty
          ? _noteController.text.trim()
          : null,
    );

    CustomLoader.loader(context);
    try {
      final response = await _bulkApi.createBulkBookingApi(request);
      if (mounted) CustomLoader.dismiss(context);

      if (response.statusCode == 200 || response.statusCode == 201) {
        final resData = response.data;
        dynamic bookingId;
        if (resData is Map) {
          if (resData['data'] != null && resData['data'] is Map) {
            bookingId =
                resData['data']['id'] ?? resData['data']['bulk_booking_id'];
          } else {
            bookingId = resData['id'] ?? resData['bulk_booking_id'];
          }
        }

        if (!mounted) return;
        _showSuccessDialog(bookingId);
      } else {
        if (!mounted) return;
        final msg =
            response.data?['message'] ?? AppLocalizations.of(context)!.failedToCreateBulkBooking;
        if (msg.toString().toLowerCase().contains('gst')) {
          _showGstinMissingDialog();
        } else {
          showToast(isError: true, message: msg.toString());
        }
      }
    } catch (e) {
      if (mounted) {
        CustomLoader.dismiss(context);
        debugPrint('Bulk booking submission error: $e');
        showToast(
            isError: true,
            message: AppLocalizations.of(context)!.failedToSubmitBulkBooking);
      }
    }
  }

  void _showGstinMissingDialog() {
    showDialog(
      context: context,
      builder: (cont) {
        return AlertDialog(
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          title: Row(
            children: [
              Icon(Icons.verified_user_outlined,
                  color: Theme.of(context).primaryColor),
              const SizedBox(width: 8),
              Text(
                AppLocalizations.of(context)!.gstinRequiredTitle,
                style: GoogleFonts.inter(fontWeight: FontWeight.bold),
              ),
            ],
          ),
          content: Text(
            AppLocalizations.of(context)!.gstinRequiredDesc,
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(cont),
              child: Text(AppLocalizations.of(context)!.cancel),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: Theme.of(context).primaryColor,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              onPressed: () {
                Navigator.pop(cont);
                _showAddGstinSheet();
              },
              child: Text(AppLocalizations.of(context)!.addGstinNow),
            ),
          ],
        );
      },
    );
  }

  void _showSuccessDialog(dynamic bookingId) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (cont) {
        return AlertDialog(
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          contentPadding: const EdgeInsets.all(24),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 70,
                height: 70,
                decoration: const BoxDecoration(
                  color: Color(0xFFE8F5E9),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.check_circle_rounded,
                  size: 45,
                  color: Colors.green,
                ),
              ),
              const SizedBox(height: 16),
              Text(
                AppLocalizations.of(context)!.requestSubmittedTitle,
                textAlign: TextAlign.center,
                style: GoogleFonts.inter(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Theme.of(context).primaryColorDark,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                AppLocalizations.of(context)!.requestSubmittedDesc,
                textAlign: TextAlign.center,
                style: GoogleFonts.inter(
                  fontSize: 13,
                  color: Theme.of(context).hintColor,
                ),
              ),
              const SizedBox(height: 24),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      style: OutlinedButton.styleFrom(
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                      onPressed: () {
                        Navigator.pop(cont); // close dialog
                        Navigator.pushReplacementNamed(
                          context,
                          MyBulkBookingsPage.routeName,
                        );
                      },
                      child: Text(AppLocalizations.of(context)!.myBulkBookings),
                    ),
                  ),
                  const SizedBox(width: 12),
                  if (bookingId != null)
                    Expanded(
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Theme.of(context).primaryColor,
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                        ),
                        onPressed: () {
                          Navigator.pop(cont);
                          Navigator.pushReplacementNamed(
                            context,
                            BulkBookingDetailPage.routeName,
                            arguments:
                                BulkBookingDetailArguments(id: bookingId),
                          );
                        },
                        child: Text(AppLocalizations.of(context)!.viewDetail),
                      ),
                    ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          AppLocalizations.of(context)!.bulkBookingGst,
          style: GoogleFonts.inter(
            fontWeight: FontWeight.w700,
            fontSize: 18,
          ),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.list_alt_rounded),
            tooltip: AppLocalizations.of(context)!.myBulkBookings,
            onPressed: () {
              Navigator.pushNamed(context, MyBulkBookingsPage.routeName);
            },
          ),
        ],
      ),
      body: SafeArea(
        child: Form(
          key: _formKey,
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Banner info
                _buildTopBanner(isDark),
                const SizedBox(height: 16),

                // 1. Vehicle Selection
                _buildSectionHeader(
                    AppLocalizations.of(context)!.selectVehicleType, Icons.airport_shuttle_rounded),
                const SizedBox(height: 8),
                _buildVehicleSelector(isDark),
                const SizedBox(height: 20),

                // 2. Vehicle count stepper
                _buildSectionHeader(AppLocalizations.of(context)!.numberOfVehicles,
                    Icons.format_list_numbered_rounded),
                const SizedBox(height: 8),
                _buildVehicleCountCard(isDark),
                const SizedBox(height: 20),

                // 3. Pickup & Drop Locations
                _buildSectionHeader(AppLocalizations.of(context)!.routeLocations, Icons.route_rounded),
                const SizedBox(height: 8),
                _buildLocationsCard(isDark),
                const SizedBox(height: 20),

                // 4. Schedule & Date Time
                _buildSectionHeader(
                    AppLocalizations.of(context)!.scheduleTiming, Icons.schedule_rounded),
                const SizedBox(height: 8),
                _buildScheduleCard(isDark),
                const SizedBox(height: 20),

                // 5. Payment Mode
                _buildSectionHeader(
                    AppLocalizations.of(context)!.paymentMethod, Icons.payments_outlined),
                const SizedBox(height: 8),
                _buildPaymentCard(isDark),
                const SizedBox(height: 20),

                // 6. Goods Type (Optional)
                _buildSectionHeader(
                    AppLocalizations.of(context)!.goodsInfoOptional, Icons.inventory_2_outlined),
                const SizedBox(height: 8),
                _buildGoodsCard(isDark),
                const SizedBox(height: 20),

                // 7. GST Customer Info
                _buildSectionHeader(
                    AppLocalizations.of(context)!.gstCustomerVerification, Icons.badge_outlined),
                const SizedBox(height: 8),
                _buildGstCard(isDark),
                const SizedBox(height: 20),

                // 8. Note for Admin
                _buildSectionHeader(
                    AppLocalizations.of(context)!.noteForAdminOptional, Icons.chat_outlined),
                const SizedBox(height: 8),
                _buildNoteCard(isDark),
                const SizedBox(height: 30),

                // Submit Button
                _buildSubmitButton(),
                const SizedBox(height: 30),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildTopBanner(bool isDark) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: isDark
              ? [const Color(0xFF1E293B), const Color(0xFF0F172A)]
              : [const Color(0xFFEEF2FF), const Color(0xFFE0E7FF)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: Theme.of(context).primaryColor.withOpacity(0.3),
          width: 1,
        ),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: Theme.of(context).primaryColor.withOpacity(0.15),
              shape: BoxShape.circle,
            ),
            child: Icon(
              Icons.local_shipping_rounded,
              color: Theme.of(context).primaryColor,
              size: 26,
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  AppLocalizations.of(context)!.bulkBookingGst,
                  style: GoogleFonts.inter(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    color: Theme.of(context).primaryColorDark,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  AppLocalizations.of(context)!.bulkBookingBannerSubtitle,
                  style: GoogleFonts.inter(
                    fontSize: 12,
                    color: Theme.of(context).hintColor,
                    height: 1.3,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionHeader(String title, IconData icon) {
    return Row(
      children: [
        Icon(icon, size: 18, color: Theme.of(context).primaryColor),
        const SizedBox(width: 8),
        Text(
          title,
          style: GoogleFonts.inter(
            fontSize: 14,
            fontWeight: FontWeight.w700,
            color: Theme.of(context).primaryColorDark,
          ),
        ),
      ],
    );
  }

  Widget _buildVehicleSelector(bool isDark) {
    if (_isLoadingVehicles) {
      return Container(
        padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 16),
        decoration: BoxDecoration(
          color: Theme.of(context).cardColor,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
              color: Theme.of(context).dividerColor.withOpacity(0.5)),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const SizedBox(
              width: 18,
              height: 18,
              child: CircularProgressIndicator(strokeWidth: 2.2),
            ),
            const SizedBox(width: 12),
            Text(
              AppLocalizations.of(context)!.loadingAvailableFleet,
              style: GoogleFonts.inter(
                fontSize: 12,
                color: Theme.of(context).hintColor,
              ),
            ),
          ],
        ),
      );
    }

    if (_vehicleTypes.isEmpty) {
      if (_selectedZoneTypeId != null && _selectedZoneTypeId!.isNotEmpty) {
        return Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: Theme.of(context).cardColor,
            borderRadius: BorderRadius.circular(12),
            border:
                Border.all(color: Theme.of(context).primaryColor, width: 1.5),
          ),
          child: Row(
            children: [
              if (_selectedVehicleImage != null &&
                  _selectedVehicleImage!.isNotEmpty)
                CachedNetworkImage(
                  imageUrl: _selectedVehicleImage!,
                  height: 30,
                  width: 45,
                  fit: BoxFit.contain,
                  errorWidget: (_, __, ___) => Icon(Icons.local_shipping,
                      color: Theme.of(context).primaryColor, size: 30),
                )
              else
                Icon(Icons.local_shipping,
                    color: Theme.of(context).primaryColor, size: 30),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      _selectedVehicleName ?? 'Commercial Goods Vehicle',
                      style: GoogleFonts.inter(
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Text(
                      'Selected vehicle type for bulk allocation',
                      style: GoogleFonts.inter(
                        fontSize: 12,
                        color: Theme.of(context).hintColor,
                      ),
                    ),
                  ],
                ),
              ),
              Icon(Icons.check_circle,
                  color: Theme.of(context).primaryColor, size: 22),
            ],
          ),
        );
      }

      final bool hasLocations = _pickupController.text.isNotEmpty &&
          (_useDifferentDrops
              ? (_vehicleDrops.isNotEmpty &&
                  _vehicleDrops.first.controller.text.isNotEmpty)
              : _dropController.text.isNotEmpty);
      return Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: isDark ? const Color(0xFF1E293B) : const Color(0xFFF8FAFC),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: Theme.of(context).dividerColor.withOpacity(0.5),
          ),
        ),
        child: Column(
          children: [
            Icon(
              hasLocations
                  ? Icons.info_outline
                  : Icons.location_searching_rounded,
              color: hasLocations
                  ? Colors.amber[700]
                  : Theme.of(context).primaryColor,
              size: 26,
            ),
            const SizedBox(height: 8),
            Text(
              hasLocations
                  ? AppLocalizations.of(context)!.noVehicleTypesFound
                  : AppLocalizations.of(context)!.enterPickupDropToLoadVehicles,
              textAlign: TextAlign.center,
              style: GoogleFonts.inter(
                fontSize: 13,
                fontWeight: FontWeight.w500,
                color: Theme.of(context).primaryColorDark,
              ),
            ),
            if (hasLocations) ...[
              const SizedBox(height: 10),
              OutlinedButton.icon(
                onPressed: _loadVehicleTypes,
                icon: const Icon(Icons.refresh, size: 16),
                label: Text(AppLocalizations.of(context)!.retryLoadingVehicles),
                style: OutlinedButton.styleFrom(
                  foregroundColor: Theme.of(context).primaryColor,
                ),
              ),
            ],
          ],
        ),
      );
    }

    return SizedBox(
      height: 110,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        itemCount: _vehicleTypes.length,
        itemBuilder: (context, index) {
          final vehicle = _vehicleTypes[index];
          final isSelected = _selectedZoneTypeId == vehicle.zoneTypeId;
          final imgUrl = vehicle.vehicleIcon.isNotEmpty
              ? vehicle.vehicleIcon
              : vehicle.icon;

          return GestureDetector(
            onTap: () {
              setState(() {
                _selectedZoneTypeId = vehicle.zoneTypeId;
                _selectedVehicleName = vehicle.name;
                _selectedVehicleImage = imgUrl;
              });
            },
            child: Container(
              width: 110,
              margin: const EdgeInsets.only(right: 12),
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: isSelected
                    ? Theme.of(context).primaryColor.withOpacity(0.08)
                    : Theme.of(context).cardColor,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: isSelected
                      ? Theme.of(context).primaryColor
                      : Theme.of(context).dividerColor,
                  width: isSelected ? 2 : 1,
                ),
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  if (imgUrl.isNotEmpty)
                    CachedNetworkImage(
                      imageUrl: imgUrl,
                      height: 40,
                      width: 55,
                      fit: BoxFit.contain,
                      errorWidget: (_, __, ___) =>
                          const Icon(Icons.local_shipping, size: 35),
                    )
                  else
                    const Icon(Icons.local_shipping, size: 35),
                  const SizedBox(height: 6),
                  Text(
                    vehicle.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    textAlign: TextAlign.center,
                    style: GoogleFonts.inter(
                      fontSize: 12,
                      fontWeight:
                          isSelected ? FontWeight.bold : FontWeight.w500,
                      color: isSelected
                          ? Theme.of(context).primaryColor
                          : Theme.of(context).primaryColorDark,
                    ),
                  ),
                  if (vehicle.capacity > 0)
                    Text(
                      '${vehicle.capacity} kg',
                      style: GoogleFonts.inter(
                        fontSize: 10,
                        color: Theme.of(context).hintColor,
                      ),
                    ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildVehicleCountCard(bool isDark) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(12),
        border:
            Border.all(color: Theme.of(context).dividerColor.withOpacity(0.6)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      AppLocalizations.of(context)!.fleetSize,
                      style: GoogleFonts.inter(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    Text(
                      AppLocalizations.of(context)!.totalVehiclesToRequest,
                      style: GoogleFonts.inter(
                        fontSize: 12,
                        color: Theme.of(context).hintColor,
                      ),
                    ),
                  ],
                ),
              ),
              // Stepper buttons
              Container(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: Theme.of(context).dividerColor),
                ),
                child: Row(
                  children: [
                    IconButton(
                      icon: const Icon(Icons.remove, size: 20),
                      onPressed: _decrementVehicles,
                    ),
                    SizedBox(
                      width: 55,
                      child: TextFormField(
                        controller: _vehicleCountController,
                        textAlign: TextAlign.center,
                        keyboardType: TextInputType.number,
                        inputFormatters: [
                          FilteringTextInputFormatter.digitsOnly,
                          LengthLimitingTextInputFormatter(3),
                        ],
                        style: GoogleFonts.inter(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                        decoration: const InputDecoration(
                          border: InputBorder.none,
                          isDense: true,
                          contentPadding: EdgeInsets.zero,
                        ),
                        onChanged: (val) {
                          setState(() {
                            _syncVehicleDropsCount();
                          });
                        },
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.add, size: 20),
                      onPressed: _incrementVehicles,
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          // Quick pills
          Wrap(
            spacing: 8,
            children: [2, 5, 10, 15, 20, 50].map((count) {
              final isCurrent =
                  _vehicleCountController.text == count.toString();
              return ChoiceChip(
                label: Text('$count ${AppLocalizations.of(context)!.vehicles}'),
                selected: isCurrent,
                onSelected: (selected) {
                  if (selected) {
                    setState(() {
                      _vehicleCountController.text = count.toString();
                      _syncVehicleDropsCount();
                    });
                  }
                },
              );
            }).toList(),
          ),
        ],
      ),
    );
  }

  Widget _buildLocationsCard(bool isDark) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(12),
        border:
            Border.all(color: Theme.of(context).dividerColor.withOpacity(0.6)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Pickup address
          TextFormField(
            controller: _pickupController,
            focusNode: _pickupFocusNode,
            onChanged: (v) => _onAddressChanged(v, true),
            decoration: InputDecoration(
              labelText: AppLocalizations.of(context)!.pickupAddressRequired,
              hintText: AppLocalizations.of(context)!.searchPickupAddress,
              prefixIcon: const Icon(Icons.location_on, color: Colors.green),
              suffixIcon: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  IconButton(
                    icon: Icon(Icons.my_location_rounded,
                        size: 20, color: Theme.of(context).primaryColor),
                    tooltip: AppLocalizations.of(context)!.useCurrentLocation,
                    onPressed: () async {
                      await _fetchAndSetCurrentUserLocationAsPickup();
                      if (_pickLat != 0.0) {
                        _loadVehicleTypes();
                      }
                    },
                  ),
                  if (_isSearchingPickup)
                    const Padding(
                      padding: EdgeInsets.all(12),
                      child: SizedBox(
                        width: 16,
                        height: 16,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      ),
                    )
                  else if (_pickupController.text.isNotEmpty)
                    IconButton(
                      icon: const Icon(Icons.clear, size: 18),
                      onPressed: () {
                        setState(() {
                          _pickupController.clear();
                          _pickupSuggestions.clear();
                          _pickLat = 0.0;
                          _pickLng = 0.0;
                        });
                      },
                    ),
                ],
              ),
              filled: true,
              fillColor: isDark ? Colors.grey[900] : const Color(0xFFF8FAFC),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
                borderSide: BorderSide(color: Theme.of(context).dividerColor),
              ),
            ),
            validator: (v) => v == null || v.trim().isEmpty
                ? AppLocalizations.of(context)!.pickupAddressIsRequired
                : null,
          ),

          if (_pickupSuggestions.isNotEmpty)
            _buildSuggestionsList(_pickupSuggestions, true, isDark),

          const SizedBox(height: 14),

          // Drop address - Default drop (HIDDEN when different drop location toggle is selected)
          if (!_useDifferentDrops) ...[
            TextFormField(
              controller: _dropController,
              focusNode: _dropFocusNode,
              onChanged: (v) => _onAddressChanged(v, false),
              decoration: InputDecoration(
                labelText: AppLocalizations.of(context)!.dropAddressRequired,
                hintText: AppLocalizations.of(context)!.searchDropAddress,
                prefixIcon: const Icon(Icons.flag_rounded, color: Colors.red),
                suffixIcon: _isSearchingDrop
                    ? const Padding(
                        padding: EdgeInsets.all(12),
                        child: SizedBox(
                          width: 16,
                          height: 16,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        ),
                      )
                    : (_dropController.text.isNotEmpty
                        ? IconButton(
                            icon: const Icon(Icons.clear, size: 18),
                            onPressed: () {
                              setState(() {
                                _dropController.clear();
                                _dropSuggestions.clear();
                                _dropLat = null;
                                _dropLng = null;
                              });
                            },
                          )
                        : null),
                filled: true,
                fillColor: isDark ? Colors.grey[900] : const Color(0xFFF8FAFC),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                  borderSide: BorderSide(color: Theme.of(context).dividerColor),
                ),
              ),
              validator: (v) =>
                  (!_useDifferentDrops && (v == null || v.trim().isEmpty))
                      ? AppLocalizations.of(context)!.dropAddressIsRequired
                      : null,
            ),
            if (_dropSuggestions.isNotEmpty)
              _buildSuggestionsList(_dropSuggestions, false, isDark),
            const SizedBox(height: 16),
          ],

          // "Different drop for each vehicle" toggle
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              color: isDark ? Colors.grey[850] : const Color(0xFFF1F5F9),
              borderRadius: BorderRadius.circular(10),
              border: Border.all(
                color: _useDifferentDrops
                    ? Theme.of(context).primaryColor
                    : Theme.of(context).dividerColor.withOpacity(0.5),
              ),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        AppLocalizations.of(context)!.differentDropForEachVehicle,
                        style: GoogleFonts.inter(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: Theme.of(context).primaryColorDark,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        _useDifferentDrops
                            ? '${AppLocalizations.of(context)!.dropFieldsMatchFleetSize} (${_vehicleCountController.text} ${AppLocalizations.of(context)!.vehicles})'
                            : AppLocalizations.of(context)!.enableDifferentDropDesc,
                        style: GoogleFonts.inter(
                          fontSize: 11,
                          color: Theme.of(context).hintColor,
                        ),
                      ),
                    ],
                  ),
                ),
                Switch(
                  value: _useDifferentDrops,
                  inactiveThumbColor: Theme.of(context).hintColor,
                  inactiveTrackColor: Theme.of(context).primaryColorDark,
                  activeThumbColor: Theme.of(context).primaryColor,
                  onChanged: _toggleDifferentDrops,
                ),
              ],
            ),
          ),
          if (_useDifferentDrops) ...[
            const SizedBox(height: 16),
            ..._vehicleDrops.asMap().entries.map((entry) {
              final idx = entry.key;
              final dropEntry = entry.value;
              return _buildVehicleDropField(idx, dropEntry, isDark);
            }),
          ],
        ],
      ),
    );
  }

  Widget _buildVehicleDropField(
      int index, VehicleDropEntry entry, bool isDark) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: isDark ? Colors.grey[900] : Colors.white,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(
          color: Theme.of(context).dividerColor.withOpacity(0.6),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                    decoration: BoxDecoration(
                      color: Theme.of(context).primaryColor.withOpacity(0.12),
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: Text(
                      '${AppLocalizations.of(context)!.vehicle} #${index + 1}',
                      style: GoogleFonts.inter(
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                        color: Theme.of(context).primaryColor,
                      ),
                    ),
                  ),
                  const SizedBox(width: 6),
                  Text(
                    AppLocalizations.of(context)!.dropLocationRequired,
                    style: GoogleFonts.inter(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: Theme.of(context).primaryColorDark,
                    ),
                  ),
                ],
              ),
              if (entry.controller.text.isNotEmpty)
                InkWell(
                  onTap: () {
                    setState(() {
                      entry.controller.clear();
                      entry.suggestions.clear();
                      entry.lat = 0.0;
                      entry.lng = 0.0;
                    });
                  },
                  child: Padding(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                    child: Text(
                      'Clear',
                      style: GoogleFonts.inter(
                        fontSize: 11,
                        color: Colors.red,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 8),
          TextFormField(
            controller: entry.controller,
            focusNode: entry.focusNode,
            onChanged: (v) => _onVehicleDropChanged(index, v),
            validator: (v) {
              if (_useDifferentDrops && (v == null || v.trim().isEmpty)) {
                return '${AppLocalizations.of(context)!.dropAddressForVehicleRequired} ${AppLocalizations.of(context)!.vehicle} #${index + 1}';
              }
              return null;
            },
            decoration: InputDecoration(
              hintText: '${AppLocalizations.of(context)!.searchDropForVehicle} #${index + 1}',
              hintStyle: GoogleFonts.inter(fontSize: 12),
              prefixIcon: const Icon(Icons.location_on_outlined,
                  size: 18, color: Colors.red),
              suffixIcon: entry.isSearching
                  ? const Padding(
                      padding: EdgeInsets.all(12),
                      child: SizedBox(
                        width: 16,
                        height: 16,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      ),
                    )
                  : (entry.controller.text.isNotEmpty
                      ? IconButton(
                          icon: const Icon(Icons.clear, size: 16),
                          onPressed: () {
                            setState(() {
                              entry.controller.clear();
                              entry.suggestions.clear();
                              entry.lat = 0.0;
                              entry.lng = 0.0;
                            });
                          },
                        )
                      : null),
              filled: true,
              fillColor: isDark ? Colors.grey[850] : const Color(0xFFF8FAFC),
              contentPadding:
                  const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
                borderSide: BorderSide(color: Theme.of(context).dividerColor),
              ),
            ),
          ),
          if (entry.suggestions.isNotEmpty)
            Container(
              margin: const EdgeInsets.only(top: 6),
              constraints: const BoxConstraints(maxHeight: 180),
              decoration: BoxDecoration(
                color: isDark ? const Color(0xFF1E293B) : Colors.white,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(
                  color: Theme.of(context).primaryColor.withOpacity(0.35),
                  width: 1,
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.08),
                    blurRadius: 6,
                    offset: const Offset(0, 3),
                  ),
                ],
              ),
              child: ListView.separated(
                shrinkWrap: true,
                padding: EdgeInsets.zero,
                itemCount:
                    entry.suggestions.length > 5 ? 5 : entry.suggestions.length,
                separatorBuilder: (_, __) => Divider(
                  height: 1,
                  color: Theme.of(context).dividerColor.withOpacity(0.4),
                ),
                itemBuilder: (context, sIndex) {
                  final item = entry.suggestions[sIndex];
                  final title = item['display_name']?.toString() ??
                      item['description']?.toString() ??
                      '';
                  final subtitle = item['description']?.toString() ?? '';

                  return ListTile(
                    dense: true,
                    leading: const Icon(Icons.flag_rounded,
                        size: 18, color: Colors.red),
                    title: Text(
                      title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: GoogleFonts.inter(
                          fontSize: 12, fontWeight: FontWeight.w600),
                    ),
                    subtitle: subtitle.isNotEmpty && subtitle != title
                        ? Text(
                            subtitle,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: GoogleFonts.inter(fontSize: 10),
                          )
                        : null,
                    onTap: () => _onSelectVehicleDropPlace(index, item),
                  );
                },
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildSuggestionsList(
      List<dynamic> suggestions, bool isPickup, bool isDark) {
    return Container(
      margin: const EdgeInsets.only(top: 6),
      constraints: const BoxConstraints(maxHeight: 220),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF1E293B) : Colors.white,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(
          color: Theme.of(context).primaryColor.withOpacity(0.35),
          width: 1.2,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.08),
            blurRadius: 8,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: ListView.separated(
        shrinkWrap: true,
        padding: EdgeInsets.zero,
        itemCount: suggestions.length > 5 ? 5 : suggestions.length,
        separatorBuilder: (_, __) => Divider(
          height: 1,
          color: Theme.of(context).dividerColor.withOpacity(0.4),
        ),
        itemBuilder: (context, index) {
          final item = suggestions[index];
          final title = item['display_name']?.toString() ??
              item['description']?.toString() ??
              '';
          final subtitle = item['description']?.toString() ?? '';

          return ListTile(
            dense: true,
            leading: Icon(
              isPickup ? Icons.location_on : Icons.flag_rounded,
              color: isPickup ? Colors.green : Colors.red,
              size: 20,
            ),
            title: Text(
              title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: GoogleFonts.inter(
                fontSize: 13,
                fontWeight: FontWeight.w600,
              ),
            ),
            subtitle: (subtitle != title && subtitle.isNotEmpty)
                ? Text(
                    subtitle,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: GoogleFonts.inter(
                      fontSize: 11,
                      color: Theme.of(context).hintColor,
                    ),
                  )
                : null,
            onTap: () => _onSelectPlace(item, isPickup),
          );
        },
      ),
    );
  }

  Widget _buildScheduleCard(bool isDark) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(12),
        border:
            Border.all(color: Theme.of(context).dividerColor.withOpacity(0.6)),
      ),
      child: Column(
        children: [
          RadioListTile<bool>(
            activeColor: Theme.of(context).primaryColor,
            value: false,
            groupValue: _isScheduleLater,
            title: Text(
              AppLocalizations.of(context)!.nowImmediateDispatch,
              style:
                  GoogleFonts.inter(fontWeight: FontWeight.w600, fontSize: 14),
            ),
            subtitle: Text(
              AppLocalizations.of(context)!.nowImmediateDispatchDesc,
              style: GoogleFonts.inter(
                  fontSize: 12, color: Theme.of(context).hintColor),
            ),
            onChanged: (val) {
              setState(() {
                _isScheduleLater = false;
              });
            },
          ),
          const Divider(height: 10),
          RadioListTile<bool>(
            value: true,
            activeColor: Theme.of(context).primaryColor,
            groupValue: _isScheduleLater,
            title: Text(
              AppLocalizations.of(context)!.scheduleForLater,
              style:
                  GoogleFonts.inter(fontWeight: FontWeight.w600, fontSize: 14),
            ),
            subtitle: Text(
              _scheduledDateTime != null
                  ? '${AppLocalizations.of(context)!.scheduledFor}: ${DateFormat('EEE, d MMM yyyy, hh:mm a').format(_scheduledDateTime!)}'
                  : AppLocalizations.of(context)!.scheduleForLaterDesc,
              style: GoogleFonts.inter(
                fontSize: 12,
                color: _scheduledDateTime != null
                    ? Theme.of(context).primaryColor
                    : Theme.of(context).hintColor,
                fontWeight: _scheduledDateTime != null
                    ? FontWeight.bold
                    : FontWeight.normal,
              ),
            ),
            secondary: IconButton(
              icon: Icon(Icons.calendar_month_rounded,
                  color: Theme.of(context).primaryColor),
              onPressed: _pickDateTime,
            ),
            onChanged: (val) {
              _pickDateTime();
            },
          ),
        ],
      ),
    );
  }

  Widget _buildPaymentCard(bool isDark) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(12),
        border:
            Border.all(color: Theme.of(context).dividerColor.withOpacity(0.6)),
      ),
      child: Column(
        children: [
          RadioListTile<int>(
            value: 1,
            activeColor: Theme.of(context).primaryColor,
            groupValue: _paymentOpt,
            title: Text(
              AppLocalizations.of(context)!.cashOnDeliverySettlement,
              style:
                  GoogleFonts.inter(fontSize: 14, fontWeight: FontWeight.w600),
            ),
            secondary: const Icon(Icons.money_rounded, color: Colors.green),
            onChanged: (v) => setState(() => _paymentOpt = v!),
          ),
          RadioListTile<int>(
            activeColor: Theme.of(context).primaryColor,
            value: 2,
            groupValue: _paymentOpt,
            title: Text(
              AppLocalizations.of(context)!.wallet,
              style:
                  GoogleFonts.inter(fontSize: 14, fontWeight: FontWeight.w600),
            ),
            secondary: const Icon(Icons.account_balance_wallet_rounded,
                color: Colors.blue),
            onChanged: (v) => setState(() => _paymentOpt = v!),
          ),
          RadioListTile<int>(
            activeColor: Theme.of(context).primaryColor,
            value: 0,
            groupValue: _paymentOpt,
            title: Text(
              AppLocalizations.of(context)!.onlineCardNetBanking,
              style:
                  GoogleFonts.inter(fontSize: 14, fontWeight: FontWeight.w600),
            ),
            secondary:
                const Icon(Icons.credit_card_rounded, color: Colors.purple),
            onChanged: (v) => setState(() => _paymentOpt = v!),
          ),
        ],
      ),
    );
  }

  Widget _buildGoodsCard(bool isDark) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(12),
        border:
            Border.all(color: Theme.of(context).dividerColor.withOpacity(0.6)),
      ),
      child: Column(
        children: [
          DropdownButtonFormField<GoodsTypeData>(
            isExpanded: true,
            initialValue: _selectedGoodsType,
            hint: Text(_isLoadingGoods
                ? AppLocalizations.of(context)!.loadingGoodsTypes
                : AppLocalizations.of(context)!.goodsInfoOptional),
            decoration: InputDecoration(
              filled: true,
              fillColor: isDark ? Colors.grey[900] : const Color(0xFFF8FAFC),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
                borderSide: BorderSide(color: Theme.of(context).dividerColor),
              ),
            ),
            items: _goodsTypes.map((g) {
              return DropdownMenuItem<GoodsTypeData>(
                value: g,
                child: Text(g.goodsTypeName),
              );
            }).toList(),
            onChanged: (val) {
              setState(() {
                _selectedGoodsType = val;
              });
            },
          ),
          const SizedBox(height: 12),
          TextFormField(
            controller: _goodsQtyController,
            decoration: InputDecoration(
              labelText: AppLocalizations.of(context)!.goodsQuantityWeight,
              hintText: AppLocalizations.of(context)!.goodsQuantityWeightHint,
              filled: true,
              fillColor: isDark ? Colors.grey[900] : const Color(0xFFF8FAFC),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
                borderSide: BorderSide(color: Theme.of(context).dividerColor),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildGstCard(bool isDark) {
    if (_isLoadingGst) {
      return const Center(child: CircularProgressIndicator());
    }

    if (_savedGstin.isNotEmpty) {
      return Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: const Color(0xFFE8F5E9).withOpacity(isDark ? 0.15 : 0.8),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: Colors.green.shade600, width: 1.2),
        ),
        child: Row(
          children: [
            const Icon(Icons.verified_rounded, color: Colors.green, size: 28),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'GSTIN: $_savedGstin',
                    style: GoogleFonts.robotoMono(
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 0.5,
                      color: Theme.of(context).primaryColorDark,
                    ),
                  ),
                  if (_savedGstFirmName.isNotEmpty)
                    Text(
                      _savedGstFirmName,
                      style: GoogleFonts.inter(
                        fontSize: 12,
                        color: Theme.of(context).hintColor,
                      ),
                    ),
                ],
              ),
            ),
            TextButton(
              onPressed: _showAddGstinSheet,
              child: const Text('Change'),
            ),
          ],
        ),
      );
    }

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFFFFF3E0).withOpacity(isDark ? 0.15 : 0.8),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.amber.shade700, width: 1.2),
      ),
      child: Row(
        children: [
          Icon(Icons.warning_amber_rounded,
              color: Colors.amber.shade800, size: 28),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  AppLocalizations.of(context)!.gstinRequiredTitle,
                  style: GoogleFonts.inter(
                    fontSize: 13,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(
                  AppLocalizations.of(context)!.gstinRequiredDesc,
                  style: GoogleFonts.inter(
                    fontSize: 11,
                    color: Theme.of(context).hintColor,
                  ),
                ),
              ],
            ),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: Theme.of(context).primaryColor,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
            ),
            onPressed: _showAddGstinSheet,
            child: Text(AppLocalizations.of(context)!.addGstinNow),
          ),
        ],
      ),
    );
  }

  Widget _buildNoteCard(bool isDark) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(12),
        border:
            Border.all(color: Theme.of(context).dividerColor.withOpacity(0.6)),
      ),
      child: TextFormField(
        controller: _noteController,
        maxLines: 3,
        decoration: InputDecoration(
          hintText:
              AppLocalizations.of(context)!.noteForAdminHint,
          filled: true,
          fillColor: isDark ? Colors.grey[900] : const Color(0xFFF8FAFC),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(10),
            borderSide: BorderSide(color: Theme.of(context).dividerColor),
          ),
        ),
      ),
    );
  }

  Widget _buildSubmitButton() {
    return SizedBox(
      width: double.infinity,
      height: 52,
      child: ElevatedButton(
        style: ElevatedButton.styleFrom(
          backgroundColor: Theme.of(context).primaryColor,
          foregroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
          elevation: 3,
        ),
        onPressed: _submitBulkBooking,
        child: Text(
          '${AppLocalizations.of(context)!.submitBulkBooking} (${_vehicleCountController.text} ${AppLocalizations.of(context)!.vehicles})',
          style: GoogleFonts.inter(
            fontSize: 15,
            fontWeight: FontWeight.bold,
            letterSpacing: 0.2,
          ),
        ),
      ),
    );
  }
}
