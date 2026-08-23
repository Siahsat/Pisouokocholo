import 'package:flutter/material.dart';
import 'package:cute_cat_app/widgets/cat_pet_widget.dart';
import 'package:cute_cat_app/widgets/stats_widget.dart';
import 'package:cute_cat_app/widgets/action_buttons.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({Key? key}) : super(key: key);

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          '🐱 اپ گربه کیوت',
          style: TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.bold,
          ),
        ),
        centerTitle: true,
        elevation: 0,
        backgroundColor: Colors.pink.shade400,
        foregroundColor: Colors.white,
      ),
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Colors.pink.shade50,
              Colors.orange.shade50,
            ],
          ),
        ),
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            children: [
              const SizedBox(height: 20),
              const CatPetWidget(),
              const SizedBox(height: 35),
              const StatsWidget(),
              const SizedBox(height: 35),
              const ActionButtons(),
              const SizedBox(height: 30),
            ],
          ),
        ),
      ),
    );
  }
}
