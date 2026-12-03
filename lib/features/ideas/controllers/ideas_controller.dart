import 'dart:async';
import 'dart:convert';
import 'dart:math';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../l10n/l10n.dart';
import '../../../shared/models/enums.dart';
import '../../ai_assistant/data/ai_repository.dart';
import '../../campaigns/models/campaign.dart';
import '../models/content_idea.dart';
import '../models/shake_detector.dart';

const _system = '''
Kamu adalah Content Idea Assistant untuk tim social media (Instagram).
Buat SATU ide konten yang spesifik untuk campaign pada JSON masukan, sesuai "angle".
Balas HANYA dengan JSON valid berbentuk:
{
  "title": "judul ide, maks 6 kata",
  "content_type": "static_post" | "carousel" | "reel" | "story" | "video",
  "funnel_stage": "awareness" | "consideration" | "conversion" | "retention",
  "pillar": "Educational" | "Entertainment" | "Community" | "Promotional" | "Product",
  "hook": "kalimat pembuka konten, maks 15 kata",
  "trend": "format/gaya konten yang dipakai, 1 kalimat",
  "why": "alasan ide ini cocok untuk campaign & audiensnya, 1 kalimat"
}
Aturan:
- Tulis title, hook, trend, dan why dalam bahasa pada field "language".
- Jangan mengulang ide pada "avoid_titles".
- Jangan mengarang angka, data, atau nama tren yang tidak kamu ketahui pasti.
''';

