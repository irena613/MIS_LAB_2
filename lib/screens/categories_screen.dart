import 'package:flutter/material.dart';
import '../models/category.dart';
import '../services/meal_api_service.dart';
import '../services/notification_service.dart';
import '../widgets/category_card.dart';
import '../constants/app_colors.dart';
import '../constants/app_strings.dart';
import 'meals_by_category_screen.dart';
import 'recipe_detail_screen.dart';

class CategoriesScreen extends StatefulWidget {
  const CategoriesScreen({super.key});

  @override
  State<CategoriesScreen> createState() => _CategoriesScreenState();
}

class _CategoriesScreenState extends State<CategoriesScreen> {
  final MealApiService _apiService = MealApiService.instance;
  List<Category> _categories = [];
  List<Category> _filteredCategories = [];
  bool _isLoading = true;
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _loadCategories();
    _searchController.addListener(_filterCategories);
  }

  Future<void> _loadCategories() async {
    try {
      final categories = await _apiService.getCategories();
      if (mounted) {
        setState(() {
          _categories = categories;
          _filteredCategories = categories;
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
        
        String errorMessage = '${AppStrings.errorLoading} categories';
        String errorDetail = '';
        
        final errorString = e.toString().toLowerCase();
        if (errorString.contains('socketexception') || 
            errorString.contains('failed host lookup') ||
            errorString.contains('no address associated')) {
          errorMessage = 'Network connection problem';
          errorDetail = 'Please check your internet connection and try again.';
        } else if (errorString.contains('timeout')) {
          errorMessage = 'Request timeout';
          errorDetail = 'The server did not respond in time. Please try again.';
        } else {
          errorDetail = e.toString();
        }
        
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  errorMessage,
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
                if (errorDetail.isNotEmpty) ...[
                  const SizedBox(height: 4),
                  Text(
                    errorDetail,
                    style: const TextStyle(fontSize: 12),
                  ),
                ],
              ],
            ),
            backgroundColor: Colors.red,
            duration: const Duration(seconds: 8),
            action: SnackBarAction(
              label: AppStrings.tryAgain,
              textColor: Colors.white,
              onPressed: () {
                setState(() {
                  _isLoading = true;
                });
                _loadCategories();
              },
            ),
          ),
        );
      }
    }
  }

  void _filterCategories() {
    final query = _searchController.text.toLowerCase();
    setState(() {
      if (query.isEmpty) {
        _filteredCategories = _categories;
      } else {
        _filteredCategories = _categories.where((category) {
          return category.strCategory.toLowerCase().contains(query) ||
              category.strCategoryDescription.toLowerCase().contains(query);
        }).toList();
      }
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(AppStrings.categoriesTitle),
        actions: [
          IconButton(
            icon: const Icon(Icons.favorite),
            tooltip: AppStrings.favoritesTitle,
            onPressed: () {
              Navigator.pushNamed(context, '/favorites');
            },
          ),
          IconButton(
            icon: const Icon(Icons.shuffle),
            tooltip: AppStrings.randomRecipeTooltip,
            onPressed: () async {
              try {
                final randomMeal = await _apiService.getRandomMeal();
                if (mounted) {
                  Navigator.pushNamed(
                    context,
                    '/recipe',
                    arguments: randomMeal,
                  );
                }
              } catch (e) {
                  if (mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text('${AppStrings.error}: $e')),
                    );
                  }
              }
            },
          ),
        ],
      ),
      body: _isLoading
          ? const Center(
              child: CircularProgressIndicator(
                valueColor: AlwaysStoppedAnimation<Color>(AppColors.brightPurple),
              ),
            )
          : Column(
              children: [
                Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: TextField(
                    controller: _searchController,
                    decoration: InputDecoration(
                      hintText: AppStrings.searchCategoriesHint,
                      prefixIcon: const Icon(Icons.search, color: AppColors.brightPurple),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                  ),
                ),
                Expanded(
                  child: _filteredCategories.isEmpty
                      ? Center(
                          child: Text(
                            AppStrings.noCategoriesFound,
                            style: TextStyle(color: AppColors.darkPurple.withOpacity(0.7)),
                          ),
                        )
                      : GridView.builder(
                          padding: const EdgeInsets.all(16.0),
                          gridDelegate:
                              const SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: 2,
                            crossAxisSpacing: 16,
                            mainAxisSpacing: 16,
                            childAspectRatio: 0.82,
                          ),
                          itemCount: _filteredCategories.length,
                          itemBuilder: (context, index) {
                            final category = _filteredCategories[index];
                            return CategoryCard(
                              category: category,
                              onTap: () {
                                Navigator.pushNamed(
                                  context,
                                  '/meals',
                                  arguments: category.strCategory,
                                );
                              },
                            );
                          },
                        ),
                ),
              ],
            ),
    );
  }
}

