import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:drift/drift.dart';
import 'package:realdrift/database/database.dart';
import 'package:realdrift/models/nutrition/meal.dart' as domain;
import 'package:realdrift/models/nutrition/meal_item.dart' as domain;
import 'package:uuid/uuid.dart';

const _uuid = Uuid();

// Provider exposing the single database instance
final databaseProvider = Provider<RealDriftDatabase>((ref) {
  final db = RealDriftDatabase();
  ref.onDispose(() => db.close());
  return db;
});

// Stream provider capturing state changes across tables mapped into reactive objects
final mealsStreamProvider = StreamProvider.autoDispose<List<domain.Meal>>((ref) {
  final db = ref.watch(databaseProvider);
  
  return db.select(db.mealTable).watch().asyncMap((mealRows) async {
    final list = <domain.Meal>[];
    for (final row in mealRows) {
      final itemRows = await (db.select(db.mealItemTable)..where((t) => t.mealId.equals(row.id))).get();
      final domainItems = itemRows.map((r) => domain.MealItem(
        id: r.id, 
        mealId: r.mealId, 
        ingredientId: r.ingredientId, 
        amount: r.amount
      )).toList();
      
      list.add(domain.Meal(id: row.id, name: row.name, time: row.time, items: domainItems));
    }
    return list;
  });
});

// Simple repository state operator notifier handles UI transaction writes
final nutritionOpsProvider = Provider((ref) {
  final db = ref.watch(databaseProvider);
  return NutritionOps(db);
});

class NutritionOps {
  final RealDriftDatabase _db;
  NutritionOps(this._db);

  Future<List<IngredientTableData>> getAllIngredients() => _db.select(_db.ingredientTable).get();

  Future<void> createMeal(String name, String time) async {
    await _db.into(_db.mealTable).insert(
          MealTableCompanion.insert(id: _uuid.v7(), name: name, time: time),
        );
  }

  Future<void> addIngredientToMeal(String mealId, int ingredientId, double amount) async {
    await _db.into(_db.mealItemTable).insert(
          MealItemTableCompanion.insert(
            id: _uuid.v7(), 
            mealId: mealId, 
            ingredientId: ingredientId, 
            amount: amount
          ),
        );
  }

  Future<void> deleteMeal(String id) async {
    await (_db.delete(_db.mealTable)..where((t) => t.id.equals(id))).go();
  }
}