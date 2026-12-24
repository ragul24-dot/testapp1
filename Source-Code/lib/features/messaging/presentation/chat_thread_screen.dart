import 'package:material_ui/material_ui.dart';

import '../../../core/responsive/breakpoints.dart';
import '../../../core/responsive/responsive_layout.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/widgets/status_badge.dart';
import '../application/messaging_controller.dart';
import '../domain/chat_models.dart';

/// Secure item-scoped chat thread masking private phone/email details.
class ChatThreadScreen extends StatefulWidget {
  const ChatThreadScreen({
    super.key,
    required this.conversationId,
    required this.messagingController,
    required this.currentUserName,
  });

  final String conversationId;
  final MessagingController messagingController;
  final String currentUserName;

  @override
  State<ChatThreadScreen> createState() => _ChatThreadScreenState();
}

class _ChatThreadScreenState extends State<ChatThreadScreen> {
  static const List<String> _quickReplies = [
    'Is this item still available?',
    'Can we meet at a public spot?',
    'I can verify unique details.',
  ];

  final TextEditingController _composerController = TextEditingController();

  @override
  void dispose() {
    _composerController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = AppColors.of(context);

    return ListenableBuilder(
      listenable: widget.messagingController,
      builder: (context, _) {
        final conversation =
            widget.messagingController.findById(widget.conversationId);

        if (conversation == null) {
          return Scaffold(
            appBar: AppBar(title: const Text('Chat')),
            body: const Center(child: Text('Conversation not found.')),
          );
        }

        return Scaffold(
          appBar: AppBar(
            title: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  conversation.otherPartyName,
                  style: theme.textTheme.titleMedium,
                ),
                Text(
                  conversation.itemTitle,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: colors.textMuted,
                  ),
                ),
              ],
            ),
            actions: [
              Padding(
                padding: const EdgeInsets.only(right: AppSpacing.md),
                child: ItemStatusBadge(
                  type: conversation.itemType,
                  status: conversation.itemStatus,
                ),
              ),
            ],
          ),
          body: SafeArea(
            child: ResponsiveContainer(
              maxWidth: AppBreakpoints.formMaxWidth + 120,
              child: Column(
                children: [
                  Container(
                    width: double.infinity,
                    margin: const EdgeInsets.only(top: AppSpacing.xs),
                    padding: const EdgeInsets.all(AppSpacing.sm),
                    decoration: BoxDecoration(
                      color: colors.trustTint,
                      borderRadius: BorderRadius.circular(AppRadius.md),
                      border: Border.all(color: colors.borderSubtle),
                    ),
                    child: Row(
                      children: [
                        Icon(
                          Icons.shield_outlined,
                          size: AppSizes.iconSm,
                          color: theme.colorScheme.primary,
                        ),
                        const SizedBox(width: AppSpacing.xs),
                        Expanded(
                          child: Text(
                            'Secure relay chat: phone numbers and emails are automatically hidden for safety.',
                            style: theme.textTheme.bodySmall,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Expanded(
                    child: conversation.messages.isEmpty
                        ? Center(
                            child: Text(
                              'Send a message to coordinate safely with ${conversation.otherPartyName}.',
                              textAlign: TextAlign.center,
                              style: theme.textTheme.bodyMedium?.copyWith(
                                color: colors.textMuted,
                              ),
                            ),
                          )
                        : ListView.separated(
                            padding: const EdgeInsets.symmetric(
                              vertical: AppSpacing.md,
                            ),
                            itemCount: conversation.messages.length,
                            separatorBuilder: (_, _) =>
                                const SizedBox(height: AppSpacing.sm),
                            itemBuilder: (context, index) {
                              return _MessageBubble(
                                message: conversation.messages[index],
                              );
                            },
                          ),
                  ),
                  SizedBox(
                    height: 38,
                    child: ListView.separated(
                      scrollDirection: Axis.horizontal,
                      itemCount: _quickReplies.length,
                      separatorBuilder: (_, _) =>
                          const SizedBox(width: AppSpacing.xs),
                      itemBuilder: (context, index) {
                        final reply = _quickReplies[index];
                        return ActionChip(
                          label: Text(reply),
                          onPressed: () => _send(reply),
                        );
                      },
                    ),
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  Padding(
                    padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                    child: Row(
                      children: [
                        Expanded(
                          child: TextField(
                            controller: _composerController,
                            textInputAction: TextInputAction.send,
                            onSubmitted: _send,
                            decoration: const InputDecoration(
                              hintText: 'Write a secure message...',
                            ),
                          ),
                        ),
                        const SizedBox(width: AppSpacing.xs),
                        FilledButton(
                          onPressed: () => _send(_composerController.text),
                          style: FilledButton.styleFrom(
                            minimumSize: const Size(52, 48),
                            padding: const EdgeInsets.symmetric(horizontal: 14),
                          ),
                          child: const Icon(Icons.send_outlined),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  void _send(String text) {
    if (text.trim().isEmpty) return;
    widget.messagingController.sendMessage(
      conversationId: widget.conversationId,
      senderName: widget.currentUserName,
      rawText: text,
    );
    _composerController.clear();
  }
}

class _MessageBubble extends StatelessWidget {
  const _MessageBubble({required this.message});

  final ChatMessage message;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = AppColors.of(context);
    final isMe = message.isFromCurrentUser;

    final bgColor = isMe
        ? theme.colorScheme.primaryContainer
        : colors.surfaceElevated;
    final fgColor = isMe
        ? theme.colorScheme.onPrimaryContainer
        : theme.colorScheme.onSurface;

    return Align(
      alignment: isMe ? Alignment.centerRight : Alignment.centerLeft,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 300),
        child: Container(
          padding: const EdgeInsets.all(AppSpacing.sm),
          decoration: BoxDecoration(
            color: bgColor,
            borderRadius: BorderRadius.circular(AppRadius.md),
            border: isMe ? null : Border.all(color: colors.borderSubtle),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                message.text,
                style: theme.textTheme.bodyMedium?.copyWith(color: fgColor),
              ),
              if (message.wasRedacted) ...[
                const SizedBox(height: 4),
                Text(
                  'Private contact details hidden for safety',
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: colors.found,
                  ),
                ),
              ],
              const SizedBox(height: 4),
              Text(
                '${message.senderName} · ${message.timestampLabel}',
                style: theme.textTheme.labelSmall?.copyWith(
                  color: isMe ? fgColor.withValues(alpha: 0.8) : colors.textMuted,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
