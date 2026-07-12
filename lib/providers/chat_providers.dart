import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/conversation.dart';
import 'auth_providers.dart';
import 'repository_providers.dart';

/// The signed-in user's chat threads (inbox), live.
final conversationsProvider = StreamProvider<List<Conversation>>((ref) {
  final user = ref.watch(currentUserProvider).asData?.value;
  if (user == null) return Stream.value(const []);
  return ref.watch(chatRepositoryProvider).watchConversations(user.uid);
});

/// Live messages for one conversation.
final messagesProvider =
    StreamProvider.family<List<Message>, String>((ref, conversationId) {
  return ref.watch(chatRepositoryProvider).watchMessages(conversationId);
});
