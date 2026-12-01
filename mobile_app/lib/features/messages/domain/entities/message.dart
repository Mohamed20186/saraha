import 'package:equatable/equatable.dart';

class Message extends Equatable {
  const Message({
    required this.id,
    required this.content,
    required this.attachments,
    required this.isRead,
    required this.isStarred,
    required this.createdAt,
  });

  final String id;
  final String content;

  /// Relative server paths, e.g. /uploads/messages/x.png
  final List<String> attachments;
  final bool isRead;
  final bool isStarred;
  final DateTime createdAt;

  Message copyWith({bool? isRead, bool? isStarred}) => Message(
        id: id,
        content: content,
        attachments: attachments,
        isRead: isRead ?? this.isRead,
        isStarred: isStarred ?? this.isStarred,
        createdAt: createdAt,
      );

  @override
  List<Object?> get props =>
      [id, content, attachments, isRead, isStarred, createdAt];
}

/// One page of the inbox plus what we need to ask for the next one.
class MessagesPage extends Equatable {
  const MessagesPage({
    required this.items,
    required this.hasNextPage,
    required this.totalItems,
  });

  final List<Message> items;
  final bool hasNextPage;
  final int totalItems;

  @override
  List<Object?> get props => [items, hasNextPage, totalItems];
}

enum MessageFilter { all, unread, starred }
