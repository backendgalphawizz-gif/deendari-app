// ignore_for_file: non_constant_identifier_names

class NotificationModel {
  final int id;
  final String title;
  final String message;
  final String? image;
  final String? imageUrl;
  final String? clickAction;
  final String? screen;
  final String type;
  final String audienceType;
  final bool isUrgent;
  final bool isActive;
  final String? publishAt;
  final String? expireAt;
  final String? sentAt;
  final String status;
  final String createdAt;
  final bool isRead;
  final String? readAt;

  NotificationModel({
    required this.id,
    required this.title,
    required this.message,
    this.image,
    this.imageUrl,
    this.clickAction,
    this.screen,
    required this.type,
    required this.audienceType,
    required this.isUrgent,
    required this.isActive,
    this.publishAt,
    this.expireAt,
    this.sentAt,
    required this.status,
    required this.createdAt,
    required this.isRead,
    this.readAt,
  });

  // ✅ copyWith added
  NotificationModel copyWith({bool? isRead, String? readAt}) {
    return NotificationModel(
      id: id,
      title: title,
      message: message,
      image: image,
      imageUrl: imageUrl,
      clickAction: clickAction,
      screen: screen,
      type: type,
      audienceType: audienceType,
      isUrgent: isUrgent,
      isActive: isActive,
      publishAt: publishAt,
      expireAt: expireAt,
      sentAt: sentAt,
      status: status,
      createdAt: createdAt,
      isRead: isRead ?? this.isRead,
      readAt: readAt ?? this.readAt,
    );
  }

  factory NotificationModel.fromJson(Map<String, dynamic> json) {
    final pivot = json['pivot'] as Map<String, dynamic>?;
    return NotificationModel(
      id: json['id'] ?? 0,
      title: json['title']?.toString() ?? '',
      message: json['message']?.toString() ?? '',
      image: json['image']?.toString(),
      imageUrl: json['image_url']?.toString(),
      clickAction: json['click_action']?.toString(),
      screen: json['screen']?.toString(),
      type: json['type']?.toString() ?? 'general',
      audienceType: json['audience_type']?.toString() ?? '',
      isUrgent: json['is_urgent'] == true,
      isActive: json['is_active'] == true,
      publishAt: json['publish_at']?.toString(),
      expireAt: json['expire_at']?.toString(),
      sentAt: json['sent_at']?.toString(),
      status: json['status']?.toString() ?? '',
      createdAt: json['created_at']?.toString() ?? '',
      isRead: pivot != null
          ? (pivot['is_read'] == 1 || pivot['is_read'] == true)
          : false,
      readAt: pivot != null ? pivot['read_at']?.toString() : null,
    );
  }
}
