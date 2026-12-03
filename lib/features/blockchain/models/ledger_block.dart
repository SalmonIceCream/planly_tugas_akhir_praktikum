import 'dart:convert';

import 'package:crypto/crypto.dart';

/// Satu blok di ledger perubahan & persetujuan konten.
class LedgerBlock {
  const LedgerBlock({
    required this.index,
    required this.ts,
    required this.userId,
    required this.userName,
    required this.action,
    required this.contentId,
    required this.contentTitle,
    required this.prevHash,
    required this.hash,
  });

  /// Hash blok pertama (genesis) menunjuk ke "tidak ada blok sebelumnya".
  static final genesisHash = '0' * 64;

  final int index;
  final String ts; // ISO-8601 UTC
  final String userId;
  final String userName;
  final String action;
  final String? contentId;
  final String contentTitle;
  final String prevHash;
  final String hash;

  /// SHA-256 dari seluruh isi blok + hash blok sebelumnya.
  /// Mengubah satu karakter saja pada blok mana pun mengubah hash-nya
  /// sehingga rantai setelahnya tidak cocok lagi.
  static String computeHash({
    required int index,
    required String ts,
    required String userId,
    required String action,
    required String? contentId,
    required String contentTitle,
    required String prevHash,
  }) {
    final data = jsonEncode([index, ts, userId, action, contentId, contentTitle, prevHash]);
    return sha256.convert(utf8.encode(data)).toString();
  }

  /// Membuat blok baru yang menyambung ke [prev] (null = blok pertama).
  factory LedgerBlock.next(
      LedgerBlock? prev, {
        required String userId,
        required String userName,
        required String action,
        required String? contentId,
        required String contentTitle,
        DateTime? now,
      }) {
    final index = prev == null ? 0 : prev.index + 1;
    final prevHash = prev?.hash ?? genesisHash;
    final ts = (now ?? DateTime.now()).toUtc().toIso8601String();
    return LedgerBlock(
      index: index,
      ts: ts,
      userId: userId,
      userName: userName,
      action: action,
      contentId: contentId,
      contentTitle: contentTitle,
      prevHash: prevHash,
      hash: computeHash(
        index: index,
        ts: ts,
        userId: userId,
        action: action,
        contentId: contentId,
        contentTitle: contentTitle,
        prevHash: prevHash,
      ),
    );
  }

  factory LedgerBlock.fromMap(Map<String, dynamic> m) => LedgerBlock(
    index: m['block_index'] as int,
    ts: m['ts'] as String,
    userId: m['user_id'] as String,
    userName: m['user_name'] as String,
    action: m['action'] as String,
    contentId: m['content_id'] as String?,
    contentTitle: (m['content_title'] as String?) ?? '',
    prevHash: m['prev_hash'] as String,
    hash: m['hash'] as String,
  );

  Map<String, dynamic> toMap(String campaignId) => {
    'campaign_id': campaignId,
    'block_index': index,
    'ts': ts,
    'user_id': userId,
    'user_name': userName,
    'action': action,
    'content_id': contentId,
    'content_title': contentTitle,
    'prev_hash': prevHash,
    'hash': hash,
  };

  /// Memeriksa seluruh rantai (urut dari blok 0). Mengembalikan indeks blok
  /// pertama yang rusak, atau null jika rantai valid.
  static int? firstInvalid(List<LedgerBlock> chain) {
    for (var i = 0; i < chain.length; i++) {
      final b = chain[i];
      final expectedPrev = i == 0 ? genesisHash : chain[i - 1].hash;
      final recomputed = computeHash(
        index: b.index,
        ts: b.ts,
        userId: b.userId,
        action: b.action,
        contentId: b.contentId,
        contentTitle: b.contentTitle,
        prevHash: b.prevHash,
      );
      if (b.index != i || b.prevHash != expectedPrev || b.hash != recomputed) {
        return b.index;
      }
    }
    return null;
  }
}