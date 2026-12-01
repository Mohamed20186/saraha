import '../../domain/entities/message.dart';

class MessageModel extends Message {
  const MessageModel({
    required super.id,
    required super.content,
    required super.attachments,
    required super.isRead,
    required super.isStarred,
    required super.createdAt,
  });

  factory MessageModel.fromJson(Map<String, dynamic> json) => MessageModel(
        id: json['id'] as String,
        content: (json['content'] ?? '') as String,
        attachments:
            ((json['attachments'] ?? const []) as List).cast<String>(),
        isRead: json['isRead'] as bool? ?? false,
        isStarred: json['isStarred'] as bool? ?? false,
        createdAt: DateTime.parse(json['createdAt'] as String).toLocal(),
      );
}

/// Parses `{ data: [...], meta: { totalItems, hasNextPage, ... } }`.
MessagesPage messagesPageFromJson(Map<String, dynamic> body) {
  final meta = (body['meta'] ?? const {}) as Map<String, dynamic>;
  final items = (body['data'] as List)
      .map((e) => MessageModel.fromJson(e as Map<String, dynamic>))
      .toList();
  return MessagesPage(
    items: items,
    hasNextPage: meta['hasNextPage'] as bool? ?? false,
    totalItems: (meta['totalItems'] as num?)?.toInt() ?? items.length,
  );
}
