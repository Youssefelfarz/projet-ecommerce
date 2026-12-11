import 'package:flutter/material.dart';
import 'screen/home/HomePage.dart';
import 'theme/shop_theme.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Memories Shop',
      theme: ThemeData(
        useMaterial3: true,
        scaffoldBackgroundColor: cartBeige,
        colorScheme: ColorScheme.fromSeed(
          seedColor: cartAubergine,
        ),
        appBarTheme: const AppBarTheme(
          backgroundColor: cartBeige,
          foregroundColor: cartDarkPurple,
          elevation: 0,
        ),
      ),
      home: const HomePage(),
    );
  }
}