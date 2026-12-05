import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:geolocator/geolocator.dart';
import '../models/city.dart';
import 'prayer_service.dart';

enum LocationResultStatus {
  success,
  serviceDisabled,
  permissionDenied,
  permissionDeniedForever,
  cityUnresolved,
  cancelled,
  error,
}

class LocationResult {
  final LocationResultStatus status;
  final Position? position;
  final City? matchedCity;
  final String message;

  LocationResult({
    required this.status,
    this.position,
    this.matchedCity,
    required this.message,
  });
}

class LocationService {
  LocationService({PrayerService? prayerService})
      : _prayerService = prayerService ?? PrayerService();

  static const _locationChannel = MethodChannel('counter_project/location');
  final PrayerService _prayerService;

  /// Request permission and detect current device location using GPS
  Future<LocationResult> getCurrentLocation() async {
    if (kIsWeb || defaultTargetPlatform != TargetPlatform.android) {
      return LocationResult(
        status: LocationResultStatus.error,
        message:
            'Pencocokan kota otomatis tersedia di Android. Pilih kota secara manual.',
      );
    }
    try {
      // 1. Check if location services are enabled on device
      final serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        return LocationResult(
          status: LocationResultStatus.serviceDisabled,
          message:
              'Layanan GPS/lokasi perangkat belum aktif. Silakan aktifkan GPS atau pilih lokasi manual.',
        );
      }

      // 2. Check and request location permission from the user
      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
        if (permission == LocationPermission.denied) {
          return LocationResult(
            status: LocationResultStatus.permissionDenied,
            message:
                'Izin lokasi ditolak oleh pengguna. Anda dapat memilih kota dari daftar manual.',
          );
        }
      }

      if (permission == LocationPermission.deniedForever) {
        return LocationResult(
          status: LocationResultStatus.permissionDeniedForever,
          message:
              'Izin lokasi ditolak secara permanen. Anda dapat mengaktifkannya di pengaturan atau memilih kota secara manual.',
        );
      }

      final position = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
        timeLimit: const Duration(seconds: 15),
      );
      final City? city;
      try {
        city = await _findCity(position);
      } on Exception {
        return _unresolved(position);
      }
      if (city == null) return _unresolved(position);

      final source = position.isMocked ? 'Lokasi simulasi' : 'Lokasi perangkat';
      return LocationResult(
        status: LocationResultStatus.success,
        position: position,
        matchedCity: city,
        message:
            '$source: ${city.lokasi} (akurasi ±${position.accuracy.round()} m).',
      );
    } on TimeoutException {
      return LocationResult(
        status: LocationResultStatus.error,
        message:
            'Lokasi perangkat belum diterima. Coba lagi atau pilih kota secara manual.',
      );
    } on Exception {
      return LocationResult(
        status: LocationResultStatus.error,
        message:
            'Lokasi perangkat tidak tersedia. Coba lagi atau pilih kota secara manual.',
      );
    }
  }

  Future<City?> _findCity(Position position) async {
    final address = await _locationChannel.invokeMapMethod<String, String>(
      'lookupAddress',
      {'latitude': position.latitude, 'longitude': position.longitude},
    ).timeout(const Duration(seconds: 8));
    if (address?['countryCode']?.toUpperCase() != 'ID') return null;

    final province = address?['adminArea']?.trim().toUpperCase();
    if (province == 'JAKARTA' ||
        province == 'DKI JAKARTA' ||
        province == 'DAERAH KHUSUS IBUKOTA JAKARTA') {
      return _prayerService.findScheduleCity('Kota Jakarta');
    }
    final district = address?['subAdminArea']?.trim();
    final region = district != null && district.isNotEmpty
        ? district
        : address?['locality']?.trim();
    if (region == null || region.isEmpty) return null;
    return _prayerService.findScheduleCity(region);
  }

  LocationResult _unresolved(Position position) => LocationResult(
        status: LocationResultStatus.cityUnresolved,
        position: position,
        message:
            'Lokasi perangkat diterima, tetapi kota atau kabupaten untuk jadwal belum bisa dicocokkan. Pilih secara manual.',
      );
}
