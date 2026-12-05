import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import '../../../core/constants/city_data.dart';
import '../models/city.dart';
import '../models/prayer_time.dart';
import '../services/location_service.dart';
import '../services/prayer_service.dart';

class PrayerProvider extends ChangeNotifier {
  final PrayerService _prayerService = PrayerService();
  late final LocationService _locationService =
      LocationService(prayerService: _prayerService);

  City? _currentCity;
  PrayerTime? _prayerTime;
  DateTime _selectedDate = DateTime.now();
  bool _isLoading = false;
  bool _isDetectingLocation = false;
  String _errorMessage = '';
  String _statusMessage = 'Lokasi Manual: KOTA JAKARTA';
  Position? _devicePosition;
  int _locationRequest = 0;
  int _scheduleRequest = 0;
  bool _disposed = false;

  City? get currentCity => _currentCity;
  PrayerTime? get prayerTime => _prayerTime;
  DateTime get selectedDate => _selectedDate;
  bool get isLoading => _isLoading;
  bool get isDetectingLocation => _isDetectingLocation;
  String get errorMessage => _errorMessage;
  String get statusMessage => _statusMessage;
  Position? get devicePosition => _devicePosition;
  bool get isGpsMode => _devicePosition != null;
  List<City> get availableCities => CityData.popularCities;

  PrayerProvider() {
    // Set default city to Jakarta
    _currentCity = CityData.defaultCity;
    _fetchPrayerTimesInternal(_currentCity!.id, _selectedDate);
  }

  /// Automatically detect location using device GPS (requires user permission)
  Future<LocationResult> detectLocationAndFetchPrayerTime() async {
    final request = ++_locationRequest;
    _isDetectingLocation = true;
    notifyListeners();

    try {
      final result = await _locationService.getCurrentLocation();

      if (_disposed || request != _locationRequest) {
        return LocationResult(
            status: LocationResultStatus.cancelled, message: '');
      }
      if (result.status == LocationResultStatus.success &&
          result.matchedCity != null) {
        if (_currentCity?.id != result.matchedCity!.id) _prayerTime = null;
        _currentCity = result.matchedCity;
        _devicePosition = result.position;
        _statusMessage = result.message;
        await _fetchPrayerTimesInternal(_currentCity!.id, _selectedDate);
      }
      if (_disposed || request != _locationRequest) {
        return LocationResult(
            status: LocationResultStatus.cancelled, message: '');
      }
      return result;
    } finally {
      if (!_disposed && request == _locationRequest) {
        _isDetectingLocation = false;
        notifyListeners();
      }
    }
  }

  /// Select a city manually from available city list
  Future<void> selectManualCity(City city) async {
    ++_locationRequest;
    _isDetectingLocation = false;
    if (_currentCity?.id != city.id) _prayerTime = null;
    _currentCity = city;
    _devicePosition = null;
    _statusMessage = 'Lokasi Manual: ${city.lokasi}';

    await _fetchPrayerTimesInternal(city.id, _selectedDate);
  }

  /// Change selected date and fetch prayer times for that date
  Future<void> setSelectedDate(DateTime date) async {
    _prayerTime = null;
    _selectedDate = date;
    notifyListeners();
    if (_currentCity != null) {
      await _fetchPrayerTimesInternal(_currentCity!.id, date);
    }
  }

  /// Search city by name and fetch its prayer times
  Future<void> fetchPrayerTimeForCity(String cityName) async {
    final request = ++_locationRequest;
    _isDetectingLocation = false;
    notifyListeners();

    try {
      final city = await _prayerService.searchCity(cityName);
      if (_disposed || request != _locationRequest) return;
      if (city != null) {
        await selectManualCity(city);
      } else {
        _errorMessage = 'Kota "$cityName" tidak ditemukan dalam database.';
        notifyListeners();
      }
    } on Exception {
      if (!_disposed && request == _locationRequest) {
        _errorMessage = 'Pencarian kota gagal. Coba lagi.';
        notifyListeners();
      }
    }
  }

  Future<void> _fetchPrayerTimesInternal(String cityId, DateTime date) async {
    final request = ++_scheduleRequest;
    _isLoading = true;
    _errorMessage = '';
    notifyListeners();

    try {
      final schedule = await _prayerService.getPrayerTime(cityId, date);
      if (_disposed || request != _scheduleRequest) return;
      _prayerTime = schedule;
      if (schedule == null) {
        _errorMessage =
            'Jadwal belum tersedia. Periksa koneksi dan coba perbarui jadwal.';
      }
    } catch (e) {
      if (!_disposed && request == _scheduleRequest) {
        _errorMessage = e.toString();
      }
    } finally {
      if (!_disposed && request == _scheduleRequest) {
        _isLoading = false;
        notifyListeners();
      }
    }
  }

  /// Refresh prayer times for the current city
  Future<void> refresh() async {
    if (_currentCity != null) {
      await _fetchPrayerTimesInternal(_currentCity!.id, _selectedDate);
    }
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}
