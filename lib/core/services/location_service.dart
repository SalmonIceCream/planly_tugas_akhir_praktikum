// Location Service Placeholder
import 'dart:async';

import 'package:geolocator/geolocator.dart';
import 'package:latlong2/latlong.dart';
import '../../l10n/l10n.dart';

/// Pesan error siap tampil untuk lokasi.
class LocationException implements Exception {
  LocationException(this.message);
  final String message;
  @override
  String toString() => message;
}

/// HARDWARE: GPS / lokasi perangkat lewat plugin geolocator.
class LocationService {
  LocationService._();

  /// Posisi perangkat saat ini. Meminta izin lokasi bila belum diberikan.
  static Future<LatLng> current() async {
    if (!await Geolocator.isLocationServiceEnabled()) {
      throw LocationException(l10n.locServiceOff);
    }

    var permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
    }
    if (permission == LocationPermission.denied) {
      throw LocationException(l10n.locDenied);
    }
    if (permission == LocationPermission.deniedForever) {
      throw LocationException(
          l10n.locDeniedForever);
    }

    try {
      final p = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
        timeLimit: const Duration(seconds: 15),
      );
      return LatLng(p.latitude, p.longitude);
    } on TimeoutException {
      throw LocationException(l10n.locTimeout);
    }
  }

  /// Jarak garis lurus (km) antara dua titik.
  static double distanceKm(LatLng a, LatLng b) =>
      Geolocator.distanceBetween(a.latitude, a.longitude, b.latitude, b.longitude) /
          1000;
}