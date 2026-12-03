import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../shared/models/enums.dart';
import '../models/campaign.dart';

class CampaignRepository {
  CampaignRepository(this._client);
  final SupabaseClient _client;

  SupabaseQueryBuilder get _table => _client.from('campaigns');

  Future<List<Campaign>> fetchAll() async {
    final response = await _table
        .select()
        .order('start_date', ascending: false);
    return (response as List)
        .map((m) => Campaign.fromMap(m as Map<String, dynamic>))
        .toList();
  }

  Future<void> create(Campaign campaign) async {
    await _table.insert(campaign.toMap());
  }

  Future<void> update(Campaign campaign) async {
    await _table.update(campaign.toMap()).eq('id', campaign.id);
  }

  Future<void> setStatus(String id, CampaignStatus status) async {
    await _table.update({'status': status.value}).eq('id', id);
  }
}

final campaignRepositoryProvider = Provider<CampaignRepository>(
  (ref) => CampaignRepository(Supabase.instance.client),
);
