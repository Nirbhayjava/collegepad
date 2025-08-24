import 'notificationservice.dart';
import 'package:flutter/material.dart';

class MyWidget extends StatefulWidget {
  const MyWidget({super.key});

  @override
  State<MyWidget> createState() => _MyWidgetState();
}

class _MyWidgetState extends State<MyWidget> {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      home: Scaffold(
          body: Center(
        child: ElevatedButton.icon(
            onPressed: () {
              NotificationService()
                  .showNotification(title: "KIDDAN FER", body: "AGYA NOTIFICATION");
            },
            icon: const Icon(Icons.notification_add),
            label: const Text("Show Notification")),
      )),
    );
  }
}
