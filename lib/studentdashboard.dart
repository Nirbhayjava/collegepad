import 'dart:typed_data';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:file_picker/file_picker.dart';
// ignore: unused_import
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'Studentdata.dart';
import 'attendencetabbar.dart';
import 'chatdata.dart';
import 'getAssignmentdata.dart';
import 'getsubject.dart';
import 'getsubjectsdata.dart';
import 'login.dart';
import 'paymentgateway.dart';
import 'submittedassignmentdata.dart';
import 'viewpdf.dart';


class Studentdashboard extends StatefulWidget {
  final SharedPreferences sharedpref;

  const Studentdashboard({Key? key, required this.sharedpref}) : super(key: key);

  @override
  State<Studentdashboard> createState() => _StudentdashboardState();
}

class _StudentdashboardState extends State<Studentdashboard> {

String? email;
String? userName;
  int cIndex = 0;
 final GlobalKey<FormState> formKey = GlobalKey<FormState>();
 TextEditingController emailController = TextEditingController();
  TextEditingController oldController = TextEditingController();
 TextEditingController newController = TextEditingController();
  List<Widget> pages = [const MyHome(), const UserProfile()];
  @override
  void initState() {
    loadUserName();
    super.initState();
    
  }

  
void signout(BuildContext context, SharedPreferences sharedpref) {
    sharedpref.setBool("isLogged", false);
    Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => Loginform(sharedpref: sharedpref)));
  }

  Future<void> loadUserName() async {
    SharedPreferences sharedpref = await SharedPreferences.getInstance();
    setState(() {
userName = sharedpref.getString("userName");
email = sharedpref.getString("email");
    });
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
          'Change Password',
          style: TextStyle(fontWeight: FontWeight.w600),
        ),
        content: Form(
          key: formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextFormField(
                controller: TextEditingController(text: email),
                 readOnly: true,
                decoration: const InputDecoration(
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.all(Radius.circular(50)),
                  ),
                  labelText: 'Email',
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
              TextFormField(
                controller: oldController,
                obscureText: true,
                decoration: const InputDecoration(
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.all(Radius.circular(50)),
                  ),
                  labelText: 'Enter Old Password',
                  prefixIcon: Icon(Icons.password),
                ),
                validator: (value) {
                  if (value!.isEmpty) {
                    return 'Please Enter Old Password';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 20),
              TextFormField(
  controller: newController,
  obscureText: true,
  decoration: const InputDecoration(
    border: OutlineInputBorder(
      borderRadius: BorderRadius.all(Radius.circular(50)),
    ),
    labelText: 'Enter New Password',
    prefixIcon: Icon(Icons.password),
  ),
  validator: (value) {
    if (value!.isEmpty) {
      return 'Please enter a new password';
    } else if (value.length < 6) {
      return 'Password must be at least 6 characters';
    }
    return null;
  },
),

               const SizedBox(height: 20),
              TextFormField(
                obscureText: true,
                decoration: const InputDecoration(
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.all(Radius.circular(50)),
                  ),
                  labelText: 'Confirm New Password',
                  prefixIcon: Icon(Icons.password),
                ),
                validator: (value) {
                  if (value!.isEmpty) {
                    return 'Please Confirm New Password';
                  } else if (value != newController.text) {
                    return 'Passwords do not match';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 20),
              ElevatedButton(
                onPressed: () async {
                  if (formKey.currentState!.validate()) {
                    try {
                      final user = FirebaseAuth.instance.currentUser;
                      final credential = EmailAuthProvider.credential(
                        email: email.toString(),
                        password: oldController.text,
                      );

                      await user!.reauthenticateWithCredential(credential);
                      await user.updatePassword(newController.text);

                      // ignore: use_build_context_synchronously
                      Navigator.pop(context);
                      showSuccessAlert();
                    } catch (error) {
                      // Handle password update error
                      print('Error updating password: $error');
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
                child: const Text("Change Password"),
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
          'Password Updated Successfully',
          style: TextStyle(fontWeight: FontWeight.w600),
        ),
        content: const Text('Your password has been updated successfully.'),
        actions: [
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context); 
              signout(context, widget.sharedpref);
            },
            child: const Text("OK"),
          ),
        ],
      );
    },
  );
}
      
              
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      home: Scaffold(
        appBar: AppBar(
          title: const Text("EDU MOSAIC" , style: TextStyle(color:Colors.white)),
          backgroundColor: const Color.fromRGBO(8, 83, 124, 1),
          centerTitle: true,
        ),
        drawer: Drawer(
          child: ListView(
            children: [
             SizedBox(
                height: 70,
                width: double.infinity,
                child: DrawerHeader(
                  decoration: const BoxDecoration(color: Color.fromRGBO(8, 83, 124, 1)),
                  child: Row(
                    children: [
                      const Icon(Icons.person_2_rounded, color: Colors.white, size: 24),
                      const SizedBox(width: 16),
                      Text(
                        userName!,
                        style: const TextStyle(color: Colors.white, fontSize: 20),
                      ),
                    ],
                  ),
                ),
              ),
              ListTile(
                  leading: const Icon(Icons.password),
                  title: const Text("Change Password"),
                  onTap: () {
                    showMyDialog();
                  }),
              ListTile(
                  leading: const Icon(Icons.logout),
                  title: const Text("LogOut"),
                  onTap: () {
                    signout(context, widget.sharedpref);
                  }),
                                
            ],
          ),
        ),
        body: LayoutBuilder(
          builder: (context, constraints) {
             if (constraints.maxWidth > 700) {
              return Row(
                children: [
                  NavigationRail(
                  useIndicator: true,
                  indicatorColor: const Color.fromARGB(255, 198, 232, 246),
                    selectedIndex: cIndex,
                    onDestinationSelected: (index) {
                      setState(() {
                        cIndex = index;
                      });
                    },
                    labelType: NavigationRailLabelType.selected,
                    selectedLabelTextStyle: const TextStyle(
                      color: Colors.blue,
                      
                    ),
                    unselectedLabelTextStyle: const TextStyle(
                      color: Colors.black,
                    ),
                    destinations: const [
                      NavigationRailDestination(
                           selectedIcon: Icon(Icons.home),
            icon: Icon(Icons.home_outlined),
                        label: Text('Home'),
                      ),
                      NavigationRailDestination(
                                   selectedIcon: Icon(Icons.person),
            icon: Icon(Icons.person_outline),
                        label: Text('Profile'),
                      ),
                    ],
                  ),
                  const VerticalDivider(thickness: 1, width: 1),
                 
                  Expanded(
                    child: pages[cIndex],
                  ),
                ],
              );
            } else {
  return Column(
    children: [
      Expanded(
        child: pages[cIndex],
      ),
      // NavigationBar(
      //   selectedIndex: cIndex,
      //   onDestinationSelected: (index) {
      //     setState(() {
      //       cIndex = index;
      //     });
      //   },
      //   destinations: const [
      //     NavigationDestination(
      //       selectedIcon: Icon(Icons.home),
      //       icon: Icon(Icons.home_outlined),
      //       label: 'Home',
      //     ),
      //     NavigationDestination(
      //       selectedIcon: Icon(Icons.person),
      //       icon: Icon(Icons.person_outline),
      //       label: 'Profile',
      //     ),
      //   ],
        
       
      //   backgroundColor: const Color.fromARGB(255, 238, 238, 238),
      
      // ),
      BottomNavigationBar(
        
  currentIndex: cIndex,
  onTap: (index) {
    setState(() {
      cIndex = index;
    });
  },
  items: const [
    BottomNavigationBarItem(
      icon: Icon(Icons.home_outlined),
      activeIcon: Icon(Icons.home),
      label: 'Home',
    ),
    BottomNavigationBarItem(
      icon: Icon(Icons.person_outline),
      activeIcon: Icon(Icons.person),
      label: 'Profile',
    ),
  ],
   selectedItemColor: const Color.fromARGB(255, 4, 92, 139),
  backgroundColor: const Color.fromARGB(255, 238, 238, 238)
)

    ],
  );
}

          },
        ),
      ),
    );
  }

  
}


