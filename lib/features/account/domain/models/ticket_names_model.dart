// To parse this JSON data, do
//
//     final ticketNamesModel = ticketNamesModelFromJson(jsonString);

import 'dart:convert';
import 'service_location_model.dart';

TicketNamesModel ticketNamesModelFromJson(String str) =>
    TicketNamesModel.fromJson(json.decode(str));

String ticketNamesModelToJson(TicketNamesModel data) =>
    json.encode(data.toJson());

class TicketNamesModel {
  bool success;
  String message;
  List<TicketNamesList> data;
  List<ServiceLocationData> serviceLocations;

  TicketNamesModel({
    required this.success,
    required this.message,
    required this.data,
    required this.serviceLocations,
  });

  factory TicketNamesModel.fromJson(Map<String, dynamic> json) =>
      TicketNamesModel(
        success: json["success"] ?? false,
        message: json["message"] ?? "",
        data: json["data"] != null
            ? List<TicketNamesList>.from(
                json["data"].map((x) => TicketNamesList.fromJson(x)))
            : [],
        serviceLocations: json["service_locations"] != null
            ? List<ServiceLocationData>.from(
                json["service_locations"].map((x) => ServiceLocationData.fromJson(x)))
            : [],
      );

  Map<String, dynamic> toJson() => {
        "success": success,
        "message": message,
        "data": List<dynamic>.from(data.map((x) => x.toJson())),
        "service_locations": List<dynamic>.from(serviceLocations.map((x) => {"id": x.id, "name": x.name})),
      };
}

class TicketNamesList {
  String id;
  String titleType;
  String userType;
  String title;

  TicketNamesList({
    required this.id,
    required this.titleType,
    required this.userType,
    required this.title,
  });

  factory TicketNamesList.fromJson(Map<String, dynamic> json) =>
      TicketNamesList(
        id: json["id"],
        titleType: json["title_type"],
        userType: json["user_type"],
        title: json["title"],
      );

  Map<String, dynamic> toJson() => {
        "id": id,
        "title_type": titleType,
        "user_type": userType,
        "title": title,
      };
}
