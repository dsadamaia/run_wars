import 'package:flutter/material.dart';
import 'screen/home_screen.dart';

void main() {
  runApp(const RunWarsApp());
}

class RunWarsApp extends StatelessWidget {
  const RunWarsApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'RunWars',
      home: const HomeScreen(),
    );
  }
}