class MyHome extends StatefulWidget {
  const MyHome({super.key});

  @override
  State<MyHome> createState() => _MyHomeState();
}

class _MyHomeState extends State<MyHome> {
  List<getsubject> al =[];
  bool isLoading=false;
      String? userName;
      String? department;
String? course;
int? semester;
int? fee;
int? rollno;
String? docid;
String? email;
int? phone;
Map<String,String> subjectmap = {};
  @override
  void initState() {
    super.initState();
    loadUserName();
    fetchdata();
  }

  
  Future<void> loadUserName() async {
    SharedPreferences sharedpref = await SharedPreferences.getInstance();
    setState(() {
userName = sharedpref.getString("userName");
department = sharedpref.getString("department");
course = sharedpref.getString("course");
semester = sharedpref.getInt("semester");
docid = sharedpref.getString("docid");

    });
  }
    void fetchdata() async {
    setState(() {
      isLoading = true;
    });
    al.clear();
    final response =
        await FirebaseFirestore.instance.collection("Subject").get();

    if (response.docs.isNotEmpty) {
      setState(() {
        for (var data1 in response.docs) {
          if (data1["departmentname"] == department && data1["course"] == course && data1["semester"]== semester) {
            String docid = data1.id;
            String subject = data1["subject"];
            String subjectcode = data1["subjectcode"];
            String departname = data1["departmentname"];
            String coursename = data1["course"];
            int semesters = data1["semester"];

            al.add(getsubject(docid,subject,subjectcode,departname,coursename,semesters));

              subjectmap.addAll({
              subject : docid
             });
          }
        }
      });
    }
    setState(() {
      isLoading = false;
    });
  }
final List<Map<String,dynamic>> data = [{
  "title":"Attendence",
  "color":const Color(0xffff6968),
  "images":"assets/atten.png",
},

    // { "title":"Result",
    // "color":const Color.fromARGB(255, 255, 139, 104),
    // "images":"assets/re.png",},
    { "title":"Pay Fee",
    "color":const Color.fromARGB(255, 255, 139, 104),
    "images":"assets/fee.png",},
    // { "title":"TimeTable",
    // "color":const Color.fromARGB(255, 255, 139, 104),
    // "images":"assets/tt.png",},

     ];
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body:ListView( children: [
      Column(
          children: [
Padding(padding: const EdgeInsets.only(top: 15,left: 15,right: 15),
  child:
             Container(
              
               height: MediaQuery.of(context).size.height * 0.123,
                  width: MediaQuery.of(context).size.width * 1.0,
              padding: const EdgeInsets.only(top: 15,left: 15,right: 15),
decoration: const BoxDecoration(
  color: Color.fromARGB(255, 180, 220, 255),
  borderRadius: BorderRadius.all(Radius.circular(20))
),
child:  Column(
  crossAxisAlignment: CrossAxisAlignment.start,
  children: [
    
     Padding(
      padding: const EdgeInsets.only(top: 3,left: 5,bottom: 15),
      child:Text("Welcome $userName !!", style: Theme.of(context).textTheme.titleMedium!.merge(
                           const TextStyle(
                             fontWeight: FontWeight.w700,
                             fontSize: 18.0,
                           ),
                         ),),
     ),
       const Padding(
      padding: EdgeInsets.only(left: 5),
     
    ),                    
  ],
),


),),
            
            isLoading ? const RefreshProgressIndicator() : 
              Padding(
            padding:
                const EdgeInsets.only(left: 22, right: 22, top: 22),
            child: Column(children: [
              GridView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: data.length,
                  gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount:
                          (MediaQuery.of(context).size.width > 600) ? 4 : 2,
                      mainAxisSpacing: 22,
                      crossAxisSpacing: 22,
                      mainAxisExtent: 90),
                  itemBuilder: (context, index) {
                    return Padding(
                      padding: const EdgeInsets.all(0),
                      child: InkWell(
                        borderRadius: BorderRadius.circular(16),
                        splashColor: const Color.fromARGB(255, 205, 214, 255),
                        onTap: () {
                          //code
                           switch (index) {
    case 0:
       Navigator.push( context, MaterialPageRoute(builder: (context) => TabDemo(docid : docid,subjectmap: subjectmap,)));
      break;
    case 1:
     Navigator.push(context, MaterialPageRoute(builder: (_) =>  MyWidget1(docid: docid) ));
      break;
  
  }
                        },
                        child: Ink(
                          decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(
                                16.0,
                              ),
                              color: const Color.fromARGB(255, 216, 243, 255),
                               boxShadow: const [
                                BoxShadow(
                                    color: Color.fromARGB(255, 226, 226, 226),
                                    blurRadius: 1,
                                    offset: Offset(1, 3))
                              ]
                           ),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Image.asset(
                                "${data.elementAt(index)["images"]}",
                                height: 40,
                                width: 40,
                              ),
                              const SizedBox(
                                height: 5,
                              ),
                              Text("${data.elementAt(index)["title"]}",
                                  style:
                                      Theme.of(context).textTheme.titleSmall),
                            ],
                          ),
                        ),
                      ),
                    );
                  }),
            ]),
          ),
            Padding(
  padding: const EdgeInsets.all(22),
  child:
            Container(
  decoration: BoxDecoration(
    borderRadius: BorderRadius.circular(16),
    boxShadow: [
      BoxShadow(
        color: const Color.fromARGB(255, 202, 231, 255).withOpacity(0.5),
        
        blurRadius: 1,
        offset: const Offset(1, 3),
      ),
    ],
  ),
  child:  
   Column(
    children: [
      const SizedBox(
        height: 22,
      ),
      const Text("Subjects", style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),),
      Padding(
                padding: const EdgeInsets.only(
                    left: 28, right: 28, bottom: 28, top: 18),
                child: Column(children: [
                  GridView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount:
                            (MediaQuery.of(context).size.width > 600) ? 4 : 2,
                        mainAxisSpacing: 22,
                        crossAxisSpacing: 22,
                        mainAxisExtent: 80),
                    itemCount: al.length,
                    itemBuilder: (context, i) {
                      return Padding(
                      padding: const EdgeInsets.all(0),
                      child: InkWell(
                        borderRadius: BorderRadius.circular(16),
                        splashColor: const Color.fromARGB(255, 205, 214, 255),
                        onTap: () {
                          Navigator.push(context, MaterialPageRoute(builder: (_)=>  Studentsubjects(subjectname : al[i].subject,departmentName: al[i].departmentname,
        courseName: al[i].coursename,
        semester: al[i].semesters,docid : al[i].docid)));
                        },
                        child: Ink(
                          decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(
                                16.0,
                              ),
                              color: const Color.fromARGB(255, 180, 220, 255),
                              boxShadow: const [
                                BoxShadow(
                                    color: Color.fromARGB(255, 197, 197, 197),
                                    blurRadius: 1,
                                    offset: Offset(1, 3))
                              ]),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              al[i].subject,
                              style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold),
                            ),
                            const SizedBox(height: 8.0),
                            Text(
                              al[i].subjectcode,
                              style: const TextStyle(fontSize: 14, ),
                            ),
                            const SizedBox(height: 8.0),
                           
                          ],
                        ),
                      )
                      )
                      );
                    },
                  )
                ])),
    ],
   )
),
      ),
           
