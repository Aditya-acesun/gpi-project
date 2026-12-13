class ChatMessage {
  const ChatMessage({
    required this.id,
    required this.senderId,
    required this.text,
    required this.sentAt,
  });

  final String id;
  final String senderId;
  final String text;
  final DateTime sentAt;

  Map<String, dynamic> toMap() => {
        'id': id,
        'senderId': senderId,
        'text': text,
        'sentAt': sentAt.toIso8601String(),
      };

  factory ChatMessage.fromMap(Map<String, dynamic> map) {
    return ChatMessage(
      id: (map['id'] ?? '') as String,
      senderId: (map['senderId'] ?? '') as String,
      text: (map['text'] ?? '') as String,
      sentAt:
          DateTime.tryParse((map['sentAt'] ?? '') as String) ?? DateTime.now(),
    );
  }
}

class MessageThread {
  const MessageThread({
    required this.id,
    required this.participantId,
    required this.participantName,
    required this.participantHeadline,
    required this.participantRole,
    required this.participantInitials,
    required this.participantColorValue,
    required this.unreadCount,
    required this.messages,
  });

  final String id;
  final String participantId;
  final String participantName;
  final String participantHeadline;
  final String participantRole;
  final String participantInitials;
  final int participantColorValue;
  final int unreadCount;
  final List<ChatMessage> messages;

  ChatMessage? get lastMessage => messages.isEmpty ? null : messages.last;

  MessageThread copyWith({
    int? unreadCount,
    List<ChatMessage>? messages,
  }) {
    return MessageThread(
      id: id,
      participantId: participantId,
      participantName: participantName,
      participantHeadline: participantHeadline,
      participantRole: participantRole,
      participantInitials: participantInitials,
      participantColorValue: participantColorValue,
      unreadCount: unreadCount ?? this.unreadCount,
      messages: messages ?? this.messages,
    );
  }
}
