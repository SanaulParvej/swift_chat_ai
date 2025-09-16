import 'package:hive_flutter/hive_flutter.dart';
import '../models/chat_message.dart';
import '../models/message_type.dart';

/// Service class for handling local storage using Hive
class StorageService {
  static const String _chatBoxName = 'chat_messages';
  static const String _settingsBoxName = 'settings';

  static late Box<ChatMessage> _chatBox;
  static late Box _settingsBox;

  /// Initialize Hive and open boxes
  static Future<void> init() async {
    // Initialize Hive Flutter
    await Hive.initFlutter();

    // Register adapters for custom types
    Hive.registerAdapter(MessageTypeAdapter());
    Hive.registerAdapter(ChatMessageAdapter());

    // Open boxes
    _chatBox = await Hive.openBox<ChatMessage>(_chatBoxName);
    _settingsBox = await Hive.openBox(_settingsBoxName);
  }

  /// Save a chat message to local storage
  ///
  /// [message] - The chat message to save
  static Future<void> saveMessage(ChatMessage message) async {
    try {
      await _chatBox.put(message.id, message);
    } catch (e) {
      throw StorageException('Failed to save message: ${e.toString()}');
    }
  }

  /// Get all chat messages from local storage
  ///
  /// Returns list of chat messages sorted by timestamp
  static List<ChatMessage> getAllMessages() {
    try {
      final messages = _chatBox.values.toList();
      // Sort messages by timestamp (oldest first)
      messages.sort((a, b) => a.timestamp.compareTo(b.timestamp));
      return messages;
    } catch (e) {
      throw StorageException('Failed to load messages: ${e.toString()}');
    }
  }

  /// Delete a specific message by ID
  ///
  /// [messageId] - The ID of the message to delete
  static Future<void> deleteMessage(String messageId) async {
    try {
      await _chatBox.delete(messageId);
    } catch (e) {
      throw StorageException('Failed to delete message: ${e.toString()}');
    }
  }

  /// Clear all chat messages
  static Future<void> clearAllMessages() async {
    try {
      await _chatBox.clear();
    } catch (e) {
      throw StorageException('Failed to clear messages: ${e.toString()}');
    }
  }

  /// Get the total number of messages
  static int getMessageCount() {
    return _chatBox.length;
  }

  /// Save a setting value
  ///
  /// [key] - The setting key
  /// [value] - The setting value
  static Future<void> saveSetting(String key, dynamic value) async {
    try {
      await _settingsBox.put(key, value);
    } catch (e) {
      throw StorageException('Failed to save setting: ${e.toString()}');
    }
  }

  /// Get a setting value
  ///
  /// [key] - The setting key
  /// [defaultValue] - Default value if key doesn't exist
  ///
  /// Returns the setting value or default value
  static T? getSetting<T>(String key, {T? defaultValue}) {
    try {
      return _settingsBox.get(key, defaultValue: defaultValue) as T?;
    } catch (e) {
      return defaultValue;
    }
  }

  /// Delete a setting
  ///
  /// [key] - The setting key to delete
  static Future<void> deleteSetting(String key) async {
    try {
      await _settingsBox.delete(key);
    } catch (e) {
      throw StorageException('Failed to delete setting: ${e.toString()}');
    }
  }

  /// Clear all settings
  static Future<void> clearAllSettings() async {
    try {
      await _settingsBox.clear();
    } catch (e) {
      throw StorageException('Failed to clear settings: ${e.toString()}');
    }
  }

  /// Get messages within a date range
  ///
  /// [startDate] - Start date for filtering
  /// [endDate] - End date for filtering
  ///
  /// Returns filtered list of messages
  static List<ChatMessage> getMessagesByDateRange(
    DateTime startDate,
    DateTime endDate,
  ) {
    try {
      final allMessages = getAllMessages();
      return allMessages.where((message) {
        return message.timestamp.isAfter(startDate) &&
            message.timestamp.isBefore(endDate);
      }).toList();
    } catch (e) {
      throw StorageException('Failed to filter messages: ${e.toString()}');
    }
  }

  /// Search messages by content
  ///
  /// [query] - Search query string
  ///
  /// Returns list of messages containing the query
  static List<ChatMessage> searchMessages(String query) {
    try {
      final allMessages = getAllMessages();
      final lowercaseQuery = query.toLowerCase();

      return allMessages.where((message) {
        return message.content.toLowerCase().contains(lowercaseQuery);
      }).toList();
    } catch (e) {
      throw StorageException('Failed to search messages: ${e.toString()}');
    }
  }

  /// Get storage statistics
  ///
  /// Returns a map with storage information
  static Map<String, dynamic> getStorageStats() {
    try {
      final messageCount = _chatBox.length;
      final settingsCount = _settingsBox.length;

      // Calculate approximate size (rough estimation)
      int totalMessages = messageCount;

      return {
        'messageCount': messageCount,
        'settingsCount': settingsCount,
        'totalMessages': totalMessages,
        'lastUpdated': DateTime.now().toIso8601String(),
      };
    } catch (e) {
      return {'error': 'Failed to get storage stats: ${e.toString()}'};
    }
  }

  /// Close all boxes (call this when app is closing)
  static Future<void> close() async {
    try {
      await _chatBox.close();
      await _settingsBox.close();
    } catch (e) {
      // Ignore errors during cleanup
    }
  }

  /// Check if storage is ready
  static bool get isReady {
    try {
      return _chatBox.isOpen && _settingsBox.isOpen;
    } catch (e) {
      return false;
    }
  }
}

/// Custom exception class for storage errors
class StorageException implements Exception {
  final String message;

  const StorageException(this.message);

  @override
  String toString() => 'StorageException: $message';
}
