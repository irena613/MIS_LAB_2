import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import '../models/meal.dart';
import '../constants/app_colors.dart';
import '../constants/app_strings.dart';

class RecipeDetailScreen extends StatelessWidget {
  final Meal meal;

  const RecipeDetailScreen({
    super.key,
    required this.meal,
  });

  Future<void> _launchYouTube(String? url) async {
    if (url == null || url.isEmpty) return;

    final uri = Uri.parse(url);
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    }
  }

  @override
  Widget build(BuildContext context) {

    return Scaffold(
      appBar: AppBar(
        title: Text(meal.strMeal),
      ),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (meal.strMealThumb != null)
              Image.network(
                meal.strMealThumb!,
                height: 250,
                fit: BoxFit.cover,
                    errorBuilder: (context, error, stackTrace) {
                      return Container(
                        height: 250,
                        color: AppColors.lightPurple,
                        child: const Icon(Icons.image_not_supported, size: 64, color: AppColors.darkPurple),
                      );
                    },
              ),
            Container(
              padding: const EdgeInsets.all(16.0),
              decoration: const BoxDecoration(
                color: Colors.white,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    meal.strMeal,
                    style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                          color: AppColors.darkPurple,
                        ),
                  ),
                  if (meal.strCategory != null || meal.strArea != null) ...[
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      children: [
                        if (meal.strCategory != null)
                          Chip(
                            label: Text(meal.strCategory!),
                            avatar: const Icon(Icons.category, size: 18, color: AppColors.darkPurple),
                          ),
                        if (meal.strArea != null)
                          Chip(
                            label: Text(meal.strArea!),
                            avatar: const Icon(Icons.location_on, size: 18, color: AppColors.darkPurple),
                          ),
                      ],
                    ),
                  ],
                  if (meal.strYoutube != null && meal.strYoutube!.isNotEmpty) ...[
                    const SizedBox(height: 16),
                    ElevatedButton.icon(
                      onPressed: () => _launchYouTube(meal.strYoutube),
                      icon: const Icon(Icons.play_circle_outline),
                      label: const Text(AppStrings.openYouTubeVideo),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.brightPurple,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 24,
                          vertical: 12,
                        ),
                      ),
                    ),
                  ],
                  if (meal.ingredients.isNotEmpty) ...[
                    const SizedBox(height: 24),
                    Text(
                      AppStrings.ingredientsTitle,
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                            fontWeight: FontWeight.bold,
                            color: AppColors.darkPurple,
                          ),
                    ),
                    const SizedBox(height: 8),
                    ...meal.ingredients.entries.map((entry) {
                      return Padding(
                        padding: const EdgeInsets.symmetric(vertical: 4.0),
                        child: Row(
                          children: [
                            Icon(Icons.check_circle_outline,
                                size: 20, color: AppColors.brightPurple),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                '${entry.key}${entry.value != null && entry.value!.isNotEmpty ? ' - ${entry.value}' : ''}',
                                style: const TextStyle(
                                  fontSize: 16,
                                  color: AppColors.darkPurple,
                                ),
                              ),
                            ),
                          ],
                        ),
                      );
                    }),
                  ],
                  if (meal.strInstructions != null &&
                      meal.strInstructions!.isNotEmpty) ...[
                    const SizedBox(height: 24),
                    Text(
                      AppStrings.instructionsTitle,
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                            fontWeight: FontWeight.bold,
                            color: AppColors.darkPurple,
                          ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      meal.strInstructions!,
                      style: TextStyle(
                        fontSize: 16,
                        height: 1.5,
                        color: AppColors.darkPurple.withOpacity(0.8),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

