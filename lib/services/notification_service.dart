import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import '../models/recipe.dart';

@pragma('vm:entry-point')
Future<void> _firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  print("Handling messagito: ${message.messageId}" );
}
class NotificationService {
  final FlutterLocalNotificationsPlugin _notifications =
  FlutterLocalNotificationsPlugin();

  Future<void> initialize() async {
    const android = AndroidInitializationSettings('@mipmap/ic_launcher');
    const settings = InitializationSettings(android: android);
    await _notifications.initialize(settings);
  }

  Future<void> showRecipeOfTheDay(String recipeId, String recipeName) async {
    const androidDetails = AndroidNotificationDetails(
      'daily_recipe',
      'Daily Recipe',
      channelDescription: 'Random recipe of the day',
      importance: Importance.high,
      priority: Priority.high,
    );

    await _notifications.show(
      0,
      'Today’s random recipe 🍽️',
      recipeName,
      const NotificationDetails(android: androidDetails),
      payload: recipeId,
    );
  }
}
