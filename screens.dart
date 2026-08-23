import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'storage.dart';
import 'main.dart';

class FoodScreen extends StatefulWidget {
  final CatState state;
  const FoodScreen({super.key, required this.state});

  @override
  State<FoodScreen> createState() => _FoodScreenState();
}

class _FoodScreenState extends State<FoodScreen> {
  String _msg = '';

  final List<Map<String, dynamic>> _foods = const [
    {'emoji': '🍪', 'label': 'تشویقی +10', 'amount': 10.0, 'note': 'یه تشکر آروم کرد'},
    {'emoji': '🐟', 'label': 'ماهی +20', 'amount': 20.0, 'note': 'با ولع خورد!'},
    {'emoji': '🥛', 'label': 'شیر +15', 'amount': 15.0, 'note': 'خیلی خوشش اومد'},
    {'emoji': '🎂', 'label': 'کیک ویژه +30', 'amount': 30.0, 'note': 'عاشق این شد!'},
  ];

  void _feed(double amount, String note) {
    setState(() {
      widget.state.food = (widget.state.food + amount).clamp(0, 100);
      _msg = '$note (+${amount.toInt()} غذا)';
    });
    Storage.save(widget.state);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('به گربه غذا بده'), backgroundColor: kAmber),
      body: AnimatedBg(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              Card(
                color: Colors.white.withOpacity(0.9),
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Wrap(
                    spacing: 10,
                    runSpacing: 10,
                    alignment: WrapAlignment.center,
                    children: _foods.map((f) {
                      return _OptionTile(
                        emoji: f['emoji'] as String,
                        label: f['label'] as String,
                        onTap: () => _feed(f['amount'] as double, f['note'] as String),
                      );
                    }).toList(),
                  ),
                ),
              ),
              const SizedBox(height: 14),
              Text(_msg, style: const TextStyle(color: kDark)),
            ],
          ),
        ),
      ),
    );
  }
}

class _OptionTile extends StatelessWidget {
  final String emoji;
  final String label;
  final VoidCallback onTap;
  const _OptionTile({required this.emoji, required this.label, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        width: 84,
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          boxShadow: const [BoxShadow(color: Color(0x14000000), blurRadius: 4)],
        ),
        child: Column(
          children: [
            Text(emoji, style: const TextStyle(fontSize: 26)),
            const SizedBox(height: 4),
            Text(label, style: const TextStyle(fontSize: 11, color: kDark), textAlign: TextAlign.center),
          ],
        ),
      ),
    );
  }
}

class PlayScreen extends StatelessWidget {
  final CatState state;
  const PlayScreen({super.key, required this.state});

  static const List<Map<String, String>> _games = [
    {'emoji': '🎾', 'label': 'دنبال توپ'},
    {'emoji': '🐭', 'label': 'شکار موش'},
    {'emoji': '🧶', 'label': 'توپ نخی'},
    {'emoji': '🔴', 'label': 'نور لیزر'},
    {'emoji': '📦', 'label': 'قایم‌موشک تو جعبه'},
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('یه بازی انتخاب کن'), backgroundColor: kAmber),
      body: AnimatedBg(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: GridView.count(
            crossAxisCount: 2,
            shrinkWrap: true,
            crossAxisSpacing: 10,
            mainAxisSpacing: 10,
            childAspectRatio: 1.3,
            children: _games.map((g) {
              return _OptionTile(
                emoji: g['emoji']!,
                label: g['label']!,
                onTap: () {
                  Navigator.of(context).push(MaterialPageRoute(
                    builder: (_) => TapGameScreen(state: state, emoji: g['emoji']!, title: g['label']!),
                  ));
                },
              );
            }).toList(),
          ),
        ),
      ),
    );
  }
}

class TapGameScreen extends StatefulWidget {
  final CatState state;
  final String emoji;
  final String title;
  const TapGameScreen({super.key, required this.state, required this.emoji, required this.title});

  @override
  State<TapGameScreen> createState() => _TapGameScreenState();
}

class _TapGameScreenState extends State<TapGameScreen> {
  static const int _target = 5;
  int _score = 0;
  double _left = 0.4;
  double _top = 0.4;
  bool _done = false;
  final math.Random _rnd = math.Random();

  void _hit() {
    HapticFeedback.lightImpact();
    setState(() {
      _score++;
      if (_score >= _target) {
        _done = true;
        widget.state.play = (widget.state.play + 25).clamp(0, 100);
        Storage.save(widget.state);
      } else {
        _left = 0.1 + _rnd.nextDouble() * 0.7;
        _top = 0.1 + _rnd.nextDouble() * 0.7;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(widget.title), backgroundColor: kAmber),
      body: AnimatedBg(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              Expanded(
                child: Container(
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.55),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: _done
                      ? Center(
                          child: Text(
                            'آفرین! گربه خیلی خوشحال شد (+25 بازی)',
                            style: const TextStyle(color: kDark, fontSize: 16),
                            textAlign: TextAlign.center,
                          ),
                        )
                      : LayoutBuilder(builder: (context, constraints) {
                          return Stack(
                            children: [
                              Positioned(
                                left: constraints.maxWidth * _left,
                                top: constraints.maxHeight * _top,
                                child: GestureDetector(
                                  onTap: _hit,
                                  child: Text(widget.emoji, style: const TextStyle(fontSize: 34)),
                                ),
                              ),
                            ],
                          );
                        }),
                ),
              ),
              const SizedBox(height: 10),
              Text('$_score از $_target', style: const TextStyle(color: kDark)),
            ],
          ),
        ),
      ),
    );
  }
}

