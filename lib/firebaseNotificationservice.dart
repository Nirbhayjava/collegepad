import 'package:firebase_messaging/firebase_messaging.dart';

// ignore: camel_case_types
class firebasenotification{

  // ignore: non_constant_identifier_names
  Future<void> BackgroundHandler(RemoteMessage message) async{
    print(message.notification!.body);
  }
Future<void>init() async{
  NotificationSettings settings = await FirebaseMessaging.instance.requestPermission();

  if(settings.authorizationStatus == AuthorizationStatus.authorized){

    FirebaseMessaging.onBackgroundMessage(BackgroundHandler);
  }
}


}