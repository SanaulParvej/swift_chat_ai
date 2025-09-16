import 'package:hive/hive.dart';
import 'package:json_annotation/json_annotation.dart';
import 'message_type.dart';

part 'chat_message.g.dart';

/// Model class for chat messages with Hive and JSON serialization support
@HiveType(typeId: 0)
@JsonSerializable()
class ChatMessage {
  @HiveField(0)
  final String id;

  @HiveField(1)
  final String content;

  @HiveField(2)
  final MessageType type;

  @HiveField(3)
  final DateTime timestamp;

  @HiveField(4)
  final bool isTyping;

  /// Constructor for ChatMessage
  ChatMessage({
    required this.id,
    required this.content,
    required this.type,
    required this.timestamp,
    this.isTyping = false,
  });

  /// Factory constructor to create ChatMessage from JSON
  factory ChatMessage.fromJson(Map<String, dynamic> json) =>
      _$ChatMessageFromJson(json);

  /// Method to convert ChatMessage to JSON
  Map<String, dynamic> toJson() => _$ChatMessageToJson(this);

  /// Factory constructor to create a user message
  factory ChatMessage.user({required String content}) {
    return ChatMessage(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      content: content,
      type: MessageType.user,
      timestamp: DateTime.now(),
    );
  }

  /// Factory constructor to create an AI message
  factory ChatMessage.ai({required String content}) {
    return ChatMessage(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      content: content,
      type: MessageType.ai,
      timestamp: DateTime.now(),
    );
  }

  /// Factory constructor to create a typing indicator message
  factory ChatMessage.typing() {
    return ChatMessage(
      id: 'typing_${DateTime.now().millisecondsSinceEpoch}',
      content: '',
      type: MessageType.ai,
      timestamp: DateTime.now(),
      isTyping: true,
    );
  }

  /// Create a copy of the message with updated properties
  ChatMessage copyWith({
    String? id,
    String? content,
    MessageType? type,
    DateTime? timestamp,
    bool? isTyping,
  }) {
    return ChatMessage(
      id: id ?? this.id,
      content: content ?? this.content,
      type: type ?? this.type,
      timestamp: timestamp ?? this.timestamp,
      isTyping: isTyping ?? this.isTyping,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is ChatMessage && other.id == id;
  }

  @override
  int get hashCode => id.hashCode;

  @override
  String toString() {
    return 'ChatMessage(id: $id, content: $content, type: $type, timestamp: $timestamp, isTyping: $isTyping)';
  }
}
