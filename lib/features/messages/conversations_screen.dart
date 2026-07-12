import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/theme/app_colors.dart';
import '../../core/utils/formatting.dart';
import '../../models/conversation.dart';
import '../../providers/auth_providers.dart';
import '../../providers/chat_providers.dart';
import '../../widgets/async_value_view.dart';
import '../../widgets/opportunity_card.dart';
import 'chat_screen.dart';

/// Inbox: the list of the user's chat threads. Shown as the "Messages" tab for
/// both students and startups.
class ConversationsScreen extends ConsumerWidget {
  const ConversationsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final me = ref.watch(currentUserProvider).asData?.value;
    final async = ref.watch(conversationsProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Messages')),
      body: SafeArea(
        child: AsyncValueView<List<Conversation>>(
          value: async,
          data: (conversations) {
            if (conversations.isEmpty) {
              return const EmptyState(
                icon: Icons.forum_outlined,
                title: 'No messages yet',
                subtitle:
                    'When you connect over an application, chats appear here.',
              );
            }
            return ListView.separated(
              padding: const EdgeInsets.all(16),
              itemCount: conversations.length,
              separatorBuilder: (_, _) => const SizedBox(height: 8),
              itemBuilder: (_, i) {
                final c = conversations[i];
                final otherName = me == null ? '' : c.otherName(me.uid);
                return _ConversationTile(
                  conversation: c,
                  otherName: otherName,
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => ChatScreen(
                        conversationId: c.id,
                        title: otherName,
                        subtitle: c.opportunityTitle,
                      ),
                    ),
                  ),
                );
              },
            );
          },
        ),
      ),
    );
  }
}

class _ConversationTile extends StatelessWidget {
  const _ConversationTile({
    required this.conversation,
    required this.otherName,
    required this.onTap,
  });

  final Conversation conversation;
  final String otherName;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = conversation;
    final hasMessage = c.lastMessage.isNotEmpty;
    return InkWell(
      borderRadius: BorderRadius.circular(16),
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 4),
        child: Row(
          children: [
            StartupAvatar(name: otherName.isEmpty ? '?' : otherName),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(otherName,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                          fontWeight: FontWeight.w700, fontSize: 15)),
                  const SizedBox(height: 2),
                  Text(
                    hasMessage ? c.lastMessage : 'Re: ${c.opportunityTitle}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                        color: AppColors.textSecondary, fontSize: 13),
                  ),
                ],
              ),
            ),
            if (hasMessage) ...[
              const SizedBox(width: 8),
              Text(timeAgo(c.lastMessageAt),
                  style: const TextStyle(
                      color: AppColors.textSecondary, fontSize: 11)),
            ],
          ],
        ),
      ),
    );
  }
}
