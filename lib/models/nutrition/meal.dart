import 'package:realdrift/models/nutrition/meal_item.dart';

class Meal {
  final String id;             // Field 1
  final String name;           // Field 2
  final String time;           // Field 3 (HH:MM Format)
  final List<MealItem> items;  // Domain aggregate (not a table column)

  const Meal({
    required this.id,
    required this.name,
    required this.time,
    this.items = const [],
  });

  Meal copyWith({List<MealItem>? mealItems}) {
    return Meal(
      id: id,
      name: name,
      time: time,
      items: mealItems ?? items,
    );
  }
}