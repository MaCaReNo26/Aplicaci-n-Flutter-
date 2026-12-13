import 'package:flutter/material.dart';
import '../providers/hike_controller.dart';

class TrackerScreen extends StatefulWidget {
  final HikeController controller;

  const TrackerScreen({super.key, required this.controller});

  @override
  State<TrackerScreen> createState() => _TrackerScreenState();
}

class _TrackerScreenState extends State<TrackerScreen> {
  final TextEditingController _routeController = TextEditingController();

  @override
  void dispose() {
    _routeController.dispose();
    super.dispose();
  }

  Future<void> _saveDialog() async {
    final messenger = ScaffoldMessenger.of(context);
    await showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Guardar evaluación de ruta'),
        content: TextField(
          controller: _routeController,
          decoration: const InputDecoration(
            labelText: 'Nombre del sendero',
            hintText: 'Ej. Sendero Chaquiñán',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: () async {
              await widget.controller.saveCurrentSession(_routeController.text);
              _routeController.clear();
              if (ctx.mounted) {
                Navigator.pop(ctx);
              }
              if (mounted) {
                messenger.showSnackBar(
                  const SnackBar(content: Text('Evaluación guardada en historial')),
                );
              }
            },
            child: const Text('Guardar'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: widget.controller,
      builder: (context, _) {
        final c = widget.controller;
        return ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Card(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  children: [
                    const Text(
                      'Podómetro y Brújula en Ruta',
                      style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      '${c.stepCount}',
                      style: const TextStyle(
                        fontSize: 52,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                    const Text('pasos detectados'),
                    const SizedBox(height: 14),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: [
                        Column(
                          children: [
                            Text(
                              '${c.estimatedDistanceKm.toStringAsFixed(2)} km',
                              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                            ),
                            Text('Distancia', style: Theme.of(context).textTheme.bodySmall),
                          ],
                        ),
                        Column(
                          children: [
                            Text(
                              '${c.estimatedCalories} kcal',
                              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                            ),
                            Text('Energía', style: Theme.of(context).textTheme.bodySmall),
                          ],
                        ),
                        Column(
                          children: [
                            Text(
                              '${c.headingDegrees.toStringAsFixed(0)}° ${c.cardinalDirection}',
                              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                            ),
                            Text('Rumbo', style: Theme.of(context).textTheme.bodySmall),
                          ],
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Text(
                      'Aceleración neta: ${c.currentMagnitude.toStringAsFixed(2)} m/s²',
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                    if (!c.sensorAvailable)
                      const Padding(
                        padding: EdgeInsets.only(top: 8),
                        child: Text(
                          'Sensores de movimiento no disponibles en este dispositivo.',
                          style: TextStyle(color: Colors.red),
                        ),
                      ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: FilledButton.icon(
                    onPressed: c.isTracking ? c.stopTracking : c.startTracking,
                    icon: Icon(c.isTracking ? Icons.pause : Icons.play_arrow),
                    label: Text(c.isTracking ? 'Pausar Sensores' : 'Activar Sensores'),
                  ),
                ),
                const SizedBox(width: 10),
                OutlinedButton.icon(
                  onPressed: c.resetSteps,
                  icon: const Icon(Icons.restart_alt),
                  label: const Text('Reiniciar'),
                ),
              ],
            ),
            const SizedBox(height: 10),
            OutlinedButton.icon(
              onPressed: c.addManualStep,
              icon: const Icon(Icons.add),
              label: const Text('Simular +100 pasos (Prueba sin movimiento)'),
            ),
            const SizedBox(height: 20),
            FilledButton.tonalIcon(
              onPressed: c.evaluation == null ? null : _saveDialog,
              icon: const Icon(Icons.save),
              label: const Text('Registrar Ruta en Bitácora'),
            ),
          ],
        );
      },
    );
  }
}