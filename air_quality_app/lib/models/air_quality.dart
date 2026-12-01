
class AirQuality {
  final String city;
  final int aqi;
  final String dominantPollutant;
  final String time;
  final double? pm25;
  final double? pm10;

  AirQuality({
    required this.city,
    required this.aqi,
    required this.dominantPollutant,
    required this.time,
    this.pm25,
    this.pm10,
  });

  factory AirQuality.fromJson(Map<String, dynamic> json) {
    final data = json['data'] as Map<String, dynamic>;
    final cityData = data['city'] as Map<String, dynamic>;
    final timeData = data['time'] as Map<String, dynamic>;

    final iaqi = data['iaqi'] as Map<String, dynamic>?;

    double? readMetric(String key) {
      final metric = iaqi?[key];

      if (metric is Map && metric['v'] != null) {
        return double.tryParse(metric['v'].toString());
      }

      return null;
    }

    return AirQuality(
      city: cityData['name']?.toString() ?? '-',
      aqi: int.tryParse(data['aqi'].toString()) ?? 0,
      dominantPollutant: data['dominentpol']?.toString() ?? '-',
      time: timeData['s']?.toString() ?? '-',
      pm25: readMetric('pm25'),
      pm10: readMetric('pm10'),
    );
  }

  String get status {
    if (aqi <= 50) return 'Baik';
    if (aqi <= 100) return 'Sedang';
    if (aqi <= 150) return 'Tidak sehat bagi kelompok sensitif';
    if (aqi <= 200) return 'Tidak sehat';
    if (aqi <= 300) return 'Sangat tidak sehat';
    return 'Berbahaya';
  }
}
