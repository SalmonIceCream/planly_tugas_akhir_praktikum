import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../core/theme/app_colors.dart';
import '../../campaigns/controllers/campaign_controller.dart';
import '../controllers/chat_controller.dart';
import '../../../l10n/l10n.dart';

/// Obrolan tim yang terikat pada satu campaign.
class ChatView extends ConsumerStatefulWidget {
  const ChatView({super.key, required this.campaignId});
  final String campaignId;

  @override
  ConsumerState<ChatView> createState() => _ChatViewState();
}

class _ChatViewState extends ConsumerState<ChatView> {
  final _input = TextEditingController();
  final _scroll = ScrollController();
  bool _sending = false;

  @override
  void dispose() {
    _input.dispose();
    _scroll.dispose();
    super.dispose();
  }

  void _toast(String msg) =>
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));

  Future<void> _send() async {
    final body = _input.text.trim();
    if (body.isEmpty || _sending) return;
    setState(() => _sending = true);
    try {
      await ref.read(chatActionsProvider).send(widget.campaignId, body);
      _input.clear();
    } catch (_) {
      _toast(l10n.messageSendFailed);
    } finally {
      if (mounted) setState(() => _sending = false);
    }
  }

  Future<void> _addMember() async {
    final c = TextEditingController();
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(context.l10n.addMember),
        content: TextField(
          controller: c,
          autofocus: true,
          keyboardType: TextInputType.emailAddress,
          decoration: InputDecoration(hintText: context.l10n.planlyAccountEmail),
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: Text(context.l10n.cancel)),
          TextButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: Text(context.l10n.add)),
        ],
      ),
    );
    // Tidak di-dispose: animasi tutup dialog masih memakai controller ini.
    // Tanpa listener, controller dibersihkan GC.
    final email = c.text.trim();
    if (ok != true || email.isEmpty) return;
    try {
      await ref.read(chatActionsProvider).addMember(widget.campaignId, email);
      _toast(l10n.memberAdded);
    } on PostgrestException catch (e) {
      // Pesan dari fungsi SQL sudah berbahasa Indonesia.
      _toast(e.message);
    } catch (_) {
      _toast(l10n.addMemberFailed);
    }
  }

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final me = Supabase.instance.client.auth.currentUser?.id;
    final campaign = ref.watch(campaignByIdProvider(widget.campaignId));
    final messages = ref.watch(chatMessagesProvider(widget.campaignId));

    // Gulir ke pesan terbaru setiap daftar berubah.
    ref.listen(chatMessagesProvider(widget.campaignId), (_, next) {
      if (next.hasValue) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (_scroll.hasClients) {
            _scroll.animateTo(_scroll.position.maxScrollExtent,
                duration: const Duration(milliseconds: 200), curve: Curves.easeOut);
          }
        });
      }
    });

    return Scaffold(
      appBar: AppBar(
        title: Text(campaign?.title ?? 'Chat'),
        actions: [
          // Server menolak jika bukan pemilik (pesannya ditampilkan).
          IconButton(
            tooltip: context.l10n.addMember,
            icon: const Icon(Icons.person_add_alt_1_outlined),
            onPressed: _addMember,
          ),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: messages.when(
                loading: () => const Center(child: CircularProgressIndicator()),
                error: (_, __) => Center(
                    child: Text(context.l10n.chatLoadFailed)),
                data: (list) => list.isEmpty
                    ? Center(
                  child: Text(context.l10n.noMessagesYet,
                      textAlign: TextAlign.center, style: text.bodyMedium),
                )
                    : ListView.builder(
                  controller: _scroll,
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
                  itemCount: list.length,
                  itemBuilder: (_, i) {
                    final m = list[i];
                    final mine = m.userId == me;
                    return Align(
                      alignment:
                      mine ? Alignment.centerRight : Alignment.centerLeft,
                      child: Container(
                        margin: const EdgeInsets.symmetric(vertical: 4),
                        padding: const EdgeInsets.symmetric(
                            horizontal: 14, vertical: 10),
                        constraints: BoxConstraints(
                            maxWidth: MediaQuery.of(context).size.width * 0.75),
                        decoration: BoxDecoration(
                          color: mine ? AppColors.primary : AppColors.surface,
                          borderRadius: BorderRadius.circular(18),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            if (!mine)
                              Text(m.senderName,
                                  style: text.bodyMedium?.copyWith(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w700,
                                      color: AppColors.primary)),
                            SelectableText(m.body,
                                style: text.bodyLarge?.copyWith(
                                    color: mine ? Colors.white : null)),
                            const SizedBox(height: 2),
                            Text(DateFormat('HH:mm').format(m.createdAt),
                                style: text.bodyMedium?.copyWith(
                                    fontSize: 11,
                                    color: mine ? Colors.white70 : null)),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 4, 8, 8),
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _input,
                      minLines: 1,
                      maxLines: 4,
                      maxLength: 2000,
                      textCapitalization: TextCapitalization.sentences,
                      decoration: InputDecoration(
                          hintText: context.l10n.writeMessage, counterText: ''),
                    ),
                  ),
                  IconButton(
                    onPressed: _sending ? null : _send,
                    icon: const Icon(Icons.send_rounded, color: AppColors.primary),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}