//             ElevatedButton(onPressed: (){
// Navigator.push(context, MaterialPageRoute(builder: (_) =>  MyWidget2()));
//             }, child: const Text("Pay Fee"))

       ] ),
      ]),
    );
  }
}
class UserProfile extends StatefulWidget {
  const UserProfile({super.key});

  @override
  UserProfileState createState() => UserProfileState();
}

class UserProfileState extends State<UserProfile> {
bool isLoading = false;
List<Studentdata> al = [];
  @override
  void initState() {
    super.initState();
    fetchUserData();
  }

 void fetchUserData() async {
  setState(() {
    isLoading = true;
  });

  SharedPreferences sharedpref = await SharedPreferences.getInstance();
  String? uid1 = sharedpref.getString("uid");
 // final userd = FirebaseAuth.instance.currentUser;
  final response = await FirebaseFirestore.instance.collection("Coursestudent").where("uid",isEqualTo: (uid1)).get();

  if (response.docs.isNotEmpty) { 
    setState(() {
      for (var data1 in response.docs) {
        String docid = data1.id;
            String email = data1["email"];
            String name = data1["name"];
            int phonenumber = data1["phonenumber"];
            String departmentname = data1["departmentname"];
           String coursename = data1["course"];
           int semesters = data1["semester"];
           String uid = data1["uid"];
           int rollno = data1["rollno"];
           String studenttoken = data1["token"];
           int fee = data1["fee"];
      al.add(Studentdata(docid,email, name,phonenumber,departmentname,coursename,semesters,uid,rollno,studenttoken,fee));
      }
    });
  }
  setState(() {
    isLoading = false;
  });
}


