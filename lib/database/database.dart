import 'dart:io';
import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart' as p;

part 'database.g.dart';

// -- Tables Definitions --

class IngredientTable extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get name => text().withLength(min: 1, max: 100)();
  IntColumn get energy => integer()();
}

class MealTable extends Table {
  TextColumn get id => text().withLength(min: 36, max: 36)();
  TextColumn get name => text().withLength(min: 1, max: 50)();
  TextColumn get time => text()();

  @override
  Set<Column> get primaryKey => {id};
}

class MealItemTable extends Table {
  TextColumn get id => text().withLength(min: 36, max: 36)();
  TextColumn get mealId => text().customConstraint('REFERENCES meal_table(id) ON DELETE CASCADE')();
  IntColumn get ingredientId => integer().customConstraint('REFERENCES ingredient_table(id) ON DELETE CASCADE')();
  RealColumn get amount => real()();

  @override
  Set<Column> get primaryKey => {id};
}

// -- Database Orchestration Engine --

@DriftDatabase(tables: [IngredientTable, MealTable, MealItemTable])
class RealDriftDatabase extends _$RealDriftDatabase {
  RealDriftDatabase() : super(_openLazyConnection());

  @override
  int get schemaVersion => 1;

  @override
  MigrationStrategy get migration => MigrationStrategy(
        beforeOpen: (details) async {
          // Enable foreign keys constraints in SQLite engine execution context
          await customStatement('PRAGMA foreign_keys = ON');
          
          // Seed minimalist baseline data if database is fresh
          final count = await select(ingredientTable).get();
          if (count.isEmpty) {
            await into(ingredientTable).insert(IngredientTableCompanion.insert(name: 'Oatmeal', energy: 389));
            await into(ingredientTable).insert(IngredientTableCompanion.insert(name: 'Chicken Breast', energy: 165));
            await into(ingredientTable).insert(IngredientTableCompanion.insert(name: 'White Rice', energy: 130));
          }
        },
      );
}

LazyDatabase _openLazyConnection() {
  return LazyDatabase(() async {
    final dbFolder = await getApplicationDocumentsDirectory();
    final file = File(p.join(dbFolder.path, 'realdrift_local_storage.sqlite'));
    return NativeDatabase.createInBackground(file);
  });
}