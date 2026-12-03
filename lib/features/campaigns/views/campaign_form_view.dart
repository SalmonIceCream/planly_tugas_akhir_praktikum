import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:latlong2/latlong.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/utils/validators.dart';
import '../../../shared/models/enums.dart';
import '../controllers/campaign_controller.dart';
import '../models/campaign.dart';
import 'campaign_location.dart';
import '../../../l10n/l10n.dart';

/// Form buat / edit campaign. `campaignId == null` berarti campaign baru.
class CampaignFormView extends ConsumerStatefulWidget {
  const CampaignFormView({super.key, this.campaignId});

  final String? campaignId;

  @override
  ConsumerState<CampaignFormView> createState() => _CampaignFormViewState();
}

class _CampaignFormViewState extends ConsumerState<CampaignFormView> {
  final _formKey = GlobalKey<FormState>();
  final _title = TextEditingController();
  final _objective = TextEditingController();
  final _audience = TextEditingController();
  final _budget = TextEditingController();
  final _locName = TextEditingController();
  LatLng? _point;

  DateTimeRange? _range;
  CampaignStatus _status = CampaignStatus.planning;
  bool _rangeError = false;
  bool _saving = false;
  Campaign? _existing;

  @override
  void initState() {
    super.initState();
    final id = widget.campaignId;
    if (id == null) return;
    final c = ref.read(campaignByIdProvider(id));
    if (c == null) return;
    _existing = c;
    _title.text = c.title;
    _objective.text = c.objective;
    _audience.text = c.targetAudience;
    _budget.text = c.budget == 0 ? '' : c.budget.toStringAsFixed(0);
    _range = DateTimeRange(start: c.startDate, end: c.endDate);
    _status = c.status;
    _locName.text = c.locationName ?? '';
    if (c.hasLocation) _point = LatLng(c.latitude!, c.longitude!);
  }

  @override
  void dispose() {
    _title.dispose();
    _objective.dispose();
    _audience.dispose();
    _budget.dispose();
    _locName.dispose();
    super.dispose();
  }

  Future<void> _pickRange() async {
    final picked = await showDateRangePicker(
      context: context,
      firstDate: DateTime(2020),
      lastDate: DateTime(2035),
      initialDateRange: _range,
    );
    if (picked != null) {
      setState(() {
        _range = picked;
        _rangeError = false;
      });
    }
  }

  Future<void> _save() async {
    final valid = _formKey.currentState!.validate();
    setState(() => _rangeError = _range == null);
    if (!valid || _range == null) return;

    setState(() => _saving = true);
    final campaign = Campaign(
      id: _existing?.id ?? '',
      title: _title.text.trim(),
      objective: _objective.text.trim(),
      targetAudience: _audience.text.trim(),
      startDate: _range!.start,
      endDate: _range!.end,
      budget: double.tryParse(_budget.text) ?? 0,
      budgetSpent: _existing?.budgetSpent ?? 0,
      status: _status,
      locationName: _locName.text.trim().isEmpty ? null : _locName.text.trim(),
      latitude: _point?.latitude,
      longitude: _point?.longitude,
    );

    try {
      final ctrl = ref.read(campaignControllerProvider.notifier);
      if (_existing == null) {
        await ctrl.create(campaign);
      } else {
        await ctrl.updateCampaign(campaign);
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

    return Scaffold(
      appBar: AppBar(title: Text(editing ? 'Edit campaign' : 'New campaign')),
      body: SafeArea(
        child: Form(
          key: _formKey,
          child: ListView(
            padding: const EdgeInsets.fromLTRB(24, 8, 24, 32),
            children: [
              TextFormField(
                controller: _title,
                textCapitalization: TextCapitalization.words,
                decoration: InputDecoration(hintText: context.l10n.campaignName),
                validator: (v) => Validators.required(v, context.l10n.campaignName),
              ),
              const SizedBox(height: 14),
              TextFormField(
                controller: _objective,
                textCapitalization: TextCapitalization.sentences,
                decoration: InputDecoration(
                    hintText: context.l10n.objectiveHint),
              ),
              const SizedBox(height: 14),
              TextFormField(
                controller: _audience,
                maxLines: 2,
                decoration: InputDecoration(
                    hintText: context.l10n.audienceHint),
              ),
              const SizedBox(height: 14),

              // Periode campaign (tanggal mulai - selesai)
              InkWell(
                onTap: _pickRange,
                borderRadius: BorderRadius.circular(16),
                child: Container(
                  padding:
                  const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    borderRadius: BorderRadius.circular(16),
                    border: _rangeError
                        ? Border.all(color: AppColors.danger)
                        : null,
                  ),
                  child: Row(
                    children: [
                      Icon(Icons.event_rounded, color: AppColors.inkSoft),
                      const SizedBox(width: 12),
                      Text(
                        _range == null
                            ? context.l10n.pickCampaignPeriod
                            : formatDateRange(_range!.start, _range!.end),
                        style: text.bodyLarge?.copyWith(
                          color: _range == null ? AppColors.inkSoft : null,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              if (_rangeError)
                Padding(
                  padding: const EdgeInsets.only(left: 18, top: 6),
                  child: Text(context.l10n.periodRequired,
                      style: const TextStyle(color: AppColors.danger, fontSize: 12)),
                ),

              const SizedBox(height: 14),
              TextFormField(
                controller: _budget,
                keyboardType: TextInputType.number,
                inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                decoration: InputDecoration(
                  prefixText: 'Rp ',
                  hintText: context.l10n.budgetOptional,
                ),
              ),

              const SizedBox(height: 24),
              Text(context.l10n.locationOptional, style: text.titleMedium),
              const SizedBox(height: 10),
              TextFormField(
                controller: _locName,
                textCapitalization: TextCapitalization.words,
                decoration: InputDecoration(
                    hintText: context.l10n.locationNameHint),
              ),
              const SizedBox(height: 12),
              LocationPicker(
                value: _point,
                onChanged: (p) => setState(() => _point = p),
              ),

              const SizedBox(height: 24),
              Text('Status', style: text.titleMedium),
              const SizedBox(height: 10),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final s in CampaignStatus.values)
                    if (s != CampaignStatus.archived)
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
                    : Text(editing ? context.l10n.saveChanges : context.l10n.createCampaign),
              ),
            ],
          ),
        ),
      ),
    );
  }
}