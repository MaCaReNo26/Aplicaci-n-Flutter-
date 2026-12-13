import 'dart:async';
import 'package:flutter/foundation.dart';
import '../logic/safety_score_engine.dart';
import '../models/hike_models.dart';
import '../services/sensor_location_service.dart';
import '../services/storage_service.dart';
import '../services/weather_service.dart';

class HikeController extends ChangeNotifier {
  final WeatherService _weatherService;
  final SensorLocationService _sensorService;
  final StorageService _storageService;

  HikeController({
    WeatherService? weatherService,
    SensorLocationService? sensorService,
    StorageService? storageService,
  })  : _weatherService = weatherService ?? WeatherService(),
        _sensorService = sensorService ?? SensorLocationService(),
        _storageService = storageService ?? StorageService();

  bool isLoading = false;
  String? errorMessage;
  LocationSample? currentLocation;
  WeatherData? currentWeather;
  SafetyEvaluation? evaluation;
  List<HikeRecord> history = [];

  bool isTracking = false;
  int stepCount = 0;
  double currentMagnitude = 9.8;
  double headingDegrees = 0.0;
  bool sensorAvailable = true;
  DateTime _lastStepTime = DateTime.fromMillisecondsSinceEpoch(0);
  StreamSubscription<double>? _accelSubscription;
  StreamSubscription<double>? _compassSubscription;

  double get estimatedDistanceKm => (stepCount * 0.75) / 1000.0;

  int get estimatedCalories => (stepCount * 0.045).round();

  String get cardinalDirection {
    const directions = ['N', 'NE', 'E', 'SE', 'S', 'SO', 'O', 'NO'];
    final index = ((headingDegrees + 22.5) % 360) ~/ 45;
    return directions[index];
  }

  Future<void> initialize() async {
    history = await _storageService.loadRecords();
    await refreshEnvironment();
  }

  Future<void> refreshEnvironment() async {
    isLoading = true;
    errorMessage = null;
    notifyListeners();

    try {
      final location = await _sensorService.getCurrentLocation();
      final weather = await _weatherService.fetchCurrentWeather(
        latitude: location.latitude,
        longitude: location.longitude,
      );
      currentLocation = location;
      currentWeather = weather;
      evaluation = SafetyScoreEngine.evaluate(
        weather: weather,
        location: location,
        steps: stepCount,
      );
    } catch (e) {
      errorMessage = e.toString().replaceFirst('Exception: ', '');
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  Future<void> loadSimulatedScenario({
    required double latitude,
    required double longitude,
    required double altitude,
  }) async {
    isLoading = true;
    errorMessage = null;
    notifyListeners();

    try {
      final location = LocationSample(
        latitude: latitude,
        longitude: longitude,
        altitude: altitude,
        speedMps: 1.2,
      );
      final weather = await _weatherService.fetchCurrentWeather(
        latitude: latitude,
        longitude: longitude,
      );
      currentLocation = location;
      currentWeather = weather;
      evaluation = SafetyScoreEngine.evaluate(
        weather: weather,
        location: location,
        steps: stepCount,
      );
    } catch (e) {
      errorMessage = e.toString().replaceFirst('Exception: ', '');
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  void startTracking() {
    if (isTracking) return;
    isTracking = true;
    sensorAvailable = true;
    notifyListeners();

    _accelSubscription = _sensorService.accelerationMagnitudeStream().listen(
      (magnitude) {
        currentMagnitude = magnitude;
        final now = DateTime.now();
        if (magnitude > 12.2 && now.difference(_lastStepTime).inMilliseconds > 320) {
          stepCount++;
          _lastStepTime = now;
          if (currentWeather != null && currentLocation != null) {
            evaluation = SafetyScoreEngine.evaluate(
              weather: currentWeather!,
              location: currentLocation!,
              steps: stepCount,
            );
          }
        }
        notifyListeners();
      },
      onError: (_) {
        sensorAvailable = false;
        isTracking = false;
        notifyListeners();
      },
    );

    _compassSubscription = _sensorService.compassHeadingStream().listen(
      (degrees) {
        headingDegrees = degrees;
        notifyListeners();
      },
      onError: (_) {},
    );
  }

  void stopTracking() {
    _accelSubscription?.cancel();
    _accelSubscription = null;
    _compassSubscription?.cancel();
    _compassSubscription = null;
    isTracking = false;
    notifyListeners();
  }

  void resetSteps() {
    stepCount = 0;
    if (currentWeather != null && currentLocation != null) {
      evaluation = SafetyScoreEngine.evaluate(
        weather: currentWeather!,
        location: currentLocation!,
        steps: stepCount,
      );
    }
    notifyListeners();
  }

  void addManualStep() {
    stepCount += 100;
    if (currentWeather != null && currentLocation != null) {
      evaluation = SafetyScoreEngine.evaluate(
        weather: currentWeather!,
        location: currentLocation!,
        steps: stepCount,
      );
    }
    notifyListeners();
  }

  Future<void> saveCurrentSession(String routeName) async {
    if (currentLocation == null || currentWeather == null || evaluation == null) {
      return;
    }
    final record = HikeRecord(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      routeName: routeName.trim().isEmpty ? 'Ruta sin nombre' : routeName.trim(),
      dateIso: DateTime.now().toIso8601String(),
      latitude: currentLocation!.latitude,
      longitude: currentLocation!.longitude,
      altitude: currentLocation!.altitude,
      temperature: currentWeather!.temperature,
      safetyScore: evaluation!.score,
      riskTitle: evaluation!.title,
      steps: stepCount,
    );
    await _storageService.saveRecord(record);
    history = await _storageService.loadRecords();
    notifyListeners();
  }

  Future<void> clearHistory() async {
    await _storageService.clearRecords();
    history = [];
    notifyListeners();
  }

  @override
  void dispose() {
    _accelSubscription?.cancel();
    _compassSubscription?.cancel();
    super.dispose();
  }
}