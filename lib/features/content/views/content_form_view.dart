import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/utils/timezone_utils.dart';
import '../../../core/utils/validators.dart';
import '../../../shared/models/enums.dart';
import '../../campaigns/controllers/campaign_controller.dart';
import '../../campaigns/models/campaign.dart';
import '../controllers/content_controller.dart';
import '../models/content_item.dart';
import 'asset_picker.dart';
import '../../../l10n/l10n.dart';

/// Saran pillar. Pengguna bebas mengetik pillar sendiri (kustom).
const _pillarSuggestions = [
  'Educational',
  'Promotional',
  'Community',
  'Testimonial',
  'Entertainment',
  'Product',
];

/// Form buat / edit konten + content brief.
/// `contentId == null` berarti konten baru.
class ContentFormView extends ConsumerStatefulWidget {
  const ContentFormView({super.key, required this.campaignId, this.contentId});

  final String campaignId;
  final String? contentId;

  @override
  ConsumerState<ContentFormView> createState() => _ContentFormViewState();
}

class _ContentFormViewState extends ConsumerState<ContentFormView> {
  final _formKey = GlobalKey<FormState>();
  final _title = TextEditingController();
  final _pillar = TextEditingController();
  final _hook = TextEditingController();
  final _copy = TextEditingController();
  final _cta = TextEditingController();
  final _caption = TextEditingController();
  final _hashtags = TextEditingController();
  final _notes = TextEditingController();

  late DateTime _date;
  TimeOfDay? _time;
  // Zona jam yang dipilih; saat simpan dikonversi ke WIB (zona penyimpanan).
  AppZone _zone = appZones.first;
  ContentType _type = ContentType.staticPost;
  FunnelStage? _funnel;
  ContentStatus _status = ContentStatus.idea;
  bool _saving = false;
  ContentItem? _existing;
  File? _newAsset; // foto baru dari kamera/galeri (diunggah saat Simpan)
  String? _assetUrl; // URL aset yang sudah tersimpan

  @override
  void initState() {
    super.initState();
    _date = _initialDate(ref.read(campaignByIdProvider(widget.campaignId)));

    final id = widget.contentId;
    if (id == null) return;
    final item = ref
        .read(contentListProvider(widget.campaignId))
        .valueOrNull
        ?.where((c) => c.id == id)
        .firstOrNull;
    if (item == null) return;

    _existing = item;
    _title.text = item.title;
    _pillar.text = item.pillar;
    _hook.text = item.hook;
    _copy.text = item.copy;
    _cta.text = item.cta;
    _caption.text = item.caption;
    _hashtags.text = item.hashtags;
    _notes.text = item.notes;
    _date = item.scheduledDate;
    _time = item.scheduledTime;
    _type = item.contentType;
    _funnel = item.funnelStage;
    _status = item.status;
    _assetUrl = item.assetUrl;
  }

  @override
  void dispose() {
    for (final c in [
      _title, _pillar, _hook, _copy, _cta, _caption, _hashtags, _notes,
    ]) {
      c.dispose();
    }
    super.dispose();
  }

  /// Hari ini jika masih di dalam periode campaign, jika tidak, tanggal terdekat.
  DateTime _initialDate(Campaign? c) {
    final today = DateUtils.dateOnly(DateTime.now());
    if (c == null) return today;
    if (today.isBefore(c.startDate)) return c.startDate;
    if (today.isAfter(c.endDate)) return c.endDate;
    return today;
  }

  Future<void> _pickDate() async {
    final c = ref.read(campaignByIdProvider(widget.campaignId));
    var first = c?.startDate ?? DateTime(2020);
    var last = c?.endDate ?? DateTime(2035);
    // Jaga agar tanggal konten lama yang di luar periode tetap valid.
    if (_date.isBefore(first)) first = _date;
    if (_date.isAfter(last)) last = _date;

    final picked = await showDatePicker(
      context: context,
      initialDate: _date,
      firstDate: first,
      lastDate: last,
    );
    if (picked != null) setState(() => _date = picked);
  }

