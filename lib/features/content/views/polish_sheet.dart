import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/app_bottom_sheet.dart';
import '../../ai_assistant/data/ai_repository.dart';

/// Field brief yang bisa dipercantik, beserta batas panjang hasilnya.
enum PolishField {
  hook('Hook', 100, 'kalimat pembuka yang menahan scroll, 1-2 kalimat pendek'),
  copy('Main copy', 600, 'isi utama konten, jelas dan ringkas'),
  cta('CTA', 40, 'ajakan bertindak yang singkat dan spesifik'),
  caption('Caption', 1200, 'caption Instagram yang enak dibaca, boleh pakai jeda baris'),
  hashtags('Hashtags', 150, '5-10 hashtag relevan, dipisah spasi, tiap hashtag diawali #');

  const PolishField(this.label, this.maxChars, this.brief);
  final String label;
  final int maxChars;
  final String brief;
}

const _styles = {
  'Santai': 'santai, akrab, seperti ngobrol dengan teman',
  'Profesional': 'profesional, rapi, dan tepercaya',
  'Persuasif': 'persuasif, mendorong audiens untuk bertindak',
  'Singkat': 'sesingkat mungkin tanpa kehilangan pesan',
};

const _system = '''
Kamu adalah editor copywriting untuk tim social media di Indonesia.
Tugasmu MEMPERCANTIK teks yang ditulis pengguna, bukan menulis ulang dari nol.
Aturan:
- Pertahankan makna asli. JANGAN menambah fakta, tanggal, harga, angka, atau klaim yang tidak ada di teks atau konteks.
- Perbaiki diksi, ritme, dan kejelasan. Ikuti gaya yang diminta.
- Bahasa Indonesia kecuali teks asli berbahasa lain.
- Patuhi batas karakter ("max_chars").
Balas HANYA dengan JSON: {"text":"hasil", "note":"catatan singkat tentang bagian yang masih kurang, atau kosong"}
''';

/// Membuka sheet "Sebelum -> Sesudah". Mengembalikan teks yang dipilih
/// pengguna, atau null jika dibatalkan.
Future<String?> showPolishSheet(
    BuildContext context, {
      required PolishField field,
      required String original,
      required Map<String, String> brief,
    }) {
  return showAppBottomSheet<String>(
    context,
    builder: (_) => _PolishSheet(field: field, original: original, brief: brief),
  );
}

class _PolishSheet extends ConsumerStatefulWidget {
  const _PolishSheet(
      {required this.field, required this.original, required this.brief});
  final PolishField field;
  final String original;
  final Map<String, String> brief;

  @override
  ConsumerState<_PolishSheet> createState() => _PolishSheetState();
}

class _PolishSheetState extends ConsumerState<_PolishSheet> {
  String _style = _styles.keys.first;
  bool _loading = true;
  String? _result, _note, _error;

  @override
  void initState() {
    super.initState();
    _run();
  }

  Future<void> _run() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final f = widget.field;
      final hasKey = await ref.read(aiRepositoryProvider).hasKey();
      if (!hasKey) {
        throw AiException('API key AI belum diisi di .env (LLM_API_KEY).');
      }
      final out = await ref.read(aiRepositoryProvider).json(
        system: _system,
        prompt: _encode({
          ...widget.brief,
          'field': f.label,
          'tujuan_field': f.brief,
          'gaya': _styles[_style]!,
          'max_chars': '${f.maxChars}',
          'teks_pengguna': widget.original,
        }),
      );
      var text = (out['text'] as String? ?? '').trim();
      if (text.isEmpty) throw AiException('AI tidak memberi hasil. Coba lagi.');
      if (text.length > f.maxChars) text = text.substring(0, f.maxChars).trimRight();
      if (!mounted) return;
      setState(() {
        _result = text;
        _note = (out['note'] as String?)?.trim();
        _loading = false;
      });
    } on AiException catch (e) {
      if (mounted) {
        setState(() {
          _error = e.message;
          _loading = false;
        });
      }
    } catch (_) {
      if (mounted) {
        setState(() {
          _error = 'Terjadi kesalahan. Coba lagi.';
          _loading = false;
        });
      }
    }
  }

  static String _encode(Map<String, String> m) =>
      m.entries.where((e) => e.value.isNotEmpty).map((e) => '${e.key}: ${e.value}').join('\n');

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return SingleChildScrollView(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('✨ Percantik ${widget.field.label}', style: text.titleLarge),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            children: [
              for (final s in _styles.keys)
                ChoiceChip(
                  label: Text(s),
                  selected: _style == s,
                  onSelected: _loading
                      ? null
                      : (_) {
                    setState(() => _style = s);
                    _run();
                  },
                ),
            ],
          ),
          const SizedBox(height: 16),
          Text('SEBELUM', style: text.labelSmall),
          const SizedBox(height: 4),
          Text(widget.original, style: text.bodyMedium),
          const SizedBox(height: 16),
          Text('SESUDAH', style: text.labelSmall?.copyWith(color: AppColors.primary)),
          const SizedBox(height: 6),
          if (_loading)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 20),
              child: Center(child: CircularProgressIndicator()),
            )
          else if (_error != null)
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(_error!,
                    style: text.bodyMedium?.copyWith(color: AppColors.danger)),
                const SizedBox(height: 8),
                TextButton.icon(
                  onPressed: _run,
                  icon: const Icon(Icons.refresh_rounded, size: 16),
                  label: const Text('Coba lagi'),
                ),
              ],
            )
          else ...[
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: AppColors.primary.withValues(alpha: 0.08),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: SelectableText(_result!, style: text.bodyLarge),
              ),
              if (_note != null && _note!.isNotEmpty) ...[
                const SizedBox(height: 8),
                Text('💡 $_note', style: text.bodySmall),
              ],
            ],
          const SizedBox(height: 8),
          Text('Saran AI. Periksa lagi sebelum dipakai.', style: text.bodySmall),
          const SizedBox(height: 16),
          Row(
            children: [
              TextButton(
                  onPressed: () => Navigator.pop(context), child: const Text('Batal')),
              const Spacer(),
              OutlinedButton(
                  onPressed: _loading ? null : _run, child: const Text('Coba lagi')),
              const SizedBox(width: 8),
              FilledButton(
                onPressed: _loading || _result == null
                    ? null
                    : () => Navigator.pop(context, _result),
                child: const Text('Pakai ini'),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
