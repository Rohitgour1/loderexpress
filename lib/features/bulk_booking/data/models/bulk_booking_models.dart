import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:restart_tagxi/l10n/app_localizations.dart';

BulkBookingListResponse bulkBookingListResponseFromJson(dynamic json) {
  if (json is String) {
    return BulkBookingListResponse.fromJson(jsonDecode(json));
  }
  return BulkBookingListResponse.fromJson(json as Map<String, dynamic>);
}

BulkBookingItem bulkBookingItemFromJson(dynamic json) {
  if (json is String) {
    return BulkBookingItem.fromJson(jsonDecode(json));
  }
  return BulkBookingItem.fromJson(json as Map<String, dynamic>);
}

class BulkBookingListResponse {
  final bool success;
  final String message;
  final List<BulkBookingItem> data;
  final int currentPage;
  final int lastPage;
  final int total;

  BulkBookingListResponse({
    this.success = true,
    this.message = '',
    required this.data,
    this.currentPage = 1,
    this.lastPage = 1,
    this.total = 0,
  });

  factory BulkBookingListResponse.fromJson(Map<String, dynamic> json) {
    List<BulkBookingItem> items = [];
    final rawData = json['data'] ?? json['bulk_bookings'] ?? [];
    if (rawData is List) {
      items = rawData.map((e) => BulkBookingItem.fromJson(e as Map<String, dynamic>)).toList();
    } else if (rawData is Map && rawData['data'] is List) {
      items = (rawData['data'] as List)
          .map((e) => BulkBookingItem.fromJson(e as Map<String, dynamic>))
          .toList();
    }

    int curPage = 1;
    int lstPage = 1;
    int tot = items.length;

    if (json['current_page'] != null) {
      curPage = int.tryParse(json['current_page'].toString()) ?? 1;
    } else if (json['meta'] != null && json['meta']['current_page'] != null) {
      curPage = int.tryParse(json['meta']['current_page'].toString()) ?? 1;
    }

    if (json['last_page'] != null) {
      lstPage = int.tryParse(json['last_page'].toString()) ?? 1;
    } else if (json['meta'] != null && json['meta']['last_page'] != null) {
      lstPage = int.tryParse(json['meta']['last_page'].toString()) ?? 1;
    }

    if (json['total'] != null) {
      tot = int.tryParse(json['total'].toString()) ?? items.length;
    } else if (json['meta'] != null && json['meta']['total'] != null) {
      tot = int.tryParse(json['meta']['total'].toString()) ?? items.length;
    }

    return BulkBookingListResponse(
      success: json['success'] ?? true,
      message: json['message']?.toString() ?? '',
      data: items,
      currentPage: curPage,
      lastPage: lstPage,
      total: tot,
    );
  }
}

class BulkBookingItem {
  final dynamic id;
  final String bookingNumber;
  final String vehicleType;
  final String vehicleTypeName;
  final String vehicleTypeImage;
  final int noOfVehicles;
  final int tripsCreated;
  final int driversAssigned;
  final String status;
  final String statusLabel;
  final String pickAddress;
  final String pickLat;
  final String pickLng;
  final String dropAddress;
  final String dropLat;
  final String dropLng;
  final String distance;
  final String duration;
  final String tripStartTime;
  final int paymentOpt;
  final String goodsTypeId;
  final String goodsTypeName;
  final String goodsTypeQuantity;
  final String gstin;
  final String gstFirmName;
  final String note;
  final String createdAt;
  final List<BulkBookingTripItem> trips;
  final List<BulkBookingDropItem> drops;

  BulkBookingItem({
    required this.id,
    this.bookingNumber = '',
    this.vehicleType = '',
    this.vehicleTypeName = '',
    this.vehicleTypeImage = '',
    this.noOfVehicles = 0,
    this.tripsCreated = 0,
    this.driversAssigned = 0,
    this.status = 'pending',
    this.statusLabel = 'Pending',
    this.pickAddress = '',
    this.pickLat = '',
    this.pickLng = '',
    this.dropAddress = '',
    this.dropLat = '',
    this.dropLng = '',
    this.distance = '',
    this.duration = '',
    this.tripStartTime = '',
    this.paymentOpt = 1,
    this.goodsTypeId = '',
    this.goodsTypeName = '',
    this.goodsTypeQuantity = '',
    this.gstin = '',
    this.gstFirmName = '',
    this.note = '',
    this.createdAt = '',
    this.trips = const [],
    this.drops = const [],
  });

