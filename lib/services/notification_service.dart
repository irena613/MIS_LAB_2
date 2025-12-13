import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import '../firebase_options.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import '../constants/app_strings.dart';
import 'meal_api_service.dart';
import '../models/meal.dart';

@pragma('vm:entry-point')
Future<void> firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  try {
    await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  } catch (e) {
    debugPrint(e.toString());
  }
}

class NotificationService {
  NotificationService._();
  
  static final NotificationService instance = NotificationService._();
  
  factory NotificationService() => instance;

  final FlutterLocalNotificationsPlugin _localNotifications =
      FlutterLocalNotificationsPlugin();
  FirebaseMessaging? _firebaseMessaging;
  final MealApiService _apiService = MealApiService.instance;

  bool _isInitialized = false;
  GlobalKey<NavigatorState>? _navigatorKey;

  void setNavigatorKey(GlobalKey<NavigatorState> key) {
    _navigatorKey = key;
  }

  Future<void> initialize() async {
    if (_isInitialized) return;

    try {
      await _initializeLocalNotifications();
      await _initializeFirebaseMessaging();
      await _requestPermissions();
      await scheduleDailyNotification();
      scheduleNotificationAfterOneMinute();
      _isInitialized = true;
    } catch (e) {
      debugPrint(e.toString());
    }
  }

  Future<void> _requestPermissions() async {
    try {
      if (_firebaseMessaging != null) {
        await _firebaseMessaging!.requestPermission(
          alert: true,
          badge: true,
          sound: true,
          provisional: false,
        );
      }
      
      final androidImplementation = _localNotifications
          .resolvePlatformSpecificImplementation<
              AndroidFlutterLocalNotificationsPlugin>();
      if (androidImplementation != null) {
        await androidImplementation.requestNotificationsPermission();
      }
    } catch (e) {
      debugPrint(e.toString());
    }
  }

  Future<void> _initializeLocalNotifications() async {
    const AndroidInitializationSettings androidSettings =
        AndroidInitializationSettings('@mipmap/ic_launcher');
    const DarwinInitializationSettings iosSettings =
        DarwinInitializationSettings(
      requestAlertPermission: true,
      requestBadgePermission: true,
      requestSoundPermission: true,
    );
    const InitializationSettings initSettings = InitializationSettings(
      android: androidSettings,
      iOS: iosSettings,
    );

    await _localNotifications.initialize(
      initSettings,
      onDidReceiveNotificationResponse: _onNotificationTapped,
    );

    const AndroidNotificationChannel channel = AndroidNotificationChannel(
      'recipe_reminders',
      AppStrings.notificationChannelName,
      description: AppStrings.notificationChannelDescription,
      importance: Importance.high,
      playSound: true,
      enableVibration: true,
    );

    final androidImplementation = _localNotifications
        .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin>();
    if (androidImplementation != null) {
      await androidImplementation.createNotificationChannel(channel);
    }
  }

  Future<void> _initializeFirebaseMessaging() async {
    try {
      if (Firebase.apps.isEmpty) return;
      
      try {
        Firebase.app();
      } catch (e) {
        debugPrint(e.toString());
        return;
      }

      try {
        _firebaseMessaging = FirebaseMessaging.instance;
      } catch (e) {
        debugPrint(e.toString());
        return;
      }

      if (_firebaseMessaging == null) return;

      FirebaseMessaging.onBackgroundMessage(firebaseMessagingBackgroundHandler);
      FirebaseMessaging.onMessage.listen(_handleForegroundMessage);
      FirebaseMessaging.onMessageOpenedApp.listen(_handleNotificationTap);

      final initialMessage = await _firebaseMessaging!.getInitialMessage();
      if (initialMessage != null) {
        _handleNotificationTap(initialMessage);
      }
    } catch (e) {
      debugPrint(e.toString());
    }
  }

  void _handleForegroundMessage(RemoteMessage message) {
    final notification = message.notification;
    if (notification != null) {
      _showLocalNotification(
        notification.title ?? AppStrings.notificationTitle,
        notification.body ?? AppStrings.notificationBody,
      );
    }
  }

