import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/chat_repository.dart';
import '../models/chat_message.dart';

final chatMessagesProvider =
StreamProvider.autoDispose.family<List<ChatMessage>, String>(
      (ref, campaignId) => ref.read(chatRepositoryProvider).watch(campaignId),
);

class ChatActions {
  ChatActions(this._ref);
  final Ref _ref;

  Future<void> send(String campaignId, String body) =>
      _ref.read(chatRepositoryProvider).send(campaignId, body);

  Future<void> addMember(String campaignId, String email) =>
      _ref.read(chatRepositoryProvider).addMember(campaignId, email);
}

final chatActionsProvider = Provider<ChatActions>((ref) => ChatActions(ref));// Chat Controller Placeholder