/// Bank ide statis per sudut. {c} diganti judul campaign. Dipakai saat tidak
/// ada API key atau AI gagal (offline, kuota habis), supaya guncangan selalu
/// menghasilkan ide.
const _bank = <IdeaAngle, List<(String, ContentType, FunnelStage, String, String, String)>>{
  IdeaAngle.viral: [
    ('Trend audio + POV tim', ContentType.reel, FunnelStage.awareness, 'Entertainment', 'POV: kamu baru tahu {c} ada di kampusmu', 'Pakai audio yang lagi naik di Reels.'),
    ('Before vs After', ContentType.reel, FunnelStage.awareness, 'Entertainment', 'Sebelum ikut {c} vs sesudahnya', 'Format transisi 2 detik.'),
    ('Meme relatable audiens', ContentType.staticPost, FunnelStage.awareness, 'Entertainment', 'Siapa yang pernah begini? (tag temanmu)', 'Meme template yang sedang ramai.'),
    ('Challenge 7 hari', ContentType.reel, FunnelStage.consideration, 'Community', 'Berani ikut challenge 7 hari {c}?', 'Ajak audiens bikin versi mereka.'),
    ('Duet / reply komentar', ContentType.reel, FunnelStage.consideration, 'Community', 'Kalian tanya, kami jawab di video ini', 'Reply komentar jadi video.'),
    ('Fakta mengejutkan 15 detik', ContentType.reel, FunnelStage.awareness, 'Educational', 'Ternyata ini yang jarang orang tahu soal {c}', 'Hook angka + teks besar.'),
    ('Tebak-tebakan viral', ContentType.story, FunnelStage.awareness, 'Entertainment', 'Tebak ini apa? Jawabannya di slide berikut', 'Pakai sticker kuis.'),
    ('Ranking tier list', ContentType.carousel, FunnelStage.consideration, 'Entertainment', 'Tier list: mana yang paling kamu butuhkan?', 'Format tier list mudah dibagikan.'),
    ('Day in the life', ContentType.reel, FunnelStage.consideration, 'Community', 'Sehari bareng tim {c}', 'Cut cepat, teks overlay.'),
    ('Reaksi first time', ContentType.video, FunnelStage.awareness, 'Entertainment', 'Reaksi pertama kali mencoba {c}', 'Ekspresi jujur menarik tonton.'),
  ],
  IdeaAngle.educational: [
    ('5 tips singkat', ContentType.carousel, FunnelStage.awareness, 'Educational', '5 hal yang wajib kamu tahu sebelum {c}', 'Satu tip per slide.'),
    ('Mitos vs Fakta', ContentType.carousel, FunnelStage.awareness, 'Educational', 'Mitos atau fakta? Banyak yang salah soal ini', 'Slide terakhir berisi CTA.'),
    ('How-to langkah demi langkah', ContentType.carousel, FunnelStage.consideration, 'Educational', 'Cara ikut {c} dalam 3 langkah', 'Jelas, ringkas, mudah disimpan.'),
    ('Glosarium istilah', ContentType.staticPost, FunnelStage.awareness, 'Educational', 'Istilah yang sering bikin bingung, dijelaskan', 'Cocok untuk disimpan.'),
    ('Checklist persiapan', ContentType.staticPost, FunnelStage.consideration, 'Educational', 'Checklist sebelum daftar {c}', 'Ajak audiens screenshot.'),
    ('FAQ jawab cepat', ContentType.story, FunnelStage.consideration, 'Educational', 'Pertanyaan paling sering soal {c}', 'Pakai sticker pertanyaan.'),
    ('Studi kasus mini', ContentType.carousel, FunnelStage.consideration, 'Educational', 'Cerita singkat: dari bingung jadi paham', 'Masalah, solusi, hasil.'),
    ('Infografik data', ContentType.staticPost, FunnelStage.awareness, 'Educational', 'Angka yang perlu kamu tahu tentang {c}', 'Satu angka besar sebagai fokus.'),
    ('Kesalahan umum pemula', ContentType.reel, FunnelStage.awareness, 'Educational', '3 kesalahan yang sering terjadi', 'Hook negatif menahan scroll.'),
    ('Penjelasan 60 detik', ContentType.video, FunnelStage.consideration, 'Educational', '{c} dijelaskan dalam satu menit', 'Satu pesan utama saja.'),
  ],
  IdeaAngle.interactive: [
    ('Polling pilihan', ContentType.story, FunnelStage.awareness, 'Community', 'Kamu tim mana? Vote sekarang', 'Sticker polling.'),
    ('Q&A terbuka', ContentType.story, FunnelStage.consideration, 'Community', 'Tanya apa saja soal {c}', 'Jawab di story berikutnya.'),
    ('Kuis kepribadian', ContentType.story, FunnelStage.awareness, 'Entertainment', 'Kamu cocok jadi apa di {c}?', 'Hasil bisa dibagikan.'),
    ('Caption lomba', ContentType.staticPost, FunnelStage.awareness, 'Community', 'Caption terbaik menang hadiah', 'Aturan jelas di caption.'),
    ('Isi titik-titik', ContentType.staticPost, FunnelStage.awareness, 'Community', 'Kalau ke {c}, aku paling nunggu ...', 'Mudah dijawab di komentar.'),
    ('Pilih A atau B', ContentType.story, FunnelStage.awareness, 'Entertainment', 'A atau B? Tidak boleh netral', 'Cepat, ringan.'),
    ('Tantangan foto', ContentType.reel, FunnelStage.consideration, 'Community', 'Tag kami dengan hasil karyamu', 'Hashtag khusus campaign.'),
    ('Giveaway sederhana', ContentType.staticPost, FunnelStage.conversion, 'Promotional', 'Giveaway untuk 3 pemenang', 'Syarat: follow, like, tag.'),
    ('Countdown story', ContentType.story, FunnelStage.conversion, 'Promotional', 'H-3 menuju {c}, sudah siap?', 'Sticker countdown.'),
    ('Minta masukan audiens', ContentType.story, FunnelStage.retention, 'Community', 'Menurutmu konten apa yang harus kami buat?', 'Tunjukkan suara mereka dipakai.'),
  ],
  IdeaAngle.behindTheScenes: [
    ('Proses pembuatan', ContentType.reel, FunnelStage.consideration, 'Community', 'Begini proses di balik {c}', 'Time-lapse singkat.'),
    ('Kenalan dengan tim', ContentType.carousel, FunnelStage.retention, 'Community', 'Orang-orang di balik {c}', 'Satu orang per slide.'),
    ('Meja kerja tim', ContentType.staticPost, FunnelStage.retention, 'Community', 'Isi meja kami hari ini', 'Foto candid terasa autentik.'),
    ('Bloopers', ContentType.reel, FunnelStage.retention, 'Entertainment', 'Yang tidak masuk video final', 'Humor menambah kedekatan.'),
    ('Rapat persiapan', ContentType.story, FunnelStage.consideration, 'Community', 'Lagi bahas apa nih? Tebak!', 'Teaser tanpa spoiler.'),
    ('Cerita awal mula', ContentType.carousel, FunnelStage.consideration, 'Community', 'Kenapa {c} dimulai', 'Cerita personal membangun kepercayaan.'),
    ('Perlengkapan yang dipakai', ContentType.staticPost, FunnelStage.consideration, 'Product', 'Alat andalan tim kami', 'Daftar singkat dengan alasan.'),
    ('Hari H persiapan', ContentType.reel, FunnelStage.conversion, 'Community', 'Sedikit lagi, ini persiapan terakhir kami', 'Bangun rasa tidak sabar.'),
    ('Ucapan terima kasih tim', ContentType.staticPost, FunnelStage.retention, 'Community', 'Terima kasih untuk semua yang terlibat', 'Tag kontributor.'),
    ('Jurnal progres mingguan', ContentType.carousel, FunnelStage.retention, 'Community', 'Progres minggu ini', 'Rutin, buat kebiasaan.'),
  ],
};

