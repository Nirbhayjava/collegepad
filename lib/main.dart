import 'package:collegeproject/splash.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'firebaseNotificationservice.dart';
import 'firebase_options.dart';

import 'package:flutter/material.dart';

import 'notificationservice.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
   firebasenotification().init();
  NotificationService().initNotification();
  final sharedpref = await SharedPreferences.getInstance();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  runApp( MyApp(sharedpref: sharedpref,));
  
  
}

class MyApp extends StatelessWidget {
  final SharedPreferences sharedpref;
  const MyApp({super.key,required this.sharedpref});

 
  @override
  Widget build(BuildContext context) {
      return  MaterialApp(
        home:  Splash(sharedpref:sharedpref),
      );
    
  }
}