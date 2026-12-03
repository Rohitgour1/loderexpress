import 'dart:convert';
import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import '../../../../common/local_data.dart';
import '../../../../core/network/dio_provider_impl.dart';
import '../../../../core/network/endpoints.dart';
import '../models/bulk_booking_models.dart';

class BulkBookingApi {
  Future<Map<String, String>> _getHeaders() async {
    final token = await AppSharedPreference.getToken();
    final authHeader = token.startsWith('Bearer ') ? token : 'Bearer $token';
    return {
      'Accept': 'application/json',
      'Content-Type': 'application/json',
      'Authorization': authHeader,
    };
  }

  // 1. Submit bulk booking
  // POST api/v1/request/bulk-booking
  Future<Response> createBulkBookingApi(BulkBookingCreateRequest request) async {
    try {
      final headers = await _getHeaders();
      final body = jsonEncode(request.toJson());
      if (kDebugMode) {
        printWrapped('POST bulk-booking body: $body');
      }
      final response = await DioProviderImpl().post(
        ApiEndpoints.bulkBooking,
        headers: headers,
        body: body,
      );
      if (kDebugMode) {
        printWrapped('POST bulk-booking response: ${response.data}');
      }
      return response;
    } catch (e) {
      debugPrint('Error creating bulk booking: $e');
      rethrow;
    }
  }

  // 2. My bulk bookings
  // GET api/v1/request/bulk-booking?page=1
  Future<Response> getBulkBookingsApi({int page = 1}) async {
    try {
      final headers = await _getHeaders();
      final response = await DioProviderImpl().get(
        '${ApiEndpoints.bulkBooking}?page=$page',
        headers: headers,
      );
      if (kDebugMode) {
        printWrapped('GET bulk-bookings response: ${response.data}');
      }
      return response;
    } catch (e) {
      debugPrint('Error fetching bulk bookings: $e');
      rethrow;
    }
  }

  // 3. Booking detail
  // GET api/v1/request/bulk-booking/{id}
  Future<Response> getBulkBookingDetailApi(dynamic id) async {
    try {
      final headers = await _getHeaders();
      final response = await DioProviderImpl().get(
        '${ApiEndpoints.bulkBooking}/$id',
        headers: headers,
      );
      if (kDebugMode) {
        printWrapped('GET bulk-booking/$id response: ${response.data}');
      }
      return response;
    } catch (e) {
      debugPrint('Error fetching bulk booking detail: $e');
      rethrow;
    }
  }

  // 4. Cancel bulk booking
  // POST api/v1/request/bulk-booking/{id}/cancel
  Future<Response> cancelBulkBookingApi(dynamic id) async {
    try {
      final headers = await _getHeaders();
      final response = await DioProviderImpl().post(
        '${ApiEndpoints.bulkBooking}/$id/cancel',
        headers: headers,
        body: jsonEncode({}),
      );
      if (kDebugMode) {
        printWrapped('POST bulk-booking/$id/cancel response: ${response.data}');
      }
      return response;
    } catch (e) {
      debugPrint('Error cancelling bulk booking: $e');
      rethrow;
    }
  }

  // 5. Single trip detail
  // GET api/v1/request/history/{request_id}
  Future<Response> getTripDetailApi(String requestId) async {
    try {
      final headers = await _getHeaders();
      final response = await DioProviderImpl().get(
        '${ApiEndpoints.history}/$requestId',
        headers: headers,
      );
      if (kDebugMode) {
        printWrapped('GET request/history/$requestId response: ${response.data}');
      }
      return response;
    } catch (e) {
      debugPrint('Error fetching trip detail: $e');
      rethrow;
    }
  }
}
