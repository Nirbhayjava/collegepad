// ignore_for_file: use_build_context_synchronously, duplicate_ignore

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'Studentverify.dart';
import 'admindashboard.dart';
import 'global.dart';
import 'Animation/FadeAnimation.dart';
import 'studentdashboard.dart';
import 'teacherdashboard.dart';
import 'teacherverify.dart';

class Loginform extends StatefulWidget {
  final SharedPreferences sharedpref;
  const Loginform({super.key, required this.sharedpref});

  @override
  State<Loginform> createState() => _LoginformState();
}

class _LoginformState extends State<Loginform> {

 final TextEditingController _emailController = TextEditingController();
 final TextEditingController _passwordController = TextEditingController();
 final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  bool isVerified = false;
  bool isLoading = false;
   bool _isObscure = true;
 final GlobalKey<FormState> formKey = GlobalKey<FormState>();
 TextEditingController emailController = TextEditingController();
Future<void>fcmadd() async{
  
}
void showMyDialog() {
  showDialog(
    context: context,
    builder: (BuildContext context) {
      return AlertDialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
        title: const Text(
          'Forgot Password',
          style: TextStyle(fontWeight: FontWeight.w600),
        ),
        content: Form(
          key: formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextFormField(
                controller: emailController,
                decoration: const InputDecoration(
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.all(Radius.circular(50)),
                  ),
                  labelText: 'Enter Your Email',
                  prefixIcon: Icon(Icons.email),
                ),
                validator: (value) {
                  if (value!.isEmpty) {
                    return 'Please Enter Your Email';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 20),
              ElevatedButton(
                onPressed: () async {
                  if (formKey.currentState!.validate()) {
                    try {
                      await FirebaseAuth.instance
                          .sendPasswordResetEmail(email: emailController.text);
                      Navigator.pop(context); 
                      showSuccessAlert();
                    } catch (error) {
                      
                      print('Error sending reset email: $error');
                    }
                  }
                },
                style: ElevatedButton.styleFrom(
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(50.0),
    ), backgroundColor: const Color.fromARGB(255, 18, 134, 196),
       padding: const EdgeInsets.symmetric(
                            horizontal: 40.0, vertical: 20.0),
  ),
                child: const Text("Send Reset Password Email"),
              ),
              const SizedBox(height: 20),
            ],
          ),
        ),
      );
    },
  );
}