  @override
  Widget build(BuildContext context) {
    return  Scaffold(
      body: 
           ListView(
            children: [
              
              Column(children: [
                isLoading? const CircularProgressIndicator():
            Padding(
              padding: const EdgeInsets.only(top: 15, left: 15, right: 15),
              child: Container(
                // height: MediaQuery.of(context).size.height * 0.09,
                width: MediaQuery.of(context).size.width * 1.0,
                padding: const EdgeInsets.only(top: 15, left: 15, right: 15),
                decoration: const BoxDecoration(
                    color: Color.fromARGB(255, 180, 220, 255),
                    borderRadius: BorderRadius.all(Radius.circular(20))),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Padding(
                      padding:
                          const EdgeInsets.only(top: 3, left: 5, bottom: 15),
                      child: Text(
                        "User Profile",
                        style: Theme.of(context).textTheme.titleMedium!.merge(
                              const TextStyle(
                                fontWeight: FontWeight.w700,
                                fontSize: 18.0,
                              ),
                            ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
              for (int i = 0; i < al.length; i++)
               Padding(
              padding: const EdgeInsets.only(top: 15, left: 15, right: 15),
              child:
                Container(
                 // height: MediaQuery.of(context).size.width * 0.5,
                  width: MediaQuery.of(context).size.width * 1.0,
            decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(16),
                            color: const Color.fromARGB(255, 226, 243, 251),
                            boxShadow: const [
                              BoxShadow(
                                  color: Color.fromARGB(255, 226, 226, 226),
                                  blurRadius: 1,
                                  offset: Offset(1, 3)),
                            ]
                            
                            ),
            padding: const EdgeInsets.all(10.0),
            child: Column(
              children: [
                //  const SizedBox(height: 10,),
                // const CircleAvatar(
                  
                //  backgroundColor: Colors.blue,
                //   radius: 50, 
                // ),
                const SizedBox(height: 20,),
                 TextField(
                  decoration: const InputDecoration(labelText: 'Name',border: OutlineInputBorder( borderRadius: BorderRadius.all(Radius.circular(20)),
    borderSide: BorderSide(
       
        width: 3,
      )
  ) ),
                  controller: TextEditingController(text: al[i].name),
                readOnly: true,
                ),
                const SizedBox(height: 10),
                TextField(
                  decoration: const InputDecoration(labelText: 'Email',border: OutlineInputBorder( borderRadius: BorderRadius.all(Radius.circular(20)),
    borderSide: BorderSide(
        
        width: 3,
      )
  ) ),
                  controller: TextEditingController(text: al[i].email),
                   readOnly: true,
                ),
                const SizedBox(height: 10),
                TextField(
                  decoration: const InputDecoration(labelText: 'Phone Number',border: OutlineInputBorder( borderRadius: BorderRadius.all(Radius.circular(20)),
    borderSide: BorderSide(
       
        width: 3,
      )
  )),
                  
                  controller: TextEditingController(text: al[i].phonenumber.toString()),
                  readOnly: true,
                ),
                 const SizedBox(height: 10),
                 TextField(
                  decoration: const InputDecoration(labelText: 'Rollno :', border: OutlineInputBorder( borderRadius: BorderRadius.all(Radius.circular(20)),
    borderSide: BorderSide(
       
        width: 3,
      )
  )),
                  controller: TextEditingController(text: al[i].rollNo.toString()),
                  readOnly: true,
                ),
                
                
                 const SizedBox(height: 10),
                 TextField(
                  decoration: const InputDecoration(labelText: 'Course', border: OutlineInputBorder( borderRadius: BorderRadius.all(Radius.circular(20)),
    borderSide: BorderSide(
       
        width: 3,
      )
  )),
                  controller: TextEditingController(text: al[i].coursename),
                  readOnly: true,
                ),
                const SizedBox(height: 10),
                TextField(
                  decoration: const InputDecoration(labelText: 'Department', border: OutlineInputBorder( borderRadius: BorderRadius.all(Radius.circular(20)),
    borderSide: BorderSide(
       
        width: 3,
      )
  )),
                  controller: TextEditingController(text: al[i].departmentname),
                  readOnly: true,
                ),
                 const SizedBox(height: 10),
                 TextField(
                  decoration: const InputDecoration(labelText: 'Semester', border: OutlineInputBorder( borderRadius: BorderRadius.all(Radius.circular(20)),
    borderSide: BorderSide(
       
        width: 3,
      )
  )),
                  controller: TextEditingController(text: al[i].semesters.toString()),
                  readOnly: true,
                ),
                 const SizedBox(height: 10),

              ],
            ),
          ),),
            ],
          ),
        
    ]       )
    
      
    );
  }
}
class Studentsubjects extends StatefulWidget {
     final String departmentName;
   final String subjectname;
  final String courseName;
  final int semester;
  final String docid;
  const Studentsubjects({super.key,required this.departmentName,
    required this.courseName,
    required this.semester,required this.subjectname,required this.docid});

  @override
  State<Studentsubjects> createState() => StudentsubjectsState();
}

class StudentsubjectsState extends State<Studentsubjects> {
    final List<Map<String, dynamic>> data = [
    {
      "title": "Assignments",
      "color": const Color(0xffff6968),
      "images": "assets/assign1.png",
    },
    {
      "title": "View Notes",
      "color": const Color.fromARGB(255, 162, 104, 255),
      "images": "assets/notes.png",
    },
    { 
     "title":"Ask Douts",
     "color":const Color.fromARGB(255, 255, 139, 104),
     "images":"assets/da.png",
     },
  ];
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      home: Scaffold(
         appBar: AppBar(  title: const Text("EDU MOSAIC" , style: TextStyle(color:Colors.white)),
          backgroundColor: const Color.fromRGBO(8, 83, 124, 1),
          centerTitle: true,
           leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () {
            Navigator.of(context).pop();
          },),
        ),
        body: ListView(
          children: [
            Column(
              children: [
  Padding(
              padding: const EdgeInsets.only(top: 15, left: 15, right: 15),
              child: Container(
                // height: MediaQuery.of(context).size.height * 0.09,
                width: MediaQuery.of(context).size.width * 1.0,
                padding: const EdgeInsets.only(top: 15, left: 15, right: 15),
                decoration: const BoxDecoration(
                    color: Color.fromARGB(255, 180, 220, 255),
                    borderRadius: BorderRadius.all(Radius.circular(20))),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Padding(
                      padding:
                          const EdgeInsets.only(top: 3, left: 5, bottom: 15),
                      child: Text(
                        widget.subjectname,
                        style: Theme.of(context).textTheme.titleMedium!.merge(
                              const TextStyle(
                                fontWeight: FontWeight.w700,
                                fontSize: 18.0,
                              ),
                            ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
 Padding(
            padding:
                const EdgeInsets.only(left: 22, right: 22, bottom: 22, top: 22),
            child: Column(children: [
              GridView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: data.length,
                  gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount:
                          (MediaQuery.of(context).size.width > 600) ? 4 : 2,
                      mainAxisSpacing: 22,
                      crossAxisSpacing: 22,
                      mainAxisExtent: 120),
                  itemBuilder: (context, index) {
                    return Padding(
                      padding: const EdgeInsets.all(0),
                      child: InkWell(
                        borderRadius: BorderRadius.circular(16),
                        splashColor: const Color.fromARGB(255, 205, 214, 255),
                        onTap: () {
                          //code
                           switch (index) {
     case 0:
     Navigator.push( context, MaterialPageRoute(builder: (context) =>  ViewAssignment(subjectname:widget.subjectname,departmentName: widget.departmentName,courseName: widget.courseName,semester: widget.semester,docid : widget.docid)));
      break;
    case 1:
      Navigator.push(context, MaterialPageRoute(builder: (_)=>  Viewnotes( subjectname:widget.subjectname,departmentName: widget.departmentName,courseName: widget.courseName,semester: widget.semester,)));
      break;
       case 2:
      Navigator.push(context, MaterialPageRoute(builder: (_)=>  Chat(subjectname:widget.subjectname,departmentName: widget.departmentName,courseName: widget.courseName,semester: widget.semester,docid : widget.docid)));
      break;
   
  }
                        },
                        child: Ink(
                          decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(
                                16.0,
                              ),
                              color: const Color.fromARGB(255, 216, 243, 255),
                               boxShadow: const [
                                BoxShadow(
                                    color: Color.fromARGB(255, 226, 226, 226),
                                    blurRadius: 1,
                                    offset: Offset(1, 3))
                              ]
                           ),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Image.asset(
                                "${data.elementAt(index)["images"]}",
                                height: 40,
                                width: 40,
                              ),
                              const SizedBox(
                                height: 5,
                              ),
                              Text("${data.elementAt(index)["title"]}",
                                  style:
                                      Theme.of(context).textTheme.titleSmall),
                            ],
                          ),
                        ),
                      ),
                    );
                  }),
            ]),
          ),
              ],
            )
          ],
        ),
      ),
    );
  }
}
class Viewnotes extends StatefulWidget {
  
   final String departmentName;
   final String subjectname;
  final String courseName;
  final int semester;
  const Viewnotes({super.key,required this.departmentName,
    required this.courseName,
    required this.semester,required this.subjectname});

