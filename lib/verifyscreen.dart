import 'dart:async';
// ignore: unused_import
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'studentdashboard.dart';

// ignore: must_be_immutable
class Verify extends StatefulWidget {
  String name;
  String phonenumber;
  // ignore: non_constant_identifier_names
  String ?Role;
  final SharedPreferences sharedpref;
  Verify({super.key, required this.sharedpref,required this.name,required this.phonenumber});

  @override
  State<Verify> createState() => _VerifyState();
}

class _VerifyState extends State<Verify> {
  bool isVerified = false;
  Timer? timer;
  String? response = "Email Sent to Your Email\nPlease Verify Your Email";

  Future<void> checkvarify() async {
    FirebaseAuth.instance.currentUser!.reload();
    isVerified = FirebaseAuth.instance.currentUser!.emailVerified;
    if (isVerified) {
      response = "verified";
      timer!.cancel();
      await FirebaseFirestore.instance.collection("Credentials").add({
"Role":"Student",        
"uid":FirebaseAuth.instance.currentUser!.uid,
"name":widget.name,
"email":FirebaseAuth.instance.currentUser!.email,
"phonenumber":int.parse(widget.phonenumber)   
      });
     // fcmadd();
      // ignore: use_build_context_synchronously
      Navigator.of(context)
          .pushReplacement(MaterialPageRoute(builder: (_) =>  Studentdashboard(sharedpref: widget.sharedpref,)));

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
//   Future<void>fcmadd() async{
//   await FirebaseFirestore.instance.collection("FCM").add({
//     "token":tokens.token
//   });
// }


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
