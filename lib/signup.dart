// // ignore_for_file: use_build_context_synchronously, duplicate_ignore

// import 'package:firebase_auth/firebase_auth.dart';
// import 'package:firebaseflutter/login.dart';
// import 'package:firebaseflutter/verifyscreen.dart';
// import 'package:flutter/material.dart';
// import 'package:flutter/services.dart';
// import 'package:shared_preferences/shared_preferences.dart';

// import 'Animation/FadeAnimation.dart';

// class Signup extends StatefulWidget {
//   final SharedPreferences sharedpref;
//   const Signup({super.key, required this.sharedpref});

//   @override
//   State<Signup> createState() => _SignupState();
// }

// class _SignupState extends State<Signup> {
//   GlobalKey<FormState> myformkey = GlobalKey<FormState>();
//   TextEditingController emailController = TextEditingController();
//   TextEditingController passwordController = TextEditingController();
//    TextEditingController nameController = TextEditingController();
//    TextEditingController phoneController = TextEditingController();

//    Future<void> signup(BuildContext context) async {
    
//     try {
//       UserCredential userCredential = await FirebaseAuth.instance
//           .createUserWithEmailAndPassword(
//               email: emailController.text, password: passwordController.text);

//       print(userCredential);

//       await FirebaseAuth.instance.currentUser!.sendEmailVerification();

//       // ignore: unnecessary_null_comparison, duplicate_ignore
//       if (userCredential.user!.uid != null) {
//         // ignore: use_build_context_synchronously
//         Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) =>  Verify(sharedpref: widget.sharedpref,name: nameController.text,phonenumber: phoneController.text,)));
//       }
//     } catch (error) {
//       print(error);
//       showDialog(
//       context: context,
//       builder: (context) {
//         return AlertDialog(
//           title: const Text("Error"),
//           content: Text("An error occurred while signing up: $error"),
//           actions: <Widget>[
//             TextButton(
//               child: const Text("OK"),
//               onPressed: () {
//                 Navigator.of(context).pop();
//               },
//             ),
//           ],
//         );
//       },
//     );
//     }
//   }
//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//         body: Stack(
//           children: [
//             Container(
//               height: double.infinity,
//               width: double.infinity,
//               decoration: const BoxDecoration(
//                 gradient: LinearGradient(colors: [
//                   Color.fromRGBO(13, 84, 147, 1),
//                   Color.fromARGB(255, 15, 67, 90),
//                 ]),
//               ),
//               child: const Padding(
//                 padding: EdgeInsets.only(top: 130.0, left: 65),
//                 child: FadeAnimation(0.8,Text(
//                   'Create Your Account',
//                   style: TextStyle(
//                       fontSize: 20,
//                       color: Colors.white,
//                      ),
//                 ),
//                 ),
//               ),
//             ),
//             Positioned(
//               left: 20,
// 	                    top: 40,
// 	                    width: 280,
// 	                    height: 100,
// 	                    child:   FadeAnimation(0.6, Container(
// 	                      decoration: const BoxDecoration(
// 	                        image: DecorationImage(
// 	                          image: AssetImage('assets/lg4.png')
// 	                        )
// 	                      ),
// 	                    )),
// 	                  ),
//             Padding(
//               padding: const EdgeInsets.only(top: 200.0),
//               child: FadeAnimation(1.1,Container(
//                 decoration: const BoxDecoration(
//                   borderRadius: BorderRadius.only(
//                       topLeft: Radius.circular(40), topRight: Radius.circular(40)),
//                   color: Colors.white,
//                 ),
//                 height: double.infinity,
//                 width: double.infinity,
//                 child:  Padding(
//                   padding: const EdgeInsets.only(left: 18.0,right: 18),
//                   child: Form(
//         key: myformkey,
//         child :
//         Column(
//                     mainAxisAlignment: MainAxisAlignment.center,
//                     children: [
//                       TextFormField(
//                         decoration: const InputDecoration(
//                             suffixIcon: Icon(Icons.check,color: Colors.grey,),
//                             prefixIcon: Icon(Icons.person),
//                             label: Text('Enter Name',style: TextStyle(
//                               color:Color.fromARGB(255, 15, 67, 90)
//                             ),)
//                         ),controller: nameController,
//               validator: (value) {
//                 if (value!.isEmpty) {
//                   return "Field is Mandatory";
//                 }
//                 return null;
//               }
//                       ),
//                       TextFormField(
//                         inputFormatters: [FilteringTextInputFormatter.digitsOnly],
//                         decoration: const InputDecoration(
//                             suffixIcon: Icon(Icons.check,color: Colors.grey,),
//                             prefixIcon: Icon(Icons.phone),
//                             label: Text('Enter Phone Number',style: TextStyle(
//                               color:Color.fromARGB(255, 15, 67, 90)
//                             ),)
//                         ),controller: phoneController,
//               validator: (value) {
//                 if (value!.isEmpty) {
//                   return "Field is Mandatory";
//                 } 
//                 else if (value.length != 10){
// return "Enter a valid 10-digit phone number";
//                 }
//                 return null;
//               }
//                       ),
//                        TextFormField(
//                         decoration: const InputDecoration(
//                             suffixIcon: Icon(Icons.check,color: Colors.grey,),
//                             prefixIcon: Icon(Icons.email),
//                             label: Text('Enter Email',style: TextStyle(
//                               color:Color.fromARGB(255, 15, 67, 90)
//                             ),)
//                         ),controller: emailController,
//               validator: (value) {
//                 if (value!.isEmpty) {
//                   return "Field is Mandatory";
//                 }
//                 return null;
//               }
//                       ),
//                        TextFormField(
//                         obscureText: true,
//                         decoration: const InputDecoration(
//                             suffixIcon: Icon(Icons.visibility_off,color: Colors.grey,),
//                             prefixIcon: Icon(Icons.lock),
//                             label: Text('Enter Password',style: TextStyle(
//                               color:Color.fromARGB(255, 15, 67, 90),
//                             ),),),
//                         controller: passwordController,
//               validator: (value) {
//                 if (value!.isEmpty) {
//                   return "Field is Mandatory";
//                 }
//                 return null;
//               },),
//                       const SizedBox(
// height: 20,
//                       ),
//                      ElevatedButton(
//                       style:  ElevatedButton.styleFrom(
//                         padding: const EdgeInsets.symmetric(
//                             horizontal: 80.0, vertical: 20.0),
//                              backgroundColor: 
//                              const Color.fromARGB(255, 42, 104, 190),
//                         shape: RoundedRectangleBorder(
//                             borderRadius: BorderRadius.circular(10.0))),
//                 onPressed: () {
//                   if (myformkey.currentState!.validate()) {
//                     signup(context);
//                   } else {
//                     print("Hello World");
//                   }
//                 },
//                 child: const Text("Signup")),
//                       const SizedBox(height: 10,),
//   const Text("Already Have Account?", style: TextStyle(color: Color.fromRGBO(167, 168, 190, 1)),),
//   TextButton(
//   style: TextButton.styleFrom(
//     foregroundColor: const Color.fromRGBO(8, 83, 124, 1), // Text Color
//   ),
//                 onPressed: () {
// Navigator.push(
//             context,
//             MaterialPageRoute(builder: (_) =>  Loginform(sharedpref: widget.sharedpref,)), 
//           );
                  
//                 }, child: const Text("Login"),
//  ),
//                     ],
//                   ),
//                 ),
//                 ),
//               ),
//               ),
//             ),
//           ],
//         ));
//   }
// }