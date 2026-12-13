import 'package:flutter/material.dart';
import 'providers/hike_controller.dart';
import 'screens/history_screen.dart';
import 'screens/home_screen.dart';
import 'screens/tracker_screen.dart';

void main() {
  runApp(const SmartHikeApp());
}

class SmartHikeApp extends StatefulWidget {
  final HikeController? controller;

  const SmartHikeApp({super.key, this.controller});

  @override
  State<SmartHikeApp> createState() => _SmartHikeAppState();
}

class _SmartHikeAppState extends State<SmartHikeApp> {
  late final HikeController _controller;
  int _selectedIndex = 0;

  @override
  void initState() {
    super.initState();
    _controller = widget.controller ?? HikeController();
    _controller.initialize();
  }

  @override
  void dispose() {
    if (widget.controller == null) {
      _controller.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final pages = [
      HomeScreen(
        controller: _controller,
        onOpenTracker: () => setState(() => _selectedIndex = 1),
      ),
      TrackerScreen(controller: _controller),
      HistoryScreen(controller: _controller),
    ];

    return MaterialApp(
      title: 'Smart Hike Quito',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF1B7F4B)),
        useMaterial3: true,
      ),
      home: Scaffold(
        appBar: AppBar(
          title: const Text('Smart Hike · Seguridad en Ruta'),
        ),
        body: pages[_selectedIndex],
        bottomNavigationBar: NavigationBar(
          selectedIndex: _selectedIndex,
          onDestinationSelected: (index) => setState(() => _selectedIndex = index),
          destinations: const [
            NavigationDestination(icon: Icon(Icons.shield), label: 'Seguridad'),
            NavigationDestination(icon: Icon(Icons.directions_walk), label: 'Monitor'),
            NavigationDestination(icon: Icon(Icons.history), label: 'Bitácora'),
          ],
        ),
      ),
    );
  }
}