// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Indonesian (`id`).
class AppLocalizationsId extends AppLocalizations {
  AppLocalizationsId([String locale = 'id']) : super(locale);

  @override
  String get cancel => 'Batal';

  @override
  String get delete => 'Hapus';

  @override
  String get save => 'Simpan';

  @override
  String get retry => 'Coba lagi';

  @override
  String get saveChanges => 'Simpan perubahan';

  @override
  String get checkConnection => 'Periksa koneksi internet kamu.';

  @override
  String get pullToRetry =>
      'Periksa koneksi internet, lalu tarik layar ke bawah untuk mencoba lagi.';

  @override
  String get genericError =>
      'Terjadi kesalahan. Periksa koneksi internet kamu.';

  @override
  String get genericErrorRetry => 'Terjadi kesalahan. Coba lagi.';

  @override
  String get saveFailed => 'Gagal menyimpan. Periksa koneksi internet kamu.';

  @override
  String get userFallback => 'Pengguna';

  @override
  String get noTime => 'Tanpa jam';

  @override
  String nDays(int count) {
    return '$count hari';
  }

  @override
  String comingSoon(Object phase) {
    return 'Segera hadir ($phase).';
  }

  @override
  String get aiLanguageName => 'Bahasa Indonesia';

  @override
  String fieldRequired(Object label) {
    return '$label wajib diisi';
  }

  @override
  String get invalidEmail => 'Format email tidak valid';

  @override
  String get min6Chars => 'Minimal 6 karakter';

  @override
  String get bioUnsupported =>
      'Perangkat ini tidak mendukung biometrik atau kunci layar.';

  @override
  String get bioCancelled => 'Autentikasi dibatalkan.';

  @override
  String get bioNotEnrolled =>
      'Belum ada sidik jari atau wajah terdaftar di perangkat.';

  @override
  String get bioPasscodeNotSet =>
      'Atur kunci layar (PIN/pola) di perangkat dulu.';

  @override
  String get bioLockedOut => 'Terlalu banyak percobaan. Coba lagi nanti.';

  @override
  String get bioFailed => 'Autentikasi gagal. Coba lagi.';

  @override
  String get bioEnableReason => 'Aktifkan kunci biometrik';

  @override
  String get unlockPlanlyReason => 'Buka Planly';

  @override
  String get planlyLocked => 'Planly terkunci';

  @override
  String get useBiometricToUnlock =>
      'Gunakan sidik jari atau wajah untuk membuka.';

  @override
  String get unlock => 'Buka kunci';

  @override
  String get signOutAccount => 'Keluar akun';

  @override
  String get loginSubtitle => 'Masuk untuk melanjutkan campaign kamu.';

  @override
  String get signIn => 'Masuk';

  @override
  String get noAccountRegister => 'Belum punya akun? Daftar';

  @override
  String get accountCreated =>
      'Akun dibuat. Cek email untuk verifikasi, lalu masuk.';

  @override
  String get createAccount => 'Buat akun';

  @override
  String get registerSubtitle => 'Mulai rencanakan campaign pertamamu.';

  @override
  String get fullName => 'Nama lengkap';

  @override
  String get name => 'Nama';

  @override
  String get passwordMinHint => 'Password (min. 6 karakter)';

  @override
  String get repeatPassword => 'Ulangi password';

  @override
  String get passwordMismatch => 'Password tidak sama';

  @override
  String get signUp => 'Daftar';

  @override
  String get haveAccountSignIn => 'Sudah punya akun? Masuk';

  @override
  String get homeLoadError =>
      'Gagal memuat konten. Periksa koneksi internet, lalu tarik layar ke bawah untuk mencoba lagi.';

  @override
  String get noContentToday => 'Tidak ada konten dijadwalkan hari ini.';

  @override
  String remTomorrowTitle(Object title) {
    return 'Besok: $title';
  }

  @override
  String remTomorrowBody(Object status) {
    return 'Pastikan konten siap. Status saat ini: $status.';
  }

  @override
  String get remReviewTitle => 'Batas review 2 hari lagi';