class CuddleScreen extends StatefulWidget {
  final CatState state;
  const CuddleScreen({super.key, required this.state});

  @override
  State<CuddleScreen> createState() => _CuddleScreenState();
}

class _CuddleScreenState extends State<CuddleScreen> {
  int _count = 0;
  static const int _target = 6;
  String _msg = 'چندبار رو گربه بزن تا بغلش کنی';

  void _pet() {
    HapticFeedback.lightImpact();
    setState(() {
      _count++;
      if (_count >= _target) {
        widget.state.cuddle = (widget.state.cuddle + 30).clamp(0, 100);
        widget.state.totalCuddles += 1;
        if (widget.state.totalCuddles == 1) {
          widget.state.addJournalEntry('اولین باری که گربه رو بغل کردی 🤗');
        }
        Storage.save(widget.state);
        _msg = 'گربه رو بغل کردی، خیلی راضیه 🤗 (+30 بغل)';
        _count = 0;
        HapticFeedback.heavyImpact();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('گربه رو بغل کن'), backgroundColor: kAmber),
      body: AnimatedBg(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              GestureDetector(
                onTap: _pet,
                child: const Text('🐱', style: TextStyle(fontSize: 90)),
              ),
              const SizedBox(height: 14),
              Text('$_count از $_target نوازش', style: const TextStyle(color: kDark)),
              const SizedBox(height: 10),
              Text(_msg, style: const TextStyle(color: kDark), textAlign: TextAlign.center),
            ],
          ),
        ),
      ),
    );
  }
}

class HelpScreen extends StatelessWidget {
  const HelpScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('راهنمای بازی'), backgroundColor: kAmber),
      body: AnimatedBg(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(color: Colors.white.withOpacity(0.9), borderRadius: BorderRadius.circular(14)),
            child: const Text(
              'این گربه سه تا نیاز داره: غذا، بازی و بغل. هر کدوم یه نوار دارن که به مرور خالی می‌شن.\n\n'
              '🍖 غذا: از بین چندتا خوراکی انتخاب کن و بهش بده.\n'
              '🎾 بازی: یکی از ۵ بازی رو انتخاب کن و باهاش بازی کن.\n'
              '🤗 بغل: چندبار رو گربه بزن تا نوازشش کنی و بغلش کنی.\n\n'
              'اگه یکی از نوارها خیلی خالی بمونه، گربه ناراحت می‌شه و دراز می‌کشه. اگه همه‌ی نوارها پر باشن، خوشحال می‌شه و گل میاره.\n\n'
              'نکات مخفی:\n'
              '🎀 روی پاپیون گربه بزن تا رنگش عوض بشه.\n'
              '😽 چندبار پشت‌سرهم رو شکمش بزن تا ماچت کنه.\n'
              '📳 گوشیت رو تکون بده، شاید یه تشویقی از آسمون بیاد!\n'
              '📖 از دفترچه‌ی خاطرات، لحظات خاص گربه رو مرور کن.',
              style: TextStyle(color: kDark, fontSize: 14, height: 1.9),
              textAlign: TextAlign.right,
            ),
          ),
        ),
      ),
    );
  }
}

class JournalScreen extends StatelessWidget {
  final CatState state;
  const JournalScreen({super.key, required this.state});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('دفترچه خاطرات گربه'), backgroundColor: kAmber),
      body: AnimatedBg(
        child: state.journal.isEmpty
            ? const Center(
                child: Text('هنوز خاطره‌ای ثبت نشده — باهاش بیشتر وقت بگذرون 🐾',
                    style: TextStyle(color: kDark)),
              )
            : ListView.separated(
                padding: const EdgeInsets.all(16),
                itemCount: state.journal.length,
                separatorBuilder: (_, __) => const SizedBox(height: 8),
                itemBuilder: (context, i) {
                  final j = state.journal[i];
                  return Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.9),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: Text(j.title, style: const TextStyle(color: kDark)),
                        ),
                        Text(
                          '${j.date.year}/${j.date.month.toString().padLeft(2, '0')}/${j.date.day.toString().padLeft(2, '0')}',
                          style: const TextStyle(color: Colors.grey, fontSize: 11),
                        ),
                      ],
                    ),
                  );
                },
              ),
      ),
    );
  }
}
