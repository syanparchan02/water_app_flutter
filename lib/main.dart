import 'package:flutter/material.dart';
import 'package:water_app/screen/register_screen.dart';
// create this screen with phone input

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'OTP App',
      theme: ThemeData(primarySwatch: Colors.blue),
      home: RegisterScreen(), // start from register screen
    );
  }
}
