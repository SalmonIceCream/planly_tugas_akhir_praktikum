import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:table_calendar/table_calendar.dart';

import '../../../core/router/route_names.dart';
import '../../../core/theme/app_colors.dart';
import '../../campaigns/controllers/campaign_controller.dart';
import '../../content/controllers/content_controller.dart';
import '../../content/controllers/reschedule_impact.dart';
import '../../content/models/content_item.dart';
import '../../content/views/content_card.dart';
import '../../../l10n/l10n.dart';

/// Kalender konten lintas campaign: pilih tanggal, lihat konten hari itu,
/// dan pindahkan jadwal (reschedule) dengan peringatan jika urutan berubah.
class CalendarView extends ConsumerStatefulWidget {
  const CalendarView({super.key});

  @override
  ConsumerState<CalendarView> createState() => _CalendarViewState();
}

class _CalendarViewState extends ConsumerState<CalendarView> {
  DateTime _selected = DateUtils.dateOnly(DateTime.now());
  DateTime _focused = DateUtils.dateOnly(DateTime.now());
  CalendarFormat _format = CalendarFormat.month;

  Future<void> _reschedule(ContentItem item, List<ContentItem> all) async {
    final campaign = ref.read(campaignByIdProvider(item.campaignId));
    var first = campaign?.startDate ?? DateTime(2020);
    var last = campaign?.endDate ?? DateTime(2035);
    if (item.scheduledDate.isBefore(first)) first = item.scheduledDate;
    if (item.scheduledDate.isAfter(last)) last = item.scheduledDate;

    final picked = await showDatePicker(
      context: context,
      initialDate: item.scheduledDate,
      firstDate: first,
      lastDate: last,
      helpText: context.l10n.moveToDate,
    );
    if (picked == null || !mounted) return;
    if (DateUtils.isSameDay(picked, item.scheduledDate)) return;

    // Peringatan jika perpindahan melewati konten lain di campaign yang sama.
    final conflicts = countSequenceConflicts(item, all, picked);
    if (conflicts > 0) {
      final ok = await showDialog<bool>(
        context: context,
        builder: (ctx) => AlertDialog(
          title: Text(context.l10n.moveContentQ),
          content: Text(
            context.l10n.moveConflictBody(conflicts),
          ),
          actions: [
            TextButton(
                onPressed: () => Navigator.pop(ctx, false),
                child: const Text('Cancel')),
            TextButton(
                onPressed: () => Navigator.pop(ctx, true),
                child: const Text('Move anyway')),
          ],
        ),
      );
      if (ok != true || !mounted) return;
    }

    try {
      await ref.read(contentActionsProvider).reschedule(item, picked);
      if (!mounted) return;
      // Pindahkan fokus kalender ke tanggal baru agar hasilnya langsung terlihat.
      setState(() {
        _selected = DateUtils.dateOnly(picked);
        _focused = _selected;
      });
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text(
            context.l10n.movedTo(DateFormat('EEE, d MMM yyyy').format(picked))),
      ));
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text(context.l10n.moveFailed),
      ));
    }
  }

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final async = ref.watch(allContentProvider);
    final titles = ref.watch(campaignTitlesProvider);
    final all = async.valueOrNull ?? const <ContentItem>[];

    // Kelompokkan per tanggal untuk penanda titik di kalender.
    final byDate = <DateTime, List<ContentItem>>{};
    for (final c in all) {
      byDate.putIfAbsent(c.scheduledDate, () => []).add(c);
    }
    final dayItems = byDate[_selected] ?? const <ContentItem>[];

    return Scaffold(
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: () async {
            ref.invalidate(allContentProvider);
            await ref.read(allContentProvider.future);
          },
          child: ListView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.fromLTRB(24, 16, 24, 32),
            children: [
              const SizedBox(height: 8),
              Text('Calendar', style: text.displaySmall),
              const SizedBox(height: 20),
              Card(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(8, 8, 8, 12),
                  child: TableCalendar<ContentItem>(
                    firstDay: DateTime.utc(2020, 1, 1),
                    lastDay: DateTime.utc(2035, 12, 31),
                    focusedDay: _focused,
                    calendarFormat: _format,
                    availableCalendarFormats: const {
                      CalendarFormat.month: 'Month',
                      CalendarFormat.week: 'Week',
                    },
                    startingDayOfWeek: StartingDayOfWeek.monday,
                    selectedDayPredicate: (d) => isSameDay(d, _selected),
                    // table_calendar memberi tanggal UTC; samakan ke tanggal lokal.
                    eventLoader: (d) =>
                    byDate[DateTime(d.year, d.month, d.day)] ?? const [],
                    onDaySelected: (sel, foc) => setState(() {
                      _selected = DateTime(sel.year, sel.month, sel.day);
                      _focused = foc;
                    }),
                    onFormatChanged: (f) => setState(() => _format = f),
                    onPageChanged: (foc) => _focused = foc,
                    headerStyle: HeaderStyle(
                      titleCentered: true,
                      formatButtonShowsNext: false,
                      titleTextStyle: text.titleLarge!,
                      formatButtonTextStyle:
                      const TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
                      formatButtonDecoration: BoxDecoration(
                        border: Border.all(color: AppColors.divider),
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    // Bawaan table_calendar abu gelap; samakan dengan tema supaya terbaca di mode gelap.
                    daysOfWeekStyle: DaysOfWeekStyle(
                      weekdayStyle: TextStyle(color: AppColors.textSecondary),
                      weekendStyle: TextStyle(color: AppColors.textTertiary),
                    ),
                    calendarStyle: CalendarStyle(
                      outsideDaysVisible: false,
                      weekendTextStyle: TextStyle(color: AppColors.textSecondary),
                      markersMaxCount: 3,
                      todayDecoration: BoxDecoration(
                          color: AppColors.primarySoft, shape: BoxShape.circle),
                      todayTextStyle: const TextStyle(
                          color: AppColors.primary, fontWeight: FontWeight.w700),
                      selectedDecoration: const BoxDecoration(
                          color: AppColors.primary, shape: BoxShape.circle),
                      markerDecoration: const BoxDecoration(
                          color: AppColors.primary, shape: BoxShape.circle),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 24),
              Text(DateFormat('EEEE, d MMMM yyyy').format(_selected),
                  style: text.titleLarge),
              const SizedBox(height: 4),
              Text(
                dayItems.isEmpty ? context.l10n.noContent : context.l10n.nContents(dayItems.length),
                style: text.bodyMedium,
              ),
              const SizedBox(height: 12),
              if (async.isLoading && all.isEmpty)
                const Padding(
                  padding: EdgeInsets.all(32),
                  child: Center(child: CircularProgressIndicator()),
                )
              else if (async.hasError && all.isEmpty)
                _MessageCard(
                  icon: Icons.cloud_off_rounded,
                  title: context.l10n.contentLoadFailed,
                  body: context.l10n.pullToRetry,
                )
              else if (dayItems.isEmpty)
                _MessageCard(
                  icon: Icons.event_available_rounded,
                  title: context.l10n.noContentYet,
                  body: context.l10n.addContentFromCampaign,
                )
                else
                  for (final item in dayItems)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Expanded(
                                child: Text(
                                  titles[item.campaignId] ?? 'Campaign',
                                  style: text.bodyMedium,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                              TextButton.icon(
                                onPressed: () => _reschedule(item, all),
                                icon: const Icon(Icons.event_repeat_rounded,
                                    size: 18),
                                label: const Text('Reschedule'),
                              ),
                            ],
                          ),
                          ContentCard(
                            item: item,
                            onTap: () => context.push(RouteNames.contentDetail(
                                item.campaignId, item.id)),
                          ),
                        ],
                      ),
                    ),
            ],
          ),
        ),
      ),
    );
  }
}

class _MessageCard extends StatelessWidget {
  const _MessageCard({
    required this.icon,
    required this.title,
    required this.body,
  });

  final IconData icon;
  final String title;
  final String body;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(28),
        child: Column(
          children: [
            Icon(icon, size: 40, color: AppColors.primary),
            const SizedBox(height: 14),
            Text(title, style: text.titleMedium),
            const SizedBox(height: 6),
            Text(body, style: text.bodyMedium, textAlign: TextAlign.center),
          ],
        ),
      ),
    );
  }
}