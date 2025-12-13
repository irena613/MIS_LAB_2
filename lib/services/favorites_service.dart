import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';
import '../models/meal.dart';

class FavoritesService {
  FavoritesService._();
  static final FavoritesService instance = FavoritesService._();
  factory FavoritesService() => instance;

  FirebaseFirestore? _firestore;
  final String _collectionName = 'favorites';
  final String _localStorageKey = 'favorites_local';

  bool get _isFirebaseAvailable {
    try {
      return Firebase.apps.isNotEmpty && _firestore != null;
    } catch (e) {
      return false;
    }
  }

  Future<void> _initialize() async {
    if (_firestore == null) {
      try {
        if (Firebase.apps.isNotEmpty) {
          try {
            _firestore = FirebaseFirestore.instance;
          } catch (e) {
            debugPrint(e.toString());
            _firestore = null;
          }
        } else {
          _firestore = null;
        }
      } catch (e) {
        debugPrint(e.toString());
        _firestore = null;
      }
    }
  }

  Future<void> addFavorite(Meal meal) async {
    await _initialize();
    
    if (_isFirebaseAvailable && _firestore != null) {
      try {
        await _firestore!.collection(_collectionName).doc(meal.idMeal).set({
          'idMeal': meal.idMeal,
          'strMeal': meal.strMeal,
          'strMealThumb': meal.strMealThumb,
          'strCategory': meal.strCategory,
          'strArea': meal.strArea,
          'strInstructions': meal.strInstructions,
          'strYoutube': meal.strYoutube,
          'ingredients': meal.ingredients,
          'addedAt': FieldValue.serverTimestamp(),
        });
        await _saveToLocalStorage(meal);
      } catch (e) {
        await _saveToLocalStorage(meal);
      }
    } else {
      await _saveToLocalStorage(meal);
    }
  }

  Future<void> _saveToLocalStorage(Meal meal) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final favorites = await getFavoritesList();
      favorites.add(meal);
      final jsonList = favorites.map((m) => _mealToJson(m)).toList();
      await prefs.setString(_localStorageKey, jsonEncode(jsonList));
    } catch (e) {
      throw Exception('Error saving favorite locally: $e');
    }
  }

  Map<String, dynamic> _mealToJson(Meal meal) {
    return {
      'idMeal': meal.idMeal,
      'strMeal': meal.strMeal,
      'strMealThumb': meal.strMealThumb,
      'strCategory': meal.strCategory,
      'strArea': meal.strArea,
      'strInstructions': meal.strInstructions,
      'strYoutube': meal.strYoutube,
      'ingredients': meal.ingredients,
    };
  }

  Meal _mealFromJson(Map<String, dynamic> json) {
    return Meal(
      idMeal: json['idMeal'] ?? '',
      strMeal: json['strMeal'] ?? '',
      strMealThumb: json['strMealThumb'],
      strCategory: json['strCategory'],
      strArea: json['strArea'],
      strInstructions: json['strInstructions'],
      strYoutube: json['strYoutube'],
      ingredients: Map<String, String?>.from(json['ingredients'] ?? {}),
    );
  }

  Future<void> removeFavorite(String mealId) async {
    await _initialize();
    
    if (_isFirebaseAvailable && _firestore != null) {
      try {
        await _firestore!.collection(_collectionName).doc(mealId).delete();
        await _removeFromLocalStorage(mealId);
      } catch (e) {
        await _removeFromLocalStorage(mealId);
      }
    } else {
      await _removeFromLocalStorage(mealId);
    }
  }

  Future<void> _removeFromLocalStorage(String mealId) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final favorites = await getFavoritesList();
      favorites.removeWhere((meal) => meal.idMeal == mealId);
      final jsonList = favorites.map((m) => _mealToJson(m)).toList();
      await prefs.setString(_localStorageKey, jsonEncode(jsonList));
    } catch (e) {
      throw Exception('Error removing favorite locally: $e');
    }
  }

  Future<bool> isFavorite(String mealId) async {
    await _initialize();
    
    if (_isFirebaseAvailable && _firestore != null) {
      try {
        final doc = await _firestore!.collection(_collectionName).doc(mealId).get();
        if (doc.exists) return true;
      } catch (e) {
        debugPrint(e.toString());
      }
    }
    
    try {
      final prefs = await SharedPreferences.getInstance();
      final jsonString = prefs.getString(_localStorageKey);
      if (jsonString != null) {
        final jsonList = jsonDecode(jsonString) as List;
        return jsonList.any((item) => (item as Map)['idMeal'] == mealId);
      }
    } catch (e) {
      debugPrint(e.toString());
    }
    
    return false;
  }

  Stream<List<Meal>> getFavorites() async* {
    await _initialize();
    
    if (_isFirebaseAvailable && _firestore != null) {
      try {
        yield* _firestore!
            .collection(_collectionName)
            .orderBy('addedAt', descending: true)
            .snapshots()
            .map((snapshot) {
          return snapshot.docs.map((doc) {
            final data = doc.data();
            return Meal(
              idMeal: data['idMeal'] ?? '',
              strMeal: data['strMeal'] ?? '',
              strMealThumb: data['strMealThumb'],
              strCategory: data['strCategory'],
              strArea: data['strArea'],
              strInstructions: data['strInstructions'],
              strYoutube: data['strYoutube'],
              ingredients: Map<String, String?>.from(data['ingredients'] ?? {}),
            );
          }).toList();
        });
        return;
      } catch (e) {
        debugPrint(e.toString());
      }
    }
    
    final favorites = await getFavoritesList();
    yield favorites;
  }

  Future<List<Meal>> getFavoritesList() async {
    await _initialize();
    
    if (_isFirebaseAvailable && _firestore != null) {
      try {
        final snapshot = await _firestore!
            .collection(_collectionName)
            .orderBy('addedAt', descending: true)
            .get();
        
        return snapshot.docs.map((doc) {
          final data = doc.data();
          return Meal(
            idMeal: data['idMeal'] ?? '',
            strMeal: data['strMeal'] ?? '',
            strMealThumb: data['strMealThumb'],
            strCategory: data['strCategory'],
            strArea: data['strArea'],
            strInstructions: data['strInstructions'],
            strYoutube: data['strYoutube'],
            ingredients: Map<String, String?>.from(data['ingredients'] ?? {}),
          );
          }).toList();
      } catch (e) {
        debugPrint(e.toString());
      }
    }
    
    try {
      final prefs = await SharedPreferences.getInstance();
      final jsonString = prefs.getString(_localStorageKey);
      if (jsonString != null) {
        final jsonList = jsonDecode(jsonString) as List;
        return jsonList.map((item) => _mealFromJson(item as Map<String, dynamic>)).toList();
      }
    } catch (e) {
      debugPrint(e.toString());
    }
    
    return [];
  }
}

