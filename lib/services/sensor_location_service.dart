import 'dart:async';
import 'dart:math';
import 'package:geolocator/geolocator.dart';
import 'package:sensors_plus/sensors_plus.dart';
import '../models/hike_models.dart';

class SensorLocationService {
  Future<LocationSample> getCurrentLocation() async {
    final serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      throw Exception('El GPS del dispositivo está desactivado.');
    }

    LocationPermission permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) {
        throw Exception('Permiso de ubicación denegado por el usuario.');
      }
    }

    if (permission == LocationPermission.deniedForever) {
      throw Exception('Permiso de ubicación denegado permanentemente. Habilítalo en Ajustes.');
    }

    final position = await Geolocator.getCurrentPosition(
      locationSettings: const LocationSettings(
        accuracy: LocationAccuracy.high,
        timeLimit: Duration(seconds: 12),
      ),
    );

    return LocationSample(
      latitude: position.latitude,
      longitude: position.longitude,
      altitude: position.altitude,
      speedMps: position.speed < 0 ? 0 : position.speed,
    );
  }

  Stream<double> accelerationMagnitudeStream() {
    return accelerometerEventStream().map((event) {
      return sqrt(event.x * event.x + event.y * event.y + event.z * event.z);
    });
  }

  Stream<double> compassHeadingStream() {
    return magnetometerEventStream().map((event) {
      final angleRad = atan2(event.y, event.x);
      double degrees = angleRad * (180 / pi);
      if (degrees < 0) {
        degrees += 360;
      }
      return degrees;
    });
  }
}