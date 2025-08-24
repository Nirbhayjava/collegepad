import 'dart:async';
import 'package:collegeproject/login.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
class Splash extends StatefulWidget {
  final SharedPreferences sharedpref;
  const Splash({super.key,required this.sharedpref});

  @override
  State<Splash> createState() => _SplashState();
}

class _SplashState extends State<Splash> {
@override
void initState(){
  super.initState();
  Timer(const Duration(seconds: 2), () { 

    Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => Loginform(sharedpref: widget.sharedpref,)));
  });
}


  @override
  Widget build(BuildContext context) {
    return  Scaffold(
      body:
      Center( child: 
      SizedBox(
        // color: const Color.fromARGB(255, 15, 67, 90),
        width: 280,
        child: const SizedBox(
          
                child: Image(image:AssetImage('assets/lg1.png')),
          
        ),
      ),
      ),
    );
  }
}