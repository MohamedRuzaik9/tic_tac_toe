// Student Name : Mohamed Ruzaik
// Student ID   : 10686380

import 'package:flutter/material.dart';
import 'package:tic_tac_toe/views/home_screen.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Tic Tac Toe',
      theme: ThemeData(
        primarySwatch: Colors.blue,
      ),
      home: HomeScreen (),
      debugShowCheckedModeBanner: false,
    );
  }
}

