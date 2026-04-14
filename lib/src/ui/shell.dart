import 'package:flutter/material.dart';
import 'home_page.dart';
import 'map_page.dart';
import 'sensors_page.dart';

class ShellPage extends StatefulWidget {
  const ShellPage({super.key});

  @override
  State<ShellPage> createState() => _ShellPageState();
}

class _ShellPageState extends State<ShellPage> {
  int index = 0;

  @override
  Widget build(BuildContext context) {
    final pages = [
      HomePage(onGoSensors: () => setState(() => index = 1)),
      SensorsPage(onBackToHome: () => setState(() => index = 0)),
      const MapPage(),
    ];

    return Scaffold(
      body: pages[index],
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: index,
        onTap: (i) => setState(() => index = i),
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.home_rounded), label: 'HOME'),
          BottomNavigationBarItem(
              icon: Icon(Icons.monitor_heart_outlined), label: 'SENSORS'),
          BottomNavigationBarItem(
              icon: Icon(Icons.map_outlined), label: 'MAP'),
        ],
      ),
    );
  }
}