void showSuccessAlert() {
  showDialog(
    context: context,
    builder: (BuildContext context) {
      return AlertDialog(
        title: const Text(
          'Email Sent Successfully',
          style: TextStyle(fontWeight: FontWeight.w600),
        ),
        content: const Text('An email has been sent to your email address with instructions to reset your password.'),
        actions: [
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context); 
            },
            child: const Text("OK"),
          ),
        ],
      );
    },
  );
}


  

  Future<void> signin(BuildContext context,SharedPreferences sharedpref) async{
   try{
    UserCredential usercredentials = await FirebaseAuth.instance.signInWithEmailAndPassword(email: _emailController.text, password: _passwordController.text);

    
              
     // ignore: unnecessary_null_comparison
     if(usercredentials.user!.uid !=null){
      final data =  await FirebaseFirestore.instance.collection("Credentials").where("uid",isEqualTo: (usercredentials.user!.uid )).get();
    final data1 =  await FirebaseFirestore.instance.collection("Coursestudent").where("uid",isEqualTo: (usercredentials.user!.uid )).get();

      if(data.docs.isNotEmpty) {
     for(var data1 in data.docs)
     {
      String docid = data1.id;

       sharedpref.setString("userName",data1["name"]);
      if(data1["Role"]=="Admin"){
        
        sharedpref.setString("uid", usercredentials.user!.uid);
          sharedpref.setString("Role",data1["Role"]);
          sharedpref.setBool("isLogged",true);
          await FirebaseFirestore.instance.collection("Credentials").doc(docid).update({
    "token":tokens.token
  });
       Navigator.pushReplacement(context,
        MaterialPageRoute(builder: (_) =>  Admindashboard(sharedpref: sharedpref,)), 
      );
     } 
     else{
    isVerified =  FirebaseAuth.instance.currentUser!.emailVerified;
      sharedpref.setString("uid", usercredentials.user!.uid);
       sharedpref.setString("Role",data1["Role"]);
      
       if(isVerified){
          sharedpref.setBool("isLogged",true);  
          sharedpref.setString("email",data1["email"]); 
            await FirebaseFirestore.instance.collection("Credentials").doc(docid).update({
    "token":tokens.token
  });
      Navigator.pushReplacement(context,
        MaterialPageRoute(builder: (_) =>  Teacherdashboared(sharedpref: sharedpref,)),
      );
       }
       else{            
       await FirebaseAuth.instance.currentUser!.sendEmailVerification();
         await FirebaseFirestore.instance.collection("Credentials").doc(docid).update({
    "token":tokens.token
  });
      Navigator.pushReplacement(context,
        MaterialPageRoute(builder: (_) =>  TeacherVerify(sharedpref: sharedpref,)),
      );
       }
     } 
// ignore: use_build_context_synchronously
     }
      }
     
     else if(data1.docs.isNotEmpty){
      isVerified =  FirebaseAuth.instance.currentUser!.emailVerified;
       for(var data in data1.docs){
         String docid = data.id;
         if(isVerified){
sharedpref.setString("uid", usercredentials.user!.uid);
sharedpref.setString("userName",data["name"]);
sharedpref.setString("department",data["departmentname"]);
sharedpref.setString("course",data["course"]);
sharedpref.setInt("semester",data["semester"]);
sharedpref.setString("docid",data.id);
 sharedpref.setString("email",data["email"]);

  sharedpref.setString("Role","Student");
          sharedpref.setBool("isLogged",true);
           await FirebaseFirestore.instance.collection("Coursestudent").doc(docid).update({
    "token":tokens.token
  });
        Navigator.pushReplacement(context,
        MaterialPageRoute(builder: (_) =>  Studentdashboard(sharedpref: sharedpref,)), 
      );
       }
     
     else{
       await FirebaseAuth.instance.currentUser!.sendEmailVerification();
        await FirebaseFirestore.instance.collection("Coursestudent").doc(docid).update({
    "token":tokens.token
  });
       Navigator.pushReplacement(context,
        MaterialPageRoute(builder: (_) =>  StudentVerify(sharedpref: sharedpref,)),
       );
     }
     }
     }
     else{
      showDialog(
        context: context,
        builder: (context) {
          return AlertDialog(
            title: const Text("User Not Found"),
            content: const Text("The provided email or password is incorrect."),
            actions:[
              ElevatedButton(
                child: const Text("OK"),
                onPressed: () {
                  Navigator.of(context).pop();
                },
              ),
            ],
          );
        },
      );
     } 
    } else {
      // Handle the case where the user does not exist
      showDialog(
        context: context,
        builder: (context) {
          return AlertDialog(
            title: const Text("User Not Found"),
            content: const Text("The provided email or password is incorrect."),
            actions: <Widget>[
              ElevatedButton(
                child: const Text("OK"),
                onPressed: () {
                  Navigator.of(context).pop();
                },
              ),
            ],
          );
        },
      );
    }
  }
  catch(error) {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text("User Not Exist"),
          content: Text("An error occurred while signing in: $error"),
          actions: [
            TextButton(
              child: const Text("OK"),
              onPressed: () {
                Navigator.of(context).pop();
              },
            ),
          ],
        );
      },
    );
  }
}
@override
void initState(){
    FirebaseMessaging.instance.getToken().then((value){
setState(() {
  tokens.token = value!;
  print(tokens.token);
});
  });
  WidgetsBinding.instance.addPostFrameCallback((timeStamp) {
    final bool isLogged = widget.sharedpref.getBool("isLogged") ?? false;
    final String role = widget.sharedpref.getString("Role") ?? "";
   bool isVerified1 =  FirebaseAuth.instance.currentUser!.emailVerified;

  print(isLogged);
  if (isLogged) {
      if (role == "Admin") {
        Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => Admindashboard(sharedpref: widget.sharedpref)));
      }
       else if (role == "Student") {
        if(isVerified1){
        Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => Studentdashboard(sharedpref: widget.sharedpref)));
      } else{
 Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => StudentVerify(sharedpref: widget.sharedpref)));
      }}
       else {
        if(isVerified1){
        Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => Teacherdashboared(sharedpref: widget.sharedpref)));
        }
        else {
          Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => TeacherVerify(sharedpref: widget.sharedpref)));
        }
      }
    }
  });
