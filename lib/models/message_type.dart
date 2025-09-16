import 'package:hive/hive.dart';

part 'message_type.g.dart';

/// Hive type adapter for MessageType enum
@HiveType(typeId: 1)
enum MessageType {
  @HiveField(0)
  user,

  @HiveField(1)
  ai,
}
