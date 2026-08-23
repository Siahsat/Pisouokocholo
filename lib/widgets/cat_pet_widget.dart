import 'package:flutter/material.dart';
import 'package:cute_cat_app/providers/cat_provider.dart';
import 'package:provider/provider.dart';

class CatPetWidget extends StatelessWidget {
  const CatPetWidget({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Consumer<CatProvider>(
      builder: (context, catProvider, child) {
        return GestureDetector(
          onTap: () {
            catProvider.feed();
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('😸 گربه خوب غذا خورد!'),
                duration: Duration(seconds: 1),
              ),
            );
          },
          child: Container(
            decoration: BoxDecoration(
              color: Colors.pink.shade50,
              borderRadius: BorderRadius.circular(20),
              boxShadow: [
                BoxShadow(
                  color: Colors.pink.withOpacity(0.2),
                  blurRadius: 10,
                  offset: const Offset(0, 5),
                ),
              ],
            ),
            padding: const EdgeInsets.all(20),
            child: Column(
              children: [
                Text(
                  '🐱',
                  style: Theme.of(context).textTheme.displayLarge,
                ),
                const SizedBox(height: 15),
                Text(
                  catProvider.catName,
                  style: Theme.of(context).textTheme.headlineSmall,
                ),
                const SizedBox(height: 10),
                Text(
                  catProvider.isHappy ? '😻 خیلی خوشحال!' : '😺 معمولی',
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
