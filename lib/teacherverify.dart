import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'teacherdashboard.dart';

class TeacherVerify extends StatefulWidget {
  final SharedPreferences sharedpref;
  const TeacherVerify({super.key,required this.sharedpref});

  @override
  State<TeacherVerify> createState() => _TeacherVerifyState();
}

class _TeacherVerifyState extends State<TeacherVerify> {
    bool isVerified = false;
  Timer? timer;
   String? response = "Email Sent to Your Email\nPlease Verify Your Email";
     Future<void> checkvarify() async {
    FirebaseAuth.instance.currentUser!.reload();
    isVerified = FirebaseAuth.instance.currentUser!.emailVerified;
    if (isVerified) {
      response = "verified";
      timer!.cancel();
     // fcmadd();
      // ignore: use_build_context_synchronously
      Navigator.of(context)
          .pushReplacement(MaterialPageRoute(builder: (_) =>  Teacherdashboared(sharedpref: widget.sharedpref,)));

    }
  }
 @override
  void initState() {
    timer = Timer.periodic(const Duration(seconds: 2), (_) {
      checkvarify();
    });
    
    super.initState();
  }

  @override
  void dispose() {
    timer!.cancel();
    super.dispose();
  }
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      home: Scaffold(
        body: Center(
          child:
          Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children : [

               const SizedBox(
  height: 400,
  width: 400,
  child: Image(
    image: AssetImage('assets/email.jpg'),
  ),
),
           Text(response!,style: const TextStyle(fontSize: 15,fontWeight:FontWeight.bold),),
            ]
          ),
        ),
      ),
    );
  }
}