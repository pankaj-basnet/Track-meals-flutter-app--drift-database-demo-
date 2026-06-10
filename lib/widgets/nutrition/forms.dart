import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:realdrift/providers/nutrition_provider.dart';
import 'package:realdrift/widgets/nutrition/meal_component.dart';
import 'package:realdrift/widgets/nutrition/meal_form.dart';
import 'package:realdrift/widgets/nutrition/nutritional_plan_detail.dart';

/// Facade Entrypoint Interface reflecting wger functional layouts
Widget getIngredientLogForm() => const IngredientLogScreen();

class IngredientLogScreen extends ConsumerWidget {
  const IngredientLogScreen({super.key});

  void _showAddIngredientSheet(BuildContext context, WidgetRef ref, String mealId) async {
    final ingredients = await ref.read(nutritionOpsProvider).getAllIngredients();
    if (!context.mounted) return;

    showModalBottomSheet(
      context: context,
      builder: (ctx) => ListView.builder(
        itemCount: ingredients.length,
        itemBuilder: (c, idx) {
          final item = ingredients[idx];
          return ListTile(
            title: Text(item.name),
            subtitle: Text('${item.energy} calories per 100g'),
            trailing: const Icon(Icons.add_circle_outline),
            onTap: () async {
              await ref.read(nutritionOpsProvider).addIngredientToMeal(mealId, item.id, 150.0);
              if (ctx.mounted) Navigator.pop(ctx);
            },
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final streamAsync = ref.watch(mealsStreamProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('RealDrift Local Logging'),
        actions: const [Padding(padding: EdgeInsets.all(16), child: NutritionChipRow(kcal: 684))],
      ),
      body: streamAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (err, stack) => Center(child: Text('Local DB Error: $err')),
        data: (mealsList) => ListView.builder(
          padding: const EdgeInsets.all(12),
          itemCount: mealsList.length,
          itemBuilder: (context, index) {
            final mealObj = mealsList[index];
            return MealSummarySection(
              meal: mealObj,
              onAddIngredient: () => _showAddIngredientSheet(context, ref, mealObj.id),
            );
          },
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => showDialog(context: context, builder: (_) => const MealForm()),
        child: const Icon(Icons.add),
      ),
    );
  }
}