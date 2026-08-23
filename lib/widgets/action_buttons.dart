import 'package:flutter/material.dart';
import 'package:cute_cat_app/providers/cat_provider.dart';
import 'package:provider/provider.dart';

class ActionButtons extends StatelessWidget {
  const ActionButtons({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Consumer<CatProvider>(
      builder: (context, catProvider, child) {
        return Column(
          children: [
            GridView.count(
              crossAxisCount: 2,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              mainAxisSpacing: 12,
              crossAxisSpacing: 12,
              children: [
                ActionButton(
                  icon: '🍽️',
                  label: 'غذا دادن',
                  onPressed: () {
                    catProvider.feed();
                    _showMessage(context, 'غذا داده شد! 😸');
                  },
                ),
                ActionButton(
                  icon: '🎮',
                  label: 'بازی کردن',
                  onPressed: () {
                    catProvider.play();
                    _showMessage(context, 'خوب بازی کردید! 😻');
                  },
                ),
                ActionButton(
                  icon: '😴',
                  label: 'خواب دادن',
                  onPressed: () {
                    catProvider.sleep();
                    _showMessage(context, 'گربه خواب رفت 😪');
                  },
                ),
                ActionButton(
                  icon: '🧘',
                  label: 'نوازش کردن',
                  onPressed: () {
                    catProvider.pet();
                    _showMessage(context, 'گربه خوش‌حال شد! 💕');
                  },
                ),
              ],
            ),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: () {
                  catProvider.reset();
                  _showMessage(context, 'بازی ریست شد! 🔄');
                },
                icon: const Icon(Icons.refresh),
                label: const Text('ریست کردن'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.red.shade400,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 12),
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  void _showMessage(BuildContext context, String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        duration: const Duration(seconds: 1),
      ),
    );
  }
}

class ActionButton extends StatelessWidget {
  final String icon;
  final String label;
  final VoidCallback onPressed;

  const ActionButton({
    Key? key,
    required this.icon,
    required this.label,
    required this.onPressed,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onPressed,
      borderRadius: BorderRadius.circular(15),
      child: Container(
        decoration: BoxDecoration(
          color: Colors.pink.shade100,
          borderRadius: BorderRadius.circular(15),
          border: Border.all(
            color: Colors.pink.shade300,
            width: 2,
          ),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              icon,
              style: const TextStyle(fontSize: 40),
            ),
            const SizedBox(height: 8),
            Text(
              label,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