super.initState();
}

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      home: Scaffold(
      backgroundColor: Colors.white,
      body: SingleChildScrollView(
      	child: Form
        (
        key: _formKey,
	        child: Column(
	          children: <Widget>[
              
	            Container(
	              height: 400,
               
	              decoration: const BoxDecoration(
	                image: DecorationImage(
	                  image: AssetImage('assets/lp.png'),
	                  fit: BoxFit.fill
	                )
	              ),
	              child: Stack(
	                children: <Widget>[
	                  Positioned(
	                    left: 30,
	                    width: 80,
	                    height: 200,
	                    child: FadeAnimation(0.8, Container(
	                      decoration: const BoxDecoration(
	                        image: DecorationImage(
	                          image: AssetImage('assets/light-1.png')
	                        )
	                      ),
	                    )),
	                  ),
	                  Positioned(
	                    left: 140,
	                    width: 80,
	                    height: 150,
	                    child: FadeAnimation(1.1, Container(
	                      decoration: const BoxDecoration(
	                        image: DecorationImage(
	                          image: AssetImage('assets/light-2.png')
	                        )
	                      ),
	                    )),
	                  ),
	                  // Positioned(
	                  //   right: 40,
	                  //   top: 40,
	                  //   width: 80,
	                  //   height: 150,
	                  //   child: FadeAnimation(1.5, Container(
	                  //     decoration: const BoxDecoration(
	                  //       image: DecorationImage(
	                  //         image: AssetImage('assets/lg1.png')
	                  //       )
	                  //     ),
	                  //   )),
	                  // ),
                    
	                  Positioned(
	                    child: FadeAnimation(1.3, Container(
	                      margin: const EdgeInsets.only(top: 280),
	                      child:  Center(
	                        child: Container(
                             width: 250,
	                    height: 150,
	                      decoration: const BoxDecoration(
	                        image: DecorationImage(
	                          image: AssetImage('assets/lg3.png')
	                        )
	                      ),
	                    )
	                      ),
	                    )),
	                  ),
                    Positioned(
	                    child: FadeAnimation(1.4, Container(
	                      margin: const EdgeInsets.only(top: 375),
	                      child:  const Center(
	                        child: Text("Login",style: TextStyle(color: Color.fromARGB(255, 0, 112, 164), fontSize: 22),),
	                      ),
	                    ),),
	                  ),
	                ],
	              ),
	            ),
	            Padding(
	              padding: const EdgeInsets.all(30.0),
	              child: Column(
	                children: <Widget>[
	                  FadeAnimation(1.5, Container(
	                    padding: const EdgeInsets.all(5),
	                    decoration: BoxDecoration(
	                      color: Colors.white,
	                      borderRadius: BorderRadius.circular(10),
	                      boxShadow: const [
	                        BoxShadow(
	                          color: Color.fromRGBO(143, 148, 251, .2),
	                          blurRadius: 20.0,
	                          offset: Offset(0, 10)
	                        )
	                      ]
	                    ),
	                    child:
                       Column(
	                      children: <Widget>[
	                        Container(
	                          padding: const EdgeInsets.all(8.0),
	                          decoration: const BoxDecoration(
	                            border: Border(bottom: BorderSide(color: Colors.grey))
	                          ),
	                          child: TextFormField(
                              controller: _emailController,
	                            decoration: InputDecoration(
	                              border: InputBorder.none,
	                              hintText: "Email",
                                prefixIcon:  const Icon(Icons.email),
	                              hintStyle: TextStyle(color: Colors.grey[400])
	                            ),
                              validator: (value) {
                  if (value!.isEmpty) {
                    return 'Please enter your email';
                  }
                  // You can add more complex email validation here if needed
                  return null;
                }
	                          ),
	                        ),
	                        Container(
	                          padding: const EdgeInsets.all(8.0),
	                          child: TextFormField(
                              controller: _passwordController,
                               obscureText: _isObscure,
                              
	                            decoration: InputDecoration(
	                              border: InputBorder.none,
	                              hintText: "Password",
                                 prefixIcon: const Icon(Icons.lock),
                                 suffixIcon: IconButton(
          icon: Icon(_isObscure ? Icons.visibility : Icons.visibility_off),
          onPressed: () {
            setState(() {
              _isObscure = !_isObscure;
            });
          },
        ),
	                              hintStyle: TextStyle(color: Colors.grey[400])
	                            ),
                              validator: (value) {
                  if (value!.isEmpty) {
                    return 'Please enter your password';
                  }
                  // You can add more complex email validation here if needed
                  return null;
                }
	                          ),
	                        )
	                      ],
	                    ),
	                  )),
                    const SizedBox(height: 10,),
                   Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                        FadeAnimation(1.6, TextButton(onPressed: (){
                      showMyDialog();
                     }, child: const Text("Forgot Your Password ?")), ),
                    ],
                   ),
	                  const SizedBox(height: 10,),
	                  FadeAnimation(1.6,ElevatedButton(
                       style:  ElevatedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 80.0, vertical: 20.0),
                             backgroundColor: 
                             const Color.fromARGB(255, 0, 112, 164),
                             textStyle: const TextStyle(
                              decorationColor: Colors.white,
                             ),
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10.0))),
                onPressed: isLoading ? null : () {
                  if (_formKey.currentState!.validate()) {
                    setState(() {
        isLoading = true;
      });
                   // signin(context,widget.sharedpref);
                    signin(context, widget.sharedpref).then((_) {
        setState(() {
          isLoading = false;
        });
      });
                  }
                    else{
                      showDialog(context: context, builder:(_){
return AlertDialog(
          title: const Text("Wrong Email or Password"),
          content: const Text("The Email or Password you entered is incorrect. Please try again."),
          actions: <Widget>[
            TextButton(
              child: const Text("OK"),
              onPressed: () {
                Navigator.of(context).pop(); 
              },
            ),
          ],
        );
                      },
                      );
                    }
                   },
                child: isLoading
      ? const RefreshProgressIndicator()  
      : const Text('Login', style:TextStyle(color: Colors.white)),
              ),),
              


	                ],
	              ),
	            )
	          ],
	        ),
	      ),
      )
    ),
    );
  }
}