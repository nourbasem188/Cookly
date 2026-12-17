import 'package:flutter/material.dart';
import '../models/meal.dart';

/// Simple app-wide state: user name + favorite meals.
class AppState extends ChangeNotifier {
  AppState._();
  static final AppState instance = AppState._();

  String userName = '';
  final List<Meal> _favorites = [];

  List<Meal> get favorites => List.unmodifiable(_favorites);

  bool isFavorite(Meal meal) => _favorites.any((m) => m.id == meal.id);

  /// Returns true if the meal is now a favorite.
  bool toggleFavorite(Meal meal) {
    final exists = isFavorite(meal);
    if (exists) {
      _favorites.removeWhere((m) => m.id == meal.id);
    } else {
      _favorites.add(meal);
    }
    notifyListeners();
    return !exists;
  }
}
