class AnnouncementModel {
  final bool success;
  final String message;
  final List<Announcement> data;

  AnnouncementModel({
    required this.success,
    required this.message,
    required this.data,
  });

  factory AnnouncementModel.fromJson(Map<String, dynamic> json) =>
      AnnouncementModel(
        success: json['success'] ?? false,
        message: json['message'] ?? '',
        data: json['data'] != null
            ? (json['data'] as List)
                .map((e) => Announcement.fromJson(e))
                .toList()
            : [],
      );
}

class Announcement {
  final String id;
  final String title;
  final String? description;
  final String? image;
  final String? url;
  final String? startDate;
  final String? endDate;
  final String? createdAt;

  Announcement({
    required this.id,
    required this.title,
    this.description,
    this.image,
    this.url,
    this.startDate,
    this.endDate,
    this.createdAt,
  });

  factory Announcement.fromJson(Map<String, dynamic> json) => Announcement(
        id: json['id']?.toString() ?? '',
        title: json['title'] ?? '',
        description: json['description'],
        image: json['image'],
        url: json['url'],
        startDate: json['start_date'],
        endDate: json['end_date'],
        createdAt: json['created_at'],
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'description': description,
        'image': image,
        'url': url,
        'start_date': startDate,
        'end_date': endDate,
        'created_at': createdAt,
      };
}
