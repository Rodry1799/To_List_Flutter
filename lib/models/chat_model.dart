import 'dart:convert';
import 'package:uuid/uuid.dart';

enum ChatType { private, group }

class Chat {
  final String id;
  final String name;
  final ChatType type;
  final List<String> participants; // معرفات المستخدمين
  final String? groupImage;
  final String? lastMessage;
  final DateTime? lastMessageTime;
  final String? lastMessageSenderId;
  final DateTime createdAt;
  final String createdBy;
  final Map<String, dynamic>? groupSettings; // إعدادات المجموعة
  final bool isActive;

  Chat({
    String? id,
    required this.name,
    required this.type,
    required this.participants,
    this.groupImage,
    this.lastMessage,
    this.lastMessageTime,
    this.lastMessageSenderId,
    DateTime? createdAt,
    required this.createdBy,
    this.groupSettings,
    this.isActive = true,
  }) : id = id ?? const Uuid().v4(),
       createdAt = createdAt ?? DateTime.now();

  Chat copyWith({
    String? name,
    ChatType? type,
    List<String>? participants,
    String? groupImage,
    String? lastMessage,
    DateTime? lastMessageTime,
    String? lastMessageSenderId,
    String? createdBy,
    Map<String, dynamic>? groupSettings,
    bool? isActive,
  }) {
    return Chat(
      id: id,
      name: name ?? this.name,
      type: type ?? this.type,
      participants: participants ?? this.participants,
      groupImage: groupImage ?? this.groupImage,
      lastMessage: lastMessage ?? this.lastMessage,
      lastMessageTime: lastMessageTime ?? this.lastMessageTime,
      lastMessageSenderId: lastMessageSenderId ?? this.lastMessageSenderId,
      createdAt: createdAt,
      createdBy: createdBy ?? this.createdBy,
      groupSettings: groupSettings ?? this.groupSettings,
      isActive: isActive ?? this.isActive,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'type': type.toString(),
      'participants': participants,
      'groupImage': groupImage,
      'lastMessage': lastMessage,
      'lastMessageTime': lastMessageTime?.millisecondsSinceEpoch,
      'lastMessageSenderId': lastMessageSenderId,
      'createdAt': createdAt.millisecondsSinceEpoch,
      'createdBy': createdBy,
      'groupSettings': groupSettings,
      'isActive': isActive,
    };
  }

  factory Chat.fromMap(Map<String, dynamic> map) {
    return Chat(
      id: map['id'] ?? '',
      name: map['name'] ?? '',
      type: ChatType.values.firstWhere(
        (e) => e.toString() == map['type'],
        orElse: () => ChatType.private,
      ),
      participants: List<String>.from(map['participants'] ?? []),
      groupImage: map['groupImage'],
      lastMessage: map['lastMessage'],
      lastMessageTime: map['lastMessageTime'] != null
          ? DateTime.fromMillisecondsSinceEpoch(map['lastMessageTime'])
          : null,
      lastMessageSenderId: map['lastMessageSenderId'],
      createdAt: DateTime.fromMillisecondsSinceEpoch(map['createdAt'] ?? 0),
      createdBy: map['createdBy'] ?? '',
      groupSettings: map['groupSettings'],
      isActive: map['isActive'] ?? true,
    );
  }

  String toJson() => json.encode(toMap());

  factory Chat.fromJson(String source) => Chat.fromMap(json.decode(source));

  @override
  String toString() {
    return 'Chat(id: $id, name: $name, type: $type, participants: $participants)';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
  
    return other is Chat && other.id == id;
  }

  @override
  int get hashCode => id.hashCode;
}

enum MessageType { text, image, task, groupTask, system }

class Message {
  final String id;
  final String chatId;
  final String senderId;
  final String content;
  final MessageType type;
  final DateTime timestamp;
  final bool isRead;
  final String? replyToMessageId;
  final Map<String, dynamic>? metadata; // للمهام والصور
  final bool isEdited;
  final DateTime? editedAt;

  Message({
    String? id,
    required this.chatId,
    required this.senderId,
    required this.content,
    required this.type,
    DateTime? timestamp,
    this.isRead = false,
    this.replyToMessageId,
    this.metadata,
    this.isEdited = false,
    this.editedAt,
  }) : id = id ?? const Uuid().v4(),
       timestamp = timestamp ?? DateTime.now();

  Message copyWith({
    String? chatId,
    String? senderId,
    String? content,
    MessageType? type,
    DateTime? timestamp,
    bool? isRead,
    String? replyToMessageId,
    Map<String, dynamic>? metadata,
    bool? isEdited,
    DateTime? editedAt,
  }) {
    return Message(
      id: id,
      chatId: chatId ?? this.chatId,
      senderId: senderId ?? this.senderId,
      content: content ?? this.content,
      type: type ?? this.type,
      timestamp: timestamp ?? this.timestamp,
      isRead: isRead ?? this.isRead,
      replyToMessageId: replyToMessageId ?? this.replyToMessageId,
      metadata: metadata ?? this.metadata,
      isEdited: isEdited ?? this.isEdited,
      editedAt: editedAt ?? this.editedAt,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'chatId': chatId,
      'senderId': senderId,
      'content': content,
      'type': type.toString(),
      'timestamp': timestamp.millisecondsSinceEpoch,
      'isRead': isRead,
      'replyToMessageId': replyToMessageId,
      'metadata': metadata,
      'isEdited': isEdited,
      'editedAt': editedAt?.millisecondsSinceEpoch,
    };
  }

  factory Message.fromMap(Map<String, dynamic> map) {
    return Message(
      id: map['id'] ?? '',
      chatId: map['chatId'] ?? '',
      senderId: map['senderId'] ?? '',
      content: map['content'] ?? '',
      type: MessageType.values.firstWhere(
        (e) => e.toString() == map['type'],
        orElse: () => MessageType.text,
      ),
      timestamp: DateTime.fromMillisecondsSinceEpoch(map['timestamp'] ?? 0),
      isRead: map['isRead'] ?? false,
      replyToMessageId: map['replyToMessageId'],
      metadata: map['metadata'],
      isEdited: map['isEdited'] ?? false,
      editedAt: map['editedAt'] != null
          ? DateTime.fromMillisecondsSinceEpoch(map['editedAt'])
          : null,
    );
  }

  String toJson() => json.encode(toMap());

  factory Message.fromJson(String source) => Message.fromMap(json.decode(source));

  @override
  String toString() {
    return 'Message(id: $id, chatId: $chatId, senderId: $senderId, content: $content, type: $type)';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
  
    return other is Message && other.id == id;
  }

  @override
  int get hashCode => id.hashCode;
}
