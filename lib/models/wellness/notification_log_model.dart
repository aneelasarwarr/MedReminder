class NotificationLogModel {
  final int? id;
  final int userId;
  final String title;
  final String body;
  final String type; // 'Medicine', 'Appointment', 'Water', 'Firebase', 'System'
  final String createdAt;
  final bool isRead;

  NotificationLogModel({
    this.id,
    required this.userId,
    required this.title,
    required this.body,
    required this.type,
    required this.createdAt,
    this.isRead = false,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'userId': userId,
      'title': title,
      'body': body,
      'type': type,
      'createdAt': createdAt,
      'isRead': isRead ? 1 : 0,
    };
  }

  factory NotificationLogModel.fromMap(Map<String, dynamic> map) {
    return NotificationLogModel(
      id: map['id'] as int?,
      userId: map['userId'] as int? ?? 1,
      title: map['title'] ?? '',
      body: map['body'] ?? '',
      type: map['type'] ?? 'System',
      createdAt: map['createdAt'] ?? '',
      isRead: (map['isRead'] == 1 || map['isRead'] == true),
    );
  }
}
