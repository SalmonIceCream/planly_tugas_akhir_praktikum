import 'dart:ui';

import 'package:flutter/widgets.dart';

import 'app_localizations.dart';

export 'app_localizations.dart';

/// Di dalam widget: `context.l10n.save`. Ikut rebuild saat bahasa perangkat berubah.
extension L10nX on BuildContext {
  AppLocalizations get l10n => AppLocalizations.of(this);
}

/// Di luar widget (controller, repository, service): teks mengikuti bahasa
/// perangkat saat dipanggil. Bahasa yang belum didukung jatuh ke Inggris.
AppLocalizations get l10n {
  final code = PlatformDispatcher.instance.locale.languageCode;
  final supported = AppLocalizations.supportedLocales.any((l) => l.languageCode == code);
  return lookupAppLocalizations(Locale(supported ? code : 'en'));
}