  @override
  String remReviewBody(Object title, Object status) {
    return '$title masih $status.';
  }

  @override
  String get remOverdueTitle => 'Konten terlambat';

  @override
  String remOverdueBody(Object title) {
    return '$title belum terbit. Publish atau jadwalkan ulang.';
  }

  @override
  String get remPublishTitle => 'Waktunya publish';

  @override
  String get remCampaignEndsTitle => 'Campaign berakhir besok';

  @override
  String get notifChannelDescription =>
      'Pengingat jadwal produksi dan publish konten';

  @override
  String get notifTestBody => 'Notifikasi pengingat berfungsi 🎉';

  @override
  String get locServiceOff =>
      'Layanan lokasi mati. Aktifkan GPS di pengaturan.';

  @override
  String get locDenied => 'Izin lokasi ditolak.';

  @override
  String get locDeniedForever =>
      'Izin lokasi ditolak permanen. Aktifkan lewat Pengaturan aplikasi.';

  @override
  String get locTimeout =>
      'Gagal mendapatkan lokasi. Coba lagi di tempat terbuka.';

  @override
  String get campaignName => 'Nama campaign';

  @override
  String get objectiveHint => 'Objective (mis. Recruitment, Awareness)';

  @override
  String get audienceHint => 'Target audience (mis. Mahasiswa usia 18–24)';

  @override
  String get pickCampaignPeriod => 'Pilih periode campaign';

  @override
  String get periodRequired => 'Periode wajib dipilih';

  @override
  String get budgetOptional => 'Budget (opsional)';

  @override
  String get locationOptional => 'Lokasi (opsional)';

  @override
  String get locationNameHint => 'Nama lokasi (mis. UPN Veteran Yogyakarta)';

  @override
  String get createCampaign => 'Buat campaign';

  @override
  String get archiveCampaignQ => 'Arsipkan campaign?';

  @override
  String get archiveCampaignBody => 'Campaign akan disembunyikan dari daftar.';

  @override
  String get archive => 'Arsipkan';

  @override
  String get archiveFailed =>
      'Gagal mengarsipkan. Periksa koneksi internet kamu.';

  @override
  String get campaignNotFound => 'Campaign tidak ditemukan';

  @override
  String get spentActual => 'Spent (aktual)';

  @override
  String get mapPinHint => 'Tap peta untuk menaruh pin, atau pakai lokasimu.';

  @override
  String get useMyLocation => 'Pakai lokasi saya';

  @override
  String metersFromYou(Object m) {
    return '$m m dari lokasimu';
  }

  @override
  String kmFromYou(Object km) {
    return '$km km dari lokasimu';
  }

  @override
  String get campaignLocation => 'Lokasi campaign';

  @override
  String get calcDistance => 'Hitung jarak dari lokasi saya';

  @override
  String get searchHint => 'Cari campaign atau konten';

  @override
  String get campaignsLoadFailed => 'Gagal memuat campaign';

  @override
  String get notFound => 'Tidak ditemukan';

  @override
  String get tryOtherKeyword => 'Coba kata kunci lain.';

  @override
  String get noCampaignsYet => 'Belum ada campaign';

  @override
  String get noCampaignsBody =>
      'Tap \"New campaign\" untuk mulai merencanakan campaign pertamamu.';

  @override
  String get content => 'Konten';

  @override
  String get moveToDate => 'Pindahkan ke tanggal';

  @override
  String get moveContentQ => 'Pindahkan konten?';

  @override
  String moveConflictBody(int count) {
    return 'Memindahkan konten ini melewati $count konten lain di campaign yang sama dan dapat mengubah timeline campaign.';
  }

  @override
  String movedTo(Object date) {
    return 'Dipindahkan ke $date';
  }

  @override
  String get moveFailed => 'Gagal memindahkan. Periksa koneksi internet kamu.';

  @override
  String get noContent => 'Tidak ada konten';

  @override
  String nContents(int count) {
    return '$count konten';
  }

  @override
  String get contentLoadFailed => 'Gagal memuat konten';

