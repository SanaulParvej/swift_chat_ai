import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../controllers/chat_controller.dart';
import '../controllers/theme_controller.dart';
import '../widgets/message_bubble.dart';
import '../widgets/chat_input_bar.dart';
import '../widgets/search_bar_widget.dart';
import 'chat_stats_screen.dart';

class ChatScreen extends StatelessWidget {
  const ChatScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final chatController = Get.find<ChatController>();
    final themeController = Get.find<ThemeController>();

    return Scaffold(
      appBar: _buildAppBar(context, chatController, themeController),
      body: Column(
        children: [
          // Search bar (conditional)
          Obx(
            () => chatController.isSearchMode.value
                ? ChatSearchBar(onClose: () => chatController.clearSearch())
                : const SizedBox.shrink(),
          ),

          // Connection status indicator
          Obx(() => _buildConnectionStatus(context, chatController)),

          // Chat messages or search results
          Expanded(
            child: Obx(
              () => chatController.isSearchMode.value
                  ? _buildSearchResults(context, chatController)
                  : _buildMessagesList(context, chatController),
            ),
          ),

          // Input bar
          ChatInputBar(
            chatController: chatController,
            onSend: () {
              // Additional send logic if needed
            },
          ),
        ],
      ),
    );
  }

  PreferredSizeWidget _buildAppBar(
    BuildContext context,
    ChatController chatController,
    ThemeController themeController,
  ) {
    return AppBar(
      title: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'SwiftChat AI',
            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 20),
          ),
          Obx(
            () => Text(
              chatController.isConnected.value
                  ? 'Online • AI Ready'
                  : 'Offline • Check Connection',
              style: TextStyle(
                fontSize: 12,
                color: chatController.isConnected.value
                    ? Colors.green
                    : Colors.red,
              ),
            ),
          ),
        ],
      ),
      actions: [
        // Search button
        IconButton(
          onPressed: () => chatController.toggleSearchMode(),
          icon: const Icon(Icons.search),
          tooltip: 'Search messages',
        ),

        // Theme toggle button
        Obx(
          () => IconButton(
            onPressed: () => themeController.toggleTheme(),
            icon: Icon(themeController.getThemeIcon()),
            tooltip: 'Toggle ${themeController.getThemeDescription()}',
          ),
        ),

        // More options menu
        PopupMenuButton<String>(
          onSelected: (value) => _handleMenuAction(value, chatController),
          itemBuilder: (context) => [
            const PopupMenuItem(
              value: 'stats',
              child: Row(
                children: [
                  Icon(Icons.analytics_outlined),
                  SizedBox(width: 8),
                  Text('Statistics'),
                ],
              ),
            ),
            const PopupMenuItem(
              value: 'clear',
              child: Row(
                children: [
                  Icon(Icons.clear_all),
                  SizedBox(width: 8),
                  Text('Clear Chat'),
                ],
              ),
            ),
            const PopupMenuItem(
              value: 'refresh',
              child: Row(
                children: [
                  Icon(Icons.refresh),
                  SizedBox(width: 8),
                  Text('Refresh Connection'),
                ],
              ),
            ),
            const PopupMenuItem(
              value: 'about',
              child: Row(
                children: [
                  Icon(Icons.info_outline),
                  SizedBox(width: 8),
                  Text('About'),
                ],
              ),
            ),
          ],
        ),
      ],
      backgroundColor: Theme.of(context).colorScheme.surface,
      elevation: 0,
      scrolledUnderElevation: 4,
    );
  }

  Widget _buildConnectionStatus(
    BuildContext context,
    ChatController chatController,
  ) {
    if (chatController.isConnected.value) return const SizedBox.shrink();

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      color: Colors.red.withValues(alpha: 0.1),
      child: Row(
        children: [
          Icon(Icons.wifi_off, size: 16, color: Colors.red.shade700),
          const SizedBox(width: 8),
          Text(
            'No connection to AI service',
            style: TextStyle(color: Colors.red.shade700, fontSize: 14),
          ),
          const Spacer(),
          TextButton(
            onPressed: () => chatController.refreshConnection(),
            child: const Text('Retry'),
          ),
        ],
      ),
    );
  }

  Widget _buildSearchResults(
    BuildContext context,
    ChatController chatController,
  ) {
    if (chatController.searchResults.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.search_off,
              size: 64,
              color: Theme.of(
                context,
              ).colorScheme.onSurface.withValues(alpha: 0.5),
            ),
            const SizedBox(height: 16),
            Text(
              chatController.searchQuery.value.isEmpty
                  ? 'Start typing to search messages'
                  : 'No messages found for "${chatController.searchQuery.value}"',
              style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                color: Theme.of(
                  context,
                ).colorScheme.onSurface.withValues(alpha: 0.7),
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.symmetric(vertical: 16),
      itemCount: chatController.searchResults.length,
      itemBuilder: (context, index) {
        final message = chatController.searchResults[index];
        return MessageBubble(message: message, showAnimation: false);
      },
    );
  }

  Widget _buildMessagesList(
    BuildContext context,
    ChatController chatController,
  ) {
    if (!chatController.hasMessages) {
      return _buildWelcomeMessage(context);
    }

    return ListView.builder(
      controller: chatController.scrollController,
      padding: const EdgeInsets.symmetric(vertical: 16),
      itemCount: chatController.messages.length,
      itemBuilder: (context, index) {
        final message = chatController.messages[index];
        return MessageBubble(
          message: message,
          showAnimation: index == chatController.messages.length - 1,
        );
      },
    );
  }

  Widget _buildWelcomeMessage(BuildContext context) {
    final theme = Theme.of(context);

    return SingleChildScrollView(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // App icon/logo
            Container(
              width: 80,
              height: 80,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    theme.colorScheme.primary,
                    theme.colorScheme.secondary,
                  ],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(20),
                boxShadow: [
                  BoxShadow(
                    color: theme.colorScheme.primary.withValues(alpha: 0.3),
                    blurRadius: 16,
                    offset: const Offset(0, 8),
                  ),
                ],
              ),
              child: Icon(
                Icons.smart_toy,
                size: 40,
                color: theme.colorScheme.onPrimary,
              ),
            ),

            const SizedBox(height: 24),

            // Welcome title
            Text(
              'Welcome to SwiftChat AI!',
              style: theme.textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.bold,
                color: theme.colorScheme.onSurface,
              ),
              textAlign: TextAlign.center,
            ),

            const SizedBox(height: 12),

            // Welcome subtitle
            Text(
              'I\'m your AI assistant powered by Groq. Ask me anything!',
              style: theme.textTheme.bodyLarge?.copyWith(
                color: theme.colorScheme.onSurface.withValues(alpha: 0.7),
              ),
              textAlign: TextAlign.center,
            ),

            const SizedBox(height: 32),

            // Suggested prompts
            Text(
              'Try asking me:',
              style: theme.textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.bold,
                color: theme.colorScheme.onSurface,
              ),
            ),

            const SizedBox(height: 16),

            ..._buildSuggestedPrompts(context),
          ],
        ),
      ),
    );
  }

  List<Widget> _buildSuggestedPrompts(BuildContext context) {
    final prompts = [
      'What can you help me with?',
      'Tell me a fun fact',
      'How does AI work?',
      'Write a creative story',
    ];

    return prompts
        .map(
          (prompt) => Padding(
            padding: const EdgeInsets.symmetric(vertical: 4),
            child: Material(
              color: Colors.transparent,
              child: InkWell(
                borderRadius: BorderRadius.circular(20),
                onTap: () => _sendSuggestedPrompt(prompt),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 8,
                  ),
                  decoration: BoxDecoration(
                    border: Border.all(
                      color: Theme.of(
                        context,
                      ).colorScheme.outline.withValues(alpha: 0.5),
                    ),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.lightbulb_outline,
                        size: 16,
                        color: Theme.of(context).colorScheme.primary,
                      ),
                      const SizedBox(width: 8),
                      Text(
                        prompt,
                        style: TextStyle(
                          color: Theme.of(context).colorScheme.onSurface,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        )
        .toList();
  }

  void _sendSuggestedPrompt(String prompt) {
    final chatController = Get.find<ChatController>();
    chatController.messageController.text = prompt;
    chatController.sendMessage();
  }

  void _handleMenuAction(String action, ChatController chatController) {
    switch (action) {
      case 'stats':
        Get.to(() => const ChatStatsScreen());
        break;
      case 'clear':
        _showClearDialog(chatController);
        break;
      case 'refresh':
        chatController.refreshConnection();
        break;
      case 'about':
        _showAboutDialog();
        break;
    }
  }

  void _showClearDialog(ChatController chatController) {
    Get.dialog(
      AlertDialog(
        title: const Text('Clear Chat History'),
        content: const Text(
          'Are you sure you want to clear all messages? This action cannot be undone.',
        ),
        actions: [
          TextButton(onPressed: () => Get.back(), child: const Text('Cancel')),
          FilledButton(
            onPressed: () {
              Get.back();
              chatController.clearMessages();
            },
            child: const Text('Clear'),
          ),
        ],
      ),
    );
  }

  void _showAboutDialog() {
    Get.dialog(
      AlertDialog(
        title: const Text('About SwiftChat AI'),
        content: const Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'SwiftChat AI is a modern chat application powered by Groq API and built with Flutter.',
            ),
            SizedBox(height: 16),
            Text('Features:', style: TextStyle(fontWeight: FontWeight.bold)),
            SizedBox(height: 8),
            Text('• Real-time AI conversations'),
            Text('• Local chat history'),
            Text('• Dark/Light theme support'),
            Text('• Material 3 design'),
            Text('• Responsive layout'),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Get.back(), child: const Text('Close')),
        ],
      ),
    );
  }
}