  @override
  State<Viewnotes> createState() => ViewnotesState();
}

class ViewnotesState extends State<Viewnotes> {
  bool isLoading = false;

List<getsubjectsdata> al =[];


@override
  void initState() {
    fetchdata();
   
    super.initState();
  }
   void fetchdata() async {
    setState(() {
      isLoading = true;
    });
    al.clear();
    final response =
        await FirebaseFirestore.instance.collection("SubjectNotes").get();

    if (response.docs.isNotEmpty) {
      setState(() {
        for (var data1 in response.docs) {
         if (data1["Department"]== widget.departmentName && data1["Course"] == widget.courseName && data1["Semester"]==widget.semester && data1["Subject"]== widget.subjectname){
            String docid = data1.id;
               String departmentname = data1["Department"];
  String coursename = data1["Course"];
  int semesters = data1["Semester"];
  String subject = data1["Subject"];
            String heading = data1["Heading"];
            String description = data1["Description"];
            String uri = data1["downloadurl"];
            al.add(getsubjectsdata(docid,departmentname,coursename,semesters,subject,heading,description,uri));
            
          
        }
        }
      });
    }
    setState(() {
      isLoading = false;
    });
  }
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      home: Scaffold(
         appBar: AppBar(  title: const Text("EDU MOSAIC" , style: TextStyle(color:Colors.white)),
          backgroundColor: const Color.fromRGBO(8, 83, 124, 1),
          centerTitle: true,
           leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () {
            Navigator.of(context).pop();
          },),
        ),
        body: ListView(
          children: [
            Column(
              children: [
                  Padding(
              padding: const EdgeInsets.only(top: 15, left: 15, right: 15),
              child: Container(
                // height: MediaQuery.of(context).size.height * 0.09,
                width: MediaQuery.of(context).size.width * 1.0,
                padding: const EdgeInsets.only(top: 15, left: 15, right: 15,bottom: 15),
                decoration: const BoxDecoration(
                    color: Color.fromARGB(255, 180, 220, 255),
                    borderRadius: BorderRadius.all(Radius.circular(20))),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                     Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                          Text("Subject Notes",
                        style: Theme.of(context).textTheme.titleMedium!.merge(
                              const TextStyle(
                                fontWeight: FontWeight.w700,
                                fontSize: 18.0,
                              ),
                            ),
                      ),
                    
                    const SizedBox(width: 10,),
                    Badge(
                    largeSize: 20,
                      textStyle: const TextStyle(fontSize: 15),
label: Text(al.length.toString()),
backgroundColor: Colors.lightBlue
                    ),



                      ],
                    ),
                  ],
                ),
              ),
            ),
            isLoading? const CircularProgressIndicator():
             (al.isEmpty)?
   Padding ( padding: const EdgeInsets.all(16),
            child: Container(
    padding: const EdgeInsets.all(16.0),
    decoration: BoxDecoration(
      borderRadius: BorderRadius.circular(16),
      color: const Color.fromARGB(255, 180, 220, 255),
    ),
    child: const Text(
      'No Notes Found',
      style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
    ),
  ),
            ):
             Padding(
                padding: const EdgeInsets.only(
                    left: 22, right: 22, bottom: 22, top: 22),
                child: Column(children: [
                  GridView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount:
                            (MediaQuery.of(context).size.width > 600) ? 4 : 1,
                        mainAxisSpacing: 22,
                        crossAxisSpacing: 22,
                        mainAxisExtent: 120),
                    itemCount: al.length,
                    itemBuilder: (context, i) {
                      return Container(
                        // margin: const EdgeInsets.all(8.0),
                        padding: const EdgeInsets.only(top: 10),
                        decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(16),
                            color: const Color.fromARGB(255, 226, 243, 251),
                            boxShadow: const [
                              BoxShadow(
                                  color: Color.fromARGB(255, 226, 226, 226),
                                  blurRadius: 1,
                                  offset: Offset(1, 3)),
                            ]
                            // Add a border for separation
                            ),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              al[i].heading,
                              style: const TextStyle(
                                  fontSize: 18, fontWeight: FontWeight.bold),
                            ),
                            const SizedBox(height: 8.0),
                            Text(
                              al[i].description,
                              style: const TextStyle(fontSize: 14),
                            ),
                            const SizedBox(height: 8.0),
                           Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              IconButton(onPressed: (){
                                 Navigator.push( context, MaterialPageRoute(builder: (context) =>  Viewpdf(uri: al[i].uri,) ));
                               }, icon: const Icon(Icons.open_in_new))
                            ],
                           )
                          ],
                        ),
                      );
                    },
                  )
                ]))
              ],
            )
          ],
        ),
      ),
    );
  }
}

class ViewAssignment extends StatefulWidget {
  final String departmentName;
   final String subjectname;
  final String courseName;
  final int semester;
  final String docid;
  const ViewAssignment({super.key,required this.departmentName,
    required this.courseName,
    required this.semester,required this.subjectname,required this.docid});

  @override
  State<ViewAssignment> createState() => _ViewAssignmentState();
}


class _ViewAssignmentState extends State<ViewAssignment> {
  bool isLoading = false;
  String uploaded = "";
PlatformFile? myfile;
String? studentdocid;
String? userName;
List<Submittedassignmentdata> al2 =[];
  String mydate = "";
  DateTime datetoday = DateTime.now();
  int marksobtained = 0;
      TextEditingController headingController = TextEditingController();
   TextEditingController descriptionController = TextEditingController();
   final GlobalKey<FormState> formKey = GlobalKey<FormState>();
  List<getAssignmentdata> al = [];

    Future<void> loadUserName() async {
    SharedPreferences sharedpref = await SharedPreferences.getInstance();
    setState(() {
studentdocid = sharedpref.getString("docid");
userName = sharedpref.getString("userName");
    });
  }
  void pickFile() async {
  final result = await FilePicker.platform.pickFiles();

  if (result == null) return;

  setState(() {
    myfile = result.files.first;
    print(myfile);
    uploaded = "File Choosed";
    print(uploaded);
  });

  if (!isValidFileExtension(myfile!.name)) {
    // ignore: use_build_context_synchronously
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Error'),
          content: const Text('Invalid file format. Please choose a valid file.'),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(context);
              },
              child: const Text('OK'),
            ),
          ],
        );
      },
    );
    setState(() {
      myfile = null;
      
    });
  }
}

bool isValidFileExtension(String fileName) {
  return fileName.toLowerCase().endsWith('.pdf') ||
      fileName.toLowerCase().endsWith('.jpg') ||
       fileName.toLowerCase().endsWith('.jpeg') ||
      fileName.toLowerCase().endsWith('.zip');
}

