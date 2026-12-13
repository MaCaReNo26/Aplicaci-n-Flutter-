import 'package:flutter/material.dart';
import '../models/hike_models.dart';
import '../providers/hike_controller.dart';

class HomeScreen extends StatelessWidget {
  final HikeController controller;
  final VoidCallback onOpenTracker;

  const HomeScreen({
    super.key,
    required this.controller,
    required this.onOpenTracker,
  });

  Color _riskColor(RiskLevel level) {
    switch (level) {
      case RiskLevel.optimal:
        return const Color(0xFF1B7F4B);
      case RiskLevel.caution:
        return const Color(0xFFD97706);
      case RiskLevel.danger:
        return const Color(0xFFDC2626);
    }
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: controller,
      builder: (context, _) {
        if (controller.isLoading) {
          return const Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                CircularProgressIndicator(),
                SizedBox(height: 16),
                Text('Obteniendo GPS y clima de montaña...'),
              ],
            ),
          );
        }

        if (controller.errorMessage != null) {
          return Center(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.location_off, size: 56, color: Colors.redAccent),
                  const SizedBox(height: 12),
                  Text(
                    controller.errorMessage!,
                    textAlign: TextAlign.center,
                    style: const TextStyle(fontSize: 16),
                  ),
                  const SizedBox(height: 20),
                  FilledButton.icon(
                    onPressed: controller.refreshEnvironment,
                    icon: const Icon(Icons.refresh),
                    label: const Text('Reintentar GPS'),
                  ),
                  const SizedBox(height: 12),
                  OutlinedButton.icon(
                    onPressed: () => controller.loadSimulatedScenario(
                      latitude: -0.1761,
                      longitude: -78.4846,
                      altitude: 2850,
                    ),
                    icon: const Icon(Icons.explore),
                    label: const Text('Usar coordenadas Parque Metropolitano'),
                  ),
                ],
              ),
            ),
          );
        }

        final eval = controller.evaluation;
        final weather = controller.currentWeather;
        final loc = controller.currentLocation;

        if (eval == null || weather == null || loc == null) {
          return Center(
            child: FilledButton(
              onPressed: controller.refreshEnvironment,
              child: const Text('Analizar entorno actual'),
            ),
          );
        }

        final color = _riskColor(eval.level);

        return RefreshIndicator(
          onRefresh: controller.refreshEnvironment,
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: color, width: 1.5),
                ),
                child: Column(
                  children: [
                    Text(
                      eval.title,
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: color,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      '${eval.score} / 100',
                      style: TextStyle(
                        fontSize: 42,
                        fontWeight: FontWeight.w900,
                        color: color,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      eval.recommendation,
                      textAlign: TextAlign.center,
                      style: const TextStyle(fontSize: 14),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: _MetricTile(
                      icon: Icons.thermostat,
                      label: 'Temperatura',
                      value: '${weather.temperature.toStringAsFixed(1)} °C',
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _MetricTile(
                      icon: Icons.air,
                      label: 'Viento',
                      value: '${weather.windSpeed.toStringAsFixed(1)} km/h',
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    child: _MetricTile(
                      icon: Icons.water_drop,
                      label: 'Precipitación',
                      value: '${weather.precipitation.toStringAsFixed(1)} mm',
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _MetricTile(
                      icon: Icons.terrain,
                      label: 'Altitud GPS',
                      value: '${loc.altitude.toStringAsFixed(0)} m',
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Diagnóstico y Alertas',
                        style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                      ),
                      const SizedBox(height: 8),
                      ...eval.alerts.map(
                        (a) => Padding(
                          padding: const EdgeInsets.only(bottom: 6),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Icon(Icons.info_outline, size: 18, color: color),
                              const SizedBox(width: 8),
                              Expanded(child: Text(a)),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 12),
              Text(
                'Coordenadas: ${loc.latitude.toStringAsFixed(4)}, ${loc.longitude.toStringAsFixed(4)}',
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodySmall,
              ),
              const SizedBox(height: 14),
              FilledButton.icon(
                onPressed: onOpenTracker,
                icon: const Icon(Icons.directions_walk),
                label: const Text('Iniciar Monitor de Caminata'),
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                alignment: WrapAlignment.center,
                children: [
                  ActionChip(
                    label: const Text('Simular Rucu Pichincha'),
                    onPressed: () => controller.loadSimulatedScenario(
                      latitude: -0.1604,
                      longitude: -78.5673,
                      altitude: 4696,
                    ),
                  ),
                  ActionChip(
                    label: const Text('Actualizar GPS real'),
                    onPressed: controller.refreshEnvironment,
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }
}

class _MetricTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;

  const _MetricTile({
    required this.icon,
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          children: [
            Icon(icon, color: Theme.of(context).colorScheme.primary),
            const SizedBox(height: 6),
            Text(label, style: Theme.of(context).textTheme.bodySmall),
            const SizedBox(height: 2),
            Text(
              value,
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
          ],
        ),
      ),
    );
  }
}