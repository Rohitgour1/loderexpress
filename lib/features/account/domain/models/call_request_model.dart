import 'dart:convert';

import 'package:restart_tagxi/core/utils/custom_loader.dart';
import 'package:restart_tagxi/l10n/app_localizations.dart';

CallRequestResponseModel callRequestResponseModelFromJson(String str) =>
    CallRequestResponseModel.fromJson(json.decode(str));

String callRequestResponseModelToJson(CallRequestResponseModel data) =>
    json.encode(data.toJson());

class CallRequestResponseModel {
  final bool success;
  final String message;
  final List<CallRequestItem> data;

  CallRequestResponseModel({
    required this.success,
    required this.message,
    required this.data,
  });

  factory CallRequestResponseModel.fromJson(Map<String, dynamic> json) =>
      CallRequestResponseModel(
        success: json["success"] ?? false,
        message: json["message"] ?? "",
        data: json["data"] != null
            ? List<CallRequestItem>.from(
                (json["data"] as List).map((x) => CallRequestItem.fromJson(x)))
            : [],
      );

  Map<String, dynamic> toJson() => {
        "success": success,
        "message": message,
        "data": List<dynamic>.from(data.map((x) => x.toJson())),
      };
}

class SingleCallRequestResponseModel {
  final bool success;
  final String message;
  final CallRequestItem? data;

  SingleCallRequestResponseModel({
    required this.success,
    required this.message,
    this.data,
  });

  factory SingleCallRequestResponseModel.fromJson(Map<String, dynamic> json) =>
      SingleCallRequestResponseModel(
        success: json["success"] ?? false,
        message: json["message"] ?? "",
        data: json["data"] != null
            ? CallRequestItem.fromJson(json["data"])
            : null,
      );

  Map<String, dynamic> toJson() => {
        "success": success,
        "message": message,
        "data": data?.toJson(),
      };
}

class CallRequestItem {
  final int id;
  final int? userId;
  final String name;
  final String mobile;
  final String userType;
  final String status;
  final String statusLabel;
  final String? note;
  final String? adminNote;
  final String createdAt;
  final String updatedAt;

  CallRequestItem({
    required this.id,
    this.userId,
    required this.name,
    required this.mobile,
    required this.userType,
    required this.status,
    required this.statusLabel,
    this.note,
    this.adminNote,
    required this.createdAt,
    required this.updatedAt,
  });

  factory CallRequestItem.fromJson(Map<String, dynamic> json) {
    final context = navigatorKey.currentContext;
    return CallRequestItem(
      id: json["id"] is int
          ? json["id"]
          : int.tryParse(json["id"]?.toString() ?? '0') ?? 0,
      userId: json["user_id"] is int
          ? json["user_id"]
          : int.tryParse(json["user_id"]?.toString() ?? ''),
      name: json["name"]?.toString() ?? '',
      mobile: json["mobile"]?.toString() ?? '',
      userType: json["user_type"]?.toString() ?? '',
      status: json["status"]?.toString() ?? 'pending',
      statusLabel:context == null ?json["status"]: json["status_label"]?.toString() ??
          (json["status"] == 'in_progress'
              ? AppLocalizations.of(context)!.inProgress
              : json["status"] ==  'completed' ?AppLocalizations.of(context)!.completed
                  
                  : json["status"] == 'cancelled'
                      ? AppLocalizations.of(context)!.cancelled
                      : AppLocalizations.of(context)!.pending),
      note: json["note"]?.toString(),
      adminNote: json["admin_note"]?.toString(),
      createdAt: json["created_at"]?.toString() ?? '',
      updatedAt: json["updated_at"]?.toString() ?? '',
    );
  }

  Map<String, dynamic> toJson() => {
        "id": id,
        "user_id": userId,
        "name": name,
        "mobile": mobile,
        "user_type": userType,
        "status": status,
        "status_label": statusLabel,
        "note": note,
        "admin_note": adminNote,
        "created_at": createdAt,
        "updated_at": updatedAt,
      };
}
