import 'package:flutter/material.dart';
import 'package:formapp/pages/about.dart';
import 'package:formapp/pages/home.dart';
import 'package:formapp/pages/richForm.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  // This widget is the root of your application.
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      initialRoute: '/',
      routes: {
        '/': (context) => Home(),
        '/about': (context) => About(),
        '/form': (context) => RichForm(), //named routes
      },
    );
  }
}
