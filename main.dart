import 'dart:async';
import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:sensors_plus/sensors_plus.dart';

import 'storage.dart';
import 'cat_painter.dart';
import 'home_screen.dart';

const Color kAmber = Color(0xFFFAC775);
const Color kCream = Color(0xFFFFF6EA);
const Color kPink = Color(0xFFF4A6C6);
const Color kPinkDark = Color(0xFFE8759E);
const Color kDark = Color(0xFF2C2C2A);
const Color kGreen = Color(0xFF639922);
const Color kOrange = Color(0xFFEF9F27);
const Color kRed = Color(0xFFE24B4A);

final List<List<String>> kQuestions = [
  ['میدونستی خیلی خوشگلی؟', 'آره', 'آره خب'],
  ['میدونستی خیلی گوگولی؟', 'آره', 'معلومه'],
  ['میدونستی خیلی برام مهمی؟', 'آره', 'آره میدونم'],
  ['میدونستی همیشه به فکرتم؟', 'آره', 'حدس میزدم'],
  ['میدونستی از دیدنت خوشحال میشم؟', 'آره', 'منم همینطور'],
  ['میدونستی خیلی دوست دارم؟', 'آره', 'آره جونم'],
];

void main() {
  runApp(const CatApp());
}

class CatApp extends StatelessWidget {
  const CatApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'یه چیزی برات دارم',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorSchemeSeed: kAmber,
        scaffoldBackgroundColor: kCream,
        textTheme: Theme.of(context).textTheme.apply(fontFamily: null),
      ),
      builder: (context, child) {
        return Directionality(textDirection: TextDirection.rtl, child: child!);
      },
      home: const RootDecider(),
    );
  }
}

/// Loads saved state on boot and decides whether to show the questions
/// or jump straight to the cat home screen.
class RootDecider extends StatefulWidget {
  const RootDecider({super.key});

  @override
  State<RootDecider> createState() => _RootDeciderState();
}

class _RootDeciderState extends State<RootDecider> {
  CatState? _state;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final saved = await Storage.load();
    if (saved != null && saved.answered) {
      final elapsedSec =
          DateTime.now().difference(saved.lastUpdate).inSeconds.clamp(0, 1 << 30);
      final decayAmt = elapsedSec / 6.0; // matches web: 1 point per 6s
      saved.food = (saved.food - decayAmt).clamp(0, 100);
      saved.play = (saved.play - decayAmt).clamp(0, 100);
      saved.cuddle = (saved.cuddle - decayAmt).clamp(0, 100);
      saved.lastUpdate = DateTime.now();
      _applyDailyReward(saved);
      await Storage.save(saved);
      setState(() {
        _state = saved;
        _loading = false;
      });
    } else {
      setState(() {
        _state = null;
        _loading = false;
      });
    }
  }

  void _applyDailyReward(CatState state) {
    final today = DateTime.now();
    final todayKey = DateTime(today.year, today.month, today.day);
    final lastKey = state.lastOpenDay == null
        ? null
        : DateTime(state.lastOpenDay!.year, state.lastOpenDay!.month,
            state.lastOpenDay!.day);
    if (lastKey == todayKey) return; // already opened today
    if (lastKey != null && todayKey.difference(lastKey).inDays == 1) {
      state.streakDays += 1;
    } else {
      state.streakDays = 1;
    }
    state.lastOpenDay = todayKey;
    if (state.streakDays == 7) {
      state.addJournalEntry('یک هفته‌ی پیاپی اومدی سراغ گربه 🎉');
    }
    final remaining =
        kAccessoryPool.where((a) => !state.unlockedAccessories.contains(a)).toList();
    if (remaining.isNotEmpty) {
      final gift = remaining[math.Random().nextInt(remaining.length)];
      state.unlockedAccessories.add(gift);
      state.pendingRewardMessage = 'هدیه‌ی امروزت: $gift 🎁';
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }
    if (_state != null) {
      return HomeScreen(initialState: _state!);
    }
    return QuestionsScreen(
      onFinished: (state) {
        _applyDailyReward(state);
        Navigator.of(context).pushReplacement(
          MaterialPageRoute(builder: (_) => HomeScreen(initialState: state)),
        );
      },
    );
  }
}

class AnimatedBg extends StatelessWidget {
  final Widget child;
  const AnimatedBg({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [kAmber, Color(0xFFF0997B), kCream],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: child,
    );
  }
}

class QuestionsScreen extends StatefulWidget {
  final void Function(CatState) onFinished;
  const QuestionsScreen({super.key, required this.onFinished});

  @override
  State<QuestionsScreen> createState() => _QuestionsScreenState();
}

class _QuestionsScreenState extends State<QuestionsScreen> {
  int _index = 0;

  void _next() {
    if (_index < kQuestions.length - 1) {
      setState(() => _index++);
    } else {
      final state = CatState(answered: true);
      widget.onFinished(state);
    }
  }

  @override
  Widget build(BuildContext context) {
    final q = kQuestions[_index];
    return Scaffold(
      body: AnimatedBg(
        child: SafeArea(
          child: Center(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.85),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Text(
                      q[0],
                      style: const TextStyle(fontSize: 19, fontWeight: FontWeight.w600, color: kDark),
                      textAlign: TextAlign.center,
                    ),
                  ),
                  const SizedBox(height: 22),
                  Wrap(
                    spacing: 12,
                    runSpacing: 12,
                    alignment: WrapAlignment.center,
                    children: [
                      _YesButton(label: q[1], onTap: _next),
                      _YesButton(label: q[2], onTap: _next),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _YesButton extends StatelessWidget {
  final String label;
  final VoidCallback onTap;
  const _YesButton({required this.label, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return ElevatedButton(
      onPressed: onTap,
      style: ElevatedButton.styleFrom(
        backgroundColor: Colors.white,
        foregroundColor: kDark,
        elevation: 3,
        padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 12),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ),
      child: Text(label, style: const TextStyle(fontSize: 14)),
    );
  }
}
