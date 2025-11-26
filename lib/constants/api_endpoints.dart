class ApiEndpoints {
  ApiEndpoints._();

  static const String baseUrl = 'https://www.themealdb.com/api/json/v1/1';
  
  static String categories() => '$baseUrl/categories.php';
  static String mealsByCategory(String category) => '$baseUrl/filter.php?c=${Uri.encodeComponent(category)}';
  static String searchMeals(String query) => '$baseUrl/search.php?s=${Uri.encodeComponent(query)}';
  static String mealById(String id) => '$baseUrl/lookup.php?i=$id';
  static String randomMeal() => '$baseUrl/random.php';
}

