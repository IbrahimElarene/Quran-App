import 'package:flutter/material.dart';

import 'features/home/view/home_screen.dart';
import 'features/quran/view/quran_screen.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  // This widget is the root of your application.
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Quran App',

      home: HomeScreen(onTabChange: (int tabIndex) {  },)
    );
  }
}


