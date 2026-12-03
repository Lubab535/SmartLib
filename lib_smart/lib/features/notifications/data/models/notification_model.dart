class NotificationModel {
  const NotificationModel({
    required this.id,
    required this.title,
    required this.message,
    required this.type,
    required this.isRead,
    this.transactionId,
    this.createdAt,
  });

  final int id;
  final String title;
  final String message;
  final String type;
  final bool isRead;
  final int? transactionId;
  final DateTime? createdAt;

  factory NotificationModel.fromJson(Map<String, dynamic> json) {
    final id = json['id'];
    if (id is! num ||
        json['title'] is! String ||
        json['message'] is! String ||
        json['type'] is! String) {
      throw const FormatException('Data notifikasi dari server tidak valid.');
    }

    return NotificationModel(
      id: id.toInt(),
      title: json['title'] as String,
      message: json['message'] as String,
      type: json['type'] as String,
      isRead: json['is_read'] == true || json['is_read'] == 1,
      transactionId: (json['transaction_id'] as num?)?.toInt(),
      createdAt: json['created_at'] is String
          ? DateTime.tryParse(json['created_at'] as String)
          : null,
    );
  }

  NotificationModel markRead() => NotificationModel(
    id: id,
    title: title,
    message: message,
    type: type,
    isRead: true,
    transactionId: transactionId,
    createdAt: createdAt,
  );
}
