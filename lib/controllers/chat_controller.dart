import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../models/chat_message.dart';
import '../models/message_type.dart';
import '../services/groq_api_service.dart';
import '../services/storage_service.dart';

class ChatController extends GetxController {
  final RxList<ChatMessage> messages = <ChatMessage>[].obs;
  final RxList<ChatMessage> searchResults = <ChatMessage>[].obs;
  final RxString searchQuery = ''.obs;
  final RxBool isSearchMode = false.obs;
  final RxBool isLoading = false.obs;
  final RxBool isTyping = false.obs;
  final RxString errorMessage = ''.obs;
  final RxBool isConnected = true.obs;

  final TextEditingController messageController = TextEditingController();
  final ScrollController scrollController = ScrollController();

  @override
  void onInit() {
    super.onInit();
    _loadMessages();
    _testConnection();
  }

  @override
  void onClose() {
    messageController.dispose();
    scrollController.dispose();
    super.onClose();
  }

  void _loadMessages() {
    try {
      if (StorageService.isReady) {
        final storedMessages = StorageService.getAllMessages();
        messages.assignAll(storedMessages);
        _scrollToBottom();
      }
    } catch (e) {
      _showError('Failed to load messages: ${e.toString()}');
    }
  }

  void _testConnection() async {
    try {
      final connected = await GroqApiService.testConnection();
      isConnected.value = connected;
      if (!connected) {
        _showError('Unable to connect to AI service');
      }
    } catch (e) {
      isConnected.value = false;
      _showError('Connection test failed');
    }
  }

  void sendMessage() async {
    final messageText = messageController.text.trim();

    if (messageText.isEmpty) {
      _showError('Please enter a message');
      return;
    }

    messageController.clear();

    final userMessage = ChatMessage.user(content: messageText);

    messages.add(userMessage);
    _scrollToBottom();

    await _saveMessage(userMessage);

    _showTypingIndicator();

    try {
      final conversationHistory = GroqApiService.formatConversationHistory(
        messages.where((msg) => !msg.isTyping).toList(),
      );

      final aiResponse = await GroqApiService.sendMessage(
        messageText,
        conversationHistory: conversationHistory.take(10).toList(),
      );

      _hideTypingIndicator();

      final aiMessage = ChatMessage.ai(content: aiResponse);

      messages.add(aiMessage);
      _scrollToBottom();

      await _saveMessage(aiMessage);

      errorMessage.value = '';
    } catch (e) {
      _hideTypingIndicator();

      final errorMsg = e is GroqApiException
          ? e.message
          : 'Failed to get AI response: ${e.toString()}';

      final aiMessage = ChatMessage.ai(
        content:
            'I apologize, but I encountered an error: $errorMsg. Please try again.',
      );

      messages.add(aiMessage);
      _scrollToBottom();

      _showError(errorMsg);
    }
  }

  void _showTypingIndicator() {
    isTyping.value = true;
    final typingMessage = ChatMessage.typing();
    messages.add(typingMessage);
    _scrollToBottom();
  }

  void _hideTypingIndicator() {
    isTyping.value = false;
    messages.removeWhere((msg) => msg.isTyping);
  }

  Future<void> _saveMessage(ChatMessage message) async {
    try {
      if (StorageService.isReady && !message.isTyping) {
        await StorageService.saveMessage(message);
      }
    } catch (e) {
      // Storage error handled silently in production
    }
  }

  void clearMessages() async {
    try {
      messages.clear();

      if (StorageService.isReady) {
        await StorageService.clearAllMessages();
      }

      errorMessage.value = '';

      Get.snackbar(
        'Success',
        'Chat history cleared',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.green.withValues(alpha: 0.7),
        colorText: Colors.white,
        duration: const Duration(seconds: 2),
      );
    } catch (e) {
      _showError('Failed to clear messages: ${e.toString()}');
    }
  }

  void retryLastMessage() {
    if (messages.isNotEmpty) {
      final lastUserMessage = messages.lastWhere(
        (msg) => msg.type == MessageType.user,
        orElse: () => messages.first,
      );

      messageController.text = lastUserMessage.content;
      sendMessage();
    }
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (scrollController.hasClients) {
        scrollController.animateTo(
          scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }

  void _showError(String message) {
    errorMessage.value = message;
    Get.snackbar(
      'Error',
      message,
      snackPosition: SnackPosition.BOTTOM,
      backgroundColor: Colors.red.withValues(alpha: 0.7),
      colorText: Colors.white,
      duration: const Duration(seconds: 4),
    );
  }

  void searchMessages(String query) {
    searchQuery.value = query;

    if (query.isEmpty) {
      searchResults.clear();
      isSearchMode.value = false;
      return;
    }

    isSearchMode.value = true;

    try {
      if (StorageService.isReady) {
        final results = StorageService.searchMessages(query);
        searchResults.assignAll(results);
      } else {
        final lowercaseQuery = query.toLowerCase();
        final results = messages
            .where(
              (msg) =>
                  msg.content.toLowerCase().contains(lowercaseQuery) &&
                  !msg.isTyping,
            )
            .toList();
        searchResults.assignAll(results);
      }
    } catch (e) {
      _showError('Search failed: ${e.toString()}');
    }
  }

  void clearSearch() {
    searchQuery.value = '';
    searchResults.clear();
    isSearchMode.value = false;
  }

  void toggleSearchMode() {
    if (isSearchMode.value) {
      clearSearch();
    } else {
      isSearchMode.value = true;
    }
  }

  int get messageCount => messages.length;

  bool get hasMessages => messages.isNotEmpty;

  ChatMessage? get lastMessage => messages.isNotEmpty ? messages.last : null;

  void refreshConnection() {
    _testConnection();
  }

  void onMessageChanged(String value) {}
}