  @override
  String get noContentYet => 'Belum ada konten';

  @override
  String get addContentFromCampaign =>
      'Tambahkan konten dari halaman detail campaign.';

  @override
  String get deleteContentQ => 'Hapus konten?';

  @override
  String get deleteContentBody => 'Konten dan brief-nya akan dihapus permanen.';

  @override
  String get deleteFailed => 'Gagal menghapus. Periksa koneksi internet kamu.';

  @override
  String get contentNotFound => 'Konten tidak ditemukan';

  @override
  String get briefEmpty =>
      'Brief masih kosong. Tap ikon edit untuk mengisi hook, copy, dan CTA.';

  @override
  String get photoUploadFailed =>
      'Gagal mengunggah foto. Periksa koneksi internet kamu.';

  @override
  String get contentTitle => 'Judul konten';

  @override
  String get title => 'Judul';

  @override
  String get schedule => 'Jadwal';

  @override
  String get setTimeOptional => 'Atur jam (opsional)';

  @override
  String savedAsWib(Object time) {
    return 'Disimpan sebagai $time WIB';
  }

  @override
  String get pillarHint => 'Pilih saran di bawah atau ketik sendiri';

  @override
  String get ctaHint => 'CTA (mis. Learn More, Daftar sekarang)';

  @override
  String get hashtagHint => '#hashtag #lainnya';

  @override
  String get internalNotes => 'Catatan internal';

  @override
  String get visualAsset => 'Aset visual';

  @override
  String get saveContent => 'Simpan konten';

  @override
  String get timelineEmpty => 'Timeline masih kosong';

  @override
  String get timelineEmptyBody =>
      'Tap \"Add content\" untuk menjadwalkan konten pertama.';

  @override
  String get noScheduledContent => 'Belum ada konten terjadwal';

  @override
  String publishedOfTotal(Object published, Object total) {
    return '$published dari $total konten sudah terbit';
  }

  @override
  String get timezones => 'Zona waktu';

  @override
  String get scheduleReadAsWib => 'Jadwal dibaca sebagai WIB';

  @override
  String get statusChangeFailed =>
      'Gagal mengubah status. Periksa koneksi internet kamu.';

  @override
  String get contentProgress => 'Progress konten';

  @override
  String get contentPublished => 'Konten sudah dipublikasikan 🎉';

  @override
  String nextStatus(Object status) {
    return 'Berikutnya: $status';
  }

  @override
  String backToStatus(Object status) {
    return 'Mundur ke $status';
  }

  @override
  String advanceToStatus(Object status) {
    return 'Lanjut ke $status';
  }

  @override
  String followersCount(Object count) {
    return '$count followers';
  }

  @override
  String reachTotalPeak(Object total, Object peak, Object date) {
    return 'Total $total · Puncak $peak pada $date';
  }

  @override
  String get accountOverview => 'Ringkasan akun';

  @override
  String accountOverviewNote(Object count) {
    return 'Semua aktivitas akun dalam $count hari terakhir, termasuk dari postingan lama.';
  }

  @override
  String get postPerformance => 'Performa postingan';

  @override
  String get accountsEngaged => 'Akun berinteraksi';

  @override
  String get interactions => 'Interaksi';

  @override
  String get topPost => 'Terbaik';

  @override
  String get tapStageToChange => 'Tap sebuah tahap untuk mengubah status.';

  @override
  String get current => 'Saat ini';

  @override
  String get photoLoadFailed => 'Foto tidak dapat dimuat';

  @override
  String get noPhotoYet => 'Belum ada foto';

  @override
  String get retakePhoto => 'Ulangi foto';

  @override
  String get takePhoto => 'Ambil foto';

  @override
  String get gallery => 'Galeri';

  @override
  String get cameraOpenFailed =>
      'Tidak dapat membuka kamera. Periksa izin kamera di pengaturan perangkat.';

  @override
  String get retake => 'Ulangi';

  @override
  String get chooseAnother => 'Pilih lain';

  @override
  String get usePhoto => 'Gunakan foto';

