import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'ai_repository.dart' show AiException;
import '../../../l10n/l10n.dart';

/// Kurs terhadap IDR beserta waktu pembaruannya.
class CurrencyRates {
  const CurrencyRates(this._perIdr, this.updated);
  final Map<String, double> _perIdr; // 1 IDR = x mata uang lain
  final DateTime updated;

  static const supported = ['IDR', 'USD', 'SGD'];

  double convert(num idr, String code) =>
      code == 'IDR' ? idr.toDouble() : idr * (_perIdr[code] ?? 0);
}

/// Kurs dari open.er-api.com (gratis, tanpa API key).
class CurrencyRepository {
  CurrencyRepository([Dio? dio])
      : _dio = dio ??
            Dio(BaseOptions(
              baseUrl: 'https://open.er-api.com/v6',
              connectTimeout: const Duration(seconds: 15),
              receiveTimeout: const Duration(seconds: 15),
            ));

  final Dio _dio;

  Future<CurrencyRates> fetch() async {
    try {
      final res = await _dio.get<Map<String, dynamic>>('/latest/IDR');
      final d = res.data ?? {};
      if (d['result'] != 'success') throw AiException('Kurs tidak tersedia.');
      final rates = d['rates'] as Map<String, dynamic>;
      return CurrencyRates(
        {
          for (final c in CurrencyRates.supported)
            if (rates[c] is num) c: (rates[c] as num).toDouble(),
        },
        DateTime.fromMillisecondsSinceEpoch(
          ((d['time_last_update_unix'] as num?)?.toInt() ?? 0) * 1000,
        ),
      );
    } on DioException {
      throw AiException(l10n.ratesFetchFailed);
    }
  }
}

/// Dimuat sekali per sesi (ponytail: tanpa cache disk; kurs diperbarui API
/// harian, jadi cukup).
final currencyRatesProvider = FutureProvider<CurrencyRates>(
  (ref) => CurrencyRepository().fetch(),
);
