class PrayerTime {
  final String tanggal;
  final String imsak;
  final String subuh;
  final String terbit;
  final String dhuha;
  final String dzuhur;
  final String ashar;
  final String maghrib;
  final String isya;
  final String date;

  final int utcOffset;
  String get zoneLabel => const {7: 'WIB', 8: 'WITA', 9: 'WIT'}[utcOffset]!;

  PrayerTime({
    required this.utcOffset,
    required this.tanggal,
    required this.imsak,
    required this.subuh,
    required this.terbit,
    required this.dhuha,
    required this.dzuhur,
    required this.ashar,
    required this.maghrib,
    required this.isya,
    required this.date,
  });

  DateTime utcTime(String time) {
    final day = DateTime.parse('${date}T00:00:00Z');
    final parts = time.split(':');
    return day.add(Duration(
        hours: int.parse(parts[0]) - utcOffset, minutes: int.parse(parts[1])));
  }

  ({String name, String time, Duration remaining})? nextPrayer(DateTime now) {
    final local = now.toUtc().add(Duration(hours: utcOffset));
    if (local.toIso8601String().substring(0, 10) != date) return null;
    for (final entry in {
      'Subuh': subuh,
      'Zuhur': dzuhur,
      'Ashar': ashar,
      'Maghrib': maghrib,
      'Isya': isya
    }.entries) {
      final remaining = utcTime(entry.value).difference(now);
      if (!remaining.isNegative) {
        return (name: entry.key, time: entry.value, remaining: remaining);
      }
    }
    return null;
  }

  factory PrayerTime.fromJson(Map<String, dynamic> json, String province) {
    final region = province.toUpperCase().trim();
    final eastern = region.contains('PAPUA') || region.contains('MALUKU');
    final central = region.contains('SULAWESI') ||
        region.contains('NUSA TENGGARA') ||
        const {
          'BALI',
          'GORONTALO',
          'KALIMANTAN TIMUR',
          'KALIMANTAN UTARA',
          'KALIMANTAN SELATAN'
        }.contains(region);
    for (final key in [
      'imsak',
      'subuh',
      'terbit',
      'dhuha',
      'dzuhur',
      'ashar',
      'maghrib',
      'isya'
    ]) {
      if (!RegExp(r'^([01][0-9]|2[0-3]):[0-5][0-9]$')
          .hasMatch(json[key]?.toString() ?? '')) {
        throw const FormatException('Waktu sholat tidak valid');
      }
    }
    return PrayerTime(
      utcOffset: eastern
          ? 9
          : central
              ? 8
              : 7,
      tanggal: json['tanggal'] as String,
      imsak: json['imsak'] as String,
      subuh: json['subuh'] as String,
      terbit: json['terbit'] as String,
      dhuha: json['dhuha'] as String,
      dzuhur: json['dzuhur'] as String,
      ashar: json['ashar'] as String,
      maghrib: json['maghrib'] as String,
      isya: json['isya'] as String,
      date: json['date'] as String,
    );
  }
}
