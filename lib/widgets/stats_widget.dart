import 'package:flutter/material.dart';
import 'package:cute_cat_app/providers/cat_provider.dart';
import 'package:provider/provider.dart';

class StatsWidget extends StatelessWidget {
  const StatsWidget({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Consumer<CatProvider>(
      builder: (context, catProvider, child) {
        return Card(
          elevation: 8,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          child: Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(20),
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  Colors.white,
                  Colors.pink.shade50,
                ],
              ),
            ),
            padding: const EdgeInsets.all(20.0),
            child: Column(
              children: [
                const Text(
                  '📊 وضعیت گربه',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 25),
                StatRow(
                  label: '🍖 گرسنگی',
                  value: catProvider.hunger,
                  color: Colors.orange,
                  emoji: '😋',
                ),
                const SizedBox(height: 18),
                StatRow(
                  label: '⚡ انرژی',
                  value: catProvider.energy,
                  color: Colors.amber,
                  emoji: '🔋',
                ),
                const SizedBox(height: 18),
                StatRow(
                  label: '❤️ شادی',
                  value: catProvider.happiness,
                  color: Colors.red,
                  emoji: '😻',
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class StatRow extends StatelessWidget {
  final String label;
  final int value;
  final Color color;
  final String emoji;

  const StatRow({
    Key? key,
    required this.label,
    required this.value,
    required this.color,
    required this.emoji,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              label,
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
              ),
            ),
            Container(
              decoration: BoxDecoration(
                color: color.withOpacity(0.2),
                borderRadius: BorderRadius.circular(8),
              ),
              padding: const EdgeInsets.symmetric(
                horizontal: 12,
                vertical: 6,
              ),
              child: Text(
                '$value/100',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  color: color,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        ClipRRect(
          borderRadius: BorderRadius.circular(12),
          child: LinearProgressIndicator(
            value: value / 100,
            minHeight: 12,
            backgroundColor: Colors.grey.shade300,
            valueColor: AlwaysStoppedAnimation<Color>(color),
          ),
        ),
      ],
    );
  }
}