/// Versi Inggris dari teks [_bank] (judul, hook, tren), urutan sama per sudut.
const _bankEn = <IdeaAngle, List<(String, String, String)>>{
  IdeaAngle.viral: [
    ('Trending audio + team POV', 'POV: you just found out {c} is on your campus', 'Use audio that is trending on Reels.'),
    ('Before vs After', 'Before joining {c} vs after', '2-second transition format.'),
    ('Relatable audience meme', 'Who else has been here? (tag a friend)', 'A meme template that is popular right now.'),
    ('7-day challenge', 'Dare to take the 7-day {c} challenge?', 'Invite the audience to make their own version.'),
    ('Duet / comment reply', 'You asked, we answer in this video', 'Turn a comment reply into a video.'),
    ('15-second surprising fact', 'Here is what few people know about {c}', 'Number hook + big text.'),
    ('Viral guessing game', 'Guess what this is? Answer on the next slide', 'Use the quiz sticker.'),
    ('Tier list ranking', 'Tier list: which one do you need most?', 'Tier lists are easy to share.'),
    ('Day in the life', 'A day with the {c} team', 'Fast cuts, text overlay.'),
    ('First-time reaction', 'First reaction to trying {c}', 'Honest expressions draw views.'),
  ],
  IdeaAngle.educational: [
    ('5 quick tips', '5 things you must know before {c}', 'One tip per slide.'),
    ('Myth vs Fact', 'Myth or fact? Many get this wrong', 'Put the CTA on the last slide.'),
    ('Step-by-step how-to', 'How to join {c} in 3 steps', 'Clear, concise, easy to save.'),
    ('Glossary of terms', 'Confusing terms, explained', 'Great for saving.'),
    ('Preparation checklist', 'Checklist before signing up for {c}', 'Ask the audience to screenshot it.'),
    ('Quick-answer FAQ', 'The most common questions about {c}', 'Use the question sticker.'),
    ('Mini case study', 'Short story: from confused to getting it', 'Problem, solution, result.'),
    ('Data infographic', 'The numbers you need to know about {c}', 'One big number as the focus.'),
    ('Common beginner mistakes', '3 mistakes that happen a lot', 'A negative hook stops the scroll.'),
    ('60-second explainer', '{c} explained in one minute', 'One main message only.'),
  ],
  IdeaAngle.interactive: [
    ('Choice poll', 'Which team are you? Vote now', 'Poll sticker.'),
    ('Open Q&A', 'Ask anything about {c}', 'Answer in the next story.'),
    ('Personality quiz', 'What would you be at {c}?', 'Results are shareable.'),
    ('Caption contest', 'Best caption wins a prize', 'Clear rules in the caption.'),
    ('Fill in the blank', 'At {c}, I am most excited for ...', 'Easy to answer in the comments.'),
    ('Pick A or B', 'A or B? No sitting on the fence', 'Quick and light.'),
    ('Photo challenge', 'Tag us with your creation', 'A campaign-specific hashtag.'),
    ('Simple giveaway', 'Giveaway for 3 winners', 'Rules: follow, like, tag.'),
    ('Countdown story', '3 days to {c}, are you ready?', 'Countdown sticker.'),
    ('Ask for audience input', 'What content should we make next?', 'Show that their voice is used.'),
  ],
  IdeaAngle.behindTheScenes: [
    ('The making-of', 'Here is the process behind {c}', 'A short time-lapse.'),
    ('Meet the team', 'The people behind {c}', 'One person per slide.'),
    ('Team workspace', 'What is on our desks today', 'Candid photos feel authentic.'),
    ('Bloopers', 'What did not make the final cut', 'Humor builds closeness.'),
    ('Prep meeting', 'What are we discussing? Guess!', 'A teaser without spoilers.'),
    ('Origin story', 'Why {c} started', 'Personal stories build trust.'),
    ('Gear we use', "Our team's go-to tools", 'A short list with reasons.'),
    ('D-day preparation', 'Almost there, here is our final prep', 'Build anticipation.'),
    ('Team thank-you', 'Thank you to everyone involved', 'Tag the contributors.'),
    ('Weekly progress journal', "This week's progress", 'Regular, build a habit.'),
  ],
};

