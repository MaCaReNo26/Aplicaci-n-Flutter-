import 'package:flutter/material.dart';
import '../providers/hike_controller.dart';

class HistoryScreen extends StatelessWidget {
  final HikeController controller;

  const HistoryScreen({super.key, required this.controller});

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: controller,
      builder: (context, _) {
        final items = controller.history;
        if (items.isEmpty) {
          return const Center(
            child: Padding(
              padding: EdgeInsets.all(24),
              child: Text(
                'Aún no hay evaluaciones registradas. Guarda una ruta desde la pestaña Monitor.',
                textAlign: TextAlign.center,
              ),
            ),
          );
        }

        return Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Rutas guardadas (${items.length})',
                    style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                  ),
                  TextButton.icon(
                    onPressed: controller.clearHistory,
                    icon: const Icon(Icons.delete_outline),
                    label: const Text('Limpiar'),
                  ),
                ],
              ),
            ),
            Expanded(
              child: ListView.builder(
                padding: const EdgeInsets.all(12),
                itemCount: items.length,
                itemBuilder: (context, index) {
                  final r = items[index];
                  return Card(
                    child: ListTile(
                      leading: CircleAvatar(
                        child: Text('${r.safetyScore}'),
                      ),
                      title: Text(r.routeName),
                      subtitle: Text(
                        '${r.riskTitle} · ${r.temperature.toStringAsFixed(1)} °C · '
                        '${r.altitude.toStringAsFixed(0)} m · ${r.steps} pasos',
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        );
      },
    );
  }
}