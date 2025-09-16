import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../controllers/chat_controller.dart';

/// Widget for displaying conversation starter suggestions
class ConversationStarters extends StatelessWidget {
  const ConversationStarters({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final chatController = Get.find<ChatController>();

    final starters = _getConversationStarters();

    return Container(
      margin: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header
          Row(
            children: [
              Icon(
                Icons.lightbulb_outline,
                color: theme.colorScheme.primary,
                size: 20,
              ),
              const SizedBox(width: 8),
              Text(
                'Conversation Starters',
                style: theme.textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: theme.colorScheme.primary,
                ),
              ),
            ],
          ),

          const SizedBox(height: 12),

          // Starters grid
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              mainAxisSpacing: 8,
              crossAxisSpacing: 8,
              childAspectRatio: 2.5,
            ),
            itemCount: starters.length,
            itemBuilder: (context, index) {
              final starter = starters[index];
              return _buildStarterCard(starter, theme, chatController);
            },
          ),
        ],
      ),
    );
  }

  /// Build individual starter card
  Widget _buildStarterCard(
    ConversationStarter starter,
    ThemeData theme,
    ChatController chatController,
  ) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: () => _sendStarter(starter.prompt, chatController),
        child: Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: theme.colorScheme.surfaceContainerHighest.withValues(
              alpha: 0.5,
            ),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: theme.colorScheme.outline.withValues(alpha: 0.3),
              width: 1,
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // Icon
              Icon(starter.icon, color: theme.colorScheme.primary, size: 16),

              const SizedBox(height: 4),

              // Title
              Text(
                starter.title,
                style: theme.textTheme.bodySmall?.copyWith(
                  fontWeight: FontWeight.w600,
                  color: theme.colorScheme.onSurfaceVariant,
                ),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// Send starter prompt
  void _sendStarter(String prompt, ChatController chatController) {
    chatController.messageController.text = prompt;
    chatController.sendMessage();
  }

  /// Get list of conversation starters
  List<ConversationStarter> _getConversationStarters() {
    return [
      ConversationStarter(
        title: 'Fun Facts',
        prompt: 'Tell me an interesting fun fact I probably don\'t know!',
        icon: Icons.lightbulb,
      ),
      ConversationStarter(
        title: 'Creative Writing',
        prompt: 'Write a short creative story in any genre you choose.',
        icon: Icons.edit,
      ),
      ConversationStarter(
        title: 'Life Advice',
        prompt:
            'Give me some practical advice for improving daily productivity.',
        icon: Icons.psychology,
      ),
      ConversationStarter(
        title: 'Technology',
        prompt: 'Explain an emerging technology that will change the future.',
        icon: Icons.computer,
      ),
      ConversationStarter(
        title: 'Science',
        prompt: 'Explain a fascinating scientific concept in simple terms.',
        icon: Icons.science,
      ),
      ConversationStarter(
        title: 'Philosophy',
        prompt: 'Share a thought-provoking philosophical question.',
        icon: Icons.school,
      ),
      ConversationStarter(
        title: 'Creativity',
        prompt: 'Give me a creative challenge or exercise to try.',
        icon: Icons.palette,
      ),
      ConversationStarter(
        title: 'Learning',
        prompt: 'Suggest something new and interesting I should learn about.',
        icon: Icons.menu_book,
      ),
    ];
  }
}

/// Model for conversation starter
class ConversationStarter {
  final String title;
  final String prompt;
  final IconData icon;

  ConversationStarter({
    required this.title,
    required this.prompt,
    required this.icon,
  });
}