  Future<void> _pickTime() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: _time ?? const TimeOfDay(hour: 19, minute: 0),
    );
    if (picked != null) setState(() => _time = picked);
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _saving = true);

    // Unggah foto baru (jika ada) ke Supabase Storage sebelum menyimpan konten.
    String? assetUrl = _assetUrl;
    if (_newAsset != null) {
      try {
        assetUrl =
        await ref.read(contentActionsProvider).uploadAsset(_newAsset!);
      } catch (_) {
        if (!mounted) return;
        setState(() => _saving = false);
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: Text(context.l10n.photoUploadFailed),
        ));
        return;
      }
    }

    final wib = _time == null ? null : toWib(_date, _time!, _zone);
    final item = ContentItem(
      id: _existing?.id ?? '',
      campaignId: widget.campaignId,
      title: _title.text.trim(),
      platform: _existing?.platform ?? 'instagram',
      contentType: _type,
      funnelStage: _funnel,
      pillar: _pillar.text.trim(),
      scheduledDate: wib?.$1 ?? _date,
      scheduledTime: wib?.$2 ?? _time,
      status: _status,
      hook: _hook.text.trim(),
      copy: _copy.text.trim(),
      cta: _cta.text.trim(),
      caption: _caption.text.trim(),
      hashtags: _hashtags.text.trim(),
      notes: _notes.text.trim(),
      assetUrl: assetUrl,
    );

    try {
      final actions = ref.read(contentActionsProvider);
      if (_existing == null) {
        await actions.create(item);
      } else {
        await actions.update(item);
      }
      if (mounted) context.pop();
    } catch (_) {
      if (!mounted) return;
      setState(() => _saving = false);
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text(context.l10n.saveFailed),
      ));
    }
  }

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final editing = _existing != null;

    Widget label(String s) => Padding(
      padding: const EdgeInsets.only(top: 24, bottom: 10),
      child: Text(s, style: text.titleMedium),
    );

    return Scaffold(
      appBar: AppBar(title: Text(editing ? 'Edit content' : 'New content')),
      body: SafeArea(
        child: Form(
          key: _formKey,
          child: ListView(
            padding: const EdgeInsets.fromLTRB(24, 8, 24, 32),
            children: [
              TextFormField(
                controller: _title,
                textCapitalization: TextCapitalization.sentences,
                decoration: InputDecoration(hintText: context.l10n.contentTitle),
                validator: (v) => Validators.required(v, context.l10n.title),
              ),

              label(context.l10n.schedule),
              _PickerTile(
                icon: Icons.event_rounded,
                text: DateFormat('EEEE, d MMMM yyyy').format(_date),
                onTap: _pickDate,
              ),
              const SizedBox(height: 10),
              _PickerTile(
                icon: Icons.schedule_rounded,
                text: _time == null ? context.l10n.setTimeOptional : _time!.format(context),
                dim: _time == null,
                onTap: _pickTime,
                onClear: _time == null ? null : () => setState(() => _time = null),
              ),
              // Selalu tampil (bukan hanya setelah jam diatur) supaya mudah ditemukan.
              ...[
                const SizedBox(height: 10),
                Wrap(
                  spacing: 8,
                  children: [
                    for (final z in appZones)
                      ChoiceChip(
                        label: Text(z.label),
                        selected: _zone == z,
                        selectedColor: AppColors.primarySoft,
                        onSelected: (_) => setState(() => _zone = z),
                      ),
                  ],
                ),
                if (_time != null && _zone != appZones.first)
                  Padding(
                    padding: const EdgeInsets.only(top: 6),
                    child: Text(
                      context.l10n.savedAsWib(toWib(_date, _time!, _zone).$2.format(context)),
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                  ),
              ],

              label('Content type'),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final t in ContentType.values)
                    ChoiceChip(
                      label: Text(t.label),
                      selected: _type == t,
                      selectedColor: AppColors.primarySoft,
                      onSelected: (_) => setState(() => _type = t),
                    ),
                ],
              ),

              label('Funnel'),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final f in FunnelStage.values)
                    ChoiceChip(
                      label: Text(f.label),
                      selected: _funnel == f,
                      selectedColor: AppColors.primarySoft,
                      // Tap lagi untuk membatalkan pilihan (funnel opsional).
                      onSelected: (sel) =>
                          setState(() => _funnel = sel ? f : null),
                    ),
                ],
              ),

              label('Content pillar'),
              TextFormField(
                controller: _pillar,
                textCapitalization: TextCapitalization.words,
                decoration: InputDecoration(
                    hintText: context.l10n.pillarHint),
              ),
              const SizedBox(height: 10),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final p in _pillarSuggestions)
                    ActionChip(
                      label: Text(p),
                      onPressed: () => setState(() => _pillar.text = p),
                    ),
                ],
              ),

              label('Content brief'),
              TextFormField(
                controller: _hook,
                maxLines: 2,
                textCapitalization: TextCapitalization.sentences,
                decoration: const InputDecoration(hintText: 'Hook'),
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _copy,
                minLines: 3,
                maxLines: 8,
                textCapitalization: TextCapitalization.sentences,
                decoration: const InputDecoration(hintText: 'Main copy'),
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _cta,
                decoration: InputDecoration(
                    hintText: context.l10n.ctaHint),
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _caption,
                minLines: 3,
                maxLines: 8,
                textCapitalization: TextCapitalization.sentences,
                decoration: const InputDecoration(hintText: 'Caption'),
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _hashtags,
                decoration: InputDecoration(hintText: context.l10n.hashtagHint),
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _notes,
                minLines: 2,
                maxLines: 5,
                decoration: InputDecoration(hintText: context.l10n.internalNotes),
              ),

              label(context.l10n.visualAsset),
              AssetPicker(
                file: _newAsset,
                url: _assetUrl,
                onPicked: (f) => setState(() => _newAsset = f),
                onRemove: () => setState(() {
                  _newAsset = null;
                  _assetUrl = null;
                }),
              ),

              label('Status'),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final s in ContentStatus.values)
                    ChoiceChip(
                      label: Text(s.label),
                      selected: _status == s,
                      selectedColor: AppColors.primarySoft,
                      onSelected: (_) => setState(() => _status = s),
                    ),
                ],
              ),

              const SizedBox(height: 32),
              FilledButton(
                onPressed: _saving ? null : _save,
                child: _saving
                    ? const SizedBox(
                  height: 22,
                  width: 22,
                  child: CircularProgressIndicator(
                      strokeWidth: 2.5, color: Colors.white),
                )
                    : Text(editing ? context.l10n.saveChanges : context.l10n.saveContent),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Kotak tap untuk memilih tanggal / jam, dengan tombol hapus opsional.
class _PickerTile extends StatelessWidget {
  const _PickerTile({
    required this.icon,
    required this.text,
    required this.onTap,
    this.onClear,
    this.dim = false,
  });

  final IconData icon;
  final String text;
  final VoidCallback onTap;
  final VoidCallback? onClear;
  final bool dim;

  @override
  Widget build(BuildContext context) {
    final style = Theme.of(context).textTheme.bodyLarge;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Row(
          children: [
            Icon(icon, color: AppColors.inkSoft),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                text,
                style: style?.copyWith(color: dim ? AppColors.inkSoft : null),
              ),
            ),
            if (onClear != null)
              GestureDetector(
                onTap: onClear,
                child: Icon(Icons.close_rounded,
                    size: 20, color: AppColors.inkSoft),
              ),
          ],
        ),
      ),
    );
  }
}