  @override
  String get messageSendFailed =>
      'Pesan gagal terkirim. Periksa koneksi internet kamu.';

  @override
  String get addMember => 'Tambah anggota';

  @override
  String get planlyAccountEmail => 'Email akun Planly';

  @override
  String get add => 'Tambah';

  @override
  String get memberAdded => 'Anggota ditambahkan.';

  @override
  String get addMemberFailed =>
      'Gagal menambah anggota. Periksa koneksi internet kamu.';

  @override
  String get chatLoadFailed =>
      'Gagal memuat chat. Periksa koneksi internet kamu.';

  @override
  String get noMessagesYet => 'Belum ada pesan.\nMulai diskusi campaign ini.';

  @override
  String get writeMessage => 'Tulis pesan';

  @override
  String get feedbackEmpty => 'Isi kesan atau saran dulu ya.';

  @override
  String get sendFailed => 'Gagal mengirim. Periksa koneksi internet kamu.';

  @override
  String get feedbackThanks => 'Terima kasih atas masukanmu!';

  @override
  String get feedbackTitle => 'Saran & Kesan';

  @override
  String get feedbackSubtitle =>
      'Ceritakan pengalamanmu dengan mata kuliah dan aplikasi ini.';

  @override
  String get rating => 'Penilaian';

  @override
  String nStars(int count) {
    return '$count bintang';
  }

  @override
  String get pickRatingFirst => 'Pilih penilaian dulu';

  @override
  String get impressions => 'Kesan';

  @override
  String get suggestions => 'Saran';

  @override
  String get send => 'Kirim';

  @override
  String get signOutQ => 'Keluar?';

  @override
  String get signOutBody => 'Kamu harus masuk lagi untuk membuka campaign.';

  @override
  String get signOut => 'Keluar';

  @override
  String get testNotifScheduled =>
      'Notifikasi uji dijadwalkan, muncul sekitar 10 detik lagi.';

  @override
  String get testNotifFailed => 'Gagal menjadwalkan notifikasi uji.';

  @override
  String get chooseFromGallery => 'Pilih dari galeri';

  @override
  String get removePhoto => 'Hapus foto';

  @override
  String get changeName => 'Ubah nama';

  @override
  String get brickBreakerSubtitle => 'Pecahkan semua bata, kejar skor terbaik';

  @override
  String get feedbackTileSubtitle => 'Masukan untuk mata kuliah dan aplikasi';

  @override
  String get testNotif => 'Uji notifikasi';

  @override
  String get testNotifSubtitle => 'Kirim pengingat contoh 10 detik lagi';

  @override
  String get darkMode => 'Mode gelap';

  @override
  String get darkModeSubtitle => 'Lebih nyaman di mata saat gelap';

  @override
  String get biometricLock => 'Kunci biometrik';

  @override
  String get biometricLockSubtitle => 'Buka app dengan sidik jari atau wajah';

  @override
  String get connectInstagram => 'Hubungkan Instagram';

  @override
  String get igConnectIntro =>
      'Data insight diambil langsung dari akun Instagram Business / Creator kamu lewat Instagram API.';

  @override
  String get igConnectSteps =>
      '1. Buka developers.facebook.com → My Apps → buat app (tipe Business).\n2. Tambahkan produk \"Instagram\" → API setup with Instagram login.\n3. Tambahkan akun Instagram kamu (harus Professional) dan beri izin instagram_business_basic + instagram_business_manage_insights.\n4. Klik \"Generate token\" untuk akunmu, salin, lalu tempel di bawah.';

  @override
  String get tokenStoredNote =>
      'Token disimpan terenkripsi di perangkat ini dan tidak pernah masuk ke kode aplikasi.';

  @override
  String get connect => 'Hubungkan';

  @override
  String get igNotConnected => 'Instagram belum terhubung.';

  @override
  String get igConnectFailed =>
      'Tidak bisa terhubung ke Instagram. Periksa koneksi internet kamu.';

  @override
  String get connStatusFailed => 'Gagal membaca status koneksi';

