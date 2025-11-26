import 'package:flutter/material.dart';
import 'screens/categories_screen.dart';
import 'screens/meals_by_category_screen.dart';
import 'screens/recipe_detail_screen.dart';
import 'models/meal.dart';
import 'theme/app_theme.dart';
import 'constants/app_strings.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: AppStrings.appTitle,
      theme: AppTheme.lightTheme,
      debugShowCheckedModeBanner: false,
      initialRoute: '/',
      routes: {
        '/': (context) => const CategoriesScreen(),
        '/meals': (context) {
          final category = ModalRoute.of(context)!.settings.arguments as String;
          return MealsByCategoryScreen(category: category);
        },
        '/recipe': (context) {
          final meal = ModalRoute.of(context)!.settings.arguments as Meal;
          return RecipeDetailScreen(meal: meal);
        },
      },
    );
  }
}
