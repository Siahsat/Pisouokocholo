import 'dart:async';
import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:sensors_plus/sensors_plus.dart';

import 'storage.dart';
import 'cat_painter.dart';
import 'main.dart';
import 'screens.dart';

class HomeScreen extends StatefulWidget {
  final CatState initialState;
  const HomeScreen({super.key, required this.initialState});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> with TickerProviderStateMixin {
  late CatState state;
  late AnimationController _blinkCtrl;
  late AnimationController _tailCtrl;
  Timer? _decayTimer;
  Timer? _rareHeartTimer;
  StreamSubscription? _accelSub;
  DateTime? _lastShake;

  Color _bowColor = kPink;
  Color _bowDark = kPinkDark;
  int _bellyTaps = 0;
  Timer? _bellyTapResetTimer;

  bool _showRareHearts = false;
  bool _showGoldenHeart = false;
  bool _treatFalling = false;
  double _treatY = 0;
  String? _floatingBowMsg;

  final List<String> _bowMsgs = [
    'بهت میاد! 🎀',
    'چه رنگ قشنگی!',
    'این یکی محبوبمه',
    '😍',
    'رنگ به رنگ میشه',
    'ایول چه شیک',
  ];

  bool get isNight {
    final h = DateTime.now().hour;
    return h >= 0 && h < 6;
  }

  @override
  void initState() {
    super.initState();
    state = widget.initialState;

    _blinkCtrl = AnimationController(vsync: this, duration: const Duration(milliseconds: 180));
    _tailCtrl = AnimationController(vsync: this, duration: const Duration(milliseconds: 1800))
      ..repeat(reverse: true);

    _scheduleBlink();
    _decayTimer = Timer.periodic(const Duration(seconds: 6), (_) => _decay());
    _rareHeartTimer = Timer.periodic(const Duration(minutes: 2), (_) => _maybeRareHeartRain());

    _accelSub = accelerometerEventStream().listen(_onAccel);

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (state.pendingRewardMessage != null) {
        _showSnack(state.pendingRewardMessage!);
        state.pendingRewardMessage = null;
      }
      if (state.mood == 'happy') {
        state.addJournalEntry('اولین باری که گربه برات گل آورد 🌸');
        Storage.save(state);
      }
      _maybeNamePrompt();
    });
  }

  @override
  void dispose() {
    _blinkCtrl.dispose();
    _tailCtrl.dispose();
    _decayTimer?.cancel();
    _rareHeartTimer?.cancel();
    _bellyTapResetTimer?.cancel();
    _accelSub?.cancel();
    super.dispose();
  }

  void _scheduleBlink() {
    Future.delayed(Duration(milliseconds: 2500 + math.Random().nextInt(3000)), () async {
      if (!mounted) return;
      await _blinkCtrl.forward();
      await _blinkCtrl.reverse();
      _scheduleBlink();
    });
  }

  void _onAccel(AccelerometerEvent e) {
    final magnitude = math.sqrt(e.x * e.x + e.y * e.y + e.z * e.z);
    final now = DateTime.now();
    if (magnitude > 22 &&
        (_lastShake == null || now.difference(_lastShake!) > const Duration(seconds: 45))) {
      _lastShake = now;
      _dropTreat();
    }
  }

  void _dropTreat() {
    setState(() {
      _treatFalling = true;
      _treatY = 0;
    });
    Timer(const Duration(milliseconds: 700), () {
      if (!mounted) return;
      setState(() {
        _treatFalling = false;
        state.food = (state.food + 8).clamp(0, 100);
      });
      HapticFeedback.mediumImpact();
      _persistAndRefresh();
      _showSnack('یه تشویقی از آسمون افتاد! 🍬');
    });
  }

  void _decay() {
    setState(() {
      state.food = (state.food - 1).clamp(0, 100);
      state.play = (state.play - 1).clamp(0, 100);
      state.cuddle = (state.cuddle - 1).clamp(0, 100);
    });
    _persistAndRefresh();
  }

  void _persistAndRefresh() {
    state.lastUpdate = DateTime.now();
    Storage.save(state);
    if (state.mood == 'happy') {
      final isFirst = !state.journal.any((j) => j.title.contains('اولین باری'));
      if (isFirst) {
        state.addJournalEntry('اولین باری که گربه برات گل آورد 🌸');
        Storage.save(state);
      }
      if (math.Random().nextDouble() < 0.08) {
        _triggerGoldenHeart();
      }
    }
  }

  void _triggerGoldenHeart() {
    setState(() => _showGoldenHeart = true);
    Timer(const Duration(seconds: 2), () {
      if (mounted) setState(() => _showGoldenHeart = false);
    });
  }

  void _maybeRareHeartRain() {
    if (math.Random().nextDouble() < 0.05) {
      setState(() => _showRareHearts = true);
      Timer(const Duration(seconds: 3), () {
        if (mounted) setState(() => _showRareHearts = false);
      });
    }
  }

  Future<void> _maybeNamePrompt() async {
    if (state.catName != null) return;
    await Future.delayed(const Duration(milliseconds: 400));
    if (!mounted) return;
    final controller = TextEditingController();
    final name = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('اسمشو چی میخوای بذاری؟'),
        content: TextField(
          controller: controller,
          textAlign: TextAlign.center,
          decoration: const InputDecoration(hintText: 'مثلاً: پیشی'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, controller.text.trim()),
            child: const Text('ثبت اسم'),
          ),
        ],
      ),
    );
    if (name != null && name.isNotEmpty) {
      setState(() => state.catName = name);
      state.addJournalEntry('روزی که اسم گربه رو گذاشتی: $name 📛');
      await Storage.save(state);
    }
  }

  void _onBellyTap() {
    _bellyTaps++;
    HapticFeedback.selectionClick();
    _bellyTapResetTimer?.cancel();
    _bellyTapResetTimer = Timer(const Duration(milliseconds: 1500), () => _bellyTaps = 0);
    if (_bellyTaps >= 5) {
      _bellyTaps = 0;
      _runAndKiss();
    }
  }

  void _runAndKiss() {
    HapticFeedback.heavyImpact();
    setState(() {
      state.totalKisses += 1;
    });
    if (state.totalKisses == 1) {
      state.addJournalEntry('اولین ماچ گربه 😽');
    }
    Storage.save(state);
    _showSnack('😽 ماچ ماچ!');
  }

  void _onBowTap() {
    final hue = math.Random().nextInt(360).toDouble();
    setState(() {
      _bowColor = HSVColor.fromAHSV(1, hue, 0.55, 0.92).toColor();
      _bowDark = HSVColor.fromAHSV(1, hue, 0.65, 0.75).toColor();
      _floatingBowMsg = _bowMsgs[math.Random().nextInt(_bowMsgs.length)];
    });
    HapticFeedback.lightImpact();
    Timer(const Duration(milliseconds: 1200), () {
      if (mounted) setState(() => _floatingBowMsg = null);
    });
  }

  void _showSnack(String text) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(text, textAlign: TextAlign.center), duration: const Duration(seconds: 2)),
    );
  }

  Future<void> _openScreen(Widget screen) async {
    await Navigator.of(context).push(MaterialPageRoute(builder: (_) => screen));
    setState(() {});
    Storage.save(state);
  }

  Color _barColor(double v) {
    if (v < 30) return kRed;
    if (v < 60) return kOrange;
    return kGreen;
  }

  @override
  Widget build(BuildContext context) {
    final mood = state.mood;
    final message = mood == 'sad'
        ? 'گربه ناراحته... یکم بهش برس 🥺'
        : mood == 'happy'
            ? '${state.catName ?? "گربه"} خیلی خوشحاله و برات گل آورد 🌸'
            : '${state.catName ?? "گربه"} حالش خوبه 🐾';

    return Scaffold(
      body: AnimatedBg(
        child: SafeArea(
          child: Stack(
            children: [
              SingleChildScrollView(
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        IconButton(
                          icon: const Icon(Icons.menu_book, color: kDark),
                          onPressed: () => _openScreen(JournalScreen(state: state)),
                          tooltip: 'دفترچه خاطرات',
                        ),
                        Text(
                          state.catName != null ? 'گربه‌ی ${state.catName}' : 'گربه من',
                          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: kDark),
                        ),
                        IconButton(
                          icon: const Icon(Icons.help_outline, color: kDark),
                          onPressed: () => _openScreen(const HelpScreen()),
                          tooltip: 'راهنما',
                        ),
                      ],
                    ),
                    if (state.streakDays > 0)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 6),
                        child: Text('🔥 ${state.streakDays} روز پیاپی',
                            style: const TextStyle(fontSize: 12, color: kDark)),
                      ),
                    AspectRatio(
                      aspectRatio: 200 / 190,
                      child: Container(
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.35),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        clipBehavior: Clip.antiAlias,
                        child: LayoutBuilder(builder: (context, constraints) {
                          return Stack(
                            fit: StackFit.expand,
                            children: [
                              if (isNight)
                                Container(color: const Color(0xFF3355AA).withOpacity(0.12)),
                              AnimatedBuilder(
                                animation: Listenable.merge([_blinkCtrl, _tailCtrl]),
                                builder: (context, _) {
                                  final tail = (math.sin(_tailCtrl.value * math.pi) - 0.3) * 0.25;
                                  return CustomPaint(
                                    painter: CatPainter(
                                      mood: mood,
                                      blink: 1 - _blinkCtrl.value,
                                      tailAngle: tail,
                                      bowColor: _bowColor,
                                      bowDark: _bowDark,
                                    ),
                                  );
                                },
                              ),
                              if (mood != 'sad')
                                _tapZone(
                                  constraints: constraints,
                                  leftFrac: 0.37,
                                  topFrac: 0.58,
                                  sizeFrac: 0.26,
                                  onTap: _onBellyTap,
                                ),
                              if (mood != 'sad')
                                _tapZone(
                                  constraints: constraints,
                                  leftFrac: 0.42,
                                  topFrac: 0.535,
                                  sizeFrac: 0.16,
                                  onTap: _onBowTap,
                                ),
                              if (_treatFalling)
                                const Positioned(
                                  top: 10,
                                  left: 0,
                                  right: 0,
                                  child: Center(child: Text('🍬', style: TextStyle(fontSize: 28))),
                                ),
                              if (_showGoldenHeart)
                                const Positioned.fill(
                                  child: Center(
                                    child: Icon(Icons.favorite, color: Color(0xFFFFD700), size: 64),
                                  ),
                                ),
                              if (_showRareHearts) const _HeartRainOverlay(),
                            ],
                          );
                        }),
                      ),
                    ),
                    if (_floatingBowMsg != null)
                      Padding(
                        padding: const EdgeInsets.only(top: 6),
                        child: Text(_floatingBowMsg!,
                            style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: kDark)),
                      ),
                    const SizedBox(height: 10),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.78),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Text(message, style: const TextStyle(fontSize: 14, color: kDark)),
                    ),
                    const SizedBox(height: 14),
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.8),
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: Column(
                        children: [
                          _careRow('🍖', state.food, () => _openScreen(FoodScreen(state: state))),
                          const SizedBox(height: 8),
                          _careRow('🎾', state.play, () => _openScreen(PlayScreen(state: state))),
                          const SizedBox(height: 8),
                          _careRow('🤗', state.cuddle, () => _openScreen(CuddleScreen(state: state))),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _tapZone({
    required BoxConstraints constraints,
    required double leftFrac,
    required double topFrac,
    required double sizeFrac,
    required VoidCallback onTap,
  }) {
    final size = constraints.maxWidth * sizeFrac;
    return Positioned(
      left: constraints.maxWidth * leftFrac,
      top: constraints.maxHeight * topFrac,
      child: GestureDetector(
        onTap: onTap,
        child: Container(width: size, height: size, color: Colors.transparent),
      ),
    );
  }

  Widget _careRow(String icon, double value, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: Row(
          children: [
            Text(icon, style: const TextStyle(fontSize: 18)),
            const SizedBox(width: 8),
            Expanded(
              child: ClipRRect(
                borderRadius: BorderRadius.circular(6),
                child: LinearProgressIndicator(
                  value: value / 100,
                  minHeight: 8,
                  backgroundColor: const Color(0xFFEEE6D8),
                  valueColor: AlwaysStoppedAnimation(_barColor(value)),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _HeartRainOverlay extends StatelessWidget {
  const _HeartRainOverlay();

  @override
  Widget build(BuildContext context) {
    final rnd = math.Random();
    return IgnorePointer(
      child: Stack(
        children: List.generate(10, (i) {
          return Positioned(
            left: rnd.nextDouble() * 180,
            top: rnd.nextDouble() * 150,
            child: Text(
              rnd.nextBool() ? '💕' : '❤️',
              style: const TextStyle(fontSize: 18),
            ),
          );
        }),
      ),
    );
  }
}