  void _handleNotificationTap(RemoteMessage message) async {
    final mealId = message.data['mealId'] ?? message.data['meal_id'];
    
    if (mealId != null) {
      try {
        final meal = await _apiService.getMealById(mealId.toString());
        _navigatorKey?.currentState?.pushNamed('/recipe', arguments: meal);
      } catch (e) {
        debugPrint(e.toString());
        _navigateToRandomRecipe();
      }
    } else {
      _navigateToRandomRecipe();
    }
  }

  void _onNotificationTapped(NotificationResponse response) async {
    if (response.payload == null || 
        response.payload!.isEmpty || 
        response.payload == 'random') {
      _navigateToRandomRecipe();
      return;
    }
    
    try {
      final meal = await _apiService.getMealById(response.payload!);
      _navigatorKey?.currentState?.pushNamed('/recipe', arguments: meal);
    } catch (e) {
      debugPrint(e.toString());
      _navigateToRandomRecipe();
    }
  }

  Future<void> _navigateToRandomRecipe() async {
    try {
      final randomMeal = await _apiService.getRandomMeal();
      _navigatorKey?.currentState?.pushNamed('/recipe', arguments: randomMeal);
    } catch (e) {
      debugPrint(e.toString());
    }
  }

  Future<void> _showLocalNotification(String title, String body, {String? payload}) async {
    const AndroidNotificationDetails androidDetails = AndroidNotificationDetails(
      'recipe_reminders',
      AppStrings.notificationChannelName,
      channelDescription: AppStrings.notificationChannelDescription,
      importance: Importance.high,
      priority: Priority.high,
      showWhen: true,
      enableVibration: true,
      playSound: true,
    );
    const DarwinNotificationDetails iosDetails = DarwinNotificationDetails(
      presentAlert: true,
      presentBadge: true,
      presentSound: true,
    );
    const NotificationDetails details = NotificationDetails(
      android: androidDetails,
      iOS: iosDetails,
    );

    await _localNotifications.show(
      DateTime.now().millisecondsSinceEpoch % 100000,
      title,
      body,
      details,
      payload: payload,
    );
  }

  Future<void> scheduleDailyNotification() async {
    try {
      await _localNotifications.cancelAll();

      const AndroidNotificationDetails androidDetails = AndroidNotificationDetails(
        'recipe_reminders',
        AppStrings.notificationChannelName,
        channelDescription: AppStrings.notificationChannelDescription,
        importance: Importance.high,
        priority: Priority.high,
        enableVibration: true,
        playSound: true,
      );
      const DarwinNotificationDetails iosDetails = DarwinNotificationDetails(
        presentAlert: true,
        presentBadge: true,
        presentSound: true,
      );
      const NotificationDetails details = NotificationDetails(
        android: androidDetails,
        iOS: iosDetails,
      );

      await _localNotifications.periodicallyShow(
        0,
        AppStrings.notificationTitle,
        AppStrings.notificationBody,
        RepeatInterval.daily,
        details,
        androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
        payload: 'random',
      );
    } catch (e) {
      debugPrint(e.toString());
    }
  }

  void scheduleNotificationAfterOneMinute() {
    Timer(const Duration(minutes: 1), () async {
      try {
        await sendRandomRecipeNotification();
      } catch (e) {
        debugPrint(e.toString());
        await _showLocalNotification(
          AppStrings.notificationTitle,
          AppStrings.notificationBody,
        );
      }
    });
  }

  Future<void> sendRandomRecipeNotification() async {
    try {
      final randomMeal = await _apiService.getRandomMeal();
      await _showLocalNotification(
        AppStrings.notificationTitle,
        'Check out ${randomMeal.strMeal}!',
        payload: randomMeal.idMeal,
      );
    } catch (e) {
      debugPrint(e.toString());
      await _showLocalNotification(
        AppStrings.notificationTitle,
        AppStrings.notificationBody,
      );
    }
  }
}
