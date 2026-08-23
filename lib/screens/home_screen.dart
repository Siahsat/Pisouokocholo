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
        title: const Text('🐱 Cute Cat App'),
        centerTitle: true,
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            const SizedBox(height: 20),
            // Cat Display
            const CatPetWidget(),
            const SizedBox(height: 30),
            // Stats
            const StatsWidget(),
            const SizedBox(height: 30),
            // Action Buttons
            const ActionButtons(),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }
}
