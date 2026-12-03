import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';

import '../../../core/services/location_service.dart';
import '../../../core/theme/app_colors.dart';
import '../../../l10n/l10n.dart';

// ponytail: pakai tile publik OpenStreetMap (cukup untuk demo). Untuk produksi
// ganti ke penyedia tile berbayar/self-host sesuai kebijakan OSM.
const _tileUrl = 'https://tile.openstreetmap.org/{z}/{x}/{y}.png';
// Samakan dengan applicationId di android/app/build.gradle(.kts).
const _userAgent = 'com.example.planly_mobile_app';
const _defaultCenter = LatLng(-7.7956, 110.3695); // Yogyakarta

List<Widget> _baseLayers(LatLng? point) => [
  TileLayer(urlTemplate: _tileUrl, userAgentPackageName: _userAgent),
  if (point != null)
    MarkerLayer(markers: [
      Marker(
        point: point,
        width: 44,
        height: 44,
        alignment: Alignment.topCenter, // ujung pin tepat di koordinat
        child: const Icon(Icons.location_on_rounded,
            size: 44, color: AppColors.primary),
      ),
    ]),
  const SimpleAttributionWidget(source: Text('OpenStreetMap')),
];

/// Pemilih lokasi di form campaign: tap peta untuk menaruh pin,
/// atau pakai GPS perangkat.
class LocationPicker extends StatefulWidget {
  const LocationPicker(
      {super.key, required this.value, required this.onChanged});

  final LatLng? value;
  final ValueChanged<LatLng?> onChanged;

  @override
  State<LocationPicker> createState() => _LocationPickerState();
}

class _LocationPickerState extends State<LocationPicker> {
  final _map = MapController();
  bool _busy = false;

  Future<void> _useMyLocation() async {
    setState(() => _busy = true);
    try {
      final p = await LocationService.current();
      widget.onChanged(p);
      _map.move(p, 15);
    } on LocationException catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(e.message)));
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final v = widget.value;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(20),
          child: SizedBox(
            height: 220,
            child: FlutterMap(
              mapController: _map,
              options: MapOptions(
                initialCenter: v ?? _defaultCenter,
                initialZoom: v == null ? 12 : 15,
                onTap: (_, point) => widget.onChanged(point),
                // Tanpa rotasi supaya mudah dipakai di dalam daftar yang bisa digulir.
                interactionOptions: const InteractionOptions(
                  flags: InteractiveFlag.drag |
                  InteractiveFlag.pinchZoom |
                  InteractiveFlag.doubleTapZoom,
                ),
              ),
              children: _baseLayers(v),
            ),
          ),
        ),
        const SizedBox(height: 8),
        Text(
          v == null
              ? context.l10n.mapPinHint
              : '${v.latitude.toStringAsFixed(5)}, ${v.longitude.toStringAsFixed(5)}',
          style: text.bodyMedium,
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            OutlinedButton.icon(
              onPressed: _busy ? null : _useMyLocation,
              icon: _busy
                  ? const SizedBox(
                  height: 16,
                  width: 16,
                  child: CircularProgressIndicator(strokeWidth: 2))
                  : const Icon(Icons.my_location_rounded, size: 18),
              label: Text(context.l10n.useMyLocation),
            ),
            if (v != null)
              TextButton(
                  onPressed: () => widget.onChanged(null),
                  child: Text(context.l10n.delete)),
          ],
        ),
      ],
    );
  }
}

/// Kartu lokasi di detail campaign: peta + jarak dari posisi pengguna.
class LocationCard extends StatefulWidget {
  const LocationCard({super.key, required this.point, this.name});

  final LatLng point;
  final String? name;

  @override
  State<LocationCard> createState() => _LocationCardState();
}

class _LocationCardState extends State<LocationCard> {
  bool _busy = false;
  String? _distance;

  Future<void> _measure() async {
    setState(() => _busy = true);
    try {
      final me = await LocationService.current();
      final km = LocationService.distanceKm(me, widget.point);
      setState(() => _distance = km < 1
          ? context.l10n.metersFromYou((km * 1000).round())
          : context.l10n.kmFromYou(km.toStringAsFixed(1)));
    } on LocationException catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(e.message)));
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final name = widget.name;
    return Card(
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            height: 170,
            child: FlutterMap(
              options: MapOptions(
                initialCenter: widget.point,
                initialZoom: 15,
                interactionOptions:
                const InteractionOptions(flags: InteractiveFlag.none),
              ),
              children: _baseLayers(widget.point),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(name == null || name.isEmpty ? context.l10n.campaignLocation : name,
                    style: text.titleLarge),
                const SizedBox(height: 2),
                Text(
                  _distance ??
                      '${widget.point.latitude.toStringAsFixed(5)}, ${widget.point.longitude.toStringAsFixed(5)}',
                  style: text.bodyMedium,
                ),
                const SizedBox(height: 8),
                TextButton.icon(
                  onPressed: _busy ? null : _measure,
                  icon: _busy
                      ? const SizedBox(
                      height: 16,
                      width: 16,
                      child: CircularProgressIndicator(strokeWidth: 2))
                      : const Icon(Icons.straighten_rounded, size: 18),
                  label: Text(context.l10n.calcDistance),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}