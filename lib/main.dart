import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:cute_cat_app/screens/home_screen.dart';
import 'package:cute_cat_app/providers/cat_provider.dart';

void main() {
  runApp(const CuteCatApp());
}

class CuteCatApp extends StatelessWidget {
  const CuteCatApp({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Cute Cat App',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.pink,
          brightness: Brightness.light,
        ),
        useMaterial3: true,
        fontFamily: 'Vazirmatn',
      ),
      home: ChangeNotifierProvider(
        create: (context) => CatProvider(),
        child: const HomeScreen(),
      ),
      debugShowCheckedModeBanner: false,
    );
  }
}