  factory BulkBookingItem.fromJson(Map<String, dynamic> json) {
    List<BulkBookingTripItem> tripList = [];
    if (json['trips'] != null && json['trips'] is List) {
      tripList = (json['trips'] as List)
          .map((t) => BulkBookingTripItem.fromJson(t as Map<String, dynamic>))
          .toList();
    }

    List<BulkBookingDropItem> dropList = [];
    if (json['drops'] != null && json['drops'] is List) {
      dropList = (json['drops'] as List)
          .map((d) => BulkBookingDropItem.fromJson(d as Map<String, dynamic>))
          .toList();
    }

    return BulkBookingItem(
      id: json['id'] ?? json['bulk_booking_id'] ?? 0,
      bookingNumber: (json['booking_number'] ?? json['request_number'] ?? json['id'] ?? '').toString(),
      vehicleType: (json['vehicle_type'] ?? json['zone_type_id'] ?? '').toString(),
      vehicleTypeName: (json['vehicle_type_name'] ?? json['vehicle_name'] ?? '').toString(),
      vehicleTypeImage: (json['vehicle_type_image'] ?? json['vehicle_image'] ?? '').toString(),
      noOfVehicles: int.tryParse((json['no_of_vehicles'] ?? json['vehicle_count'] ?? 0).toString()) ?? 0,
      tripsCreated: int.tryParse((json['trips_created'] ?? 0).toString()) ?? 0,
      driversAssigned: int.tryParse((json['drivers_assigned'] ?? 0).toString()) ?? 0,
      status: (json['status'] ?? 'pending').toString().toLowerCase(),
      statusLabel: (json['status_label'] ?? _defaultStatusLabel(json['status']?.toString())).toString(),
      pickAddress: (json['pick_address'] ?? json['pickup_address'] ?? '').toString(),
      pickLat: (json['pick_lat'] ?? json['pickup_lat'] ?? '').toString(),
      pickLng: (json['pick_lng'] ?? json['pickup_lng'] ?? '').toString(),
      dropAddress: (json['drop_address'] ?? '').toString(),
      dropLat: (json['drop_lat'] ?? '').toString(),
      dropLng: (json['drop_lng'] ?? '').toString(),
      distance: (json['distance'] ?? '').toString(),
      duration: (json['duration'] ?? '').toString(),
      tripStartTime: (json['trip_start_time'] ?? '').toString(),
      paymentOpt: int.tryParse((json['payment_opt'] ?? 1).toString()) ?? 1,
      goodsTypeId: (json['goods_type_id'] ?? '').toString(),
      goodsTypeName: (json['goods_type_name'] ?? json['goods_type'] ?? '').toString(),
      goodsTypeQuantity: (json['goods_type_quantity'] ?? '').toString(),
      gstin: (json['gstin'] ?? '').toString(),
      gstFirmName: (json['gst_firm_name'] ?? json['firm_name'] ?? '').toString(),
      note: (json['note'] ?? json['admin_note'] ?? '').toString(),
      createdAt: (json['created_at'] ?? '').toString(),
      trips: tripList,
      drops: dropList,
    );
  }

  static String _defaultStatusLabel(String? status) {
    switch (status?.toLowerCase()) {
      case 'pending':
        return 'Pending Approval';
      case 'in_progress':
        return 'In Progress';
      case 'confirmed':
        return 'Confirmed';
      case 'completed':
        return 'Completed';
      case 'cancelled':
        return 'Cancelled';
      default:
        return 'Pending';
    }
  }

  bool get isPending => status == 'pending';
  bool get isInProgress => status == 'in_progress';
  bool get isConfirmed => status == 'confirmed';
  bool get isCompleted => status == 'completed';
  bool get isCancelled => status == 'cancelled';
}

class BulkBookingTripItem {
  final String requestId;
  final String requestNumber;
  final String tripStatus;
  final String driverName;
  final String driverMobile;
  final String carNumber;
  final String tripStartTime;
  final dynamic requestEtaAmount;

  BulkBookingTripItem({
    required this.requestId,
    required this.requestNumber,
    required this.tripStatus,
    required this.driverName,
    required this.driverMobile,
    required this.carNumber,
    required this.tripStartTime,
    required this.requestEtaAmount,
  });

  factory BulkBookingTripItem.fromJson(Map<String, dynamic> json) {
    return BulkBookingTripItem(
      requestId: (json['request_id'] ?? json['id'] ?? '').toString(),
      requestNumber: (json['request_number'] ?? '').toString(),
      tripStatus: (json['trip_status'] ?? json['status'] ?? 'searching_driver').toString(),
      driverName: (json['driver_name'] ?? '').toString(),
      driverMobile: (json['driver_mobile'] ?? '').toString(),
      carNumber: (json['car_number'] ?? json['vehicle_number'] ?? '').toString(),
      tripStartTime: (json['trip_start_time'] ?? '').toString(),
      requestEtaAmount: json['request_eta_amount'] ?? json['eta_amount'] ?? 0,
    );
  }

