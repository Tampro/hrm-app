/// `GET /notifications/me` item.
class FeedItem {
  FeedItem({
    required this.id,
    required this.title,
    this.eventType,
    this.linkType,
    this.linkId,
    this.read = false,
    this.createdAt,
  });

  final String id;
  final String title;

  /// e.g. LEAVE_APPROVED — what happened.
  final String? eventType;

  /// What the notification points to (e.g. LEAVE_APPLICATION) and its id.
  final String? linkType;
  final String? linkId;
  final bool read;
  final DateTime? createdAt;

  FeedItem copyRead() => FeedItem(
        id: id,
        title: title,
        eventType: eventType,
        linkType: linkType,
        linkId: linkId,
        read: true,
        createdAt: createdAt,
      );

  factory FeedItem.fromJson(Map<String, dynamic> json) => FeedItem(
        id: '${json['id']}',
        title: (json['title'] as String?) ?? '',
        eventType: json['eventType'] as String?,
        linkType: json['linkType'] as String?,
        linkId: json['linkId']?.toString(),
        read: json['read'] == true,
        createdAt: DateTime.tryParse('${json['createdAt']}')?.toLocal(),
      );
}

class AnnouncementAttachment {
  AnnouncementAttachment({required this.name, this.viewUrl, this.downloadUrl});

  final String name;
  final String? viewUrl;
  final String? downloadUrl;

  factory AnnouncementAttachment.fromJson(Map<String, dynamic> json) => AnnouncementAttachment(
        name: (json['name'] as String?) ?? '',
        viewUrl: json['viewUrl'] as String?,
        downloadUrl: json['downloadUrl'] as String?,
      );
}

/// `GET /org/announcements/my[/id]`: company news that reaches me.
class Announcement {
  Announcement({
    required this.id,
    required this.title,
    this.category,
    this.categoryColor,
    this.shortDescription,
    this.contentPreview,
    this.content,
    this.startDate,
    this.endDate,
    this.featured = false,
    this.highPriority = false,
    this.attachments = const [],
  });

  final String id;
  final String title;
  final String? category;
  final String? categoryColor;
  final String? shortDescription;
  final String? contentPreview;

  /// Only on the detail (`/my/{id}`).
  final String? content;
  final String? startDate;
  final String? endDate;
  final bool featured;
  final bool highPriority;
  final List<AnnouncementAttachment> attachments;

  factory Announcement.fromJson(Map<String, dynamic> json) {
    final category = json['category'] is Map ? json['category'] as Map : null;
    return Announcement(
      id: '${json['id']}',
      title: (json['title'] as String?) ?? '',
      category: category?['name'] as String?,
      categoryColor: category?['color'] as String?,
      shortDescription: json['shortDescription'] as String?,
      contentPreview: json['contentPreview'] as String?,
      content: json['content'] as String?,
      startDate: json['startDate'] as String?,
      endDate: json['endDate'] as String?,
      featured: json['featured'] == true,
      highPriority: json['highPriority'] == true,
      attachments: [
        for (final a in (json['attachments'] as List? ?? const []))
          AnnouncementAttachment.fromJson(Map<String, dynamic>.from(a as Map)),
      ],
    );
  }
}
