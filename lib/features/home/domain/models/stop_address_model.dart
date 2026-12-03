class AddressModel {
  String orderId;
  String? shortAddress;
  String address;
  double lat;
  double lng;
  bool pickup;
  bool? isAirportLocation;
  String? type;
  String? name;
  String? number;
  String? instructions;
  dynamic completedAt;
  bool isCompleted;

  AddressModel({
    required this.orderId,
    this.shortAddress,
    required this.address,
    required this.lat,
    required this.lng,
    required this.pickup,
    this.isAirportLocation,
    this.type,
    this.name,
    this.number,
    this.instructions,
    this.completedAt,
    this.isCompleted = false,
  });
  
  factory AddressModel.empty(bool isPickup){
    return AddressModel(
      orderId: '',
      shortAddress: '',
      address: '',
      lat: 0,
      lng: 0,
      pickup: isPickup,
      isAirportLocation: false,
      type: '',
      name: '',
      number: '',
      instructions: '',
      completedAt: '',
      isCompleted: false,
    );
  }

  factory AddressModel.fromJson(Map<String, dynamic> json) => AddressModel(
        orderId: json["order"]?.toString() ?? '',
        shortAddress: (json["short_address"] != null &&
                json["short_address"].toString().isNotEmpty)
            ? json["short_address"]
            : (json["address"].toString().isNotEmpty)
                ? json["address"].toString().split(',')[0]
                : '',
        address: json["address"] ?? '',
        lat: json["latitude"] != null
            ? (double.tryParse(json["latitude"].toString()) ?? 0.0)
            : 0.0,
        lng: json["longitude"] != null
            ? (double.tryParse(json["longitude"].toString()) ?? 0.0)
            : 0.0,
        pickup: json["pickup"] ?? false,
        isAirportLocation: json["is_airport"],
        type: json["type"],
        name: json["poc_name"],
        number: json["poc_mobile"],
        instructions: json["poc_instruction"],
        completedAt: json["completed_at"],
        isCompleted: json["completed_at"] != null &&
            json["completed_at"].toString().isNotEmpty &&
            json["completed_at"].toString() != 'null',
      );

  Map<String, dynamic> toJson() => {
        "order": orderId,
        "short_address": (address.toString().isNotEmpty)
            ? address.toString().split(',')[0]
            : shortAddress,
        "address": address,
        "latitude": lat,
        "longitude": lng,
        "pickup": pickup,
        "is_airport": isAirportLocation,
        if (type != null) "type": type,
        "poc_name": name,
        "poc_mobile": number,
        "poc_instruction": instructions,
        if (completedAt != null) "completed_at": completedAt,
      };
}
