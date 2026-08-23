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
              mainAxisSpacing: 15,
              crossAxisSpacing: 15,
              children: [
                ActionButton(
                  icon: '🍽️',
                  label: 'غذا دادن',
                  onPressed: catProvider.energy >= 20
                      ? () {
                          catProvider.feed();
                          _showMessage(context, 'غذا داده شد! 😸');
                        }
                      : null,
                ),
                ActionButton(
                  icon: '🎮',
                  label: 'بازی کردن',
                  onPressed: catProvider.energy >= 30
                      ? () {
                          catProvider.play();
                          _showMessage(context, 'خوب بازی کردید! 😻');
                        }
                      : null,
                ),
                ActionButton(
                  icon: '😴',
                  label: 'خواب دادن',
                  onPressed: () {
                    catProvider.sleep();
                    _showMessage(context, 'گربه خوابید 😴');
                  },
                ),
                ActionButton(
                  icon: '🤚',
                  label: 'نوازش کردن',
                  onPressed: () {
                    catProvider.pet();
                    _showMessage(context, 'گربه خوشحال شد! 💕');
                  },
                ),
              ],
            ),
            const SizedBox(height: 20),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: () {
                  showDialog(
                    context: context,
                    builder: (context) => AlertDialog(
                      title: const Text('بازی رو ریست کنید؟'),
                      content: const Text(
                        'تمام داده‌ها حذف خواهند شد و بازی از نو شروع می‌شود.',
                      ),
                      actions: [
                        TextButton(
                          onPressed: () => Navigator.pop(context),
                          child: const Text('لغو'),
                        ),
                        ElevatedButton(
                          onPressed: () {
                            catProvider.reset();
                            Navigator.pop(context);
                            _showMessage(context, 'بازی ریست شد! 🔄');
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.red.shade400,
                          ),
                          child: const Text('ریست کردن'),
                        ),
                      ],
                    ),
                  );
                },
                icon: const Icon(Icons.refresh),
                label: const Text('ریست کردن'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.red.shade400,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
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
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(10),
        ),
      ),
    );
  }
}

class ActionButton extends StatelessWidget {
  final String icon;
  final String label;
  final VoidCallback? onPressed;

  const ActionButton({
    Key? key,
    required this.icon,
    required this.label,
    required this.onPressed,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final isDisabled = onPressed == null;
    return InkWell(
      onTap: onPressed,
      borderRadius: BorderRadius.circular(18),
      child: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: isDisabled
                ? [Colors.grey.shade300, Colors.grey.shade200]
                : [Colors.pink.shade100, Colors.pink.shade50],
          ),
          borderRadius: BorderRadius.circular(18),
          border: Border.all(
            color: isDisabled ? Colors.grey.shade400 : Colors.pink.shade300,
            width: 2,
          ),
          boxShadow: isDisabled
              ? []
              : [
                  BoxShadow(
                    color: Colors.pink.withOpacity(0.2),
                    blurRadius: 8,
                    offset: const Offset(0, 4),
                  ),
                ],
          color: isDisabled ? Colors.grey.shade100 : null,
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              icon,
              style: TextStyle(
                fontSize: 45,
                color: Colors.black.withOpacity(isDisabled ? 0.5 : 1.0),
              ),
            ),
            const SizedBox(height: 10),
            Text(
              label,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.bold,
                color: isDisabled ? Colors.grey.shade600 : Colors.black,
              ),
            ),
            if (isDisabled) ...[const SizedBox(height: 4)],
            if (isDisabled)
              Text(
                '⚠️ انرژی کم',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 10,
                  color: Colors.red.shade600,
                ),
              ),
          ],
        ),
      ),
    );
  }
}