  @override
  String get igConnectPitch =>
      'Lihat reach dan engagement postingan campaign kamu langsung dari Instagram.';

  @override
  String get adsRecSubtitle => 'Saran promosi berdasarkan performa';

  @override
  String noPostsInRange(Object range) {
    return 'Belum ada postingan dalam $range hari terakhir.';
  }

  @override
  String get posts => 'Postingan';

  @override
  String get disconnectInstagram => 'Putuskan Instagram';

  @override
  String get noReachData => 'Belum ada data reach.';

  @override
  String get dailyReach => 'Reach harian';

  @override
  String avgPerDay(Object value) {
    return '$value rata-rata / hari';
  }

  @override
  String get noCaption => '(tanpa caption)';

  @override
  String get adsNoPosts =>
      'Belum ada postingan Instagram dalam periode campaign ini (30 hari terakhir).';

  @override
  String get aiKeyTitle => 'API key AI (Gemini)';

  @override
  String get aiKeyBody =>
      'Buat key gratis di aistudio.google.com/apikey, lalu tempel di sini. Disimpan terenkripsi di perangkat ini, tidak ada di kode aplikasi.';

  @override
  String get changeAiKey => 'Ganti API key AI';

  @override
  String get adsRecIntro =>
      'Saran promosi berbayar dari AI, berdasarkan performa Instagram dan sisa budget.';

  @override
  String get createCampaignFirst =>
      'Buat campaign dulu untuk memakai fitur ini.';

  @override
  String get connectIgFirst =>
      'Hubungkan Instagram dulu supaya AI punya data performa.';

  @override
  String get analyzing => 'Menganalisis...';

  @override
  String get analyzeWithAi => 'Analisis dengan AI';

  @override
  String get adsDisclaimer =>
      'Rekomendasi ini dihasilkan AI dari data yang tersedia dan hanya saran perencanaan. Bukan pengeluaran aktual, dan tidak ada iklan yang dijalankan otomatis.';

  @override
  String get usedActual => 'Terpakai (aktual)';

  @override
  String get remaining => 'Sisa';

  @override
  String get loadingRates => 'Memuat kurs...';

  @override
  String shownInIdr(Object error) {
    return '$error (ditampilkan dalam IDR)';
  }

  @override
  String ratesAsOf(Object date) {
    return 'Kurs per $date';
  }

  @override
  String get promoteThis => '🔥 Promosikan konten ini';

  @override
  String get noAdsNeeded => '⏸ Belum perlu ads';

  @override
  String get why => 'Kenapa';

  @override
  String get suggestedBudget => 'Budget disarankan';

  @override
  String get duration => 'Durasi';

  @override
  String get ratesFetchFailed =>
      'Gagal mengambil kurs. Periksa koneksi internet kamu.';

  @override
  String get aiKeyMissing => 'API key AI belum diisi di .env (LLM_API_KEY).';

  @override
  String get aiNoAnswer => 'AI tidak mengembalikan jawaban. Coba lagi.';

  @override
  String get aiUnreadable => 'Jawaban AI tidak bisa dibaca. Coba lagi.';

  @override
  String get aiQuota => 'Kuota AI habis. Coba lagi beberapa saat.';

  @override
  String get aiRejected =>
      'Permintaan ditolak Google. Periksa API key dan akses model.';

  @override
  String get aiModelNotFound => 'Model AI tidak ditemukan.';

  @override
  String get aiServerError => 'Server AI sedang bermasalah. Coba lagi nanti.';

  @override
  String get aiTimeout => 'AI terlalu lama merespons. Coba lagi.';

  @override
  String get aiUnreachable =>
      'Tidak bisa menghubungi AI. Periksa koneksi internet kamu.';

  @override
  String aiCallFailed(Object type) {
    return 'Gagal memanggil AI ($type).';
  }

  @override
  String get aiNoIdeas => 'AI belum menemukan ide. Coba guncang lagi.';

  @override
  String get yourCampaign => 'campaign kamu';

  @override
  String ideaWhy(Object angle, Object stage) {
    return 'Sudut $angle cocok untuk tahap $stage.';
  }

