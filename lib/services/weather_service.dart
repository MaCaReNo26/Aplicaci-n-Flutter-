import 'dart:async';
import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/hike_models.dart';

class WeatherService {
  final http.Client _client;

  WeatherService({http.Client? client}) : _client = client ?? http.Client();

  Future<WeatherData> fetchCurrentWeather({
    required double latitude,
    required double longitude,
  }) async {
    final uri = Uri.parse(
      'https://api.open-meteo.com/v1/forecast'
      '?latitude=${latitude.toStringAsFixed(4)}'
      '&longitude=${longitude.toStringAsFixed(4)}'
      '&current=temperature_2m,precipitation,weather_code,wind_speed_10m',
    );

    final response = await _client.get(uri).timeout(const Duration(seconds: 10));

    if (response.statusCode != 200) {
      throw Exception('Error del servicio meteorológico (HTTP ${response.statusCode})');
    }

    final decoded = jsonDecode(response.body);
    if (decoded is! Map<String, dynamic> || decoded['current'] == null) {
      throw Exception('Respuesta meteorológica con formato inválido');
    }

    return WeatherData.fromJson(decoded);
  }
}