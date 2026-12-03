import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../models/chat_message.dart';
import '../../../l10n/l10n.dart';

class ChatRepository {
  ChatRepository(this._db);
  final SupabaseClient _db;

  /// Aliran realtime (Supabase Realtime) pesan satu campaign, terlama di atas.
  /// ponytail: stream memuat semua pesan; tambahkan paginasi bila obrolan panjang.
  Stream<List<ChatMessage>> watch(String campaignId) => _db
      .from('chat_messages')
      .stream(primaryKey: ['id'])
      .eq('campaign_id', campaignId)
      .order('created_at', ascending: true)
      .map((rows) => rows.map(ChatMessage.fromMap).toList());

  Future<void> send(String campaignId, String body) async {
    final user = _db.auth.currentUser!;
    final name = (user.userMetadata?['full_name'] as String?) ??
        user.email ??
        l10n.userFallback;
    await _db.from('chat_messages').insert({
      'campaign_id': campaignId,
      'user_id': user.id,
      'sender_name': name,
      'body': body.trim(),
    });
  }

  Future<void> addMember(String campaignId, String email) => _db.rpc(
    'add_campaign_member',
    params: {'p_campaign': campaignId, 'p_email': email},
  );
}

final chatRepositoryProvider = Provider<ChatRepository>(
      (ref) => ChatRepository(Supabase.instance.client),
);// Chat Repository Placeholder
