import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class CatProvider extends ChangeNotifier {
  late SharedPreferences _prefs;
  bool _isInitialized = false;

  String _catName = 'وسکی';
  int _hunger = 50;
  int _energy = 80;
  int _happiness = 70;
  int _petCount = 0;

  // Getters
  String get catName => _catName;
  int get hunger => _hunger;
  int get energy => _energy;
  int get happiness => _happiness;
  int get petCount => _petCount;
  bool get isHappy => _happiness > 60;
  bool get isInitialized => _isInitialized;

  CatProvider() {
    _initialize();
  }

  Future<void> _initialize() async {
    _prefs = await SharedPreferences.getInstance();
    _loadData();
    _isInitialized = true;
    notifyListeners();
  }

  void _loadData() {
    _catName = _prefs.getString('catName') ?? 'وسکی';
    _hunger = _prefs.getInt('hunger') ?? 50;
    _energy = _prefs.getInt('energy') ?? 80;
    _happiness = _prefs.getInt('happiness') ?? 70;
    _petCount = _prefs.getInt('petCount') ?? 0;
  }

  Future<void> _saveData() async {
    await _prefs.setString('catName', _catName);
    await _prefs.setInt('hunger', _hunger);
    await _prefs.setInt('energy', _energy);
    await _prefs.setInt('happiness', _happiness);
    await _prefs.setInt('petCount', _petCount);
  }

  void feed() {
    if (energy < 20) return;
    _hunger = (_hunger - 30).clamp(0, 100);
    _energy = (_energy - 10).clamp(0, 100);
    _happiness = (_happiness + 5).clamp(0, 100);
    _saveData();
    notifyListeners();
  }

  void play() {
    if (energy < 30) return;
    _hunger = (_hunger + 20).clamp(0, 100);
    _energy = (_energy - 30).clamp(0, 100);
    _happiness = (_happiness + 30).clamp(0, 100);
    _saveData();
    notifyListeners();
  }

  void sleep() {
    _hunger = (_hunger + 10).clamp(0, 100);
    _energy = 100;
    _happiness = (_happiness + 10).clamp(0, 100);
    _saveData();
    notifyListeners();
  }

  void pet() {
    _happiness = (_happiness + 20).clamp(0, 100);
    _petCount++;
    _saveData();
    notifyListeners();
  }

  void reset() {
    _hunger = 50;
    _energy = 80;
    _happiness = 70;
    _petCount = 0;
    _catName = 'وسکی';
    _saveData();
    notifyListeners();
  }

  Future<void> setCatName(String name) async {
    _catName = name;
    await _saveData();
    notifyListeners();
  }
}
