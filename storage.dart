import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';

class JournalEntry {
  final String title;
  final DateTime date;

  JournalEntry({required this.title, required this.date});

  Map<String, dynamic> toJson() => {
        'title': title,
        'date': date.toIso8601String(),
      };

  factory JournalEntry.fromJson(Map<String, dynamic> json) => JournalEntry(
        title: json['title'] as String,
        date: DateTime.parse(json['date'] as String),
      );
}

class CatState {
  bool answered;
  double food;
  double play;
  double cuddle;
  String? catName;
  DateTime lastUpdate;
  DateTime? lastOpenDay;
  int streakDays;
  List<String> unlockedAccessories;
  List<JournalEntry> journal;
  int totalCuddles;
  int totalKisses;

  /// Transient (not persisted) — used to show a one-time reward banner.
  String? pendingRewardMessage;

  CatState({
    this.answered = false,
    this.food = 85,
    this.play = 85,
    this.cuddle = 85,
    this.catName,
    DateTime? lastUpdate,
    this.lastOpenDay,
    this.streakDays = 0,
    List<String>? unlockedAccessories,
    List<JournalEntry>? journal,
    this.totalCuddles = 0,
    this.totalKisses = 0,
  })  : lastUpdate = lastUpdate ?? DateTime.now(),
        unlockedAccessories = unlockedAccessories ?? [],
        journal = journal ?? [];

  String get mood {
    if (food <= 15 || play <= 15 || cuddle <= 15) return 'sad';
    if (food >= 70 && play >= 70 && cuddle >= 70) return 'happy';
    return 'normal';
  }

  void addJournalEntry(String title) {
    // avoid duplicate identical titles
    if (journal.any((j) => j.title == title)) return;
    journal.insert(0, JournalEntry(title: title, date: DateTime.now()));
  }

  Map<String, dynamic> toJson() => {
        'answered': answered,
        'food': food,
        'play': play,
        'cuddle': cuddle,
        'catName': catName,
        'lastUpdate': lastUpdate.toIso8601String(),
        'lastOpenDay': lastOpenDay?.toIso8601String(),
        'streakDays': streakDays,
        'unlockedAccessories': unlockedAccessories,
        'journal': journal.map((j) => j.toJson()).toList(),
        'totalCuddles': totalCuddles,
        'totalKisses': totalKisses,
      };

  factory CatState.fromJson(Map<String, dynamic> json) => CatState(
        answered: json['answered'] as bool? ?? false,
        food: (json['food'] as num?)?.toDouble() ?? 85,
        play: (json['play'] as num?)?.toDouble() ?? 85,
        cuddle: (json['cuddle'] as num?)?.toDouble() ?? 85,
        catName: json['catName'] as String?,
        lastUpdate: json['lastUpdate'] != null
            ? DateTime.parse(json['lastUpdate'] as String)
            : DateTime.now(),
        lastOpenDay: json['lastOpenDay'] != null
            ? DateTime.parse(json['lastOpenDay'] as String)
            : null,
        streakDays: json['streakDays'] as int? ?? 0,
        unlockedAccessories:
            (json['unlockedAccessories'] as List?)?.cast<String>() ?? [],
        journal: (json['journal'] as List?)
                ?.map((e) => JournalEntry.fromJson(e as Map<String, dynamic>))
                .toList() ??
            [],
        totalCuddles: json['totalCuddles'] as int? ?? 0,
        totalKisses: json['totalKisses'] as int? ?? 0,
      );
}

class Storage {
  static const _key = 'cat_state_v1';

  static Future<CatState?> load() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_key);
    if (raw == null) return null;
    try {
      return CatState.fromJson(jsonDecode(raw) as Map<String, dynamic>);
    } catch (_) {
      return null;
    }
  }

  static Future<void> save(CatState state) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_key, jsonEncode(state.toJson()));
  }
}

/// Accessories that can be unlocked as a daily login reward.
const List<String> kAccessoryPool = [
  '🎩 کلاه شیک',
  '👓 عینک بامزه',
  '🧣 شال گردن',
  '🌟 یقه ستاره‌ای',
  '🎗️ روبان طلایی',
  '👑 تاج کوچولو',
  '🕶️ عینک آفتابی',
];