void upload( String docid) async {
  if (myfile == null) {
 
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Error'),
          content: const Text('Please choose a file before uploading.'),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(context);
              },
              child: const Text('OK'),
            ),
          ],
        );
      },
    );
    return;
  }

  Uint8List filesbytes = myfile!.bytes!;
  
 
  if (!isValidFileExtension(myfile!.name)) {
    // Show an error message
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Error'),
          content: const Text('Invalid file format. Please choose a valid file.'),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(context);
              },
              child: const Text('OK'),
            ),
          ],
        );
      },
    );
    
    setState(() {
      myfile = null;
    });
    return;
  }

  try {
    final ref = FirebaseStorage.instance.ref().child("SubmitedAssignments").child("${headingController.text}.${getFileExtension(myfile!.name)}");
    
    final uploadTask =  ref.putData(filesbytes);

    await uploadTask.whenComplete(() async {
      final uri = await ref.getDownloadURL();
      print(uri);

      await FirebaseFirestore.instance.collection("Assignments").doc(docid).collection("Submitted").add({
        "studentname" : userName,
         "studentdocid" : studentdocid,
         "Assigndocid": docid,
         "Heading": headingController.text,
         "Addedon": mydate,
        "downloadurl": uri,
        "marksobtained" : marksobtained,
        "status" : "Unchecked",
      });

      setState(() {
         headingController.text = ""; 
        myfile = null; 
        fetchdata();
      });
    });
  } catch (error) {
    print(error);
  }
}

String getFileExtension(String fileName) {
  return fileName.split('.').last.toLowerCase();
}
   void showmydialog(String docid)
  {
     showDialog(
              context: context,
              builder: (BuildContext context) {
                return AlertDialog(
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16)),
                  title: const Text(
                    'Submit Assignment',
                    style: TextStyle(fontWeight: FontWeight.w600),
                  ),
                  content: Form(
                    key: formKey,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                                                TextFormField(
                          controller: headingController,
                          decoration: const InputDecoration(
                           border:  OutlineInputBorder(
                          borderRadius: BorderRadius.all(Radius.circular(50)),
                        ),
                            labelText: 'Enter Heading',
                            prefixIcon: Icon(Icons.person),
                          ),
                          validator: (value) {
                            if (value!.isEmpty) {
                              return 'Please Enter Heading';
                            }
                            return null;
                          },
                        ),
const SizedBox(height: 16,),
  
                        ElevatedButton(onPressed: 
                        ( ){
                        pickFile();
                        }
                        , child: const Text("Choose File")),

                      
                      ],
                    ),
                  ),
                  actions: [
                    TextButton(
                      child: const Text('Cancel'),
                      onPressed: () {
                        Navigator.of(context).pop();
                        setState(() {
                          headingController = TextEditingController();
                          descriptionController = TextEditingController();
                        });
                      },
                    ),
                    TextButton(
                            onPressed: () {
                              if (formKey.currentState!.validate()) {
                              upload(docid);
                                Navigator.pop(context);
                                showDialog(
        context: context,
        builder: (BuildContext context) {
          return AlertDialog(
            title: const Text('Alert'),
            content: const Text("Assignment Uploaded"), 
            actions: [
              TextButton(
                onPressed: () {
                  Navigator.pop(context);
                },
                child: const Text('OK'),
              ),
            ],
          );
        },
      );
                              }
                            },
                            child: const Text('Add'),
                          ),
                  ],
                );
              },
            );
  }



  @override
  void initState() {
    mydate = datetoday.toString().substring(0,10);
    fetchdata();
    loadUserName();
    super.initState();
    uploaded = "No File Choosed";
  }
   void fetchdata() async {
    setState(() {
      isLoading = true;
    });
    al.clear();


    final response =
        await FirebaseFirestore.instance.collection("Assignments").where("Department",isEqualTo: widget.departmentName).where("Course",isEqualTo:widget.courseName).where("Semester",isEqualTo:widget.semester).where("Subject",isEqualTo: widget.subjectname).get();

    if (response.docs.isNotEmpty) {
        for (var data1 in response.docs) {
          
          String assigneddocid = data1.id;
                 String departmentname = data1["Department"];
  String coursename = data1["Course"];
  int semesters = data1["Semester"];
  String subject = data1["Subject"];
            String heading = data1["Heading"];
            String description = data1["Description"];
            String uri = data1["downloadurl"];
            String addedon = data1["Addedon"];
            String subjectdocid = data1["subjectdocid"];
            String duedate = data1["Duedate"];
            int maximummarks = data1["maximummarks"];
          final response1 = await FirebaseFirestore.instance.collection("Assignments").doc(assigneddocid).collection("Submitted").where("Assigndocid",isEqualTo: assigneddocid).where("studentdocid",isEqualTo: studentdocid).get();

 if(response1.docs.isNotEmpty){
 setState(() {
        for (var data1 in response1.docs) {
          // String submittedon = data1["Addedon"];
          // String heading = data1["Heading"];
          int marksobtained = data1["marksobtained"];
          String status = data1["status"];
          // String studentname = data1["studentname"];

           

            al.add(getAssignmentdata(assigneddocid,departmentname,coursename,semesters,subject,heading,description,uri,addedon,subjectdocid,duedate,maximummarks,status,marksobtained));
            
          
        }
      });

          }
else {
        
         setState(() {
              al.add(getAssignmentdata(assigneddocid,departmentname,coursename,semesters,subject,heading,description,uri,addedon,subjectdocid,duedate,maximummarks,"Not Submitted",0));
            
         });
          
        
        }
        }
    
    }
    setState(() {
      isLoading = false;
    });
  
}
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(  title: const Text("EDU MOSAIC" , style: TextStyle(color:Colors.white)),
          backgroundColor: const Color.fromRGBO(8, 83, 124, 1),
          centerTitle: true,
           leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () {
            Navigator.of(context).pop();
          },),
        ),
      body: 
      ListView(
        children: [
          Column(
            children: [
                  Padding(
              padding: const EdgeInsets.only(top: 15, left: 15, right: 15),
              child: Container(
                // height: MediaQuery.of(context).size.height * 0.09,
                width: MediaQuery.of(context).size.width * 1.0,
                padding: const EdgeInsets.only(top: 15, left: 15, right: 15,bottom: 15),
                decoration: const BoxDecoration(
                    color: Color.fromARGB(255, 180, 220, 255),
                    borderRadius: BorderRadius.all(Radius.circular(20))),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.center,

                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                          Text("Assignments",
                        style: Theme.of(context).textTheme.titleMedium!.merge(
                              const TextStyle(
                                fontWeight: FontWeight.w700,
                                fontSize: 18.0,
                              ),
                            ),
                      ),
                    
                    const SizedBox(width: 10,),
                    Badge(
                    largeSize: 20,
                      textStyle: const TextStyle(fontSize: 15),
label: Text(al.length.toString()),
backgroundColor: Colors.lightBlue
                    ),
                      ],
                    ),

                  ],
                ),
              ),
            ),
                        isLoading ? const RefreshProgressIndicator() : (al.isEmpty)?
            Padding ( padding: const EdgeInsets.all(16),
            child: Container(
    padding: const EdgeInsets.all(16.0),
    decoration: BoxDecoration(
      borderRadius: BorderRadius.circular(16),
      color: const Color.fromARGB(255, 180, 220, 255),
    ),
    child: const Text(
      'No Assignment Found',
      style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
    ),
  ),
            ):
                     Padding(
                padding: const EdgeInsets.only(
                    left: 22, right: 22, bottom: 22, top: 22),
                child: Column(children: [
                  GridView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount:
                            (MediaQuery.of(context).size.width > 600) ? 4 : 1,
                        mainAxisSpacing: 22,
                        crossAxisSpacing: 22,
                        mainAxisExtent: 240),
                   itemCount: al.length,
                    itemBuilder: (context, i) {
                      return Container(
                        // margin: const EdgeInsets.all(8.0),
                        padding: const EdgeInsets.only(top: 10),
                        decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(16),
                            color: const Color.fromARGB(255, 226, 243, 251),
                            boxShadow: const [
                              BoxShadow(
                                  color: Color.fromARGB(255, 226, 226, 226),
                                  blurRadius: 1,
                                  offset: Offset(1, 3)),
                            ]
                            // Add a border for separation
                            ),
                        child:SingleChildScrollView(
                          child:  Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              al[i].heading,
                              style: const TextStyle(
                                  fontSize: 18, fontWeight: FontWeight.bold),
                            ),
                            const SizedBox(height: 8.0),
                            Text(
                              'Description: ${al[i].description}',
                              style: const TextStyle(fontSize: 14),
                            ),
                             const SizedBox(height: 8.0),
                               Text(
                              'Maximum Marks: ${al[i].maximummarks}',
                              style: const TextStyle(fontSize: 14),
                            ),
                            const SizedBox(height: 8.0),
                            Text(
                              'Added On: ${al[i].addedon}',
                              style: const TextStyle(fontSize: 14),
                            ),
                            const SizedBox(height: 8.0),
                                                        Text(
                              'Due Date: ${al[i].duedate}',
                              style: const TextStyle(fontSize: 14),
                            ),
                            const SizedBox(height: 8.0),
                             Text(
                              'Marks: ${al[i].marksobtained}',
                              style: const TextStyle(fontSize: 14),
                            ),
                            const SizedBox(height: 8.0),
                            Text(
                              'Status: ${al[i].status}',
                              style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold),
                            ),
                            const SizedBox(height: 8.0),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                              children: [
                              //  IconButton(onPressed: (){
                              //    Navigator.push( context, MaterialPageRoute(builder: (context) =>  Viewpdf(uri: al[i].uri,) ));
                              //  }, icon: const Icon(Icons.file_open_outlined)),
IconButton(
  onPressed: () {
    String fileExtension = al[i].uri;
print(fileExtension);
    if (fileExtension.toLowerCase().contains("pdf")) {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => Viewpdf(uri: al[i].uri),
        ),
      );
    } else if (fileExtension.toLowerCase().contains("jpg") || fileExtension.toLowerCase().contains("jpeg")) {
      String imageUrl = al[i].uri;
      showDialog(
        context: context,
        builder: (BuildContext context) {
          return AlertDialog(
            content: SizedBox(
              height: 500,
              width: 500,
              child: Image.network(imageUrl),
            )
          );
        },
      );
    } else {
      showDialog(
        context: context,
        builder: (BuildContext context) {
          return const AlertDialog(
            content: Text('Unsupported file type'),
          );
        },
      );
    }
  },
  icon: const Icon(Icons.open_in_new),
),

                              (al[i].status == "Checked" || al[i].status == "Unchecked") ?  const IconButton(onPressed: null,icon: Icon(Icons.file_upload_outlined))
                               :
                                IconButton(onPressed: (){
                                showmydialog(al[i].docid);
                               }, icon: const Icon(Icons.file_upload_outlined))
                              ],
                            )
                          ],
                        ),
                        ),
                      );
                    },
                  )
                ])),

        ],
      ),
      ],
          )
    );
  }
}

