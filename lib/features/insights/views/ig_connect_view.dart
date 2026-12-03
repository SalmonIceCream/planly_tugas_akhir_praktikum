import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/utils/validators.dart';
import '../controllers/instagram_controller.dart';
import '../../../l10n/l10n.dart';

/// Form untuk menempel access token Instagram (disimpan terenkripsi).
class IgConnectView extends ConsumerStatefulWidget {
  const IgConnectView({super.key});

  @override
  ConsumerState<IgConnectView> createState() => _IgConnectViewState();
}

class _IgConnectViewState extends ConsumerState<IgConnectView> {
  final _formKey = GlobalKey<FormState>();
  final _token = TextEditingController();
  bool _busy = false;

  @override
  void dispose() {
    _token.dispose();
    super.dispose();
  }

  Future<void> _connect() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _busy = true);
    final error = await ref.read(igConnectionProvider.notifier).connect(_token.text);
    if (!mounted) return;
    setState(() => _busy = false);
    if (error == null) {
      context.pop();
    } else {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(error)));
    }
  }

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Scaffold(
      appBar: AppBar(title: Text(context.l10n.connectInstagram)),
      body: SafeArea(
        child: Form(
          key: _formKey,
          child: ListView(
            padding: const EdgeInsets.fromLTRB(24, 8, 24, 32),
            children: [
              Text(
                context.l10n.igConnectIntro,
                style: text.bodyMedium,
              ),
              const SizedBox(height: 20),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Text(
                    context.l10n.igConnectSteps,
                    style: text.bodyMedium?.copyWith(height: 1.6),
                  ),
                ),
              ),
              const SizedBox(height: 20),
              TextFormField(
                controller: _token,
                minLines: 3,
                maxLines: 5,
                autocorrect: false,
                enableSuggestions: false,
                decoration: const InputDecoration(hintText: 'Access token'),
                validator: (v) => Validators.required(v, 'Token'),
              ),
              const SizedBox(height: 8),
              Text(
                context.l10n.tokenStoredNote,
                style: text.bodyMedium?.copyWith(fontSize: 12),
              ),
              const SizedBox(height: 24),
              FilledButton(
                onPressed: _busy ? null : _connect,
                child: _busy
                    ? const SizedBox(
                  height: 22,
                  width: 22,
                  child: CircularProgressIndicator(
                      strokeWidth: 2.5, color: Colors.white),
                )
                    : Text(context.l10n.connect),
              ),
            ],
          ),
        ),
      ),
    );
  }
}