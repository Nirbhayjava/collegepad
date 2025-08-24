// ignore_for_file: body_might_complete_normally_nullable

import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import 'signin.dart';

class FirebaseAuthDemo extends StatefulWidget {
  const FirebaseAuthDemo({super.key});

  @override
  State<FirebaseAuthDemo> createState() => _FirebaseAuthDemoState();
}

class _FirebaseAuthDemoState extends State<FirebaseAuthDemo> {
  TextEditingController emailcontroller = TextEditingController();
  TextEditingController passwordController = TextEditingController();
  GlobalKey<FormState> formkey= GlobalKey<FormState>();
  Timer? timer;

  String response = "Response will shown here";
  String verification = "";
  bool isVerified = false;
  bool isEmailsend = false;

  void checkemailverification() {
    setState(() {
FirebaseAuth.instance.currentUser!.reload();
isVerified = FirebaseAuth.instance.currentUser!.emailVerified;
if(isVerified){
  const snackBar = SnackBar(
        content: Text('Signup successful!'),
        duration: Duration(seconds: 3), 
      );
      // ignore: use_build_context_synchronously
      ScaffoldMessenger.of(context).showSnackBar(snackBar);
  verification = "Verified";
  isEmailsend = false;
  timer!.cancel();
}
 });
  }
  Future<void> signup() async {
    try {

      setState(() {
        verification = "Email not Verified";
      });
      UserCredential usercredentials = await FirebaseAuth.instance
          .createUserWithEmailAndPassword(
              email: emailcontroller.text, password: passwordController.text);

  await  FirebaseAuth.instance.currentUser!.sendEmailVerification();
// ignore: unnecessary_null_comparison
if(usercredentials.user!.uid !=null){
setState(() {
  isEmailsend = true;
});
}

        setState(() {
           response = usercredentials.user!.uid;
         });
    } catch (error) {
      setState(() {
        response = error.toString();
      });
    }
  }

  Future<void> signin() async{
    UserCredential usercredentials = await FirebaseAuth.instance.signInWithEmailAndPassword(email: emailcontroller.text, password: passwordController.text);

    
     // ignore: unnecessary_null_comparison
     if(usercredentials.user!.uid !=null){
// ignore: use_build_context_synchronously
Navigator.of(context).pushReplacement(
        MaterialPageRoute(builder: (context) => const Signin()), // Replace NextScreen with your actual screen
      );
    }
  }
  @override
  void initState() {
    timer =  Timer.periodic(const Duration(seconds: 3), (_) {
      if(isEmailsend){
checkemailverification();
         } });
    super.initState();
  }
@override
 void dispose(){
timer!.cancel();
  super.dispose();
 }


  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Firebase Authentication'),
      ),
      body: Column(
          children: [
            Padding(padding: const EdgeInsets.all(20),
            child: Form(
              key: formkey,
              child: Column(
              children :[
            Text(response),
            TextFormField(
              decoration: const InputDecoration(
                hintText: "Enter Email",
                labelText: "Enter Email",
              ),
              controller: emailcontroller,
              validator: (value) {
                if(value == null && value!.isEmpty){
                  return "Please Enter Your Email";
                }
              },
            ),
            
            const SizedBox(
              height: 10,
            ),
            TextFormField(
              decoration: const InputDecoration(
                hintText: "Enter Password",
                labelText: "Enter Password",
              ),
              obscureText: true,
              controller: passwordController,
              validator: (value) {
                if(value == null && value!.isEmpty){
                  return "Please Enter Your Password";
                }
              },
            ),
            const SizedBox(
              height: 10,
            ),
            ElevatedButton.icon(
                onPressed: (){
                  if(formkey.currentState!.validate()){
                    signup();
                  }
                },
                icon: const Icon(Icons.add),
                label: const Text("Signup")),
                const SizedBox(
              height: 10,
            ),
                Text(verification),
const SizedBox(
              height: 10,
            ),
                 ElevatedButton.icon(
                onPressed: (){
                  if(formkey.currentState!.validate()){
                    signin();
                  }
                },
                icon: const Icon(Icons.add),
                label: const Text("Signin")),
          ],
        ),
      ),)
          ]
      ),
    
    );
  }
}
