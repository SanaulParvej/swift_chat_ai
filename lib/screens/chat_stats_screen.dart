import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../controllers/chat_controller.dart';
import '../services/storage_service.dart';

/// Screen showing chat statistics and insights
class ChatStatsScreen extends StatelessWidget {
  const ChatStatsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final chatController = Get.find<ChatController>();

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Chat Statistics',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        backgroundColor: theme.colorScheme.surface,
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Overview Cards
            _buildOverviewSection(theme, chatController),

            const SizedBox(height: 24),

            // Message Analysis
            _buildMessageAnalysisSection(theme, chatController),

            const SizedBox(height: 24),

            // Activity Insights
            _buildActivitySection(theme, chatController),

            const SizedBox(height: 24),

            // Storage Info
            _buildStorageSection(theme),
          ],
        ),
      ),
    );
  }

  /// Build overview statistics section
  Widget _buildOverviewSection(ThemeData theme, ChatController chatController) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Overview',
          style: theme.textTheme.headlineSmall?.copyWith(
            fontWeight: FontWeight.bold,
            color: theme.colorScheme.onSurface,
          ),
        ),

        const SizedBox(height: 16),

        Row(
          children: [
            Expanded(
              child: _buildStatCard(
                'Total Messages',
                '${chatController.messageCount}',
                Icons.message,
                theme.colorScheme.primary,
                theme,
              ),
            ),

            const SizedBox(width: 12),

            Expanded(
              child: _buildStatCard(
                'Your Messages',
                '${_getUserMessageCount(chatController)}',
                Icons.person,
                theme.colorScheme.secondary,
                theme,
              ),
            ),
          ],
        ),

        const SizedBox(height: 12),

        Row(
          children: [
            Expanded(
              child: _buildStatCard(
                'AI Responses',
                '${_getAIMessageCount(chatController)}',
                Icons.smart_toy,
                theme.colorScheme.tertiary,
                theme,
              ),
            ),

            const SizedBox(width: 12),

            Expanded(
              child: _buildStatCard(
                'Conversations',
                '${_getConversationCount(chatController)}',
                Icons.chat_bubble_outline,
                Colors.green,
                theme,
              ),
            ),
          ],
        ),
      ],
    );
  }

  /// Build message analysis section
  Widget _buildMessageAnalysisSection(
    ThemeData theme,
    ChatController chatController,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Message Analysis',
          style: theme.textTheme.headlineSmall?.copyWith(
            fontWeight: FontWeight.bold,
            color: theme.colorScheme.onSurface,
          ),
        ),

        const SizedBox(height: 16),

        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: theme.colorScheme.surfaceContainerHighest.withValues(
              alpha: 0.5,
            ),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Column(
            children: [
              _buildAnalysisRow(
                'Average Message Length',
                '${_getAverageMessageLength(chatController)} characters',
                Icons.text_fields,
                theme,
              ),
              const Divider(),
              _buildAnalysisRow(
                'Longest Message',
                '${_getLongestMessage(chatController)} characters',
                Icons.format_size,
                theme,
              ),
              const Divider(),
              _buildAnalysisRow(
                'Most Active Time',
                _getMostActiveTime(chatController),
                Icons.schedule,
                theme,
              ),
              const Divider(),
              _buildAnalysisRow(
                'Favorite Topics',
                _getFavoriteTopics(chatController),
                Icons.topic,
                theme,
              ),
            ],
          ),
        ),
      ],
    );
  }

  /// Build activity insights section
  Widget _buildActivitySection(ThemeData theme, ChatController chatController) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Activity Insights',
          style: theme.textTheme.headlineSmall?.copyWith(
            fontWeight: FontWeight.bold,
            color: theme.colorScheme.onSurface,
          ),
        ),

        const SizedBox(height: 16),

        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: theme.colorScheme.surfaceContainerHighest.withValues(
              alpha: 0.5,
            ),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Column(
            children: [
              _buildActivityRow(
                'First Message',
                _getFirstMessageDate(chatController),
                Icons.first_page,
                theme,
              ),
              const Divider(),
              _buildActivityRow(
                'Last Message',
                _getLastMessageDate(chatController),
                Icons.last_page,
                theme,
              ),
              const Divider(),
              _buildActivityRow(
                'Most Active Day',
                _getMostActiveDay(chatController),
                Icons.calendar_today,
                theme,
              ),
              const Divider(),
              _buildActivityRow(
                'Chat Streak',
                '${_getChatStreak(chatController)} days',
                Icons.local_fire_department,
                theme,
              ),
            ],
          ),
        ),
      ],
    );
  }

  /// Build storage information section
  Widget _buildStorageSection(ThemeData theme) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Storage Information',
          style: theme.textTheme.headlineSmall?.copyWith(
            fontWeight: FontWeight.bold,
            color: theme.colorScheme.onSurface,
          ),
        ),

        const SizedBox(height: 16),

        FutureBuilder<Map<String, dynamic>>(
          future: Future.value(StorageService.getStorageStats()),
          builder: (context, snapshot) {
            if (!snapshot.hasData) {
              return const CircularProgressIndicator();
            }

            final stats = snapshot.data!;
            return Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: theme.colorScheme.surfaceContainerHighest.withValues(
                  alpha: 0.5,
                ),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Column(
                children: [
                  _buildStorageRow(
                    'Messages Stored',
                    '${stats['messageCount']}',
                    Icons.storage,
                    theme,
                  ),
                  const Divider(),
                  _buildStorageRow(
                    'Settings Stored',
                    '${stats['settingsCount']}',
                    Icons.settings,
                    theme,
                  ),
                  const Divider(),
                  _buildStorageRow(
                    'Last Updated',
                    _formatDate(stats['lastUpdated']),
                    Icons.update,
                    theme,
                  ),
                ],
              ),
            );
          },
        ),
      ],
    );
  }

  /// Build individual stat card
  Widget _buildStatCard(
    String title,
    String value,
    IconData icon,
    Color color,
    ThemeData theme,
  ) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withValues(alpha: 0.3), width: 1),
      ),
      child: Column(
        children: [
          Icon(icon, color: color, size: 24),
          const SizedBox(height: 8),
          Text(
            value,
            style: theme.textTheme.headlineSmall?.copyWith(
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            title,
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurface.withValues(alpha: 0.7),
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  /// Build analysis row
  Widget _buildAnalysisRow(
    String label,
    String value,
    IconData icon,
    ThemeData theme,
  ) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          Icon(icon, color: theme.colorScheme.primary, size: 20),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              label,
              style: theme.textTheme.bodyMedium?.copyWith(
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
          Text(
            value,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.onSurface.withValues(alpha: 0.7),
            ),
          ),
        ],
      ),
    );
  }

  /// Build activity row
  Widget _buildActivityRow(
    String label,
    String value,
    IconData icon,
    ThemeData theme,
  ) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          Icon(icon, color: theme.colorScheme.secondary, size: 20),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              label,
              style: theme.textTheme.bodyMedium?.copyWith(
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
          Flexible(
            child: Text(
              value,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurface.withValues(alpha: 0.7),
              ),
              textAlign: TextAlign.end,
            ),
          ),
        ],
      ),
    );
  }

  /// Build storage row
  Widget _buildStorageRow(
    String label,
    String value,
    IconData icon,
    ThemeData theme,
  ) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          Icon(icon, color: theme.colorScheme.tertiary, size: 20),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              label,
              style: theme.textTheme.bodyMedium?.copyWith(
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
          Text(
            value,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.onSurface.withValues(alpha: 0.7),
            ),
          ),
        ],
      ),
    );
  }

  // Helper methods for statistics calculation
  int _getUserMessageCount(ChatController controller) {
    return controller.messages
        .where((msg) => msg.type.toString().contains('user'))
        .length;
  }

  int _getAIMessageCount(ChatController controller) {
    return controller.messages
        .where((msg) => msg.type.toString().contains('ai'))
        .length;
  }

  int _getConversationCount(ChatController controller) {
    // Simple heuristic: count conversation breaks (gaps > 1 hour)
    if (controller.messages.isEmpty) return 0;

    int conversations = 1;
    for (int i = 1; i < controller.messages.length; i++) {
      final timeDiff = controller.messages[i].timestamp.difference(
        controller.messages[i - 1].timestamp,
      );
      if (timeDiff.inHours > 1) {
        conversations++;
      }
    }
    return conversations;
  }

  int _getAverageMessageLength(ChatController controller) {
    if (controller.messages.isEmpty) return 0;

    final totalLength = controller.messages
        .where((msg) => !msg.isTyping)
        .map((msg) => msg.content.length)
        .reduce((a, b) => a + b);

    return (totalLength /
            controller.messages.where((msg) => !msg.isTyping).length)
        .round();
  }

  int _getLongestMessage(ChatController controller) {
    if (controller.messages.isEmpty) return 0;

    return controller.messages
        .where((msg) => !msg.isTyping)
        .map((msg) => msg.content.length)
        .reduce((a, b) => a > b ? a : b);
  }

  String _getMostActiveTime(ChatController controller) {
    if (controller.messages.isEmpty) return 'No data';

    // Group messages by hour
    final hourCounts = <int, int>{};
    for (final msg in controller.messages) {
      final hour = msg.timestamp.hour;
      hourCounts[hour] = (hourCounts[hour] ?? 0) + 1;
    }

    final mostActiveHour = hourCounts.entries
        .reduce((a, b) => a.value > b.value ? a : b)
        .key;
    return '${mostActiveHour.toString().padLeft(2, '0')}:00 - ${(mostActiveHour + 1).toString().padLeft(2, '0')}:00';
  }

  String _getFavoriteTopics(ChatController controller) {
    // Simple keyword analysis
    final keywords = [
      'code',
      'help',
      'question',
      'explain',
      'how',
      'what',
      'why',
    ];
    final counts = <String, int>{};

    for (final msg in controller.messages) {
      for (final keyword in keywords) {
        if (msg.content.toLowerCase().contains(keyword)) {
          counts[keyword] = (counts[keyword] ?? 0) + 1;
        }
      }
    }

    if (counts.isEmpty) return 'General chat';

    final top = counts.entries.reduce((a, b) => a.value > b.value ? a : b);
    return top.key.toUpperCase();
  }

  String _getFirstMessageDate(ChatController controller) {
    if (controller.messages.isEmpty) return 'No messages';

    final first = controller.messages.first;
    return _formatDate(first.timestamp.toIso8601String());
  }

  String _getLastMessageDate(ChatController controller) {
    if (controller.messages.isEmpty) return 'No messages';

    final last = controller.messages.last;
    return _formatDate(last.timestamp.toIso8601String());
  }

  String _getMostActiveDay(ChatController controller) {
    if (controller.messages.isEmpty) return 'No data';

    // Group messages by day of week
    final dayCounts = <int, int>{};
    for (final msg in controller.messages) {
      final day = msg.timestamp.weekday;
      dayCounts[day] = (dayCounts[day] ?? 0) + 1;
    }

    final mostActiveDay = dayCounts.entries
        .reduce((a, b) => a.value > b.value ? a : b)
        .key;

    const days = [
      'Monday',
      'Tuesday',
      'Wednesday',
      'Thursday',
      'Friday',
      'Saturday',
      'Sunday',
    ];
    return days[mostActiveDay - 1];
  }

  int _getChatStreak(ChatController controller) {
    if (controller.messages.isEmpty) return 0;

    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    int streak = 0;

    // Simple streak calculation - days with messages
    final messageDays =
        controller.messages
            .map(
              (msg) => DateTime(
                msg.timestamp.year,
                msg.timestamp.month,
                msg.timestamp.day,
              ),
            )
            .toSet()
            .toList()
          ..sort((a, b) => b.compareTo(a));

    DateTime checkDate = today;
    for (final messageDay in messageDays) {
      if (messageDay.isAtSameMomentAs(checkDate)) {
        streak++;
        checkDate = checkDate.subtract(const Duration(days: 1));
      } else if (messageDay.isBefore(checkDate)) {
        break;
      }
    }

    return streak;
  }

  String _formatDate(String? isoString) {
    if (isoString == null) return 'Unknown';

    try {
      final date = DateTime.parse(isoString);
      return '${date.day}/${date.month}/${date.year}';
    } catch (e) {
      return 'Invalid date';
    }
  }
}
