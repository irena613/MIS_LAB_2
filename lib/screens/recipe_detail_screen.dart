import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import '../models/meal.dart';
import '../constants/app_colors.dart';
import '../constants/app_strings.dart';
import '../services/favorites_service.dart';

class RecipeDetailScreen extends StatefulWidget {
  final Meal meal;

  const RecipeDetailScreen({
    super.key,
    required this.meal,
  });

  @override
  State<RecipeDetailScreen> createState() => _RecipeDetailScreenState();
}

class _RecipeDetailScreenState extends State<RecipeDetailScreen> {
  final FavoritesService _favoritesService = FavoritesService.instance;
  bool _isFavorite = false;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _checkFavoriteStatus();
  }

  Future<void> _checkFavoriteStatus() async {
    try {
      final isFav = await _favoritesService.isFavorite(widget.meal.idMeal);
      if (mounted) {
        setState(() {
          _isFavorite = isFav;
          _isLoading = false;
        });
      }
    } catch (e) {
      debugPrint(e.toString());
      if (mounted) {
        setState(() {
          _isFavorite = false;
          _isLoading = false;
        });
      }
    }
  }

  Future<void> _toggleFavorite() async {
    if (_isLoading) return;
    
    setState(() {
      _isLoading = true;
    });

    try {
      final wasFavorite = _isFavorite;
      if (_isFavorite) {
        await _favoritesService.removeFavorite(widget.meal.idMeal);
      } else {
        await _favoritesService.addFavorite(widget.meal);
      }
      
      if (mounted) {
        setState(() {
          _isFavorite = !_isFavorite;
          _isLoading = false;
        });
        
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(wasFavorite 
                ? 'Removed from favorites' 
                : 'Added to favorites'),
            duration: const Duration(seconds: 2),
          ),
        );
      }
    } catch (e) {
      debugPrint(e.toString());
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
        final errorString = e.toString().toLowerCase();
        if (!errorString.contains('no firebase app') && 
            !errorString.contains('firebase.initializeapp')) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Error: $e')),
          );
        }
      }
    }
  }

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
        title: Text(widget.meal.strMeal),
        actions: [
          IconButton(
            icon: _isLoading
                ? const SizedBox(
                    width: 24,
                    height: 24,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : Icon(
                    _isFavorite ? Icons.favorite : Icons.favorite_border,
                    color: _isFavorite ? Colors.red : null,
                  ),
            onPressed: _toggleFavorite,
            tooltip: _isFavorite ? 'Remove from favorites' : 'Add to favorites',
          ),
        ],
      ),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (widget.meal.strMealThumb != null)
              Image.network(
                widget.meal.strMealThumb!,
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
                    widget.meal.strMeal,
                    style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                          color: AppColors.darkPurple,
                        ),
                  ),
                  if (widget.meal.strCategory != null || widget.meal.strArea != null) ...[
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      children: [
                        if (widget.meal.strCategory != null)
                          Chip(
                            label: Text(widget.meal.strCategory!),
                            avatar: const Icon(Icons.category, size: 18, color: AppColors.darkPurple),
                          ),
                        if (widget.meal.strArea != null)
                          Chip(
                            label: Text(widget.meal.strArea!),
                            avatar: const Icon(Icons.location_on, size: 18, color: AppColors.darkPurple),
                          ),
                      ],
                    ),
                  ],
                  if (widget.meal.strYoutube != null && widget.meal.strYoutube!.isNotEmpty) ...[
                    const SizedBox(height: 16),
                    ElevatedButton.icon(
                      onPressed: () => _launchYouTube(widget.meal.strYoutube),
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
                  if (widget.meal.ingredients.isNotEmpty) ...[
                    const SizedBox(height: 24),
                    Text(
                      AppStrings.ingredientsTitle,
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                            fontWeight: FontWeight.bold,
                            color: AppColors.darkPurple,
                          ),
                    ),
                    const SizedBox(height: 8),
                    ...widget.meal.ingredients.entries.map((entry) {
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
                  if (widget.meal.strInstructions != null &&
                      widget.meal.strInstructions!.isNotEmpty) ...[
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
                      widget.meal.strInstructions!,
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

