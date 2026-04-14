import 'package:flutter/material.dart';
import 'package:mochioboy/src/theme.dart';
import 'ui/shell.dart';

class MochiApp extends StatelessWidget {
  const MochiApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Mochi Dashboard',
      debugShowCheckedModeBanner: false,
      theme: buildTheme(),
      home: const ShellPage(),
    );
  }
}