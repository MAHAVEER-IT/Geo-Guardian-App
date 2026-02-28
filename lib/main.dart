import 'package:flutter/material.dart';
import 'screens/tourist_client_screen.dart';

/// Entry point of the Geo-Guardian Tourist Client app
void main() {
  runApp(const GeoGuardianApp());
}

/// Root widget of the application
class GeoGuardianApp extends StatelessWidget {
  const GeoGuardianApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Geo-Guardian Tourist',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(primarySwatch: Colors.blue, useMaterial3: true),
      home: const TouristClientScreen(),
    );
  }
}