  String formattedStatus(BuildContext context) {
    switch (tripStatus.toLowerCase()) {
      case 'searching_driver':
        return AppLocalizations.of(context)!.searchingDriver;
      case 'driver_assigned':
        return AppLocalizations.of(context)!.driverAssigned;
      case 'driver_arrived':
        return AppLocalizations.of(context)!.driverArrived;
      case 'trip_started':
        return AppLocalizations.of(context)!.tripStarted;
      case 'completed':
        return AppLocalizations.of(context)!.completed;
      case 'cancelled':
        return AppLocalizations.of(context)!.cancelled;
      default:
        return tripStatus.replaceAll('_', ' ').toUpperCase();
    }
  }
}

class BulkBookingDropItem {
  final double dropLat;
  final double dropLng;
  final String dropAddress;

  BulkBookingDropItem({
    required this.dropLat,
    required this.dropLng,
    required this.dropAddress,
  });

  Map<String, dynamic> toJson() => {
        'drop_lat': dropLat,
        'drop_lng': dropLng,
        'drop_address': dropAddress,
      };

  factory BulkBookingDropItem.fromJson(Map<String, dynamic> json) =>
      BulkBookingDropItem(
        dropLat: double.tryParse(json['drop_lat']?.toString() ?? '0') ?? 0.0,
        dropLng: double.tryParse(json['drop_lng']?.toString() ?? '0') ?? 0.0,
        dropAddress: (json['drop_address'] ?? '').toString(),
      );
}

class BulkBookingCreateRequest {
  final String vehicleType;
  final int noOfVehicles;
  final double pickLat;
  final double pickLng;
  final String pickAddress;
  final double? dropLat;
  final double? dropLng;
  final String? dropAddress;
  final List<BulkBookingDropItem>? drops;
  final String? distance;
  final String? duration;
  final String? tripStartTime;
  final int paymentOpt; // 0 = online, 1 = cash (default), 2 = wallet
  final String? goodsTypeId;
  final String? goodsTypeQuantity;
  final String? gstin;
  final String? gstFirmName;
  final String? note;

  BulkBookingCreateRequest({
    required this.vehicleType,
    required this.noOfVehicles,
    required this.pickLat,
    required this.pickLng,
    required this.pickAddress,
    this.dropLat,
    this.dropLng,
    this.dropAddress,
    this.drops,
    this.distance,
    this.duration,
    this.tripStartTime,
    this.paymentOpt = 1,
    this.goodsTypeId,
    this.goodsTypeQuantity,
    this.gstin,
    this.gstFirmName,
    this.note,
  });

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> map = {
      'vehicle_type': vehicleType,
      'no_of_vehicles': noOfVehicles,
      'pick_lat': pickLat,
      'pick_lng': pickLng,
      'pick_address': pickAddress,
      'payment_opt': paymentOpt,
    };

    if (dropLat != null && dropLng != null && dropAddress != null && dropAddress!.isNotEmpty) {
      map['drop_lat'] = dropLat;
      map['drop_lng'] = dropLng;
      map['drop_address'] = dropAddress;
    }

    if (drops != null && drops!.isNotEmpty) {
      map['drops'] = drops!.map((e) => e.toJson()).toList();
    }

    if (distance != null && distance!.isNotEmpty) {
      map['distance'] = distance;
    }

    if (duration != null && duration!.isNotEmpty) {
      map['duration'] = duration;
    }

    if (tripStartTime != null && tripStartTime!.isNotEmpty) {
      map['trip_start_time'] = tripStartTime;
    }

    if (goodsTypeId != null && goodsTypeId!.isNotEmpty) {
      map['goods_type_id'] = goodsTypeId;
    }

    if (goodsTypeQuantity != null && goodsTypeQuantity!.isNotEmpty) {
      map['goods_type_quantity'] = goodsTypeQuantity;
    }

    if (gstin != null && gstin!.isNotEmpty) {
      map['gstin'] = gstin;
    }

    if (gstFirmName != null && gstFirmName!.isNotEmpty) {
      map['gst_firm_name'] = gstFirmName;
    }

    if (note != null && note!.isNotEmpty) {
      map['note'] = note;
    }

    return map;
  }
}
