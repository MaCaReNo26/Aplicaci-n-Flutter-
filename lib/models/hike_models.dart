class WeatherData {
  final double temperature;
  final double windSpeed;
  final double precipitation;
  final int weatherCode;

  const WeatherData({
    required this.temperature,
    required this.windSpeed,
    required this.precipitation,
    required this.weatherCode,
  });

  factory WeatherData.fromJson(Map<String, dynamic> json) {
    final current = json['current'] as Map<String, dynamic>;
    return WeatherData(
      temperature: (current['temperature_2m'] as num).toDouble(),
      windSpeed: (current['wind_speed_10m'] as num).toDouble(),
      precipitation: (current['precipitation'] as num).toDouble(),
      weatherCode: (current['weather_code'] as num).toInt(),
    );
  }
}

class LocationSample {
  final double latitude;
  final double longitude;
  final double altitude;
  final double speedMps;

  const LocationSample({
    required this.latitude,
    required this.longitude,
    required this.altitude,
    required this.speedMps,
  });
}

enum RiskLevel { optimal, caution, danger }

class SafetyEvaluation {
  final int score;
  final RiskLevel level;
  final String title;
  final String recommendation;
  final List<String> alerts;

  const SafetyEvaluation({
    required this.score,
    required this.level,
    required this.title,
    required this.recommendation,
    required this.alerts,
  });
}

class HikeRecord {
  final String id;
  final String routeName;
  final String dateIso;
  final double latitude;
  final double longitude;
  final double altitude;
  final double temperature;
  final int safetyScore;
  final String riskTitle;
  final int steps;

  const HikeRecord({
    required this.id,
    required this.routeName,
    required this.dateIso,
    required this.latitude,
    required this.longitude,
    required this.altitude,
    required this.temperature,
    required this.safetyScore,
    required this.riskTitle,
    required this.steps,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'routeName': routeName,
        'dateIso': dateIso,
        'latitude': latitude,
        'longitude': longitude,
        'altitude': altitude,
        'temperature': temperature,
        'safetyScore': safetyScore,
        'riskTitle': riskTitle,
        'steps': steps,
      };

  factory HikeRecord.fromJson(Map<String, dynamic> json) {
    return HikeRecord(
      id: json['id'] as String,
      routeName: json['routeName'] as String,
      dateIso: json['dateIso'] as String,
      latitude: (json['latitude'] as num).toDouble(),
      longitude: (json['longitude'] as num).toDouble(),
      altitude: (json['altitude'] as num).toDouble(),
      temperature: (json['temperature'] as num).toDouble(),
      safetyScore: (json['safetyScore'] as num).toInt(),
      riskTitle: json['riskTitle'] as String,
      steps: (json['steps'] as num).toInt(),
    );
  }
}