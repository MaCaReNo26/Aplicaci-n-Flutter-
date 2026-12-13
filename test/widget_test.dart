import 'package:flutter_test/flutter_test.dart';
import 'package:smart_hike_flutter/logic/safety_score_engine.dart';
import 'package:smart_hike_flutter/main.dart';
import 'package:smart_hike_flutter/models/hike_models.dart';
import 'package:smart_hike_flutter/providers/hike_controller.dart';
import 'package:smart_hike_flutter/services/sensor_location_service.dart';
import 'package:smart_hike_flutter/services/storage_service.dart';
import 'package:smart_hike_flutter/services/weather_service.dart';

class FakeWeatherService extends WeatherService {
  final bool shouldFail;
  final WeatherData data;

  FakeWeatherService({
    this.shouldFail = false,
    this.data = const WeatherData(
      temperature: 16.0,
      windSpeed: 10.0,
      precipitation: 0.0,
      weatherCode: 1,
    ),
  });

  @override
  Future<WeatherData> fetchCurrentWeather({
    required double latitude,
    required double longitude,
  }) async {
    if (shouldFail) {
      throw Exception('Sin conexión a la API de clima');
    }
    return data;
  }
}

class FakeSensorService extends SensorLocationService {
  final bool denyPermission;

  FakeSensorService({this.denyPermission = false});

  @override
  Future<LocationSample> getCurrentLocation() async {
    if (denyPermission) {
      throw Exception('Permiso de ubicación denegado por el usuario.');
    }
    return const LocationSample(
      latitude: -0.1761,
      longitude: -78.4846,
      altitude: 2850,
      speedMps: 0.0,
    );
  }

  @override
  Stream<double> accelerationMagnitudeStream() => const Stream.empty();

  @override
  Stream<double> compassHeadingStream() => const Stream.empty();
}

class FakeStorageService extends StorageService {
  final List<HikeRecord> _items = [];

  @override
  Future<List<HikeRecord>> loadRecords() async => List.from(_items);

  @override
  Future<void> saveRecord(HikeRecord record) async {
    _items.insert(0, record);
  }

  @override
  Future<void> clearRecords() async {
    _items.clear();
  }
}

void main() {
  test('Prueba Normal 1: clima despejado y baja altitud genera ruta óptima', () {
    final result = SafetyScoreEngine.evaluate(
      weather: const WeatherData(
        temperature: 18.0,
        windSpeed: 8.0,
        precipitation: 0.0,
        weatherCode: 0,
      ),
      location: const LocationSample(
        latitude: -0.18,
        longitude: -78.48,
        altitude: 2800,
        speedMps: 1.0,
      ),
    );
    expect(result.level, RiskLevel.optimal);
    expect(result.score, 100);
  });

  test('Prueba Normal 2: lluvia fuerte y viento intenso clasifican en peligro', () {
    final result = SafetyScoreEngine.evaluate(
      weather: const WeatherData(
        temperature: 5.0,
        windSpeed: 40.0,
        precipitation: 4.5,
        weatherCode: 65,
      ),
      location: const LocationSample(
        latitude: -0.16,
        longitude: -78.56,
        altitude: 4200,
        speedMps: 0.5,
      ),
    );
    expect(result.level, RiskLevel.danger);
    expect(result.score, lessThan(50));
  });

  testWidgets('Prueba Normal 3: renderiza pantalla principal y navega entre pestañas',
      (WidgetTester tester) async {
    final controller = HikeController(
      weatherService: FakeWeatherService(),
      sensorService: FakeSensorService(),
      storageService: FakeStorageService(),
    );

    await tester.pumpWidget(SmartHikeApp(controller: controller));
    await tester.pumpAndSettle();

    expect(find.text('RUTA ÓPTIMA'), findsOneWidget);
    await tester.tap(find.text('Monitor'));
    await tester.pumpAndSettle();
    expect(find.text('Podómetro y Brújula en Ruta'), findsOneWidget);
  });

  testWidgets('Prueba de Error 1: gestiona permiso de ubicación denegado',
      (WidgetTester tester) async {
    final controller = HikeController(
      weatherService: FakeWeatherService(),
      sensorService: FakeSensorService(denyPermission: true),
      storageService: FakeStorageService(),
    );

    await tester.pumpWidget(SmartHikeApp(controller: controller));
    await tester.pumpAndSettle();

    expect(find.text('Permiso de ubicación denegado por el usuario.'), findsOneWidget);
    expect(find.text('Reintentar GPS'), findsOneWidget);
  });

  testWidgets('Prueba de Error 2: gestiona caída de red en la API meteorológica',
      (WidgetTester tester) async {
    final controller = HikeController(
      weatherService: FakeWeatherService(shouldFail: true),
      sensorService: FakeSensorService(),
      storageService: FakeStorageService(),
    );

    await tester.pumpWidget(SmartHikeApp(controller: controller));
    await tester.pumpAndSettle();

    expect(find.text('Sin conexión a la API de clima'), findsOneWidget);
  });
}