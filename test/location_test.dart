import 'dart:convert';

import 'package:counter_project/features/prayer_times/providers/prayer_provider.dart';
import 'package:counter_project/features/prayer_times/services/location_service.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  const gps = MethodChannel('flutter.baseflow.com/geolocator');
  const address = MethodChannel('counter_project/location');
  const latitude = -8.13;
  const longitude = 112.56;
  final messenger =
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;

  setUp(() {
    debugDefaultTargetPlatformOverride = TargetPlatform.android;
    messenger.setMockMethodCallHandler(gps, (call) async {
      switch (call.method) {
        case 'isLocationServiceEnabled':
          return true;
        case 'checkPermission':
          return 2; // While in use.
        case 'getCurrentPosition':
          return {
            'latitude': latitude,
            'longitude': longitude,
            'accuracy': 12.0
          };
      }
      throw MissingPluginException(call.method);
    });
  });

  tearDown(() {
    debugDefaultTargetPlatformOverride = null;
    messenger.setMockMethodCallHandler(gps, null);
    messenger.setMockMethodCallHandler(address, null);
  });

  test(
      'uses device coordinates and selects the kabupaten instead of a namesake city',
      () async {
    messenger.setMockMethodCallHandler(address, (call) async {
      expect(call.method, 'lookupAddress');
      expect(call.arguments, {'latitude': latitude, 'longitude': longitude});
      return {
        'countryCode': 'ID',
        'subAdminArea': 'Kabupaten Malang',
        'locality': 'Kepanjen'
      };
    });
    await http.runWithClient(() async {
      final prayer = PrayerProvider();
      addTearDown(prayer.dispose);
      final result = await prayer.detectLocationAndFetchPrayerTime();
      expect(result.status, LocationResultStatus.success);
      expect(prayer.currentCity?.id, '1614');
      expect(prayer.prayerTime, isNull); // Schedule API returned 503.
      expect(prayer.devicePosition?.latitude, latitude);
      expect(result.message, contains('±12 m'));
    }, () => MockClient(_myQuran));
  });

  test('retains selected city when the region name is ambiguous', () async {
    messenger.setMockMethodCallHandler(address, (_) async {
      return {'countryCode': 'ID', 'subAdminArea': 'Malang'};
    });
    await http.runWithClient(() async {
      final prayer = PrayerProvider();
      addTearDown(prayer.dispose);
      final result = await prayer.detectLocationAndFetchPrayerTime();
      expect(result.status, LocationResultStatus.cityUnresolved);
      expect(result.position, isNotNull);
      expect(prayer.currentCity?.lokasi, 'KOTA JAKARTA');
      expect(prayer.isGpsMode, isFalse);
    }, () => MockClient(_myQuran));
  });

  test('reports denied permission before requesting position or address',
      () async {
    messenger.setMockMethodCallHandler(gps, (call) async {
      switch (call.method) {
        case 'isLocationServiceEnabled':
          return true;
        case 'checkPermission':
        case 'requestPermission':
          return 0;
      }
      fail('Unexpected GPS call: ${call.method}');
    });
    final result = await LocationService().getCurrentLocation();
    expect(result.status, LocationResultStatus.permissionDenied);
    expect(result.position, isNull);
  });
}

Future<http.Response> _myQuran(http.Request request) async {
  if (request.url.path.endsWith('/cari/MALANG')) {
    return http.Response(
        jsonEncode({
          'status': true,
          'data': [
            {'id': '1419', 'lokasi': 'KAB. PEMALANG'},
            {'id': '1634', 'lokasi': 'KOTA MALANG'},
            {'id': '1614', 'lokasi': 'KAB. MALANG'},
          ],
        }),
        200);
  }
  expect(request.url.path, matches(r'/jadwal/(1301|1614)/'));
  return http.Response('', 503);
}