/// Ide terakhir; null = belum diguncang. Satu ide per guncangan: dari AI
/// (Gemini) jika ada API key, selain itu acak dari [_bank] tanpa jaringan.
class IdeasController extends AutoDisposeAsyncNotifier<ContentIdea?> {
  final _seen = <String>{}; // judul yang sudah keluar, supaya tidak berulang
  String? _last; // judul (kunci bank) ide yang sedang tampil
  bool _disposed = false;

  /// Kenapa ide terakhir tidak dari AI; null jika dari AI atau key belum diisi.
  String? aiError;

  @override
  FutureOr<ContentIdea?> build() {
    ref.onDispose(() => _disposed = true);
    return null;
  }

  /// Null jika tidak ada key atau AI gagal; pemanggil jatuh ke [_bank].
  Future<ContentIdea?> _fromAi(Campaign? c, IdeaAngle angle) async {
    aiError = null;
    try {
      final repo = ref.read(aiRepositoryProvider);
      if (!await repo.hasKey() || _disposed) return null;
      state = const AsyncLoading();
      final json = await repo
          .json(
            system: _system,
            prompt: jsonEncode({
              'language': l10n.localeName == 'id' ? 'Indonesia' : 'English',
              'angle': '${angle.label}: ${angle.brief}',
              'campaign': c == null
                  ? null
                  : {
                      'title': c.title,
                      'objective': c.objective,
                      'target_audience': c.targetAudience,
                      'location': c.locationName,
                    },
              'avoid_titles': _seen.toList().reversed.take(15).toList(),
            }),
            temperature: 1.0,
          )
          // Guncangan harus terasa cepat; lebih lama dari ini pakai ide bawaan.
          .timeout(const Duration(seconds: 20));
      return ContentIdea.fromJson(json);
    } catch (e) {
      aiError = e is AiException
          ? e.message
          : e is TimeoutException
              ? l10n.aiTimeout
              : l10n.genericErrorRetry;
      return null;
    }
  }

  Future<void> generate(Campaign? campaign, IdeaAngle angle, {Random? random}) async {
    final ai = await _fromAi(campaign, angle);
    if (_disposed) return;
    if (ai != null) {
      _seen.add(ai.title);
      _last = ai.title;
      state = AsyncData(ai);
      return;
    }
    final name = campaign?.title ?? l10n.yourCampaign;
    final bank = _bank[angle]!;
    var pool = bank.where((i) => !_seen.contains(i.$1)).toList();
    if (pool.isEmpty) {
      // Sudut ini sudah habis: mulai lagi, asal bukan ide yang sedang tampil.
      _seen.removeAll(bank.map((i) => i.$1));
      pool = bank.where((i) => i.$1 != _last).toList();
    }
    final i = pool[(random ?? Random()).nextInt(pool.length)];
    _seen.add(i.$1);
    _last = i.$1;
    // Teks ide mengikuti bahasa perangkat; selain Indonesia memakai Inggris.
    final t = l10n.localeName == 'id'
        ? (i.$1, i.$5, i.$6)
        : _bankEn[angle]![bank.indexOf(i)];
    state = AsyncData(ContentIdea(
      title: t.$1,
      contentType: i.$2,
      funnelStage: i.$3,
      pillar: i.$4,
      hook: t.$2.replaceAll('{c}', name),
      trend: t.$3,
      why: l10n.ideaWhy(angle.label, i.$3.label),
    ));
  }
}

final ideasControllerProvider =
AsyncNotifierProvider.autoDispose<IdeasController, ContentIdea?>(IdeasController.new);
