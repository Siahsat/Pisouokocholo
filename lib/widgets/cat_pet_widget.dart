import 'package:flutter/material.dart';
import 'package:cute_cat_app/providers/cat_provider.dart';
import 'package:provider/provider.dart';

class CatPetWidget extends StatefulWidget {
  const CatPetWidget({Key? key}) : super(key: key);

  @override
  State<CatPetWidget> createState() => _CatPetWidgetState();
}

class _CatPetWidgetState extends State<CatPetWidget>
    with SingleTickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<double> _scaleAnimation;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 500),
      vsync: this,
    );
    _scaleAnimation =
        Tween<double>(begin: 1.0, end: 1.2).animate(_animationController);
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<CatProvider>(
      builder: (context, catProvider, child) {
        return GestureDetector(
          onTap: () {
            _animationController.forward().then((_) {
              _animationController.reverse();
            });
            catProvider.feed();
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('😸 گربه خوب غذا خورد!'),
                duration: Duration(seconds: 1),
              ),
            );
          },
          child: ScaleTransition(
            scale: _scaleAnimation,
            child: Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    Colors.pink.shade100,
                    Colors.pink.shade50,
                  ],
                ),
                borderRadius: BorderRadius.circular(20),
                boxShadow: [
                  BoxShadow(
                    color: Colors.pink.withOpacity(0.3),
                    blurRadius: 15,
                    offset: const Offset(0, 8),
                  ),
                ],
              ),
              padding: const EdgeInsets.all(30),
              child: Column(
                children: [
                  Text(
                    '😺',
                    style: Theme.of(context).textTheme.displayLarge?.copyWith(
                          fontSize: 120,
                        ),
                  ),
                  const SizedBox(height: 20),
                  Text(
                    catProvider.catName,
                    style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                          fontWeight: FontWeight.bold,
                          fontSize: 28,
                        ),
                  ),
                  const SizedBox(height: 15),
                  Container(
                    decoration: BoxDecoration(
                      color: catProvider.isHappy
                          ? Colors.green.shade100
                          : Colors.yellow.shade100,
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(
                        color: catProvider.isHappy
                            ? Colors.green.shade300
                            : Colors.yellow.shade300,
                      ),
                    ),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 8,
                    ),
                    child: Text(
                      catProvider.isHappy ? '😻 خیلی خوشحال!' : '😸 معمولی',
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                            fontWeight: FontWeight.w600,
                          ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
