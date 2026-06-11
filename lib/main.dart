// lib/main.dart
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:realdrift/providers/nutrition_provider.dart';
import 'package:realdrift/widgets/nutrition/meal_list_section.dart';
import 'package:realdrift/widgets/nutrition/plan_list_screen.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(
    const ProviderScope(
      child: RealDriftAppEngine(),
    ),
  );
}

class RealDriftAppEngine extends StatelessWidget {
  const RealDriftAppEngine({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'RealDrift DEMO',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF0A5C9E),
          brightness: Brightness.dark,
        ),
      ),
      home: const PlanListScreen(),
      routes: {
        MealListSection.routeName : (context) => MealListSection(planId: '019eb1f9-abb8-7a86-ae0d-9259150b16d5')
      },
    );
  }
}