  @override
  String get ideaStepContext => 'Membaca konteks campaign…';

  @override
  String get ideaStepTrends => 'Mencari tren terbaru di Google…';

  @override
  String get ideaStepCompose => 'Menyusun ide konten…';

  @override
  String ideaNotes(Object angle, Object trend, Object why) {
    return 'Ide Planly ($angle). Tren: $trend\nAlasan: $why';
  }

  @override
  String addedToTimeline(Object date) {
    return 'Ditambahkan ke timeline: $date';
  }

  @override
  String get addFailed => 'Gagal menambahkan. Periksa koneksi internet kamu.';

  @override
  String angleLabel(Object angle) {
    return 'Sudut: $angle';
  }

  @override
  String get fillGeminiKey =>
      'Isi key Gemini lewat halaman Ads Recommendation, lalu coba lagi.';

  @override
  String get shakeYourPhone => 'Guncang ponselmu';

  @override
  String get shakeBody =>
      'Satu guncangan, satu ide. Arah guncangan menentukan sudut idenya.';

  @override
  String get shuffleNoShake => 'Kocok tanpa guncang';

  @override
  String get ideasForYou => 'Ide untukmu';

  @override
  String get ideaGeneric => 'Belum ada campaign, jadi ide ini bersifat umum.';

  @override
  String forCampaign(Object title) {
    return 'Untuk $title';
  }

  @override
  String get shakeAgain => 'Guncang lagi untuk ide baru';

  @override
  String get builtinIdeaNote => 'Ide bawaan Planly (acak), bukan hasil AI.';

  @override
  String get aiIdeaNote =>
      'Ide dari AI (Gemini). Periksa dulu sebelum dipakai.';

  @override
  String get alreadyAdded => 'Sudah ditambahkan';

  @override
  String get addToTimeline => 'Tambah ke timeline';

  @override
  String get shuffleAgain => 'Kocok lagi';

  @override
  String get trendCaps => 'TREN';

  @override
  String get whyFitsCaps => 'KENAPA COCOK';

  @override
  String get reload => 'Muat ulang';

  @override
  String get ledgerLoadFailed =>
      'Gagal memuat ledger. Periksa koneksi internet kamu.';

  @override
  String get ledgerSubtitle =>
      'Catatan tamper-evident untuk perubahan dan persetujuan konten.';

  @override
  String get ledgerEmpty =>
      'Belum ada catatan. Buat atau ubah konten, dan aksinya akan tercatat di sini.';

  @override
  String get chainValid => 'Rantai valid';

  @override
  String get chainBroken => 'Rantai rusak';

  @override
  String chainValidBody(int count) {
    return '$count blok, semua hash cocok.';
  }

  @override
  String chainBrokenBody(Object index) {
    return 'Ketidakcocokan mulai di blok #$index. Data kemungkinan diubah di luar aplikasi.';
  }

  @override
  String get untitled => '(tanpa judul)';

  @override
  String get gameIntro =>
      'Geser paddle untuk memantulkan bola dan pecahkan semua bata. Kamu punya 3 nyawa.';

  @override
  String get totalScore => 'Skor total';

  @override
  String get bricksBroken => 'Bata pecah';

  @override
  String get played => 'Dimainkan';

  @override
  String bestScore(Object score) {
    return 'Skor terbaik: $score';
  }

  @override
  String get start => 'Mulai';

  @override
  String get tapToLaunch => 'Tap untuk meluncurkan bola';

  @override
  String get newRecord => 'Rekor baru! Ini skor terbaikmu.';

  @override
  String reachedLevel(Object level) {
    return 'Bagus! Kamu sampai level $level.';
  }

  @override
  String get keepGoing => 'Tetap semangat. Coba lagi untuk skor lebih tinggi.';

  @override
  String nPoints(Object score) {
    return '$score poin';
  }

  @override
  String nBricksBroken(Object count) {
    return '$count bata pecah';
  }

  @override
  String get playAgain => 'Main lagi';

  @override
  String get done => 'Selesai';
}
