/// Akun Instagram yang terhubung (Instagram API with Instagram Login).
class IgAccount {
  const IgAccount({
    required this.username,
    required this.followers,
    required this.mediaCount,
  });

  final String username;
  final int followers;
  final int mediaCount;

  factory IgAccount.fromMap(Map<String, dynamic> m) => IgAccount(
    username: (m['username'] as String?) ?? '-',
    followers: (m['followers_count'] as num?)?.toInt() ?? 0,
    mediaCount: (m['media_count'] as num?)?.toInt() ?? 0,
  );
}

/// Reach akun untuk satu hari.
class IgDailyReach {
  const IgDailyReach(this.day, this.value);
  final DateTime day;
  final int value;
}

/// Satu postingan beserta metrik aslinya dari Instagram.
/// Metrik insight bernilai null jika API menolaknya (mis. postingan lama).
class IgMedia {
  const IgMedia({
    required this.id,
    required this.caption,
    required this.type,
    required this.permalink,
    required this.timestamp,
    required this.likes,
    required this.comments,
    this.thumbnailUrl,
    this.reach,
    this.saved,
    this.shares,
    this.interactions,
  });

  final String id;
  final String caption;
  final String type; // IMAGE, VIDEO, CAROUSEL_ALBUM
  final String permalink;
  final DateTime timestamp;
  final int likes;
  final int comments;
  final String? thumbnailUrl;
  final int? reach;
  final int? saved;
  final int? shares;
  final int? interactions;

  /// Engagement rate (%) = total interaksi / reach. Null jika reach tidak ada.
  double? get engagementRate {
    final r = reach, i = interactions;
    if (r == null || r == 0 || i == null) return null;
    return i / r * 100;
  }

  /// [insights] = peta nama metrik -> nilai, hasil `/{media-id}/insights`.
  factory IgMedia.fromMap(Map<String, dynamic> m, Map<String, int> insights) =>
      IgMedia(
        id: m['id'] as String,
        caption: (m['caption'] as String?) ?? '',
        type: (m['media_type'] as String?) ?? 'IMAGE',
        permalink: (m['permalink'] as String?) ?? '',
        timestamp: DateTime.parse(m['timestamp'] as String).toLocal(),
        likes: (m['like_count'] as num?)?.toInt() ?? 0,
        comments: (m['comments_count'] as num?)?.toInt() ?? 0,
        thumbnailUrl:
        (m['thumbnail_url'] as String?) ?? (m['media_url'] as String?),
        reach: insights['reach'],
        saved: insights['saved'],
        shares: insights['shares'],
        interactions: insights['total_interactions'],
      );
}