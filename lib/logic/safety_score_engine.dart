import '../models/hike_models.dart';

class SafetyScoreEngine {
  static SafetyEvaluation evaluate({
    required WeatherData weather,
    required LocationSample location,
    int steps = 0,
  }) {
    int score = 100;
    final List<String> alerts = [];

    if (weather.precipitation > 2.0) {
      score -= 35;
      alerts.add('Lluvia fuerte (${weather.precipitation.toStringAsFixed(1)} mm): terreno resbaladizo.');
    } else if (weather.precipitation > 0.2) {
      score -= 15;
      alerts.add('Llovizna activa (${weather.precipitation.toStringAsFixed(1)} mm): usar capa impermeable.');
    }

    if (weather.windSpeed > 35.0) {
      score -= 25;
      alerts.add('Ráfagas intensas (${weather.windSpeed.toStringAsFixed(1)} km/h): evitar crestas expuestas.');
    } else if (weather.windSpeed > 20.0) {
      score -= 10;
      alerts.add('Viento moderado (${weather.windSpeed.toStringAsFixed(1)} km/h): llevar cortavientos.');
    }

    if (weather.temperature < 7.0) {
      score -= 15;
      alerts.add('Baja temperatura (${weather.temperature.toStringAsFixed(1)} °C): riesgo de enfriamiento.');
    } else if (weather.temperature > 28.0) {
      score -= 15;
      alerts.add('Alta temperatura (${weather.temperature.toStringAsFixed(1)} °C): aumentar hidratación.');
    }

    if (location.altitude > 3200.0 && weather.temperature < 10.0) {
      score -= 10;
      alerts.add('Altitud elevada (${location.altitude.toStringAsFixed(0)} m) con frío: ascender con pausa.');
    }

    if (steps > 5000 && weather.temperature > 24.0) {
      score -= 5;
      alerts.add('Esfuerzo prolongado ($steps pasos): reponer electrolitos.');
    }

    score = score.clamp(0, 100);

    if (alerts.isEmpty) {
      alerts.add('Condiciones estables en ruta. Mantén ritmo constante e hidratación.');
    }

    if (score >= 80) {
      return SafetyEvaluation(
        score: score,
        level: RiskLevel.optimal,
        title: 'RUTA ÓPTIMA',
        recommendation: 'Condiciones favorables para iniciar o continuar la caminata.',
        alerts: alerts,
      );
    } else if (score >= 50) {
      return SafetyEvaluation(
        score: score,
        level: RiskLevel.caution,
        title: 'PRECAUCIÓN',
        recommendation: 'Ruta transitable con equipo adecuado y vigilancia del clima.',
        alerts: alerts,
      );
    } else {
      return SafetyEvaluation(
        score: score,
        level: RiskLevel.danger,
        title: 'PELIGRO / POSPONER',
        recommendation: 'Se recomienda suspender el ascenso o buscar resguardo inmediato.',
        alerts: alerts,
      );
    }
  }
}