class Chat extends StatefulWidget {
    final String departmentName;
   final String subjectname;
  final String courseName;
  final int semester;
  final String docid;
  
  const Chat({super.key,required this.departmentName,
    required this.courseName,
    required this.semester,required this.subjectname,required this.docid});

  @override
  State<Chat> createState() => _ChatState();
}

class _ChatState extends State<Chat> {
  bool isLoading = false;
  String mydate = "";
  String mytime= "";
  DateTime datetoday = DateTime.now();
  List<String> al =[];
  List<Chatdata> al2 =[];
  List<Chatdata> from =[];
List<Chatdata> to =[];
  String? studentdocid;
  String? userName;
  CollectionReference? chatCollection;
  int messageId = 0;
  TextEditingController chatController = TextEditingController();
  @override
  void initState() {
     mydate = datetoday.toString().substring(0,10);
     mytime = datetoday.toString().substring(11, 19);
     loadUserName();
   fetchAssignteacherdata();
   CollectionReference a1 = FirebaseFirestore.instance.collection('Assignteacher');

a1.snapshots().listen((QuerySnapshot snapshot) { 

     if (snapshot.docs.isNotEmpty) {
          al.clear();
          for (var data in snapshot.docs) {
            String docid = data.id;
          CollectionReference c =   a1.doc(docid).collection("chat");
               
          c.snapshots().listen((QuerySnapshot snapshot) { 
            if(snapshot.docs.isNotEmpty)
            {
              setState(() {
                messageId = snapshot.docs.length;
              });
              print("Chat length: ${snapshot.docs.length}");
              print("---> $messageId");
            }
          });

          }
          isLoading = false;
        }


});
    super.initState();
  }
      Future<void> loadUserName() async {
    SharedPreferences sharedpref = await SharedPreferences.getInstance();
    setState(() {
studentdocid = sharedpref.getString("docid");
userName = sharedpref.getString("userName");
    });
  }

