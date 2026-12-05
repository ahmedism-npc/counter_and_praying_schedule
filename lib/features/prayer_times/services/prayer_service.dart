import 'dart:convert';
import 'package:http/http.dart' as http;
import '../../../core/constants/api_constants.dart';
import '../../../core/constants/city_data.dart';
import '../models/city.dart';
import '../models/prayer_time.dart';

class PrayerService {
  static final _districtPrefix = RegExp(r'^KAB(?:UPATEN)?\.?\s+');
  static final _cityPrefix = RegExp(r'^KOTA(?:\s+ADMINISTRASI)?\s+');

  String _normalizeCityName(String name) => name
      .trim()
      .toUpperCase()
      .replaceAll(RegExp(r'\s+'), ' ')
      .replaceFirst(_districtPrefix, 'KAB. ')
      .replaceFirst(_cityPrefix, 'KOTA ');

  Future<List<City>> _searchRemote(String query) async {
    final baseUri = Uri.parse(ApiConstants.baseUrl);
    final uri = baseUri.replace(pathSegments: [
      ...baseUri.pathSegments,
      'sholat',
      'kota',
      'cari',
      query,
    ]);
    final response = await http.get(uri).timeout(const Duration(seconds: 4));
    if (response.statusCode != 200) return [];
    final data = json.decode(response.body);
    if (data is! Map || data['status'] != true || data['data'] is! List) {
      return [];
    }
    return (data['data'] as List)
        .whereType<Map<String, dynamic>>()
        .map(City.fromJson)
        .toList();
  }

  /// Accept only a matching city/district from the schedule provider.
  Future<City?> findScheduleCity(String region) async {
    final normalized = _normalizeCityName(region);
    final name = normalized.replaceFirst(RegExp(r'^(KAB\. |KOTA )'), '');
    if (name.isEmpty) return null;

    final matches = (await _searchRemote(name)).where((city) {
      final candidate = _normalizeCityName(city.lokasi);
      if (normalized != name) return candidate == normalized;
      return candidate == name ||
          candidate == 'KOTA $name' ||
          candidate == 'KAB. $name';
    }).toSet();
    return matches.length == 1 ? matches.single : null;
  }

  Future<City?> searchCity(String cityName) async {
    final query = cityName.trim();
    if (query.isEmpty) return null;

    // 1. Check local popular cities first for instantaneous match
    final upperQuery = query.toUpperCase();
    for (final city in CityData.popularCities) {
      if (city.lokasi == 'KOTA $upperQuery' ||
          city.lokasi == 'KAB. $upperQuery' ||
          city.lokasi == upperQuery) {
        return city;
      }
    }

    // 2. Fetch from remote API
    try {
      final cities = await _searchRemote(query);
      if (cities.isNotEmpty) {
        final normalized = _normalizeCityName(query);
        for (final city in cities) {
          final candidate = _normalizeCityName(city.lokasi);
          if (candidate == normalized ||
              candidate == 'KOTA $normalized' ||
              candidate == 'KAB. $normalized') {
            return city;
          }
        }
        return cities.first;
      }
    } catch (_) {
      // Fallback in popular cities
      for (final city in CityData.popularCities) {
        if (city.lokasi.contains(upperQuery)) {
          return city;
        }
      }
    }

    // Partial fallback in popular cities
    for (final city in CityData.popularCities) {
      if (city.lokasi.contains(upperQuery)) {
        return city;
      }
    }

    return null;
  }

  Future<PrayerTime?> getPrayerTime(String cityId, DateTime date) async {
    try {
      final year = date.year;
      final month = date.month.toString().padLeft(2, '0');
      final day = date.day.toString().padLeft(2, '0');

      final response = await http
          .get(
            Uri.parse(
              '${ApiConstants.baseUrl}/sholat/jadwal/$cityId/$year/$month/$day',
            ),
          )
          .timeout(const Duration(seconds: 4));

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        if (data['status'] == true &&
            data['data'] != null &&
            data['data']['jadwal'] != null) {
          final payload = data['data'];
          final daily = payload['jadwal'];
          if (int.tryParse(payload['id'].toString()) != int.tryParse(cityId) ||
              daily['date'] != '$year-$month-$day' ||
              payload['daerah'] is! String) {
            return null;
          }
          return PrayerTime.fromJson(daily, payload['daerah']);
        }
      }
      return null;
    } catch (_) {
      return null;
    }
  }
}
