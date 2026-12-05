class City {
  final String id;
  final String lokasi;
  final double? latitude;
  final double? longitude;

  City({
    required this.id,
    required this.lokasi,
    this.latitude,
    this.longitude,
  });

  factory City.fromJson(Map<String, dynamic> json) {
    final name = json['lokasi'];
    final id = json['id']?.toString();
    if (name is! String ||
        name.trim().isEmpty ||
        id == null ||
        !RegExp(r'^\d+$').hasMatch(id)) {
      throw const FormatException('Data kota tidak valid');
    }
    return City(
      id: id,
      lokasi: name,
      latitude: double.tryParse(json['latitude']?.toString() ?? ''),
      longitude: double.tryParse(json['longitude']?.toString() ?? ''),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'lokasi': lokasi,
      if (latitude != null) 'latitude': latitude,
      if (longitude != null) 'longitude': longitude,
    };
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is City && runtimeType == other.runtimeType && id == other.id;

  @override
  int get hashCode => id.hashCode;

  @override
  String toString() => lokasi;
}
