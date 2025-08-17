import 'package:flutter/material.dart';
import 'pages/metro_home.dart';

void main() {
  runApp(const MetroApp());
}

class MetroApp extends StatelessWidget {
  const MetroApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Metro',
      theme: ThemeData(useMaterial3: true, colorSchemeSeed: Colors.green),
      home: MetroHomePage(),
    );
  }
}
