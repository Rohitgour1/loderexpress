import 'dart:convert';

GoodsTypeModel goodsTypeModelFromJson(String str) =>
    GoodsTypeModel.fromJson(json.decode(str));

class GoodsTypeModel {
  bool success;
  String message;
  List<GoodsTypeData> data;
  String? goodsTypeDisclaimer;

  GoodsTypeModel({
    required this.success,
    required this.message,
    required this.data,
    this.goodsTypeDisclaimer,
  });

  factory GoodsTypeModel.fromJson(Map<String, dynamic> json) => GoodsTypeModel(
        success: json["success"],
        message: json["message"],
        data: List<GoodsTypeData>.from(
            json["data"].map((x) => GoodsTypeData.fromJson(x))),
        goodsTypeDisclaimer: json["goods_type_disclaimer"],
      );
}

class GoodsTypeData {
  int id;
  String goodsTypeName;
  String goodsTypesFor;
  dynamic companyKey;
  int active;
  String createdAt;
  String updatedAt;
  String? description;

  GoodsTypeData({
    required this.id,
    required this.goodsTypeName,
    required this.goodsTypesFor,
    required this.companyKey,
    required this.active,
    required this.createdAt,
    required this.updatedAt,
    this.description,
  });

  factory GoodsTypeData.fromJson(Map<String, dynamic> json) => GoodsTypeData(
        id: json["id"] ?? 0,
        goodsTypeName: json["goods_type_name"] ?? '',
        goodsTypesFor: json["goods_types_for"] ?? '',
        companyKey: json["company_key"] ?? '',
        active: json["active"] ?? 0,
        createdAt: json["created_at"] ?? '',
        updatedAt: json["updated_at"] ?? '',
        description: json["description"],
      );
}
