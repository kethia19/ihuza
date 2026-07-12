import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../models/application.dart';
import '../../models/conversation.dart';
import '../../providers/auth_providers.dart';
import '../../providers/repository_providers.dart';
import 'chat_screen.dart';

/// Opens (creating if needed) the chat thread tied to an [application] and
/// navigates to it. Works from both sides: the student's "My Applications" and
/// the startup's applicant pipeline both call this, landing in the same thread
/// because the conversation id equals the application id.
Future<void> openChatForApplication(
  BuildContext context,
  WidgetRef ref,
  Application application,
) async {
  final me = ref.read(currentUserProvider).asData?.value;
  if (me == null) return;

  // We need the startup founder's uid to be the second participant.
  final startup =
      await ref.read(startupRepositoryProvider).getStartup(application.startupId);
  if (startup == null || !context.mounted) return;

  final conversation = Conversation(
    id: application.id, // one thread per application
    participants: [application.studentId, startup.createdBy],
    studentId: application.studentId,
    studentName: application.studentName,
    startupId: application.startupId,
    startupName: application.startupName,
    startupAdminUid: startup.createdBy,
    opportunityId: application.opportunityId,
    opportunityTitle: application.opportunityTitle,
    lastMessageAt: DateTime.now(),
    createdAt: DateTime.now(),
  );

  await ref.read(chatRepositoryProvider).ensureConversation(conversation);
  if (!context.mounted) return;

  Navigator.of(context).push(
    MaterialPageRoute(
      builder: (_) => ChatScreen(
        conversationId: conversation.id,
        title: conversation.otherName(me.uid),
        subtitle: conversation.opportunityTitle,
      ),
    ),
  );
}
