import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_tokens.dart';
import '../../core/widgets/ai_insight_card.dart';
import '../../core/widgets/app_bottom_sheet.dart';
import '../../core/widgets/app_card.dart';
import '../../core/widgets/buttons.dart';
import '../../core/widgets/chips.dart';
import '../../core/widgets/date_strip.dart';
import '../../core/widgets/empty_state.dart';
import '../../core/widgets/glow_orb.dart';
import '../../core/widgets/hero_mesh.dart';
import '../../core/widgets/progress.dart';
import '../../core/widgets/stat_tile.dart';
import '../../core/widgets/wordmark.dart';

/// Halaman sementara untuk meninjau seluruh design system.
/// ponytail: hapus rute & tile di Profile sebelum rilis.
class DesignGalleryView extends StatefulWidget {
  const DesignGalleryView({super.key});

  @override
  State<DesignGalleryView> createState() => _DesignGalleryViewState();
}

class _DesignGalleryViewState extends State<DesignGalleryView> {
  DateTime _day = DateTime.now();
  String _filter = 'All';

  Widget _h(String t) => Padding(
    padding: const EdgeInsets.only(top: 32, bottom: 12),
    child: Text(t, style: Theme.of(context).textTheme.titleLarge),
  );

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final today = DateTime(DateTime.now().year, DateTime.now().month, DateTime.now().day);

    return Scaffold(
      appBar: AppBar(title: const Text('Design gallery')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(AppSpacing.screenH, 0, AppSpacing.screenH, 40),
        children: [
          _h('Wordmark & tipografi'),
          const Wordmark(),
          const SizedBox(height: 12),
          Text('Display 40', style: text.displayLarge),
          Text('Headline 28', style: text.displaySmall),
          Text('Title 20', style: text.titleLarge),
          Text('Body large 16', style: text.bodyLarge),
          Text('Body 14 secondary', style: text.bodyMedium),
          Text('Caption 12', style: text.bodySmall),

          _h('Warna'),
          Wrap(spacing: 8, runSpacing: 8, children: [
            for (final c in [
              AppColors.primary, AppColors.primaryDeep, AppColors.primaryLight, AppColors.coral,
              AppColors.blush, AppColors.peach, AppColors.cream, AppColors.ink,
              AppColors.surfaceMuted, AppColors.success, AppColors.warning, AppColors.error,
              AppColors.pillar1, AppColors.pillar2, AppColors.pillar3, AppColors.pillar4, AppColors.pillar6,
            ])
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: c,
                  borderRadius: BorderRadius.circular(AppRadius.tile),
                  border: Border.all(color: AppColors.divider),
                ),
              ),
          ]),

          _h('HeroMesh'),
          ClipRRect(
            borderRadius: BorderRadius.circular(AppRadius.hero),
            child: const HeroMesh(height: 180),
          ),

          _h('GlowOrb'),
          const Center(child: Padding(
            padding: EdgeInsets.symmetric(vertical: 40),
            child: GlowOrb(size: 120, sparkle: true, breathing: true),
          )),

          _h('Tombol'),
          GradientButton(label: 'Save Content', icon: Icons.check_rounded, onPressed: () {}),
          const SizedBox(height: 12),
          InkButton(label: 'Get Started', onPressed: () {}),
          const SizedBox(height: 12),
          GhostButton(label: 'Cancel', onPressed: () {}),

          _h('Chip'),
          PillChipRow<String>(
            options: const ['All', 'Active', 'Planning', 'Completed'],
            selected: _filter,
            onSelected: (v) => setState(() => _filter = v),
            labelOf: (v) => v,
          ),
          const SizedBox(height: 12),
          const Wrap(spacing: 8, children: [TagChip('1–15 Oct'), TagChip('Reel'), TagChip('Awareness')]),

          _h('DateStrip'),
          DateStrip(
            selected: _day,
            onSelected: (d) => setState(() => _day = d),
            counts: {today: 2, today.add(const Duration(days: 1)): 1, today.add(const Duration(days: 2)): 5},
          ),

          _h('Progress'),
          const StageProgressCard(
            title: 'AFLEAD 10.0',
            subtitle: '2 of 6 contents published',
            value: 0.8,
          ),
          const SizedBox(height: 12),
          const Row(children: [
            CircularProgressBadge(value: 0.35),
            SizedBox(width: 16),
            CircularProgressBadge(value: 0.8, size: 64),
          ]),

          _h('StatTile (bento)'),
          const Row(children: [
            Expanded(child: StatTile(label: 'Reach', value: '24.5K', delta: '+3.2% from last week', highlight: true)),
            SizedBox(width: 12),
            Expanded(child: StatTile(label: 'Engagement', value: '8.42%', delta: '+0.6% from last week')),
          ]),

          _h('AIInsightCard'),
          const AIInsightCard(
              text: 'Konten testimonial mendapat engagement lebih tinggi dari promosi. Pertimbangkan menambah satu per minggu.'),

          _h('AppCard'),
          AppCard(
            onTap: () {},
            child: Text('Kartu dengan efek tekan (tap untuk coba)', style: text.bodyLarge),
          ),

          _h('Bottom sheet'),
          GhostButton(
            label: 'Buka bottom sheet',
            onPressed: () => showAppBottomSheet<void>(
              context,
              builder: (ctx) => Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Move content', style: text.titleLarge),
                  const SizedBox(height: 8),
                  Text('Moving this content may affect the campaign timeline.', style: text.bodyMedium),
                  const SizedBox(height: 24),
                  Row(children: [
                    Expanded(child: GhostButton(label: 'Cancel', onPressed: () => Navigator.pop(ctx))),
                    const SizedBox(width: 12),
                    Expanded(child: GradientButton(label: 'Move Anyway', onPressed: () => Navigator.pop(ctx))),
                  ]),
                ],
              ),
            ),
          ),

          _h('EmptyState'),
          const AppCard(
            child: EmptyState(
              title: 'Belum ada konten',
              body: 'Tambahkan konten pertama untuk mengisi timeline.',
              actionLabel: 'Add content',
            ),
          ),
        ],
      ),
    );
  }
}