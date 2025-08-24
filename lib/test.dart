import 'dart:convert';
import 'package:http/http.dart' as http;

class Fcm{

Future<void> sendFCMMessage(String fcmToken, String title, String body) async {
  const String serverKey = 'AAAAZdlAszw:APA91bFBAAqikeqPVbYx4TQ9tQpCj9jEOLUC7McGDO61A6ZRZoi9ir-0daQyijr7tWWQZAob-BfkmPDOI-9rcNxvlvaT6LqI97Zt8I7AMyQRxYEcYG8wBvIW0aZHs9FEkDSFuF565y_c'; 
  const String fcmUrl = 'https://fcm.googleapis.com/fcm/send';

  final Map<String, dynamic> notification = {
    'title': title,
    'body': body,
  };

  final Map<String, dynamic> data = {
    'click_action': 'FLUTTER_NOTIFICATION_CLICK', // Replace with the desired action
  };

  final Map<String, dynamic> payload = {
    'notification': notification,
    'data': data,
    'to': fcmToken,
  };

  final headers = {
    'Content-Type': 'application/json',
    'Authorization': 'key=$serverKey',
  };

  try {
    final response = await http.post(
      Uri.parse(fcmUrl),
      headers: headers,
      body: json.encode(payload),
    );

    if (response.statusCode == 200) {
      print('FCM message sent successfully');
    } else {
      print('Failed to send FCM message: ${response.statusCode}');
    }
  } catch (e) {
    print('Error sending FCM message: $e');
  }
}
}