
import 'dart:convert';
import 'package:http/http.dart' as http;

import '../models/air_quality.dart';
import '../config.dart';

class AirQualityService {
  Future<AirQuality> fetchAqi(String city) async {
    final query = city.trim();

    // Mendukung pencarian nama kota dan koordinat
    final encodedCity = query.startsWith('geo:')
        ? query
        : Uri.encodeComponent(query);

    final url = Uri.parse(
      'https://api.waqi.info/feed/$encodedCity/'
          '?token=${Uri.encodeQueryComponent(Config.waqiToken)}',
    );

    final response = await http
        .get(url)
        .timeout(const Duration(seconds: 15));

    if (response.statusCode != 200) {
      throw Exception('Gagal terhubung ke server');
    }

    final json = jsonDecode(response.body);

    if (json['status'] != 'ok') {
      throw Exception(
        'API WAQI: ${json['data'] ?? 'Data tidak ditemukan'}',
      );
    }

    return AirQuality.fromJson(json);
  }
}