     void fetchAssignteacherdata() async {
    setState(() {
      isLoading = true;
    });
    al.clear();
    final response =
        await FirebaseFirestore.instance.collection("Assignteacher").where("departmentname",isEqualTo: widget.departmentName).where("course",isEqualTo: widget.courseName).where("subject",isEqualTo: widget.subjectname).where("semester",isEqualTo: widget.semester).get();

    if (response.docs.isNotEmpty) {
      setState(() {
        for (var data1 in response.docs) {
         
            String docid = data1.id;
           
            al.add(docid);
          print(docid);
        }
      });
    }
    setState(() {
      isLoading = false;
      fetchmessage();
    });
  }

  void sendMessage() async{
        await FirebaseFirestore.instance.collection("Assignteacher").doc(al[0]).collection("chat").add({
          "message" : chatController.text,
          "from" : studentdocid,
          "to" : al[0],
          "date" : mydate,
          "timestamp" :DateTime.now().microsecondsSinceEpoch,
          
        });

        setState(() {
          chatController = TextEditingController();  
        });
  }


  void fetchmessage() {
   chatCollection = FirebaseFirestore.instance
      .collection("Assignteacher")
      .doc(al[0])
      .collection("chat");

  chatCollection!
  .where("to",isEqualTo:studentdocid)
      .where("from", isEqualTo: al[0])
      .snapshots()
      .listen((QuerySnapshot snapshot) {
     

    if (snapshot.docs.isNotEmpty) {
      setState(() {
        al2.clear();
        from.clear();
        for (var data1 in snapshot.docs) {
          String date = data1["date"];
          String message = data1["message"];
          String msgid = data1["timestamp"].toString();
          from.add(Chatdata(date, message, "teacher", "student", msgid));
        }
          al2 = from+to;
        al2.sort((a, b) => a.msgid.compareTo(b.msgid));
        fetchmessage1();
      });
    }
    else{
      setState(() {
        fetchmessage1();
      });
    }

  });
}


  void fetchmessage1() {
  chatCollection!.where("from",isEqualTo: studentdocid)
      .where("to", isEqualTo: al[0])
      .snapshots()
      .listen((QuerySnapshot snapshot) {
    

    if (snapshot.docs.isNotEmpty) {
      setState(() {
        al2.clear();
        to.clear();
        for (var data1 in snapshot.docs) {
          String date = data1["date"];
          String message = data1["message"];
        String msgid = data1["timestamp"].toString();
          to.add(Chatdata(date, message, "student", "teacher", msgid));
        }
         al2 = from+to;
        al2.sort((a, b) => a.msgid.compareTo(b.msgid));
      });
    }else{
      setState(() {
        fetchmessage();
      });
    }

  });
}


  @override
  Widget build(BuildContext context) {
    return Scaffold(
            appBar: AppBar(  title: const Text("EDU MOSAIC" , style: TextStyle(color:Colors.white)),
          backgroundColor: const Color.fromRGBO(8, 83, 124, 1),
          centerTitle: true,
           leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () {
            Navigator.of(context).pop();
          },),
        ),
      
body: 
    Column(
      children: [
                 Padding(
              padding: const EdgeInsets.only(top: 15, left: 15, right: 15),
              child: Container(
                // height: MediaQuery.of(context).size.height * 0.09,
                width: MediaQuery.of(context).size.width * 1.0,
                padding: const EdgeInsets.only(top: 15, left: 15, right: 15,bottom: 15),
                decoration: const BoxDecoration(
                    color: Color.fromARGB(255, 180, 220, 255),
                    borderRadius: BorderRadius.all(Radius.circular(20))),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.center,

                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                          Text("${widget.subjectname} TEACHER",
                        style: Theme.of(context).textTheme.titleMedium!.merge(
                              const TextStyle(
                                fontWeight: FontWeight.w700,
                                fontSize: 18.0,
                              ),
                            ),
                      ),
                      ],
                    ),

                  ],
                ),
              ),
            ),
          const SizedBox(height: 15,),
            // for (int i = 0; i < al2.length; i++)
            // (al2[i].from == "teacher") ?
Expanded(
            child: ListView.builder(
              itemCount: al2.length,
              itemBuilder: (context, index) {
                return (al2[index].from == "student")
            ?    ListTile(
                  trailing:Column(
  children: [
    Container(
      padding: const EdgeInsets.only(top: 5,left: 15,right : 15, bottom: 5), 
      decoration: BoxDecoration(
        color: const Color.fromARGB(255, 73, 133, 219), 
        borderRadius: BorderRadius.circular(10.0), 
      ),
      child: Column(
        children: [
          Text(
            al2[index].message,
            style: const TextStyle(color: Colors.white),
          ),
           const SizedBox(height: 3,),
          Text(
            al2[index].date,
            style: const TextStyle(color: Colors.white,fontSize: 10), 
          ),
        ],
      ),
    ),
  ],
)
                ) :  ListTile(
                  leading: Column(
  children: [
    Container(
      padding: const EdgeInsets.only(top: 5,left: 15,right : 15, bottom: 5), 
      decoration: BoxDecoration(
        color: const Color.fromARGB(255, 73, 133, 219), 
        borderRadius: BorderRadius.circular(10.0), 
      ),
      child: Column(
        children: [
          Text(
            al2[index].message,
            style: const TextStyle(color: Colors.white),
          ),
           const SizedBox(height: 3,),
          Text(
            al2[index].date,
            style: const TextStyle(color: Colors.white,fontSize: 10), 
          ),
        ],
      ),
    ),
  ],
)
                );
                 },
            ),
          ),
                
Padding(padding: const EdgeInsets.only(left: 15,right: 15,bottom: 15),
child: Row(
  children: [
    Expanded(child: TextFormField(
       decoration: const InputDecoration(
                           border:  OutlineInputBorder(
                          borderRadius: BorderRadius.all(Radius.circular(50)),
                        ),
                            labelText: 'Enter Message',
                            prefixIcon: Icon(Icons.message),
                          ),
      controller: chatController ,
      
    )),
    const SizedBox(width: 6,),
    SizedBox(
       width: MediaQuery.of(context).size.width * 0.15,
      child: ElevatedButton(onPressed: (){
        sendMessage();
      },
        style: ElevatedButton.styleFrom(
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(50.0),
    ), backgroundColor: const Color.fromARGB(255, 18, 134, 196),
       padding: const EdgeInsets.symmetric(
                            horizontal: 20.0, vertical: 20.0),
  ),
       child: const Icon(Icons.send_rounded)),
    )
  ],
),
),

            
      ],
    )
 
    );
  }
}