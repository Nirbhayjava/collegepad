
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:file_picker/file_picker.dart';
// ignore: unused_import
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';

// import 'Studentdata.dart';
import 'Studentdata.dart';
import 'Userdata.dart';
import 'getAssignmentdata.dart';
import 'getassignteacher.dart';
import 'getsubjectsdata.dart';
import 'login.dart';
import 'markattendence.dart';
import 'subjectstudents.dart';
import 'submittedassignmentdata.dart';
import 'test.dart';
import 'viewpdf.dart';
// import 'sendstudentemail.dart';

class Teacherdashboared extends StatefulWidget {
  final SharedPreferences sharedpref;
  const Teacherdashboared({super.key,required this.sharedpref});

  @override
  State<Teacherdashboared> createState() => _TeacherdashboaredState();
}
String? email;
String? userName;
 final GlobalKey<FormState> formKey = GlobalKey<FormState>();
 TextEditingController emailController = TextEditingController();
  TextEditingController oldController = TextEditingController();
 TextEditingController newController = TextEditingController();
class _TeacherdashboaredState extends State<Teacherdashboared> {
  int currentPageIndex = 0;

  @override
  void initState() {
    loadUserName();
    super.initState();
    
  }

  Future<void> loadUserName() async {
    SharedPreferences sharedpref = await SharedPreferences.getInstance();
    setState(() {
userName = sharedpref.getString("userName");
email = sharedpref.getString("email");
    });
  }

void signout(BuildContext context,SharedPreferences sharedpref){
  sharedpref.setBool("isLogged",false);
Navigator.pushReplacement(context, MaterialPageRoute(builder: (_)=>     Loginform(sharedpref: sharedpref)));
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
                     
                      print('Error updating password: $error');
                    }
                  }
                },
                style: ElevatedButton.styleFrom(
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(50.0),
                  ),
                  backgroundColor: const Color.fromARGB(255, 18, 134, 196),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 40.0,
                    vertical: 20.0,
                  ),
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

     int cIndex = 0;

  List<Widget> pages = [const MyHome(), const UserProfile()];
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      home: Scaffold(
        appBar: AppBar(title: const Text("EDU MOSAIC", style: TextStyle(color: Colors.white),),
       backgroundColor: const Color.fromRGBO(8, 83, 124, 1),
        centerTitle: true,
        ),
        drawer: Drawer(child: ListView(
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
)

              ),
             ListTile(
              leading: const Icon(Icons.password_rounded),
              title: const Text ("Change Password"),
              onTap: (){
                showMyDialog();
              }
            ),
              ListTile(
              leading: const Icon(Icons.logout),
              title: const Text ("LogOut"),
              onTap: (){
                signout(context, widget.sharedpref);
              }
            )
          ],
        )),
        //  bottomNavigationBar: BottomNavigationBar(
        //   backgroundColor: const Color.fromARGB(255, 238, 238, 238),
        //     // selectedFontSize: 10,
        //     selectedItemColor:const Color.fromARGB(255, 30, 135, 192),
        //     // selectedIconTheme: const IconThemeData(size: 40),
        //     currentIndex: cIndex,
        //     onTap: (value) {
        //       setState(() {
        //         cIndex = value;
        //       });
        //     },
        //     items: const [
        //       BottomNavigationBarItem(icon: Icon(Icons.home), label: "Home"),
        //       BottomNavigationBarItem(
        //           icon: Icon(
        //             Icons.person,
        //           ),
        //           label: "Profile")
        //     ]),
        body:// pages[cIndex],
         LayoutBuilder(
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
      String? userName;
String? email;
bool isLoading = false;
 List<getassignteacher> al = [];
  @override
  void initState() {
    super.initState();
    loadUserName();
    fetchdata();
  }
  void fetchdata() async {
    setState(() {
      isLoading = true;
    });
    al.clear();
    final response =
        await FirebaseFirestore.instance.collection("Assignteacher").get();

    if (response.docs.isNotEmpty) {
      setState(() {
        for (var data1 in response.docs) {
          if (data1["teacher"] == email) {
            String docid = data1.id;
            String teacher = data1["teacher"];
            String departname = data1["departmentname"];
            String subname = data1["subject"];
            String coursename = data1["course"];
            int semesters = data1["semester"];
            String subjectdocid = data1["subjectdocid"];

            al.add(getassignteacher(docid,teacher,departname,coursename,subname,semesters,subjectdocid));
            
          }
        }
      });
    }
    setState(() {
      isLoading = false;
    });
  }
  
  Future<void> loadUserName() async {
    SharedPreferences sharedpref = await SharedPreferences.getInstance();
    setState(() {
      userName = sharedpref.getString("userName");
email = sharedpref.getString("email");
    });
  }
final List<Map<String,dynamic>> data = [{
  "title":"Attendence",
  "color":const Color(0xffff6968),
  "images":"assets/at.png",
},

     { "title":"Pay Fee",
   "color":const Color.fromARGB(255, 255, 139, 104),
     "images":"assets/fee.png",},
    // { "title":"TimeTable",
    // "color":const Color.fromARGB(255, 255, 139, 104),
    // "images":"assets/tt.png",},
    // { "title":"Ask Douts",
    // "color":const Color.fromARGB(255, 255, 139, 104),
    // "images":"assets/da.png",},
    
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
child: SingleChildScrollView(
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
      // child: Text(
      //   "A Greet welcome to you.",
      //   style: Theme.of(context).textTheme.titleSmall
      // ),
    ),                    
  ],
),
)


),),

 isLoading? const CircularProgressIndicator():
            isLoading? const CircularProgressIndicator():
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
      const Text("Subjects", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),),
 Padding(
                padding: const EdgeInsets.only(
                    left: 22, right: 22, bottom: 22, top: 22),
                child: Column(children: [
                  GridView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount:
                            (MediaQuery.of(context).size.width > 600) ? 4 : 2,
                        mainAxisSpacing: 22,
                        crossAxisSpacing: 22,
                        mainAxisExtent: 130),
                    itemCount: al.length,
                    itemBuilder: (context, i) {
                      return Padding(
                      padding: const EdgeInsets.all(0),
                      child: InkWell(
                        borderRadius: BorderRadius.circular(16),
                        splashColor: const Color.fromARGB(255, 205, 214, 255),
                        onTap: () {
                          Navigator.push(context, MaterialPageRoute(builder: (_)=>  Teachersubject( subjectname : al[i].subjectname,departmentName: al[i].departmentname,
        courseName: al[i].coursename,
        semester: al[i].semesters, subjectdocid : al[i].subjectdocid)));
                        },
                        child: Ink(
                          decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(
                                16.0,
                              ),
                              color: const Color.fromARGB(255, 180, 220, 255),
                              boxShadow: const [
                                BoxShadow(
                                    color: Color.fromARGB(255, 194, 194, 194),
                                    blurRadius: 1,
                                    offset: Offset(1, 3))
                              ]),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                               al[i].subjectname,
                              style: const TextStyle(
                                  fontSize: 16, fontWeight: FontWeight.bold),
                            ),
                            const SizedBox(height: 8.0),
                            Text(
                              'Course: ${al[i].coursename}',
                              style: const TextStyle(fontSize: 14,),
                            ),
                            const SizedBox(height: 8.0),
                            Text(
                              'Department: ${al[i].departmentname}',
                              style: const TextStyle(fontSize: 14, ),
                            ),
                            const SizedBox(height: 8.0),
                            Text(
                              'Semester: ${al[i].semesters.toString()}',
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
List<User1> al = [];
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
  final response = await FirebaseFirestore.instance.collection("Credentials").where("uid",isEqualTo: (uid1)).get();

  if (response.docs.isNotEmpty) { 
    setState(() {
      for (var data1 in response.docs) {
        String docid = data1.id;
            String role = data1["Role"];
            String email = data1["email"];
            String name = data1["name"];
            String uid = data1["uid"];
            int phonenumber = data1["phonenumber"];

      al.add(User1(docid, role, email, name, uid, phonenumber));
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
                //   radius: 70, 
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
                  decoration: const InputDecoration(labelText: 'Occupation', border: OutlineInputBorder( borderRadius: BorderRadius.all(Radius.circular(20)),
    borderSide: BorderSide(
       
        width: 3,
      )
  )),
                  controller: TextEditingController(text: al[i].role),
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

class Teachersubject extends StatefulWidget {
  final String subjectname;
   final String departmentName;
  final String courseName;
  final int semester;
  final String subjectdocid;
  const Teachersubject({super.key, required this.departmentName,
    required this.courseName,
    required this.semester, required this.subjectname, required this.subjectdocid});

  @override
  State<Teachersubject> createState() => TeachersubjectState();
}

class TeachersubjectState extends State<Teachersubject> {
  String? teacherdocid;
    final List<Map<String, dynamic>> data = [
    {
      "title": "Students Queries",
      "color": const Color(0xffff6968),
      "images": "assets/queries.png",
    },
    {
      "title": "Manage Notes",
      "color": const Color.fromARGB(255, 162, 104, 255),
      "images": "assets/notes.png",
    },
    {
  "title":"Mark Attendence",
  "color":const Color(0xffff6968),
  "images":"assets/atten.png",
},
{
      "title": "Manage Assignments",
      "color": const Color(0xffff6968),
      "images": "assets/assign1.png",
    },
   
  ];



 
  
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
home: Scaffold(
   appBar: AppBar(  title: const Text("EDU MOSAIC", style: TextStyle(color: Colors.white),),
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
      Navigator.push( context, MaterialPageRoute(builder: (context) => Subjectstudents(departmentName: widget.departmentName,courseName: widget.courseName,semester: widget.semester,subjectname:widget.subjectname,)));
      break;
    case 1:
      Navigator.push(context, MaterialPageRoute(builder: (_)=>  Notes( subjectname:widget.subjectname,departmentName: widget.departmentName,courseName: widget.courseName,semester: widget.semester,)));
      break;
   case 2:
      Navigator.push(context, MaterialPageRoute(builder: (_)=>  Markattendence( subjectname:widget.subjectname,departmentName: widget.departmentName,courseName: widget.courseName,semester: widget.semester,subjectdocid: widget.subjectdocid)));
      break;
   case 3:  
      Navigator.push(context, MaterialPageRoute(builder: (_)=>   Assignment(subjectname:widget.subjectname,departmentName: widget.departmentName,courseName: widget.courseName,semester: widget.semester,subjectdocid: widget.subjectdocid)));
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
class Notes extends StatefulWidget {
   final String departmentName;
   final String subjectname;
  final String courseName;
  final int semester;
  const Notes({super.key,required this.departmentName,
    required this.courseName,
    required this.semester,required this.subjectname});

  @override
  State<Notes> createState() => NotesState();
}

class NotesState extends State<Notes> {
    TextEditingController headingController = TextEditingController();
   TextEditingController descriptionController = TextEditingController();
  final GlobalKey<FormState> formKey = GlobalKey<FormState>();
  bool isEdit = false;
  String response = "";
  String downloaduri = "";
  bool isLoading = false;
  List<getsubjectsdata> al = [];
  List<Studentdata> al2 = [];
   String? mydocid;

  
  PlatformFile? myfile;
  @override
  void initState() {
    fetchdata();
   sendnotificationtostudents();
    super.initState();
  }
    String searchQuery = '';

  List<getsubjectsdata> getFilteredNotes() {
    return al
        .where((note) =>
            note.heading.toLowerCase().contains(searchQuery.toLowerCase()) ||
            note.description.toLowerCase().contains(searchQuery.toLowerCase()))
        .toList();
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
         if(data1["Subject"]== widget.subjectname){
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
    void deletenotes(String docid) async {
    await FirebaseFirestore.instance
        .collection("SubjectNotes")
        .doc(docid)
        .delete();
       
    fetchdata();
  }
  
  void pickFile() async {
  final result = await FilePicker.platform.pickFiles();

  if (result == null) return;

  setState(() {
    myfile = result.files.first;
    print("----------------------> meri file $myfile");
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
      fileName.toLowerCase().endsWith('.jpeg') ||
      fileName.toLowerCase().endsWith('.jpg') ||
      fileName.toLowerCase().endsWith('.zip');
}
void upload() async {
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
  
  print("------------------> myfilebytes $filesbytes");
 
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
    final ref = FirebaseStorage.instance.ref().child("SubjectNotes").child(myfile!.name);
    
    final uploadTask =  ref.putData(filesbytes);

   final snapshot =  await uploadTask.whenComplete((){});

   final uri = await snapshot.ref.getDownloadURL();

      print(uri);

            await FirebaseFirestore.instance.collection("SubjectNotes").add({
        "Department" : widget.departmentName,
        "Course": widget.courseName,
        "Semester" : widget.semester,
        "Subject": widget.subjectname,
        "Heading": headingController.text,
        "Description": descriptionController.text,
        "downloadurl": uri,
      });

      setState(() {
        headingController.text = ""; 
        descriptionController.text = "";
        fetchdata();
      });
  } catch (error) {
    print(error);
  }
}

String getFileExtension(String fileName) {
  return fileName.split('.').last.toLowerCase();
}
void sendnotificationtostudents () async{
    setState(() {
      isLoading = true;
    });
    al2.clear();
    final response =
        await FirebaseFirestore.instance.collection("Coursestudent").where("departmentname",isEqualTo: widget.departmentName).where("course",isEqualTo: widget.courseName).where("semester",isEqualTo: widget.semester).get();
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
            al2.add(Studentdata(docid,email,name,phonenumber,departmentname,coursename,semesters,uid,rollno,studenttoken,fee));  
        }
      });
    }
    setState(() {
      isLoading = false;
    });
}


   void showmydialog()
  {
     showDialog(
              context: context,
              builder: (BuildContext context) {
                return AlertDialog(
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16)),
                  title: const Text(
                    'Add Notes',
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
                        TextFormField(
                          controller: descriptionController,
                          decoration: const InputDecoration(
                            labelText: 'Enter Description',
                            prefixIcon: Icon(Icons.email),
                          ),
                          validator: (value) {
                            if (value!.isEmpty) {
                              return 'Please enter Description';
                            }
                            return null;
                          },
                        ),
const SizedBox(height: 15,),
                        ElevatedButton(onPressed: 
                        (

                          
                        ){
                          pickFile();
                         //  Navigator.push( context, MaterialPageRoute(builder: (context) =>  const Uploadfiles() ));
                        //   if(kIsWeb){
                        //  // pickFile();
                        //   }
                        //   else{
                        //    // pickFile();
                        //   }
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
                        isEdit = false;
                        setState(() {
                          headingController = TextEditingController();
                          descriptionController = TextEditingController();
                        });
                      },
                    ),
                    TextButton(
                            onPressed: () {
                              if (formKey.currentState!.validate()) {
                              upload();
                                Navigator.pop(context);
                                showDialog(
        context: context,
        builder: (BuildContext context) {
          return AlertDialog(
            title: const Text('Alert'),
            content: const Text("Notes Uploaded"),  
            actions: [
              TextButton(
                onPressed: () {
                    for (int i = 0; i < al2.length; i++){
                                       String fcmToken = al2[i].studenttoken;
                                     Fcm().sendFCMMessage(fcmToken,widget.subjectname,"${headingController.text} Notes Uploaded");
                              }
                  Navigator.pop(context);
                  fetchdata();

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
  Widget build(BuildContext context) {
    return MaterialApp(
home: Scaffold(
   floatingActionButton: FloatingActionButton.extended(
          backgroundColor: const Color.fromARGB(255, 0, 112, 164),
          onPressed: () {
           showmydialog();
          },
          label: const Text("Notes"),
          icon: const Icon(Icons.add),
        ),
  appBar: AppBar(  title: const Text("EDU MOSAIC", style: TextStyle(color: Colors.white),),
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
                          Text("Manage Notes",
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
  padding: const EdgeInsets.only(top: 18,left: 18,right: 18),
  child: TextField(
  onChanged: (value) {
    setState(() {
      searchQuery = value;
    });
  },
  decoration: InputDecoration(
    labelText: 'Search Notes',
    prefixIcon: const Icon(Icons.search),
    border: OutlineInputBorder(
      borderRadius: BorderRadius.circular(20.0), 
    ),
    focusedBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(20.0), 
      borderSide: BorderSide(
        color: Theme.of(context).primaryColor, 
      ),
    ),
  ),
),
),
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
                   itemCount: getFilteredNotes().length,
                    itemBuilder: (context, i) {
                      var filteredNotes = getFilteredNotes();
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
                              filteredNotes[i].heading,
                              style: const TextStyle(
                                  fontSize: 18, fontWeight: FontWeight.bold),
                            ),
                            const SizedBox(height: 8.0),
                            Text(
                              'Description: ${filteredNotes[i].description}',
                              style: const TextStyle(fontSize: 14),
                            ),
                            const SizedBox(height: 8.0),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                              children: [
                                IconButton(
                                  onPressed: () {
                                    if (filteredNotes[i].docid.isNotEmpty) {
                                            showDialog(
        context: context,
        builder: (BuildContext context) {
          return AlertDialog(
            title: const Text('Confirm Deletion'),
            content: const Text('Are you sure you want to delete this Notes?'),
            actions:[
              TextButton(
                child: const Text('Cancel'),
                onPressed: () {
                  Navigator.of(context).pop(); 
                },
              ),
              TextButton(
                child: const Text('Delete'),
                onPressed: () {
                  deletenotes(filteredNotes[i].docid);
                  Navigator.of(context).pop(); 
                },
              ),
            ],
          );
        },
      );
                        
                                    } else {
                                      ScaffoldMessenger.of(context)
                                          .showSnackBar(
                                        const SnackBar(
                                          content: Text('No Record Found'),
                                        ),
                                      );
                                    }
                                  },
                                  icon: const Icon(
                                    Icons.delete,
                                    color: Color.fromARGB(255, 15, 87, 120),
                                  ),
                                ),
                               IconButton(onPressed: (){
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

class Assignment extends StatefulWidget {
    final String departmentName;
   final String subjectname;
  final String courseName;
  final int semester;
  final String subjectdocid;
  const Assignment({super.key,required this.departmentName,
    required this.courseName,
    required this.semester,required this.subjectname,required this.subjectdocid});

  @override
  State<Assignment> createState() => AssignmentState();
}

class AssignmentState extends State<Assignment> {

  List<getAssignmentdata> al = [];
  List<Studentdata> al2 = [];
  bool isEdit = false;
      TextEditingController headingController = TextEditingController();
   TextEditingController descriptionController = TextEditingController();
  final GlobalKey<FormState> formKey = GlobalKey<FormState>();
  TextEditingController dateController = TextEditingController();
  String mydate = "";
  DateTime datetoday = DateTime.now();
bool isLoading = false;
  @override
  void initState() {
     mydate = datetoday.toString().substring(0,10);
     fetchdata();
     sendnotificationtostudents();

    super.initState();
  }

   void fetchdata() async {
    setState(() {
      isLoading = true;
    });
    al.clear();
    final response =
        await FirebaseFirestore.instance.collection("Assignments").get();

    if (response.docs.isNotEmpty) {
      setState(() {
        for (var data1 in response.docs) {
         if(data1["subjectdocid"]== widget.subjectdocid){
            String docid = data1.id;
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
            al.add(getAssignmentdata(docid,departmentname,coursename,semesters,subject,heading,description,uri,addedon,subjectdocid,duedate,maximummarks,"",0)); 
        }
        }
      });
    }
    setState(() {
      isLoading = false;
    });
  }

  PlatformFile? myfile;

  //   void pickFile() async{
  //   final result = await FilePicker.platform.pickFiles();

  //   if(result == null) return;

  //   setState(() {
  //     myfile = result.files.first;
  //     print(myfile);
  //   });
    
  // }
  void pickFile() async {
  final result = await FilePicker.platform.pickFiles();

  if (result == null) return;

  setState(() {
    myfile = result.files.first;
    print(myfile);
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



//   void upload() async {
//    Uint8List filesbytes = myfile!.bytes!;

//   // File f = File(myfile!.path!);

//   try {
//     final ref = FirebaseStorage.instance.ref().child("SubjectAssignments").child("${headingController.text}.png");
    
//     final uploadTask =  ref.putData(filesbytes);

//     await uploadTask.whenComplete(() async {
     
//       final uri = await ref.getDownloadURL();

//       print(uri);

//       await FirebaseFirestore.instance.collection("Assignments").add({
//         "Department" : widget.departmentName,
//         "Course": widget.courseName,
//         "Semester" : widget.semester,
//         "Subject": widget.subjectname,
//         "subjectdocid" : widget.subjectdocid,
//         "Heading": headingController.text,
//         "Description": descriptionController.text,
//         "Addedon":mydate,
//         "Duedate" : dateController.text,
//         "downloadurl": uri,
//       });

//       setState(() {
//         headingController.text = ""; 
//         descriptionController.text = "";
//        // fetchdata();
//       });
//     });
//   } 
  
//   catch (error) {
//     print(error);
//   }
// }
void upload() async {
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
    final ref = FirebaseStorage.instance.ref().child("SubjectAssignments").child("${headingController.text}.${getFileExtension(myfile!.name)}");
    
    final uploadTask =  ref.putData(filesbytes);

    await uploadTask.whenComplete(() async {
      final uri = await ref.getDownloadURL();
      print(uri);

      await FirebaseFirestore.instance.collection("Assignments").add({
        "Department" : widget.departmentName,
        "Course": widget.courseName,
        "Semester" : widget.semester,
        "Subject": widget.subjectname,
        "subjectdocid" : widget.subjectdocid,
        "Heading": headingController.text,
        "Description": descriptionController.text,
        "Addedon": mydate,
        "Duedate" : dateController.text,
        "maximummarks" : 24,
        "downloadurl": uri,
      });

      setState(() {
        headingController.text = ""; 
        descriptionController.text = "";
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

void sendnotificationtostudents () async{
    setState(() {
      isLoading = true;
    });
    al2.clear();
    final response =
        await FirebaseFirestore.instance.collection("Coursestudent").where("departmentname",isEqualTo: widget.departmentName).where("course",isEqualTo: widget.courseName).where("semester",isEqualTo: widget.semester).get();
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
            al2.add(Studentdata(docid,email,name,phonenumber,departmentname,coursename,semesters,uid,rollno,studenttoken,fee));  
        }
      });
    }
    setState(() {
      isLoading = false;
    });
}

   void showmydialog()
  {
     showDialog(
              context: context,
              builder: (BuildContext context) {
                return AlertDialog(
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16)),
                  title: const Text(
                    'Add Assignment',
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
                        const SizedBox(height: 12,),
                        TextFormField(
                          controller: descriptionController,
                          decoration: const InputDecoration(
                            border:  OutlineInputBorder(
                          borderRadius: BorderRadius.all(Radius.circular(50)),
                        ),
                            labelText: 'Enter Description',
                            prefixIcon: Icon(Icons.email),
                          ),
                          validator: (value) {
                            if (value!.isEmpty) {
                              return 'Please enter Description';
                            }
                            return null;
                          },
                        ),

 GestureDetector(
                                        onTap: (

                                        ) async {
                                          final selectedDate =
                                              await showDatePicker(
                                            context: context,
                                            initialDate: DateTime.now(),
                                            firstDate: DateTime.now(),
                                            lastDate: DateTime(DateTime.now().year, DateTime.now().month + 2, 0),
                                          );
                                          if (selectedDate != null) {
                                            setState(() {
                                              dateController.text = selectedDate
                                                  .toIso8601String()
                                                  .split("T")[0];
                                            });
                                             
                                          }
                                        },
                                        child: AbsorbPointer(
                                          child:  Padding(
                    padding: const EdgeInsets.all(16.0), 
                    child: TextFormField(
                      keyboardType: TextInputType.datetime,
                      controller: dateController,
                      cursorColor: Colors.red,
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return "Date Required";
                        }
                        return null;
                      },
                      decoration: const InputDecoration(
                        focusedBorder: OutlineInputBorder(
                          borderSide: BorderSide(color: Colors.orange),
                        ),
                        filled: true,
                        hintText: "Set Due Date ",
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.all(Radius.circular(50)),
                        ),
                        prefixIcon: Icon(Icons.date_range),
                        
                      ),
                    ),
                                        ),
                                      ),
    ),
  
                        ElevatedButton(onPressed: 
                        (

                          
                        ){
                          // Navigator.push( context, MaterialPageRoute(builder: (context) =>  const Uploadfiles() ));
                        //   if(kIsWeb){
                        //  // pickFile();
                        //   }
                        //   else{
                        //    // pickFile();
                        //   }
                        pickFile();
                        }
                        , child: const Text("Choose File")),
  //                        const SizedBox(height: 10,),
  //                          ElevatedButton(onPressed: (){
  //   upload();
  // }, child: const Text("Upload"))
                      ],
                    ),
                  ),
                  actions: [
                    TextButton(
                      child: const Text('Cancel'),
                      onPressed: () {
                        Navigator.of(context).pop();
                        isEdit = false;
                        setState(() {
                          headingController = TextEditingController();
                          descriptionController = TextEditingController();
                        });
                      },
                    ),
                    TextButton(
                            onPressed: () {
                              if (formKey.currentState!.validate()) {
                              upload();
                               for (int i = 0; i < al2.length; i++){
                                       String fcmToken = al2[i].studenttoken;                                 
                                     Fcm().sendFCMMessage(fcmToken,widget.subjectname,"${headingController.text} Uploaded");
                                      // String studentemail = al2[i].email;
                                      // sendstudentassignmentmail().sendassignmentmail(studentemail,widget.subjectname,dateController.text);
                              }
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
      void deleteassignment(String docid) async {
    await FirebaseFirestore.instance
        .collection("Assignments")
        .doc(docid)
        .delete();
       
    fetchdata();
  }


  @override
  Widget build(BuildContext context) {
    return Scaffold(
         floatingActionButton: FloatingActionButton.extended(
          backgroundColor: const Color.fromARGB(255, 0, 112, 164),
          onPressed: () {
           showmydialog();
          },
          label: const Text("Assignment"),
          icon: const Icon(Icons.add),
        ),
        appBar: AppBar(  title: const Text("EDU MOSAIC", style: TextStyle(color: Colors.white),),
          backgroundColor: const Color.fromRGBO(8, 83, 124, 1),
          centerTitle: true,
           leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () {
            Navigator.of(context).pop();
          },),
        ),
body: ListView(
  children:  [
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
                          Text("Manage Assignments",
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
                        mainAxisExtent: 200),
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
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                              children: [
                                IconButton(
                                  onPressed: () {
                                    if (al[i].docid.isNotEmpty) {
                                            showDialog(
        context: context,
        builder: (BuildContext context) {
          return AlertDialog(
            title: const Text('Confirm Deletion'),
            content: const Text('Are you sure you want to delete this Assignment?'),
            actions:[
              TextButton(
                child: const Text('Cancel'),
                onPressed: () {
                  Navigator.of(context).pop(); 
                },
              ),
              TextButton(
                child: const Text('Delete'),
                onPressed: () {
                  deleteassignment(al[i].docid);
                  Navigator.of(context).pop(); 
                },
              ),
            ],
          );
        },
      );
                        
                                    } else {
                                      ScaffoldMessenger.of(context)
                                          .showSnackBar(
                                        const SnackBar(
                                          content: Text('No Record Found'),
                                        ),
                                      );
                                    }
                                  },
                                  icon: const Icon(
                                    Icons.delete,
                                    color: Color.fromARGB(255, 15, 87, 120),
                                  ),
                                ),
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

    IconButton(onPressed: (){
                                 Navigator.push( context, MaterialPageRoute(builder: (context) => Submittedassignments(subjectname:widget.subjectname,departmentName: widget.departmentName,courseName: widget.courseName,semester: widget.semester,subjectdocid: widget.subjectdocid,assigndocid: al[i].docid,) ));
                               }, icon: const Icon(Icons.view_headline)),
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
    );
  }
}
class Submittedassignments extends StatefulWidget {
      final String departmentName;
   final String subjectname;
  final String courseName;
  final int semester;
  final String subjectdocid;
  final String assigndocid;
  const Submittedassignments({super.key,required this.departmentName,
    required this.courseName,
    required this.semester,required this.subjectname,required this.subjectdocid,required this.assigndocid});

  @override
  State<Submittedassignments> createState() => _SubmittedassignmentsState();
}

class _SubmittedassignmentsState extends State<Submittedassignments> {

List<Submittedassignmentdata> al =[];
      TextEditingController statusController = TextEditingController();
   TextEditingController marksController = TextEditingController();
   final GlobalKey<FormState> formKey = GlobalKey<FormState>();
bool isLoading = false;
  @override
  void initState() {
   getsubbmittedassignment();
    super.initState();
  }
  void getsubbmittedassignment() async{
    al.clear();
final response1 = await FirebaseFirestore.instance.collection("Assignments").doc(widget.assigndocid).collection("Submitted").get();

    if (response1.docs.isNotEmpty) {
      setState(() {
        for (var data1 in response1.docs) {
          String docid = data1.id;
          String submittedon = data1["Addedon"];
          String heading = data1["Heading"];
          int marksobtained = data1["marksobtained"];
          String status = data1["status"];
          String studentname = data1["studentname"];
          String uri = data1["downloadurl"];

           

            al.add(Submittedassignmentdata(docid,submittedon,heading, marksobtained,status,studentname,uri)); 
          
        }
      });
    }
  }

   void update(String docid) async {
    await FirebaseFirestore.instance.collection("Assignments").doc(widget.assigndocid).collection("Submitted").doc(docid).update({
      "status": "Checked",
      "marksobtained": int.parse(marksController.text),
    });
    setState(() {
      marksController.text = ""; 
      getsubbmittedassignment();
    });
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
                    'Submit Marks',
                    style: TextStyle(fontWeight: FontWeight.w600),
                  ),
                  content: Form(
                    key: formKey,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                                                TextFormField(
                                                  inputFormatters: [
                            FilteringTextInputFormatter.digitsOnly
                          ],
                          controller: marksController,
                          decoration: const InputDecoration(
                           border:  OutlineInputBorder(
                          borderRadius: BorderRadius.all(Radius.circular(50)),
                        ),
                            labelText: 'Enter Marks',
                            prefixIcon: Icon(Icons.event_note_sharp),
                          ),
                          validator: (value) {
                            if (value!.isEmpty) {
                              return 'Please Enter Marks';
                            }
                            return null;
                          },
                        ),
const SizedBox(height: 10,),
                      ],
                    ),
                  ),
                  actions: [
                    TextButton(
                      child: const Text('Cancel'),
                      onPressed: () {
                        Navigator.of(context).pop();
                        setState(() {
                          marksController = TextEditingController();
                        });
                      },
                    ),
                    TextButton(
                            onPressed: () {
                              if (formKey.currentState!.validate()) {
                            //  upload(docid);
                            update(docid);
                                Navigator.pop(context);
                                showDialog(
        context: context,
        builder: (BuildContext context) {
          return AlertDialog(
            title: const Text('Alert'),
            content: const Text("Assignment Marks Uploaded"), 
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
                            child: const Text('Upload'),
                          ),
                  ],
                );
              },
            );
  }





  @override
  Widget build(BuildContext context) {
    return Scaffold(
       appBar: AppBar(  title: const Text("EDU MOSAIC", style: TextStyle(color: Colors.white),),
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
                          Text("Submitted Assignments",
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
                        mainAxisExtent: 180),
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
                            
                            ),
                        child: 
                        SingleChildScrollView(child:
                        Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              al[i].studentname,
                              style: const TextStyle(
                                  fontSize: 18, fontWeight: FontWeight.bold),
                            ),
                            const SizedBox(height: 8.0),
                            Text(
                              'Submiited on: ${al[i].submittedon}',
                              style: const TextStyle(fontSize: 14),
                            ),
                            const SizedBox(height: 8.0),
                            Text(
                              'Heading: ${al[i].heading}',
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
                              style: const TextStyle(fontSize: 14),
                            ),
                            Row( 
                              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                              children: [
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
),                       (al[i].status == "Checked") ?  const IconButton(onPressed: null,icon: Icon(Icons.file_open_outlined))
                               :
                                 IconButton(onPressed: (){
                                showmydialog(al[i].docid);
                               }, icon: const Icon(Icons.file_open_outlined)),
                              ],
                            )
                          ],
                        ),
                        ),
                      );
                    },
                  )
                ]))
      ],
    )
  ],
),
    );
  }
}

