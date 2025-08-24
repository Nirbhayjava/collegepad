// ignore_for_file: non_constant_identifier_names

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'Assignteacherdata.dart';
import 'Coursedata.dart';
import 'Notificationtab.dart';
import 'Ntdatastudent.dart';
import 'Studentdata.dart';
import 'Subjectdata.dart';
import 'Teachers.dart';
import 'Userdata.dart';
import 'counts.dart';
import 'deparmentdata.dart';
import 'login.dart';
import 'notificationdata.dart';
import 'sendemail.dart';
import 'sendstudentemail.dart';
import 'test.dart';

class Admindashboard extends StatefulWidget {
  final SharedPreferences sharedpref;
  const Admindashboard({super.key, required this.sharedpref});

  @override
  State<Admindashboard> createState() => _AdmindashboardState();
}

class _AdmindashboardState extends State<Admindashboard> {
  int currentPageIndex = 0;


  void signout(BuildContext context, SharedPreferences sharedpref) {
    sharedpref.setBool("isLogged", false);
    Navigator.pushReplacement(context,
        MaterialPageRoute(builder: (_) => Loginform(sharedpref: sharedpref)));
  }


  int cIndex = 0;

  List<Widget> pages = [
    const MyHome(),
    const AddTeacher(),
     const Deparment(),
   const Addcourse(),
   const UserProfile()
  ];
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      
      home: Scaffold(
     
        appBar: AppBar(
          title: const Text("EDU MOSAIC", style: TextStyle(color: Colors.white)),
          backgroundColor: const Color.fromRGBO(8, 83, 124, 1),
          centerTitle: true,
        ),
        drawer: Drawer(
            child: ListView(
          children: [
            const SizedBox(
                height: 70,
                width: double.infinity,
                child: DrawerHeader(
                  decoration:
                      BoxDecoration(color: Color.fromRGBO(8, 83, 124, 1)),
                  child: Row(
                    children: [
                      Icon(Icons.person_2_rounded,
                          color: Colors.white, size: 24),
                      SizedBox(width: 16),
                      Text(
                        'Hello Admin',
                        style: TextStyle(color: Colors.white, fontSize: 20),
                      ),
                    ],
                  ),
                )),
           
            ListTile(
                leading: const Icon(Icons.logout),
                title: const Text("LogOut"),
                onTap: () {
                  signout(context, widget.sharedpref);
                })
          ],
        )),
        // bottomNavigationBar: BottomNavigationBar(
        //     backgroundColor: const Color.fromARGB(255, 238, 238, 238),
            
        //     // selectedFontSize: 10,
        //     selectedItemColor: Colors.black,
        //     // selectedIconTheme: const IconThemeData(size: 40),
        //     unselectedItemColor: const Color.fromARGB(255, 4, 92, 139),
        //   //  unselectedLabelStyle: const TextStyle(color: Colors.black),
        //     currentIndex: cIndex,
        //     onTap: (value) {
        //       setState(() {
        //         cIndex = value;
        //       });
        //     },
        //     items: const [
        //       BottomNavigationBarItem(icon: Icon(Icons.home), label: "Home"),
        //       BottomNavigationBarItem(
        //           icon: Icon(Icons.person_2), label: "Teachers"),
        //            BottomNavigationBarItem(icon: Icon(Icons.school), label: "Deparments"),
        //              BottomNavigationBarItem(icon: Icon(Icons.subject), label: "Courses"),
                    
        //       BottomNavigationBarItem(
        //           icon: Icon(
        //             Icons.person,
        //           ),
        //           label: "Profile"),
                 
        //     ]),
        body: // pages[cIndex],
        LayoutBuilder(
          builder: (context, constraints) {
            if (constraints.maxWidth > 700) {
              // Use NavigationRail
              return Row(
                children: [
                  NavigationRail(
                    selectedIndex: cIndex,
                    onDestinationSelected: (index) {
                      setState(() {
                        cIndex = index;
                      });
                    },
                    labelType: NavigationRailLabelType.selected,
                    destinations: const [
                      NavigationRailDestination(
                        icon: Icon(Icons.home),
                        label: Text('Home'),
                      ),
                      NavigationRailDestination(
                        icon: Icon(Icons.person_2),
                        label: Text('Teachers'),
                      ),
                      NavigationRailDestination(
                        icon: Icon(Icons.school),
                        label: Text('Departments'),
                      ),
                      NavigationRailDestination(
                        icon: Icon(Icons.subject),
                        label: Text('Courses'),
                      ),
                      NavigationRailDestination(
                        icon: Icon(Icons.person),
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
              // Use BottomNavigationBar
              return Column(
                children: [
                Expanded(child: pages[cIndex]),
                BottomNavigationBar(
                backgroundColor: const Color.fromARGB(255, 238, 238, 238),
                selectedItemColor: Colors.black,
                unselectedItemColor: const Color.fromARGB(255, 4, 92, 139),
                currentIndex: cIndex,
                onTap: (value) {
                  setState(() {
                    cIndex = value;
                  });
                },
                items: const [
                  BottomNavigationBarItem(icon: Icon(Icons.home), label: "Home"),
                  BottomNavigationBarItem(
                      icon: Icon(Icons.person_2), label: "Teachers"),
                  BottomNavigationBarItem(
                      icon: Icon(Icons.school), label: "Departments"),
                  BottomNavigationBarItem(
                      icon: Icon(Icons.subject), label: "Courses"),
                  BottomNavigationBarItem(
                      icon: Icon(Icons.person), label: "Profile"),
                ],
              )
              ],);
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
  State<MyHome> createState() => MyHomeState();
}

class MyHomeState extends State<MyHome> {
    String? userName;
    bool isLoading = false;
    List<Counts> al=[];
  @override
  void initState() {
    super.initState();
  fetch();

    loadUserName();
  }

  Future<void> fetch() async {
    setState(() {
      isLoading = true;
    });
    CollectionReference test =
        FirebaseFirestore.instance.collection("Counts");
    test.snapshots().listen((QuerySnapshot snapshot) {
      setState(() {
        if (snapshot.docs.isNotEmpty) {
          al.clear();
          for (var data in snapshot.docs) {
            String docid = data.id;
            int teachercount = data["teachercount"];
            int deparmentcount = data["Departmentcount"];
            int coursecount = data["coursecount"];
            al.add(Counts(docid,teachercount,deparmentcount,coursecount));
          }
          isLoading = false;
        }
      });
    });
  }


  Future<void> loadUserName() async {
    SharedPreferences sharedpref = await SharedPreferences.getInstance();
    setState(() {
      userName = sharedpref.getString("userName");
    });
  }
  
  final List<Map<String, dynamic>> data = [
    {
      "title": "Add Subject",
      "color": const Color(0xffff6968),
      "images": "assets/bba.png",
    },
    {
      "title": "Notifications",
      "color": const Color.fromARGB(255, 162, 104, 255),
      "images": "assets/noti.png",
    },
    {
      "title": "Assign Teacher",
      "color": Colors.indigoAccent.shade100,
      "images": "assets/assign.png",
    },
    {
      "title": "Manage Students",
      "color": const Color.fromARGB(255, 255, 139, 104),
      "images": "assets/ms.png",
    },
  ];

  
   void show(BuildContext context)
 {
  showModalBottomSheet(
    backgroundColor: Colors.transparent,
    context: context, builder: (context){
    return Column(
      children: [
        IconButton(onPressed: (){
          Navigator.pop(context);
        }, icon: const Icon(Icons.close)),
const SizedBox(height: 20),

Column(
  children: [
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
      Navigator.push( context, MaterialPageRoute(builder: (context) => const Addsubject()));
      break;
    case 1:
      Navigator.push(context, MaterialPageRoute(builder: (_)=>  TabDemo1()));
      break;
    case 2:
      Navigator.push(context, MaterialPageRoute(builder: (_)=> const AssignTeacher()));
      break;
    case 3:
    Navigator.push(context, MaterialPageRoute(builder: (_)=> const Addstudents()));
      break;
  }
                        },
                        child: Ink(
                          decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(
                                16.0,
                              ),
                              color: const Color.fromARGB(255, 239, 250, 255),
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
    );
  });
 }
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      
        floatingActionButton: FloatingActionButton.extended(
          backgroundColor: const Color.fromARGB(255, 0, 112, 164),
          onPressed: () {
           show(context);
          },
          label: const Text("More"),
          
        ),
      body: ListView(children: [
        Column(children: [
          Padding(
            padding: const EdgeInsets.only(top: 15, left: 15, right: 15),
            child: Container(
              height: MediaQuery.of(context).size.height * 0.123,
              width: MediaQuery.of(context).size.width * 1.0,
              padding: const EdgeInsets.only(top: 15, left: 15, right: 15),
              decoration: const BoxDecoration(
                  color: Color.fromARGB(255, 180, 220, 255),
                  borderRadius: BorderRadius.all(Radius.circular(20))),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(
                    padding: const EdgeInsets.only(top: 3, left: 5, bottom: 15),
                    child: Text(
                      "Welcome $userName !!",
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
          const SizedBox(height: 10,),
           for (int i = 0; i < al.length; i++)
                       Container(
                         margin: const EdgeInsets.only(top: 15,left: 22,right: 22,bottom: 15),
                        padding: const EdgeInsets.only(top: 15,bottom: 15),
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
                        child:Row(
  mainAxisAlignment: MainAxisAlignment.center,
  children: [
    Image.asset(
      "assets/stats.png",
      height: 40,
      width: 40,
    ),
    const SizedBox(width: 40), 
    // Column(
    //   mainAxisAlignment: MainAxisAlignment.center,
    //   children: [
    //     Text(
    //       'Total Teachers: ${al[i].teachercount.toString()}',
    //       style: const TextStyle(
    //         fontSize: 18,
    //       ),
    //     ),
    //     const SizedBox(height: 10),
    //     Text(
    //       'Total Courses: ${al[i].coursecount.toString()}',
    //       style: const TextStyle(
    //         fontSize: 18,
    //       ),
    //     ),
    //     const SizedBox(height: 10),
    //     Text(
    //       'Total Departments: ${al[i].Departmentcount.toString()}',
    //       style: const TextStyle(
    //         fontSize: 18,
    //       ),
    //     ),
    //   ],
    // ),
    Column(
  mainAxisAlignment: MainAxisAlignment.center,
  children: [
     const SizedBox(height: 10,),
    Container(
      width: 180,
   //   margin: const EdgeInsets.all(15.0),
      padding: const EdgeInsets.only(top: 15, bottom: 15,left: 15),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        color: const Color.fromARGB(255, 180, 220, 255),
        boxShadow: const [
          BoxShadow(
            color: Color.fromARGB(255, 226, 226, 226),
            blurRadius: 1,
            offset: Offset(1, 3),
          ),
        ],
      ),
      child: Text(
        'Total Teachers: ${al[i].teachercount.toString()}',
        style: const TextStyle(
          fontSize: 18,
        ),
      ),
    ),
   // const SizedBox(height: 10),
    Container(
      width: 180,
      margin: const EdgeInsets.all(15.0),
      padding: const EdgeInsets.only(top: 15, bottom: 15,left: 15),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        color: const Color.fromARGB(255, 180, 220, 255),
        boxShadow: const [
          BoxShadow(
            color: Color.fromARGB(255, 226, 226, 226),
            blurRadius: 1,
            offset: Offset(1, 3),
          ),
        ],
      ),
      child: Text(
        'Total Courses: ${al[i].coursecount.toString()}',
        style: const TextStyle(
          fontSize: 18,
        ),
      ),
    ),
    
    Container(
      width: 200,
     // margin: const EdgeInsets.all(15.0),
      padding: const EdgeInsets.only(top: 15, bottom: 15,left: 15),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        color: const Color.fromARGB(255, 180, 220, 255),
        boxShadow: const [
          BoxShadow(
            color: Color.fromARGB(255, 226, 226, 226),
            blurRadius: 1,
            offset: Offset(1, 3),
          ),
        ],
      ),
      child: Text(
        'Total Departments: ${al[i].Departmentcount.toString()}',
        style: const TextStyle(
          fontSize: 18,
        ),
      ),
    ),
    const SizedBox(height: 10,)
  ],
)

  ],
)
                      ),
        ]),
      ]),
    );
  }
}

class AddTeacher extends StatefulWidget {
  const AddTeacher({super.key});

  @override
  State<AddTeacher> createState() => _AddTeacherState();
}

class _AddTeacherState extends State<AddTeacher> {
  TextEditingController nameController = TextEditingController();
  TextEditingController emailController = TextEditingController();
  TextEditingController phoneController = TextEditingController();
   TextEditingController passwordController = TextEditingController();
  final GlobalKey<FormState> formKey = GlobalKey<FormState>();
  bool isEdit = false;
  String? mydocid;

  @override
  void initState() {
    fetchdata();
   
    super.initState();
  }
  String searchQuery = '';

List<Teachers> getFilteredTeachers() {
  return al
      .where((teacher) =>
          teacher.name.toLowerCase().contains(searchQuery.toLowerCase()) ||
          teacher.email.toLowerCase().contains(searchQuery.toLowerCase()))
      .toList();
}
bool isLoading = false;
  List<Teachers> al = [];
  void addteachertofirebase() async {
     final teacherCred = await FirebaseAuth.instance
          .createUserWithEmailAndPassword(
              email: emailController.text, password: passwordController.text);
if(teacherCred.user!.uid.isNotEmpty){
// ignore: unused_local_variable
    final response =
        await FirebaseFirestore.instance.collection("Credentials").add({
      "Role": "Teacher",
      "uid": FirebaseAuth.instance.currentUser!.uid,
      "name": nameController.text,
      "email": emailController.text,
      "phonenumber": int.parse(phoneController.text),
    });
    setState(() {
      nameController = TextEditingController();
      emailController = TextEditingController();
      phoneController = TextEditingController();
       incrementTeacherCount();
      fetchdata();
    });
}
  } 

void incrementTeacherCount() async {
  final countDoc = await FirebaseFirestore.instance.collection("Counts").doc("6y48U3Iisudj4ttZcMYE").get();
  final currentCount = countDoc.data()?["teachercount"] as int;
  final newCount = currentCount + 1;

  await FirebaseFirestore.instance.collection("Counts").doc("6y48U3Iisudj4ttZcMYE").update({
    "teachercount": newCount,
  });
}
void decrementTeacherCount() async {
  final countDoc = await FirebaseFirestore.instance.collection("Counts").doc("6y48U3Iisudj4ttZcMYE").get();
  final currentCount = countDoc.data()?["teachercount"] as int;

  if (currentCount > 0) {
    final newCount = currentCount - 1;

    await FirebaseFirestore.instance.collection("Counts").doc("6y48U3Iisudj4ttZcMYE").update({
      "teachercount": newCount,
    });
  }
}


  

  void fetchdata() async {
    setState(() {
      isLoading = true;
    });
    al.clear();
    final response =
        await FirebaseFirestore.instance.collection("Credentials").get();

    if (response.docs.isNotEmpty) {
      setState(() {
        for (var data1 in response.docs) {
          if (data1["Role"] == "Teacher") {
            String docid = data1.id;
            String role = data1["Role"];
            String email = data1["email"];
            String name = data1["name"];
            String uid = data1["uid"];
            int phonenumber = data1["phonenumber"];

            al.add(Teachers(docid, role, email, name, uid, phonenumber));
            
          }
        }
      });
    }
    setState(() {
      isLoading = false;
    });
  }

  void deleteteacher(String docid) async {
    await FirebaseFirestore.instance
        .collection("Credentials")
        .doc(docid)
        .delete();
        decrementTeacherCount();
    fetchdata();
  }

  void update() async {
    await FirebaseFirestore.instance
        .collection("Credentials")
        .doc(mydocid)
        .update({
      "name": nameController.text,
      "email": emailController.text,
      "phonenumber": int.parse(phoneController.text),
    });
    setState(() {
      isEdit = false;
      nameController = TextEditingController();
      phoneController = TextEditingController();
      emailController = TextEditingController();
      passwordController = TextEditingController();
      fetchdata();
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
                    'Add Teacher',
                    style: TextStyle(fontWeight: FontWeight.w600),
                  ),
                  content: Form(
                    key: formKey,
                    child: SingleChildScrollView(
                      child:  Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        TextFormField(
                          controller: nameController,
                          decoration: const InputDecoration(
                            labelText: 'Enter Name',
                            prefixIcon: Icon(Icons.person),
                          ),
                          validator: (value) {
                            if (value!.isEmpty) {
                              return 'Please Enter Name';
                            }
                            return null;
                          },
                        ),
                        TextFormField(
                          controller: emailController,
                          decoration: const InputDecoration(
                            labelText: 'Enter Email',
                            prefixIcon: Icon(Icons.email),
                          ),
                          validator: (value) {
                            if (value!.isEmpty) {
                              return 'Please enter an email';
                            }
                            return null;
                          },
                        ),
                      TextFormField(
  obscureText: true,
  controller: passwordController,
  decoration: const InputDecoration(
    labelText: 'Enter Password',
    prefixIcon: Icon(Icons.password),
  ),
  validator: (value) {
    if (value!.isEmpty) {
      return 'Please enter a password';
    } else if (value.length < 6) {
      return 'Password must be at least 6 characters';
    }
    return null;
  },
),

                        TextFormField(
                          inputFormatters: [
                            FilteringTextInputFormatter.digitsOnly
                          ],
                          controller: phoneController,
                          decoration: const InputDecoration(
                            labelText: 'Enter Phone Number',
                            prefixIcon: Icon(Icons.phone),
                          ),
                          validator: (value) {
                            if (value!.isEmpty) {
                              return 'Please Phone Number';
                            }else if (value.length != 10){
return "Enter a valid 10-digit phone number";
                }
                            return null;
                          },
                        ),
                      ],
                    ),
                    )
                  ),
                  actions: [
                    TextButton(
                      child: const Text('Cancel'),
                      onPressed: () {
                        Navigator.of(context).pop();
                        isEdit = false;
                        setState(() {
                          nameController = TextEditingController();
                          phoneController = TextEditingController();
                          passwordController = TextEditingController();
                          emailController = TextEditingController();
                        });
                      },
                    ),
                    isEdit
                        ? TextButton(
                            onPressed: () {
                              if (formKey.currentState!.validate()) {
                                update();
                                Navigator.pop(context);
                              }
                            },
                            child: const Text('Update to Firebase'),
                          )
                        : TextButton(
                            onPressed: () {
                              if (formKey.currentState!.validate()) {
                                addteachertofirebase();
                                sendEmail().sendcredentials(emailController.text, passwordController.text);
                                Navigator.pop(context);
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
    return Scaffold(
        floatingActionButton: FloatingActionButton.extended(
          backgroundColor: const Color.fromARGB(255, 0, 112, 164),
          onPressed: () {
           showmydialog();
          },
          label: const Text("Teacher"),
          icon: const Icon(Icons.add),
        ),
        body: ListView(children: [
          Column(children: [
            
             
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
                          Text("Manage Teachers",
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
            Padding(
  padding: const EdgeInsets.only(top: 18,left: 18,right: 18),
  child: TextField(
  onChanged: (value) {
    setState(() {
      searchQuery = value;
    });
  },
  decoration: InputDecoration(
    labelText: 'Search Teachers',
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
                        mainAxisExtent: 150),
                     itemCount: getFilteredTeachers().length,
                    itemBuilder: (context, i) {
                      var filteredTeachers = getFilteredTeachers();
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
                              filteredTeachers[i].name,
                              style: const TextStyle(
                                  fontSize: 18, fontWeight: FontWeight.bold),
                            ),
                            const SizedBox(height: 8.0),
                            Text(
                              'Phone: ${filteredTeachers[i].phonenumber.toString()}',
                              style: const TextStyle(fontSize: 14),
                            ),
                            const SizedBox(height: 8.0),
                            Text(
                              'Email: ${filteredTeachers[i].email}',
                              style: const TextStyle(fontSize: 14),
                            ),
                            const SizedBox(height: 8.0),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                              children: [
                                IconButton(
                                  onPressed: () {
                                    if (filteredTeachers[i].docid.isNotEmpty) {
                                            showDialog(
        context: context,
        builder: (BuildContext context) {
          return AlertDialog(
            title: const Text('Confirm Deletion'),
            content: const Text('Are you sure you want to delete this Teacher?'),
            actions: <Widget>[
              TextButton(
                child: const Text('Cancel'),
                onPressed: () {
                  Navigator.of(context).pop(); 
                },
              ),
              TextButton(
                child: const Text('Delete'),
                onPressed: () {
                  deleteteacher(filteredTeachers[i].docid);
                  
                    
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
                                       isEdit = true;
                                      setState(() {
                                        nameController.text = filteredTeachers[i].name;
                                        emailController.text = filteredTeachers[i].email;
                                        phoneController.text =
                                            filteredTeachers[i].phonenumber.toString();
                                       
                                        mydocid = filteredTeachers[i].docid;
                                        showmydialog();
                                      });
                                    },
                                    icon: const Icon(
                                      Icons.edit,
                                      color: Color.fromARGB(255, 15, 87, 120),
                                    )),
                              ],
                            )
                          ],
                        ),
                      );
                    },
                  )
                ]))
          ]),
        ]));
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
  //final userd = FirebaseAuth.instance.currentUser;
  final respon = await FirebaseFirestore.instance.collection("Credentials").where("uid",isEqualTo: (uid1!)).get();

  if (respon.docs.isNotEmpty) { 
    setState(() {
      for (var data2 in respon.docs) {
        String docid = data2.id;
            String role = data2["Role"];
            String email = data2["email"];
            String name = data2["name"];
            String uid = data2["uid"];
            int phonenumber = int.parse(data2["phonenumber"]);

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
                    color: Color.fromARGB(255, 213, 235, 255),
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
                 const SizedBox(height: 10,),
                const CircleAvatar(
                  backgroundImage: AssetImage("assets/taa.png"),
                 //backgroundColor: Colors.blue,
                  radius: 70, 
                ),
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
class Deparment extends StatefulWidget {
  const Deparment({super.key});

  @override
  State<Deparment> createState() => _DeparmentState();
}

class _DeparmentState extends State<Deparment> {
   TextEditingController departnameController = TextEditingController();
  TextEditingController hodController = TextEditingController();
  TextEditingController hodphoneController = TextEditingController();
  // TextEditingController passwordController = TextEditingController();
  final GlobalKey<FormState> formKey = GlobalKey<FormState>();
   bool isEdit = false;
bool isLoading = false;
 String? mydocid;
 List<Deparmentdata> al = [];
   String searchQuery = '';

  List<Deparmentdata> getFilteredDepartments() {
    return al
        .where((department) =>
            department.departmentname.toLowerCase().contains(searchQuery.toLowerCase()))
        .toList();
  }
   @override
  void initState() {
    fetchdata();
    super.initState();
  }
     void addepartmenttofirebase() async {
// ignore: unused_local_variable
    final response =
        await FirebaseFirestore.instance.collection("Department").add({
      "hodname": hodController.text,
      "departmentname": departnameController.text,
      "phonenumber": int.parse(hodphoneController.text),
    });
    setState(() {
      hodController = TextEditingController();
      departnameController = TextEditingController();
      hodController = TextEditingController();
      incrementDepartmentCount();
      fetchdata();
    });

  }
void incrementDepartmentCount() async {
  final countDoc = await FirebaseFirestore.instance.collection("Counts").doc("6y48U3Iisudj4ttZcMYE").get();
  final currentCount = countDoc.data()?["Departmentcount"] as int;
  final newCount = currentCount + 1;

  await FirebaseFirestore.instance.collection("Counts").doc("6y48U3Iisudj4ttZcMYE").update({
    "Departmentcount": newCount,
  });
}
void decrementDepartmentCount() async {
  final countDoc = await FirebaseFirestore.instance.collection("Counts").doc("6y48U3Iisudj4ttZcMYE").get();
  final currentCount = countDoc.data()?["Departmentcount"] as int;

  if (currentCount > 0) {
    final newCount = currentCount - 1;

    await FirebaseFirestore.instance.collection("Counts").doc("6y48U3Iisudj4ttZcMYE").update({
      "Departmentcount": newCount,
    });
  }
}
  
  void fetchdata() async {
    setState(() {
      isLoading = true;
    });
    al.clear();
    final response =
        await FirebaseFirestore.instance.collection("Department").get();

    if (response.docs.isNotEmpty) {
      setState(() {
        for (var data1 in response.docs) {
         
            String docid = data1.id;
            String departmentname = data1["departmentname"];
            String hodname = data1["hodname"];
            int hodphonenumber = data1["phonenumber"];

            al.add(Deparmentdata(docid,departmentname, hodname, hodphonenumber));
          
        }
      });
    }
    setState(() {
      isLoading = false;
    });
  }

 void deletedepartment(String docid) async {
    await FirebaseFirestore.instance
        .collection("Department")
        .doc(docid)
        .delete();
        decrementDepartmentCount();
    fetchdata();
  }
    void updatedepartment() async {
    await FirebaseFirestore.instance
        .collection("Department")
        .doc(mydocid)
        .update({
      "departmentname": departnameController.text,
      "hodname": hodController.text, 
      "phonenumber": int.parse(hodphoneController.text),
    });
    setState(() {
      isEdit = false;
       departnameController = TextEditingController();
       hodphoneController = TextEditingController();
       hodController = TextEditingController();
      fetchdata();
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
                    'Add Deparment',
                    style: TextStyle(fontWeight: FontWeight.w600),
                  ),
                  content: Form(
                    key: formKey,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        TextFormField(
                          controller: departnameController,
                          decoration: const InputDecoration(
                            labelText: 'Enter Deparment Name',
                            prefixIcon: Icon(Icons.person),
                          ),
                          validator: (value) {
                            if (value!.isEmpty) {
                              return 'Please Enter Name';
                            }
                            return null;
                          },
                        ),
                        TextFormField(
                          controller: hodController,
                          decoration: const InputDecoration(
                            labelText: 'Enter HOD name',
                            prefixIcon: Icon(Icons.email),
                          ),
                          validator: (value) {
                            if (value!.isEmpty) {
                              return 'Please Enter HOD Name';
                            }
                            return null;
                          },
                        ),
                        
                        TextFormField(
                          inputFormatters: [
                            FilteringTextInputFormatter.digitsOnly
                          ],
                          controller: hodphoneController,
                          decoration: const InputDecoration(
                            labelText: 'Enter HOD Phone Number',
                            prefixIcon: Icon(Icons.phone),
                          ),
                          validator: (value) {
                            if (value!.isEmpty) {
                              return 'Please Phone Number';
                            }else if (value.length != 10){
return "Enter a valid 10-digit phone number";
                }
                            return null;
                          },
                        ),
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
                          departnameController = TextEditingController();
                          hodphoneController = TextEditingController();
                          hodController = TextEditingController();
                        });
                      },
                    ),
                    isEdit
                        ? TextButton(
                            onPressed: () {
                              if (formKey.currentState!.validate()) {
                                updatedepartment();
                                Navigator.pop(context);
                              }
                            },
                            child: const Text('Update Details'),
                          )
                        : TextButton(
                            onPressed: () {
                              if (formKey.currentState!.validate()) {
                                addepartmenttofirebase();
                                Navigator.pop(context);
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
     List<Deparmentdata> filteredDepartments = getFilteredDepartments();
    return Scaffold(
       floatingActionButton: FloatingActionButton.extended(
          backgroundColor: const Color.fromARGB(255, 0, 112, 164),
          onPressed: () {
          showmydialog();
          },
          label: const Text("Department"),
          icon: const Icon(Icons.add),
        ),
      body:ListView(
            children: [
             Column(children: [
               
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
                          Text("Manage Departments",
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
               Padding(
                padding: const EdgeInsets.only(top: 18,left: 18,right: 18),
                child:TextField(
  onChanged: (value) {
    setState(() {
      searchQuery = value;
    });
  },
  decoration: InputDecoration(
    labelText: 'Search Department',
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
                        mainAxisExtent: 150),
                    itemCount: filteredDepartments.length,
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
                              filteredDepartments[i].departmentname,
                              style: const TextStyle(
                                  fontSize: 18, fontWeight: FontWeight.bold),
                            ),
                            const SizedBox(height: 8.0),
                            Text(
                              'HOD Name: ${filteredDepartments[i].hodname}',
                              style: const TextStyle(fontSize: 14),
                            ),
                             const SizedBox(height: 8.0),
                            Text(
                              'Hod Phone No.: ${filteredDepartments[i].hodphonenumber.toString()}',
                              style: const TextStyle(fontSize: 14),
                            ),
                            const SizedBox(height: 8.0),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                              children: [
                                IconButton(
                                  onPressed: () {
                                    if (filteredDepartments[i].docid.isNotEmpty) {
                                            showDialog(
        context: context,
        builder: (BuildContext context) {
          return AlertDialog(
            title: const Text('Confirm Deletion'),
            content: const Text('Are you sure you want to delete this Department?'),
            actions: [
              TextButton(
                child: const Text('Cancel'),
                onPressed: () {
                  Navigator.of(context).pop(); 
                },
              ),
              TextButton(
                child: const Text('Delete'),
                onPressed: () { 
                  deletedepartment(filteredDepartments[i].docid);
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
                                       isEdit = true;
                                      setState(() {
                                         hodController.text = filteredDepartments[i].hodname;
                                         departnameController.text = filteredDepartments[i].departmentname;
                                         hodphoneController.text =
                                             filteredDepartments[i].hodphonenumber.toString();
                                       
                                         mydocid = filteredDepartments[i].docid;
                                         showmydialog();
                                      });
                                    },
                                    icon: const Icon(
                                      Icons.edit,
                                      color: Color.fromARGB(255, 15, 87, 120),
                                    )),
                              ],
                            )
                          ],
                        ),
                      );
                    },
                  )
                ]))
             ],)
            ],
          ),
    );
  }
}
class Addcourse extends StatefulWidget {
  const Addcourse({super.key});

  @override
  State<Addcourse> createState() => AddcourseState();
}

class AddcourseState extends State<Addcourse> {
  bool isLoading = false;
bool isEdit = false;
String? mydocid;
  String? departvalue;
  int? semvalue;
  String? coursevalue;
  List<String> al = ['B.Tech', 'M.Tech', 'BCA', 'MCA', 'MECHANICS'];
  List<String> depart = [];
  List<int>semesters = [2,4,6,8];
  List<Coursedata> al2 = [];
  final GlobalKey<FormState> formKey = GlobalKey<FormState>();

     @override
  void initState() {
    fetchdata();
    fetchcoursedata();
    super.initState();
  }
  String searchQuery = '';

List<Coursedata> getFilteredCourses() {
  return al2
      .where((course) =>
          course.departmentname.toLowerCase().contains(searchQuery.toLowerCase()) ||
          course.coursename.toLowerCase().contains(searchQuery.toLowerCase()))
      .toList();
}

  void incrementCourseCount() async {
  final countDoc = await FirebaseFirestore.instance.collection("Counts").doc("6y48U3Iisudj4ttZcMYE").get();
  final currentCount = countDoc.data()?["coursecount"] as int;
  final newCount = currentCount + 1;

  await FirebaseFirestore.instance.collection("Counts").doc("6y48U3Iisudj4ttZcMYE").update({
    "coursecount": newCount,
  });
}
void decrementCourseCount() async {
  final countDoc = await FirebaseFirestore.instance.collection("Counts").doc("6y48U3Iisudj4ttZcMYE").get();
  final currentCount = countDoc.data()?["coursecount"] as int;

  if (currentCount > 0) {
    final newCount = currentCount - 1;

    await FirebaseFirestore.instance.collection("Counts").doc("6y48U3Iisudj4ttZcMYE").update({
      "coursecount": newCount,
    });
  }
}
   void addcoursetofirebase() async {
// ignore: unused_local_variable
    final response =
        await FirebaseFirestore.instance.collection("Course").add({
       "course": coursevalue,
       "departmentname": departvalue,
      "semester": semvalue,
    });
    setState(() {
      // hodController = TextEditingController();
      // departnameController = TextEditingController();
      // hodController = TextEditingController();
      // fetchdata();
      fetchcoursedata();
      incrementCourseCount();
    });
  }void deletecoursedata(String docid) async {
    await FirebaseFirestore.instance
        .collection("Course")
        .doc(docid)
        .delete();
    fetchcoursedata();
    decrementCourseCount();
  }
   void updatecourse() async {
    await FirebaseFirestore.instance
        .collection("Course")
        .doc(mydocid)
        .update({
       "course": coursevalue,
       "departmentname": departvalue,
      "semester": semvalue,
    });
    setState(() {
      isEdit = false;
         semvalue = null;
                  departvalue = "";
                  coursevalue = "";
      //  departnameController = TextEditingController();
      //  hodphoneController = TextEditingController();
      //  hodController = TextEditingController();
      fetchcoursedata();
    });
  }
  
    void fetchdata() async {
    setState(() {
      isLoading = true;
    });
    depart.clear();
    final response =
        await FirebaseFirestore.instance.collection("Department").get();

    if (response.docs.isNotEmpty) {
      setState(() {
        for (var data1 in response.docs) {
         
            String departmentname = data1["departmentname"];
           
            depart.add(departmentname);
          
        }
      });
    }
    setState(() {
      isLoading = false;
    });
  }
   void fetchcoursedata() async {
    setState(() {
      isLoading = true;
    });
    al2.clear();
    final response =
        await FirebaseFirestore.instance.collection("Course").get();

    if (response.docs.isNotEmpty) {
      setState(() {
        for (var data1 in response.docs) {
         
            String docid = data1.id;
            String departmentname = data1["departmentname"];
            String coursename = data1["course"];
            int semesters = data1["semester"];

            al2.add(Coursedata(docid,departmentname, coursename, semesters));
          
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
                    'Add Course',
                    style: TextStyle(fontWeight: FontWeight.w600),
                  ),
                  content: Form(
                    key: formKey,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                          DropdownButtonFormField(
                        decoration: const InputDecoration(
    prefixIcon: Icon(Icons.school_sharp,),
  ),
          icon: const Icon(Icons.arrow_downward),
          hint: const Text("Select Department"),
          items: depart.map((value) {
            return DropdownMenuItem(
              value: value,
              child: Text(value.toString()),
            );
          }).toList(),
          onChanged: (value) {
            setState(() {
              departvalue = value.toString();
            });
          },
            validator: (values) {
            if(values == null)
            {
              return "Please Select Deparment";
            }
            return null;
          },
          
        ),const SizedBox(height: 10,),
                       DropdownButtonFormField(
                        decoration: const InputDecoration(
    prefixIcon: Icon(Icons.book,),
  ),
          icon: const Icon(Icons.arrow_downward),
          hint: const Text("Select Course"),
          items: al.map((String value) {
            return DropdownMenuItem(
              value: value,
              child: Text(value),
            );
          }).toList(),
          onChanged: (value) {
            setState(() {
              coursevalue = value;
            });
          },
            validator: (values) {
            if(values == null)
            {
              return "Please Select Course";
            }
            return null;
          },
        ),
        const SizedBox(height: 10,),
                               DropdownButtonFormField
                               ( decoration: const InputDecoration(
    prefixIcon: Icon(Icons.notes,),
  ),
          icon: const Icon(Icons.arrow_downward),
          hint: const Text("Select No. of Semesters"),
          items: semesters.map((int value) {
            return DropdownMenuItem(
              value: value,
              child: Text(value.toString()),
            );
          }).toList(),
          onChanged: (value) {
            setState(() {
              semvalue = value;
            });
          },
            validator: (values) {
            if(values == null)
            {
              return "Please Select Semester";
            }
            return null;
          },
        ),
                        
                      ],
                    ),
                  ),
                  actions: [
                    TextButton(
                      child: const Text('Cancel'),
                      onPressed: () {
                        Navigator.of(context).pop();
                        isEdit = false;
                      },
                    ),
                    isEdit
                        ? TextButton(
                            onPressed: () {
                              if (formKey.currentState!.validate()) {
                                updatecourse();
                                Navigator.pop(context);
                              }
                            },
                            child: const Text('Update Details'),
                          )
                        : TextButton(
                            onPressed: () {
                              if (formKey.currentState!.validate()) {
                               addcoursetofirebase();
                                Navigator.pop(context);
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
    return  Scaffold(
        floatingActionButton: FloatingActionButton.extended(
          backgroundColor: const Color.fromARGB(255, 0, 112, 164),
          onPressed: () {
          showmydialog();
          },
          label: const Text("Course"),
          icon: const Icon(Icons.add),
        ),
        body: ListView(
            children: [
             Column(children: [
               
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
                          Text("Manage Courses",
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
            Padding(
  padding: const EdgeInsets.only(top: 18,left: 18,right: 18),
  child: TextField(
  onChanged: (value) {
    setState(() {
      searchQuery = value;
    });
  },
  decoration: InputDecoration(
    labelText: 'Search Course',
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
                        mainAxisExtent: 150),
                    itemCount: getFilteredCourses().length,
                    itemBuilder: (context, i) {
                      var filteredCourses = getFilteredCourses();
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
                              filteredCourses[i].departmentname,
                              style: const TextStyle(
                                  fontSize: 18, fontWeight: FontWeight.bold),
                            ),
                            const SizedBox(height: 8.0),
                            Text(
                              'Course: ${filteredCourses[i].coursename}',
                              style: const TextStyle(fontSize: 14),
                            ),
                             const SizedBox(height: 8.0),
                            Text(
                              'Semesters: ${filteredCourses[i].semesters.toString()}',
                              style: const TextStyle(fontSize: 14),
                            ),
                            const SizedBox(height: 8.0),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                              children: [
                                IconButton(
                                  onPressed: () {
                                    if (filteredCourses[i].docid.isNotEmpty) {
                                            showDialog(
        context: context,
        builder: (BuildContext context) {
          return AlertDialog(
            title: const Text('Confirm Deletion'),
            content: const Text('Are you sure you want to delete this Course?'),
            actions: [
              TextButton(
                child: const Text('Cancel'),
                onPressed: () {
                  Navigator.of(context).pop();
                  setState(() {
                  });
                },
              ),
              TextButton(
                child: const Text('Delete'),
                onPressed: () { 
                 deletecoursedata(filteredCourses[i].docid);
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
                                       isEdit = true;
                                      setState(() {
                                           departvalue = filteredCourses[i].departmentname;
                                          coursevalue = filteredCourses[i].coursename;
                                          semvalue = filteredCourses[i].semesters;
                                     //  print(al2[i].semesters);
                                          mydocid = filteredCourses[i].docid;
                                         showmydialog();
                                      });
                               
                                    },
                                    icon: const Icon(
                                      Icons.edit,
                                      color: Color.fromARGB(255, 15, 87, 120),
                                    )),
                              ],
                            )
                          ],
                        ),
                      );
                    },
                  )
                ]))
             ],)
            ],
          ),
      );
  }
}
class Addsubject extends StatefulWidget {
  const Addsubject({super.key});

  @override
  State<Addsubject> createState() => AddsubjectState();
}

class AddsubjectState extends State<Addsubject> {
    bool isLoading = false;
bool isEdit = false;
String? mydocid;
  int? semvalue;
  String? coursevalue;
String? departvalue;
  List<int>semesters = [1,2,3,4,5,6,7,8];
  List<Subjectdata> al2 = [];
   List<String> depart = [];
    List<DropdownMenuItem> course = [];
  TextEditingController subjectnamecontroller = TextEditingController();
  TextEditingController subjectcodecontroller = TextEditingController();
  final GlobalKey<FormState> formKey = GlobalKey<FormState>();
  final GlobalKey<FormFieldState> _key = GlobalKey<FormFieldState>();

  @override
  void initState() {
    fetchdata();
    fetchsubjectdata();
    fetchdepartmentdata();
    super.initState();
  }
  String searchQuery = '';

List<Subjectdata> getFilteredSubjects() {
  return al2
      .where((subject) =>
          subject.subname.toLowerCase().contains(searchQuery.toLowerCase()) ||
          subject.subcode.toLowerCase().contains(searchQuery.toLowerCase()) ||
          subject.coursename.toLowerCase().contains(searchQuery.toLowerCase()) ||
          subject.departmentname.toLowerCase().contains(searchQuery.toLowerCase()))
      .toList();
}
          void fetchdepartmentdata() async {
    setState(() {
      isLoading = true;
    });
    depart.clear();
    final response =
        await FirebaseFirestore.instance.collection("Department").get();

    if (response.docs.isNotEmpty) {
      setState(() {
        for (var data1 in response.docs) {
         
            String departmentname = data1["departmentname"];
           
            depart.add(departmentname);
          
        }
      });
    }
    setState(() {
      isLoading = false;
    });
  }
  
 void deletesubject(String docid) async {
    await FirebaseFirestore.instance
        .collection("Subject")
        .doc(docid)
        .delete();
    fetchsubjectdata();
  }
     void updatesubject() async {
    await FirebaseFirestore.instance
        .collection("Subject")
        .doc(mydocid)
        .update({
      "departmentname": departvalue,
      "course": coursevalue,
       "subject": subjectnamecontroller.text,
       "subjectcode": subjectcodecontroller.text, 
       "semester": semvalue,
    });
     setState(() {
      isEdit = false;
       
      fetchsubjectdata();
    });
    
    }
   void fetchsubjectdata() async {
    setState(() {
      isLoading = true;
    });
    al2.clear();
    final response =
        await FirebaseFirestore.instance.collection("Subject").get();

    if (response.docs.isNotEmpty) {
      setState(() {
        for (var data1 in response.docs) {
         
            String docid = data1.id;
            String subname = data1["subject"];
            String subcode = data1["subjectcode"];
            String coursename = data1["course"];
            String departmentname = data1["departmentname"];
            int semesters = data1["semester"];

            al2.add(Subjectdata(docid,subname,subcode,coursename,departmentname, semesters,));
          
        }
      });
    }
    setState(() {
      isLoading = false;
    });
  }
   void addsubjecttofirebase() async {
// ignore: unused_local_variable
    final response =
        await FirebaseFirestore.instance.collection("Subject").add({
      "departmentname": departvalue,
       "course": coursevalue,
       "subject": subjectnamecontroller.text,
       "subjectcode": subjectcodecontroller.text, 
       "semester": semvalue,
    });
    setState(() {
      fetchsubjectdata();
    });
    }
    void fetchdata() async {
    setState(() {
      isLoading = true;
    });
    
    final response = await FirebaseFirestore.instance.collection("Course").where("departmentname",isEqualTo: (departvalue)).get();
       if (response.docs.isNotEmpty) {
      course.clear();
   
      setState(() {
          
        for (var data1 in response.docs) {
         
            String coursename = data1["course"];

            course.add(DropdownMenuItem(
              
              value: coursename,
              child: Text(coursename)
            ));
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
                    'Add Subject',
                    style: TextStyle(fontWeight: FontWeight.w600),
                  ),
                  content: Form(
                    key: formKey,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const SizedBox(height: 10,),
                         DropdownButtonFormField
                               ( decoration: const InputDecoration(
    prefixIcon: Icon(Icons.notes,),
  ),
          icon: const Icon(Icons.arrow_downward),
          hint: const Text("Select Department"),
          items: depart.map((value) {
            return DropdownMenuItem(
              value: value,
              child: Text(value.toString()),
            );
          }).toList(),
          onChanged: (value) {
            setState(() {
              _key.currentState!.reset();
              departvalue = value.toString();
              
              fetchdata();
            });
          },
            validator: (values) {
            if(values == null)
            {
              return "Please Select Department";
            }
            return null;
          },
         
        ),
        const SizedBox(height: 10,),
                           DropdownButtonFormField(
                            key: _key,
                        decoration: const InputDecoration(
    prefixIcon: Icon(Icons.school_sharp,),
  ),
          icon: const Icon(Icons.arrow_downward),
          hint: const Text("Select Course"),
          items: course,
          onChanged: (value) {
            setState(() {
              coursevalue = value.toString();
              
            });
          },
            validator: (values) {
            if(values == null)
            {
              return "Please Select Course";
            }
            return null;
          },
          
        ), const SizedBox(height: 10,),const SizedBox(height: 10,),
           TextFormField(
                          controller: subjectnamecontroller,
                          decoration: const InputDecoration(
                            labelText: 'Enter Subject name',
                            prefixIcon: Icon(Icons.email),
                          ),
                          validator: (value) {
                            if (value!.isEmpty) {
                              return 'Please Enter Subject Name';
                            }
                            return null;
                          },
                        ), const SizedBox(height: 10,),
                         TextFormField(
                          controller: subjectcodecontroller,
                          decoration: const InputDecoration(
                            labelText: 'Enter Subject Code',
                            prefixIcon: Icon(Icons.email),
                          ),
                          validator: (value) {
                            if (value!.isEmpty) {
                              return 'Please Enter Subject Code';
                            }
                            return null;
                          },
                        ),       
        const SizedBox(height: 10,),
                               DropdownButtonFormField
                               ( decoration: const InputDecoration(
    prefixIcon: Icon(Icons.notes,),
  ),
          icon: const Icon(Icons.arrow_downward),
          hint: const Text("Select Semester"),
          items: semesters.map((int value) {
            return DropdownMenuItem(
              value: value,
              child: Text(value.toString()),
            );
          }).toList(),
          onChanged: (value) {
            setState(() {
              semvalue = value;
            });
          },
           validator: (values) {
            if(values == null)
            {
              return "Please Select Semester";
            }
            return null;
          },
        ),
                        
                      ],
                    ),
                  ),
                  actions: [
                    TextButton(
                      child: const Text('Cancel'),
                      onPressed: () {
                        Navigator.of(context).pop();
                        isEdit = false;
                      },
                    ),
                    isEdit
                        ? TextButton(
                            onPressed: () {
                              if (formKey.currentState!.validate()) {
                                updatesubject();
                                Navigator.pop(context);
                              }
                            },
                            child: const Text('Update Details'),
                          )
                        : TextButton(
                            onPressed: () {
                              if (formKey.currentState!.validate()) {
                               addsubjecttofirebase();
                                Navigator.pop(context);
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
    return  MaterialApp(
      home: Scaffold(  
        appBar: AppBar(
          title: const Text("EDU MOSAIC", style: TextStyle(color: Colors.white)),
          backgroundColor: const Color.fromRGBO(8, 83, 124, 1),
          centerTitle: true,
           leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () {
            Navigator.of(context).pop();
          },
        ),
      ),
         floatingActionButton: FloatingActionButton.extended(
          backgroundColor: const Color.fromARGB(255, 0, 112, 164),
          onPressed: () {
          showmydialog();
          },
          label: const Text("Subject"),
          icon: const Icon(Icons.add),
        ),
        body: ListView(
            children: [
             Column(children: [
              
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
                          Text("Manage Subjects ",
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
label: Text(al2.length.toString()),
backgroundColor: Colors.lightBlue
                    ),



                      ],
                    ),
                  ],
                ),
              ),
            ),
           Padding(
  padding: const EdgeInsets.only(top: 18,left: 18,right: 18),
  child: TextField(
  onChanged: (value) {
    setState(() {
      searchQuery = value;
    });
  },
  decoration: InputDecoration(
    labelText: 'Search Subject',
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
                        mainAxisExtent: 200),
                    itemCount: getFilteredSubjects().length,
                    itemBuilder: (context, i) {
                      var filteredSubjects = getFilteredSubjects();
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
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              filteredSubjects[i].subname,
                              style: const TextStyle(
                                  fontSize: 18, fontWeight: FontWeight.bold),
                            ),
                            const SizedBox(height: 8.0),
                             Text(
                              'Subject Code: ${filteredSubjects[i].subcode}',
                              style: const TextStyle(fontSize: 14),
                            ),
                             const SizedBox(height: 8.0),
                              Text(
                              'Department: ${filteredSubjects[i].departmentname}',
                              style: const TextStyle(fontSize: 14),
                            ),
                             const SizedBox(height: 8.0),
                            Text(
                              'Course: ${filteredSubjects[i].coursename}',
                              style: const TextStyle(fontSize: 14),
                            ),
                             const SizedBox(height: 8.0),
                            Text(
                              'Semesters: ${filteredSubjects[i].semesters.toString()}',
                              style: const TextStyle(fontSize: 14),
                            ),
                            const SizedBox(height: 8.0),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                              children: [
                                IconButton(
                                  onPressed: () {
                                    if (filteredSubjects[i].docid.isNotEmpty) {
                                            showDialog(
        context: context,
        builder: (BuildContext context) {
          return AlertDialog(
            title: const Text('Confirm Deletion'),
            content: const Text('Are you sure you want to delete this Subject?'),
            actions: [
              TextButton(
                child: const Text('Cancel'),
                onPressed: () {
                  Navigator.of(context).pop();
                  setState(() {
                  });
                },
              ),
              TextButton(
                child: const Text('Delete'),
                onPressed: () { 
                 deletesubject(filteredSubjects[i].docid);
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
                                       isEdit = true;
                                      setState(() {
                                        subjectnamecontroller.text = filteredSubjects[i].subname;
                                        subjectcodecontroller.text = filteredSubjects[i].subcode;
                                         coursevalue = filteredSubjects[i].coursename;
                                           semvalue = filteredSubjects[i].semesters;
                                    
                                          mydocid = filteredSubjects[i].docid;
                                         showmydialog();
                                      });
                               
                                    },
                                    icon: const Icon(
                                      Icons.edit,
                                      color: Color.fromARGB(255, 15, 87, 120),
                                    )),
                              ],
                            )
                          ],
                        ),
                      );
                    },
                  )
                ]))
             ],)
            ],
          ),
      ),
    );
  }
}
class SendNotifications extends StatefulWidget {
  const SendNotifications({super.key});

  @override
  State<SendNotifications> createState() => SendNotificationsState();
}
bool isLoading = false;
List<Ntdata> al = [];
List<String> fcm = [];
bool selectAllStudents = false;
bool selectAllTeachers = false;
bool selectAll = false;
final GlobalKey<FormState> formKey = GlobalKey<FormState>();
  TextEditingController TitleController = TextEditingController();
  TextEditingController BodyController = TextEditingController();
class SendNotificationsState extends State<SendNotifications> {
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
        await FirebaseFirestore.instance.collection("Credentials").get();

    if (response.docs.isNotEmpty) {
      setState(() {
        for (var data1 in response.docs) {
         String docid = data1.id;
         String role = data1["Role"];
         String name = data1["name"];
         String token = data1["token"];
        al.add(Ntdata(docid,role,name,token));  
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
                    'Send Notification',
                    style: TextStyle(fontWeight: FontWeight.w600),
                  ),
                  content: Form(
                    key: formKey,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                       
                        TextFormField(
                          controller: TitleController,
                          decoration: const InputDecoration(
                            labelText: 'Enter Title',
                            prefixIcon: Icon(Icons.email),
                          ),
                          validator: (value) {
                            if (value!.isEmpty) {
                              return 'Please Enter Title of Notification';
                            }
                            return null;
                          },
                        ),
                         TextFormField(
                          controller: BodyController,
                          decoration: const InputDecoration(
                            
                            labelText: 'Enter Body',
                            prefixIcon: Icon(Icons.note),
                          ),
                          validator: (value) {
                            if (value!.isEmpty) {
                              return 'Please Enter body of Notification';
                            }
                            return null;
                          },
                        ),
                       
                      ],
                    ),
                  ),
                  actions: [
                    TextButton(
                      child: const Text('Cancel'),
                      onPressed: () {
                        Navigator.of(context).pop();
                        setState(() {
                          TitleController = TextEditingController();
                          BodyController = TextEditingController();
                         
                        });
                      },
                    ),
                   TextButton(
                            onPressed: () {
                              if (formKey.currentState!.validate()) {
                               for (int i = 0; i < fcm.length; i++){
                              
                                       String fcmToken = fcm[i];
                                       print(fcmToken);
                                     Fcm().sendFCMMessage(fcmToken,TitleController.text,BodyController.text);
                              }
                                Navigator.pop(context);
                                  setState(() {
                          TitleController = TextEditingController();
                          BodyController = TextEditingController();
                        });
                          showDialog(
        context: context,
        builder: (BuildContext context) {
          return AlertDialog(
            title: const Text('Success'),
            content: const Text('Notification sent successfully'),
            actions:[
              TextButton(
                child: const Text('OK'),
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
                            child: const Text('Send'),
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
             if (fcm.isEmpty) {
      showDialog(
        context: context,
        builder: (BuildContext context) {
          return AlertDialog(
            title: const Text('ALERT'),
            content: const Text('Please select recipients before sending.'),
            actions:[
              TextButton(
                child: const Text('OK'),
                onPressed: () {
                  Navigator.of(context).pop();
                },
              ),
            ],
          );
        },
      );
    } else {
         showmydialog();
          }
          },
          label: const Text("Send"),
          icon: const Icon(Icons.send),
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
                        "Notifications",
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
            isLoading ? const RefreshProgressIndicator():
             Padding(
                padding: const EdgeInsets.only(
                    left: 22, right: 22, bottom: 22, top: 22),
                child: Column(children: [
                   Row(
        children: [
          Checkbox(
            value: selectAll,
            onChanged: (value) {
              setState(() {
                selectAll = value!;
                for (var item in al) {
                  item.isSelected = value;
                  if (value) {
                    fcm.add(item.token);
                  } else {
                    fcm.remove(item.token);
                  }
                }
              });
            },
          ),
          const Text(
            'Select All',
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(width: 10,),
          Checkbox(
            value: selectAllTeachers,
            onChanged: (value) {
              setState(() {
                selectAllTeachers = value!;
                for (var item in al) {
                  if (item.role == 'Teacher') {
                    item.isSelected = value;
                    if (value) {
                      fcm.add(item.token);
                    } else {
                      fcm.remove(item.token);
                    }
                  }
                }
              });
            },
          ),
          const Text(
            'Select All Teachers',
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
      const SizedBox(height: 10,),
                  GridView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount:
                            (MediaQuery.of(context).size.width > 600) ? 4 : 1,
                        mainAxisSpacing: 22,
                        crossAxisSpacing: 22,
                        mainAxisExtent: 140),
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
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                                      Row(
            children: [
              Checkbox(
                value: al[i].isSelected,
                onChanged: (value) {
                  setState(() {
                    al[i].isSelected = value!;
                    if (value) {
                      fcm.add(al[i].token);
                    } else {
                      fcm.remove(al[i].token);
                    }
                  });
                },
              ),
            ],
          ),
                            Text(
                              al[i].name,
                              style: const TextStyle(
                                  fontSize: 18, fontWeight: FontWeight.bold),
                            ),
                            const SizedBox(height: 8.0),
                            Text(
                              'Role: ${al[i].role}',
                              style: const TextStyle(fontSize: 14),
                            ),
                            const SizedBox(height: 8.0),
                          ],
                        ),
                      );
                    },
                  )
                ]))
              ],
            )
          ],
        )
      ),
    );
  }
}

class Sendnotificationstudents extends StatefulWidget {
  const Sendnotificationstudents({super.key});

  @override
  State<Sendnotificationstudents> createState() => _SendnotificationstudentsState();
}

class _SendnotificationstudentsState extends State<Sendnotificationstudents> {

  List<NtdataStudent> al = [];
  List<String> fcm = [];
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
        await FirebaseFirestore.instance.collection("Coursestudent").get();

    if (response.docs.isNotEmpty) {
      setState(() {
        for (var data1 in response.docs) {
         String docid = data1.id;
         String uid = data1["uid"];
         String name = data1["name"];
         String token = data1["token"];
         String department = data1["departmentname"];
        al.add(NtdataStudent(docid,uid,name,token,department));  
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
                    'Send Notification',
                    style: TextStyle(fontWeight: FontWeight.w600),
                  ),
                  content: Form(
                    key: formKey,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                       
                        TextFormField(
                          controller: TitleController,
                          decoration: const InputDecoration(
                            labelText: 'Enter Title',
                            prefixIcon: Icon(Icons.email),
                          ),
                          validator: (value) {
                            if (value!.isEmpty) {
                              return 'Please Enter Title of Notification';
                            }
                            return null;
                          },
                        ),
                         TextFormField(
                          controller: BodyController,
                          decoration: const InputDecoration(
                            
                            labelText: 'Enter Body',
                            prefixIcon: Icon(Icons.note),
                          ),
                          validator: (value) {
                            if (value!.isEmpty) {
                              return 'Please Enter body of Notification';
                            }
                            return null;
                          },
                        ),
                       
                      ],
                    ),
                  ),
                  actions: [
                    TextButton(
                      child: const Text('Cancel'),
                      onPressed: () {
                        Navigator.of(context).pop();
                        setState(() {
                          TitleController = TextEditingController();
                          BodyController = TextEditingController();
                         
                        });
                      },
                    ),
                   TextButton(
                            onPressed: () {
                              if (formKey.currentState!.validate()) {
                               for (int i = 0; i < fcm.length; i++){
                                       String fcmToken = fcm[i];
                                     Fcm().sendFCMMessage(fcmToken,TitleController.text,BodyController.text);
                              }
                                Navigator.pop(context);
                                  setState(() {
                          TitleController = TextEditingController();
                          BodyController = TextEditingController();
                        });
                          showDialog(
        context: context,
        builder: (BuildContext context) {
          return AlertDialog(
            title: const Text('Success'),
            content: const Text('Notification sent successfully'),
            actions:[
              TextButton(
                child: const Text('OK'),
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
                            child: const Text('Send'),
                          ),
                  ],
                );
              },
            );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
            floatingActionButton: FloatingActionButton.extended(
          backgroundColor: const Color.fromARGB(255, 0, 112, 164),
          onPressed: () {
             if (fcm.isEmpty) {
      showDialog(
        context: context,
        builder: (BuildContext context) {
          return AlertDialog(
            title: const Text('ALERT'),
            content: const Text('Please select recipients before sending.'),
            actions:[
              TextButton(
                child: const Text('OK'),
                onPressed: () {
                  Navigator.of(context).pop();
                },
              ),
            ],
          );
        },
      );
    } else {
         showmydialog();
          }
          },
          label: const Text("Send"),
          icon: const Icon(Icons.send),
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
                        "Notifications",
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
             isLoading ? const RefreshProgressIndicator():
             Padding(
                padding: const EdgeInsets.only(
                    left: 22, right: 22, bottom: 22, top: 22),
                child: Column(children: [
                   Row(
        children: [
          Checkbox(
            value: selectAll,
            onChanged: (value) {
              setState(() {
                selectAll = value!;
                for (var item in al) {
                  item.isSelected = value;
                  if (value) {
                    fcm.add(item.token);
                  } else {
                    fcm.remove(item.token);
                  }
                }
              });
            },
          ),
          const Text(
            'Select All',
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(width: 10,),
          Checkbox(
            value: selectAllTeachers,
            onChanged: (value) {
              setState(() {
                selectAllTeachers = value!;
                for (var item in al) {
                  if (item.department == 'CSE') {
                    item.isSelected = value;
                    if (value) {
                      fcm.add(item.token);
                    } else {
                      fcm.remove(item.token);
                    }
                  }
                }
              });
            },
          ),
          const Text(
            'Select All CSE students',
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
      const SizedBox(height: 10,),
                  GridView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount:
                            (MediaQuery.of(context).size.width > 600) ? 4 : 1,
                        mainAxisSpacing: 22,
                        crossAxisSpacing: 22,
                        mainAxisExtent: 140),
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
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                                      Row(
            children: [
              Checkbox(
                value: al[i].isSelected,
                onChanged: (value) {
                  setState(() {
                    al[i].isSelected = value!;
                    if (value) {
                      fcm.add(al[i].token);
                    } else {
                      fcm.remove(al[i].token);
                    }
                  });
                },
              ),
            ],
          ),
                            Text(
                              al[i].name,
                              style: const TextStyle(
                                  fontSize: 18, fontWeight: FontWeight.bold),
                            ),
                            const SizedBox(height: 8.0),
                            Text(
                              'Department: ${al[i].department}',
                              style: const TextStyle(fontSize: 14),
                            ),
                            const SizedBox(height: 8.0),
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


class AssignTeacher extends StatefulWidget {
  const AssignTeacher({super.key});

  @override
  State<AssignTeacher> createState() => AssignTeacherState();
}

class AssignTeacherState extends State<AssignTeacher> {
  
  final GlobalKey<FormFieldState> _key = GlobalKey<FormFieldState>();
  bool isEdit = false;
   List<int>semesters = [1,2,3,4,5,6,7,8];
  List<String> depart = [];
List<String> subject= [];
Map<String,String> subjectid = {};
List<String> Teachers=[];
List<ATdata> al = [];
     int? semvalue;
  String? coursevalue;
  String? departvalue;
  String? subjectvalue;
  String? teachervalue;
  String? mydocid;
   List<DropdownMenuItem> course = [];
    @override
  void initState() {
    //fetchcoursedata();
    fetchdepartmentdata();
    fetchsubjectdata();
    fetchteacherdata();
    fetchAssignteacherdata();
    super.initState();
  }
    void updateassignteacher() async {
    await FirebaseFirestore.instance
        .collection("Assignteacher")
        .doc(mydocid)
        .update({
    "teacher":teachervalue,
       "departmentname": departvalue,
       "course": coursevalue,
       "subject": subjectvalue,
      "semester": semvalue,
    });
    setState(() {
      isEdit = false;
      fetchAssignteacherdata();
    });
  }
   void deleteassignteacher(String docid) async {
    await FirebaseFirestore.instance
        .collection("Assignteacher")
        .doc(docid)
        .delete();
    fetchAssignteacherdata();
  }
     void fetchAssignteacherdata() async {
    setState(() {
      isLoading = true;
    });
    al.clear();
    final response =
        await FirebaseFirestore.instance.collection("Assignteacher").get();

    if (response.docs.isNotEmpty) {
      setState(() {
        for (var data1 in response.docs) {
         
            String docid = data1.id;
            String teacher = data1["teacher"];
            String departname = data1["departmentname"];
            String subname = data1["subject"];
            String coursename = data1["course"];
            int semesters = data1["semester"];
            String subjectdocid = data1["subjectdocid"];
            al.add(ATdata(docid,teacher,departname,coursename,subname,semesters,subjectdocid));
          
        }
      });
    }
    setState(() {
      isLoading = false;
    });
  }
     void assignteachertofirebase() async {
// ignore: unused_local_variable
    final response =
        await FirebaseFirestore.instance.collection("Assignteacher").add({

       "teacher":teachervalue,
       "departmentname": departvalue,
       "course": coursevalue,
       "subject": subjectvalue,
      "semester": semvalue,
      "subjectdocid" : subjectid[subjectvalue],
    });
    setState(() {
      fetchAssignteacherdata();
    });
  }
   void fetchteacherdata() async {
    setState(() {
      isLoading = true;
    });
    subject.clear();
    final response =
        await FirebaseFirestore.instance.collection("Credentials").get();

    if (response.docs.isNotEmpty) {
      setState(() {
        for (var data1 in response.docs) {
         if(data1["Role"]=="Teacher"){
            String teacheremail = data1["email"];
           
            Teachers.add(teacheremail);
         }
        }
      });
    }
    setState(() {
      isLoading = false;
    });
  }
        void fetchsubjectdata() async {
    setState(() {
      isLoading = true;
    });
    subject.clear();
    final response =
        await FirebaseFirestore.instance.collection("Subject").get();

    if (response.docs.isNotEmpty) {
      setState(() {
        for (var data1 in response.docs) {
         
            String docid = data1.id;
            String subjectname = data1["subject"];
           
            subject.add(subjectname);
             subjectid.addAll({
              subjectname : docid
             });

          
        }
      });
    }
    setState(() {
      isLoading = false;
    });
  }
           void fetchdepartmentdata() async {
  
    depart.clear();
    final response =
        await FirebaseFirestore.instance.collection("Department").get();

    if (response.docs.isNotEmpty) {
      setState(() {
        for (var data1 in response.docs) {
         
            String departmentname = data1["departmentname"];
           
            depart.add(departmentname);
          
        }
      });
    }

  }
       void fetchcoursedata() async {
          
    final response = await FirebaseFirestore.instance.collection("Course").where("departmentname",isEqualTo: (departvalue)).get();

    if (response.docs.isNotEmpty) {
      course.clear();
   
      setState(() {
          
        for (var data1 in response.docs) {
         
            String coursename = data1["course"];

            course.add(DropdownMenuItem(
              
              value:  coursename,
              child: Text(coursename)
            ));
        }
       
      });
    }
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
                    'Assign Teacher',
                    style: TextStyle(fontWeight: FontWeight.w600),
                  ),
                  content: Form(
                    key: formKey,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                         DropdownButtonFormField
                               ( decoration: const InputDecoration(
    prefixIcon: Icon(Icons.notes,),
  ),
          icon: const Icon(Icons.arrow_downward),
          hint: const Text("Select Teacher"),
          items: Teachers.map(( value) {
            return DropdownMenuItem(
              value: value,
              child: Text(value.toString()),
            );
          }).toList(),
          onChanged: (value) {
            setState(() {
              teachervalue = value.toString();
            });
          },  validator: (values) {
            if(values == null)
            {
              return "Please Select Teacher";
            }
            return null;
          },
          
        ),
        const SizedBox(height: 10,),
                        DropdownButtonFormField
                               ( decoration: const InputDecoration(
    prefixIcon: Icon(Icons.notes,),
  ),
          icon: const Icon(Icons.arrow_downward),
          hint: const Text("Select Department"),
          items: depart.map((value) {
            return DropdownMenuItem(
              value: value,
              child: Text(value.toString()),
            );
          }).toList(),
          onChanged: (value) {
            setState(() {
              _key.currentState!.reset();
              departvalue = value.toString();
              
              fetchcoursedata();
            });
          },
         
        ),
        const SizedBox(height: 10,),
                           DropdownButtonFormField(
                            key: _key,
                        decoration: const InputDecoration(
    prefixIcon: Icon(Icons.school_sharp,),
  ),
          icon: const Icon(Icons.arrow_downward),
          hint: const Text("Select Course"),
          items: course,
          onChanged: (value) {
            setState(() {
              coursevalue = value.toString();
              
            });
          },
          
        ),const SizedBox(height: 10,),
       DropdownButtonFormField
                               ( decoration: const InputDecoration(
    prefixIcon: Icon(Icons.notes,),
  ),
          icon: const Icon(Icons.arrow_downward),
          hint: const Text("Select Semester"),
          items: semesters.map((int value) {
            return DropdownMenuItem(
              value: value,
              child: Text(value.toString()),
            );
          }).toList(),
          onChanged: (value) {
            setState(() {
              semvalue = value;
            });
          },
            validator: (values) {
            if(values == null)
            {
              return "Please Select Semester";
            }
            return null;
          },
         
        ),
        const SizedBox(height: 10,),
                          DropdownButtonFormField(
                        decoration: const InputDecoration(
    prefixIcon: Icon(Icons.school_sharp,),
  ),
          icon: const Icon(Icons.arrow_downward),
          hint: const Text("Select Subject"),
          items: subject.map((value) {
            return DropdownMenuItem(
              value: value,
              child: Text(value.toString()),
            );
          }).toList(),
          onChanged: (value) {
            setState(() {
              subjectvalue = value.toString();
            });
          },
            validator: (values) {
            if(values == null)
            {
              return "Please Select Subject";
            }
            return null;
          },
          
        ),
         
          
                               
                        
                      ],
                    ),
                  ),
                  actions: [
                    TextButton(
                      child: const Text('Cancel'),
                      onPressed: () {
                        Navigator.of(context).pop();
                        isEdit = false;
                        formKey.currentState!.reset();
                      },
                    ),
                    isEdit
                        ? TextButton(
                            onPressed: () {
                              if (formKey.currentState!.validate()) {
                               updateassignteacher();
                                Navigator.pop(context);
                              }
                            },
                            child: const Text('Update Details'),
                          )
                        : TextButton(
                            onPressed: () {
                              if (formKey.currentState!.validate()) {
                              assignteachertofirebase();
                              formKey.currentState!.reset();
                                Navigator.pop(context);
                              }
                            },
                            child: const Text('Assign'),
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
          title: const Text("EDU MOSAIC", style: TextStyle(color: Colors.white)),
          backgroundColor: const Color.fromRGBO(8, 83, 124, 1),
          centerTitle: true,
           leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () {
            Navigator.of(context).pop();
          },
        ),
      ),
       floatingActionButton: FloatingActionButton.extended(
          backgroundColor: const Color.fromARGB(255, 0, 112, 164),
          onPressed: () {
          showmydialog();
          },
          label: const Text("Assign Teacher"),
          icon: const Icon(Icons.add),
        ),
        body:  ListView(
            children: [
               Column(children: [
            
             isLoading? const CircularProgressIndicator():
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
                          Text("Manage Assigned Teachers",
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
                              al[i].teacher,
                              style: const TextStyle(
                                  fontSize: 18, fontWeight: FontWeight.bold),
                            ),
                            const SizedBox(height: 8.0),
                            Text(
                              'Department: ${al[i].departmentname}',
                              style: const TextStyle(fontSize: 14),
                            ),
                            const SizedBox(height: 8.0),
                            Text(
                              'Course: ${al[i].coursename}',
                              style: const TextStyle(fontSize: 14),
                            ),
                            const SizedBox(height: 8.0),
                            Text(
                              'Subject: ${al[i].subjectname}',
                              style: const TextStyle(fontSize: 14),
                            ),
                            const SizedBox(height: 8.0),
                            Text(
                              'Semester: ${al[i].semesters.toString()}',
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
            content: const Text('Are you sure you want to delete this Teacher?'),
            actions: <Widget>[
              TextButton(
                child: const Text('Cancel'),
                onPressed: () {
                  Navigator.of(context).pop(); 
                },
              ),
              TextButton(
                child: const Text('Delete'),
                onPressed: () {
                  deleteassignteacher(al[i].docid);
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
                                       isEdit = true;
                                      setState(() {
                                        // teachervalue = al[i].teacher;
                                        // departvalue = al[i].departmentname;
                                        //   coursevalue = al[i].coursename;
                                        //   subjectvalue = al[i].subjectname;
                                        //   semvalue = al[i].semesters;

                                        mydocid = al[i].docid;
                                        showmydialog();
                                      });
                                    },
                                    icon: const Icon(
                                      Icons.edit,
                                      color: Color.fromARGB(255, 15, 87, 120),
                                    )),
                              ],
                            )
                          ],
                        ),
                      );
                    },
                  )
                ]))
          ]),
            ],
          ),
      ),
    );
  }
}

class Addstudents extends StatefulWidget {
  const Addstudents({super.key});

  @override
  State<Addstudents> createState() => _AddstudentsState();
}

class _AddstudentsState extends State<Addstudents> {
  final GlobalKey<FormFieldState> _key = GlobalKey<FormFieldState>();
  final GlobalKey<FormFieldState> key1 = GlobalKey<FormFieldState>();
   final GlobalKey<FormState> Key2 = GlobalKey<FormState>();
  final GlobalKey<FormState> formKey = GlobalKey<FormState>();
    TextEditingController nameController = TextEditingController();
  TextEditingController emailController = TextEditingController();
  TextEditingController phoneController = TextEditingController();
   TextEditingController passwordController = TextEditingController();
   bool isEdit = false;
   bool isLoading = false;
   List<Studentdata> al = [];
     List<int>semesters = [1,2,3,4,5,6,7,8];
     List<int>fee = [10000,20000,30000,40000,50000,60000,70000,80000];
     List<DropdownMenuItem> course = [];
  List<String> depart = [];
  int? semvalue;
  int?feevalue;
  String? coursevalue;
  String? departvalue;
   String? mydocid;
   @override
  void initState() {
   // fetchdata();
    fetchdepartmentdata();
    // fetchcoursedata();
    super.initState();
  }
//      void addstudenttofirebase() async {
//       final studentCred = await FirebaseAuth.instance
//           .createUserWithEmailAndPassword(
//               email: emailController.text, password: passwordController.text);
// if(studentCred.user!.uid.isNotEmpty){
// // ignore: unused_local_variable
//     final response =
//         await FirebaseFirestore.instance.collection("Coursestudent").add({
//       "name": nameController.text,
//       "email": emailController.text,
//       "phonenumber": int.parse(phoneController.text),
//       "departmentname": departvalue,
//        "course": coursevalue,
//        "semester": semvalue,
//        "uid": FirebaseAuth.instance.currentUser!.uid,
//     });
//      // ignore: unused_local_variable
     
//     setState(() {
//       nameController = TextEditingController();
//       emailController = TextEditingController();
//       phoneController = TextEditingController();
//      fetchdata();
//     });
// }
//   }
void addstudenttofirebase() async {
  final studentCred = await FirebaseAuth.instance
      .createUserWithEmailAndPassword(
          email: emailController.text, password: passwordController.text);

  if (studentCred.user!.uid.isNotEmpty) {
    // Get the latest roll number
    final latestRollNumberQuery = await FirebaseFirestore.instance
        .collection("Coursestudent")
        .orderBy("rollno", descending: true)
        .limit(1)
        .get();

    int newRollNumber = 2000;

    if (latestRollNumberQuery.docs.isNotEmpty) {
      
      newRollNumber = latestRollNumberQuery.docs[0]["rollno"] + 1;
    }

   
    // ignore: unused_local_variable
    final response = await FirebaseFirestore.instance
        .collection("Coursestudent")
        .add({
      "name": nameController.text,
      "email": emailController.text,
      "phonenumber": int.parse(phoneController.text),
      "departmentname": departvalue,
      "course": coursevalue,
      "semester": semvalue,
      "uid": FirebaseAuth.instance.currentUser!.uid,
      "rollno": newRollNumber, 
      "token" : "",
      "fee" : feevalue,
      "feestatus": "Unpaid",
    });

    setState(() {
      nameController = TextEditingController();
      emailController = TextEditingController();
      phoneController = TextEditingController();
      fetchdata();
    });
  }
}


        void fetchdepartmentdata() async {
  
    depart.clear();
    final response =
        await FirebaseFirestore.instance.collection("Department").get();

    if (response.docs.isNotEmpty) {
      setState(() {
        for (var data1 in response.docs) {
         
            String departmentname = data1["departmentname"];
           
            depart.add(departmentname);
          
        }
      });
    }

  }
        void fetchcoursedata() async {
          
    final response = await FirebaseFirestore.instance.collection("Course").where("departmentname",isEqualTo: (departvalue)).get();

    if (response.docs.isNotEmpty) {
      course.clear();
   
      setState(() {
          
        for (var data1 in response.docs) {
         
            String coursename = data1["course"];

            course.add(DropdownMenuItem(
              
              value:  coursename,
              child: Text(coursename)
            ));
        }
       
      });
    }
  
  }
  void fetchFilteredData() async {
  setState(() {
    isLoading = true;
  });

  al.clear();

  final response = await FirebaseFirestore.instance
      .collection("Coursestudent")
      .where("departmentname", isEqualTo: departvalue)
      .where("course", isEqualTo: coursevalue)
      .where("semester", isEqualTo: semvalue)
      .get();

  if (response.docs.isNotEmpty) {
    setState(() {
      for (var data1 in response.docs) {
        String docid = data1.id;
        String email = data1["email"];
        String name = data1["name"];
        int phonenumber = data1["phonenumber"];
        String departname = data1["departmentname"];
        String coursename = data1["course"];
        int semesters = data1["semester"];
        String uid = data1["uid"]; 
        int rollno = data1["rollno"];
String token = data1["token"];
int fee = data1["fee"];
        al.add(Studentdata(docid, email, name, phonenumber, departname, coursename, semesters,uid,rollno,token,fee));
      }    });
    }
  

  setState(() {
    isLoading = false;
  });
}
    void fetchdata() async {
    setState(() {
      isLoading = true;
    });
    al.clear();
    final response =
        await FirebaseFirestore.instance.collection("Coursestudent").get();

    if (response.docs.isNotEmpty) {
      setState(() {
        for (var data1 in response.docs) {
            String docid = data1.id;
            String email = data1["email"];
            String name = data1["name"];
            int phonenumber = data1["phonenumber"];
             String departname = data1["departmentname"];
            String coursename = data1["course"];
            int semesters = data1["semester"];
            String uid = data1["uid"];
            int rollno = data1["rollno"];
            String token = data1["token"];
            int fee = data1["fee"];
            al.add(Studentdata(docid, email, name,phonenumber,departname,coursename,semesters,uid,rollno,token,fee));
        }
      });
    }
    setState(() {
      isLoading = false;
    });
  } 
    void deleteStudent(String docid) async {
    await FirebaseFirestore.instance
        .collection("Coursestudent")
        .doc(docid)
        .delete();
    fetchFilteredData();
  }
    void updateStudentdata() async {
    await FirebaseFirestore.instance
        .collection("Coursestudent")
        .doc(mydocid)
        .update({
      "name": nameController.text,
      "email": emailController.text,
      "phonenumber": int.parse(phoneController.text),
      "semester": semvalue,
      "fee" : feevalue
    });
    setState(() {
      isEdit = false;
      nameController = TextEditingController();
      phoneController = TextEditingController();
      emailController = TextEditingController();
      passwordController = TextEditingController();
      fetchFilteredData();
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
                    'Add Student',
                    style: TextStyle(fontWeight: FontWeight.w600),
                  ),
                  content: Form(
                    key: formKey,
                    child: SingleChildScrollView(
                      child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        TextFormField(
                          controller: nameController,
                          decoration: const InputDecoration(
                            labelText: 'Enter Name',
                            prefixIcon: Icon(Icons.person),
                          ),
                          validator: (value) {
                            if (value!.isEmpty) {
                              return 'Please Enter Name';
                            }
                            return null;
                          },
                        ),
                        TextFormField(
                          controller: emailController,
                          decoration: const InputDecoration(
                            labelText: 'Enter Email',
                            prefixIcon: Icon(Icons.email),
                          ),
                          validator: (value) {
                            if (value!.isEmpty) {
                              return 'Please Enter Email';
                            }
                            return null;
                          },
                        ),
                           TextFormField(
  obscureText: true,
  controller: passwordController,
  decoration: const InputDecoration(
    labelText: 'Enter Password',
    prefixIcon: Icon(Icons.password),
  ),
  validator: (value) {
    if (value!.isEmpty) {
      return 'Please enter a password';
    } else if (value.length < 6) {
      return 'Password must be at least 6 characters';
    }
    return null;
  },
),
                        TextFormField(
                          inputFormatters: [
                            FilteringTextInputFormatter.digitsOnly
                          ],
                          controller: phoneController,
                          decoration: const InputDecoration(
                            labelText: 'Enter Phone Number',
                            prefixIcon: Icon(Icons.phone),
                          ),
                          validator: (value) {
                            if (value!.isEmpty) {
                              return 'Please Enter Phone Number';
                            }else if (value.length != 10){
return "Enter a valid 10-digit phone number";
                }
                            return null;
                          },
                        ), const SizedBox(height: 10,),
                         DropdownButtonFormField
                               ( decoration: const InputDecoration(
    prefixIcon: Icon(Icons.notes,),
  ),
          icon: const Icon(Icons.arrow_downward),
          hint: const Text("Select Department"),
          items: depart.map((value) {
            return DropdownMenuItem(
              value: value,
              child: Text(value.toString()),
            );
          }).toList(),
          onChanged: (value) {
            setState(() {
              _key.currentState!.reset();
              departvalue = value.toString();
              
              fetchcoursedata();
            });
          },
         
        ),
        const SizedBox(height: 10,),
                          DropdownButtonFormField(
                            key: _key,
                        decoration: const InputDecoration(
    prefixIcon: Icon(Icons.school_sharp,),
  ),
          icon: const Icon(Icons.arrow_downward),
          hint: const Text("Select Course"),
          items: course,
          onChanged: (value) {
            setState(() {
              coursevalue = value.toString();
              
            });
          },
          
        ), const SizedBox(height: 10,),
          
                               DropdownButtonFormField
                               ( decoration: const InputDecoration(
    prefixIcon: Icon(Icons.notes,),
  ),
          icon: const Icon(Icons.arrow_downward),
          hint: const Text("Select Semester"),
          items: semesters.map((int value) {
            return DropdownMenuItem(
              value: value,
              child: Text(value.toString()),
            );
          }).toList(),
          onChanged: (value) {
            setState(() {
              semvalue = value;
            });
          },
         
        ),
        const SizedBox(height: 10,),
          
                               DropdownButtonFormField
                               ( decoration: const InputDecoration(
    prefixIcon: Icon(Icons.notes,),
  ),
          icon: const Icon(Icons.arrow_downward),
          hint: const Text("Select Fee"),
          items: fee.map((int value) {
            return DropdownMenuItem(
              value: value,
              child: Text(value.toString()),
            );
          }).toList(),
          onChanged: (value) {
            setState(() {
              feevalue = value;
            });
          },
         
        ),
                      ],
                    ),
                    )
                  ),
                  actions: [
                    TextButton(
                      child: const Text('Cancel'),
                      onPressed: () {
                        Navigator.of(context).pop();
                        isEdit = false;
                        setState(() {
                          nameController = TextEditingController();
                          phoneController = TextEditingController();
                          passwordController = TextEditingController();
                          emailController = TextEditingController();
                        });
                      },
                    ),
                    isEdit
                        ? TextButton(
                            onPressed: () {
                              if (formKey.currentState!.validate()) {
                                updateStudentdata();
                                Navigator.pop(context);
                              }
                            },
                            child: const Text('Update Details'),
                          )
                        : TextButton(
                            onPressed: () {
                              if (formKey.currentState!.validate()) {
                               addstudenttofirebase();   
                                sendstudentEmail().sendcredentials(emailController.text, passwordController.text);
                                Navigator.pop(context);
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
    return  MaterialApp(
      home: Scaffold(
         appBar: AppBar(
          title: const Text("EDU MOSAIC", style: TextStyle(color:Colors.white)),
          backgroundColor: const Color.fromRGBO(8, 83, 124, 1),
          centerTitle: true,
           leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () {
            Navigator.of(context).pop();
          },
        ),
      ), floatingActionButton: FloatingActionButton.extended(
          backgroundColor: const Color.fromARGB(255, 0, 112, 164),
          onPressed: () {
          showmydialog();
          },
          label: const Text("Student"),
          icon: const Icon(Icons.add),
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
                        "Manage Students",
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
           Padding(padding: const EdgeInsets.all(16),
           child: Form(
            key: Key2,
            child: 
            Column(
children: [
Row(
  children: [
Expanded(child:  DropdownButtonFormField
                               ( decoration: const InputDecoration(
    prefixIcon: Icon(Icons.notes, ),
      border: OutlineInputBorder(
                    borderRadius: BorderRadius.all(
                      Radius.circular(30.0),           
                    ),
                    
      ),
      
      
  ),
 
          icon: const Icon(Icons.arrow_downward),
          hint: const Text("Department"),
          items: depart.map((value) {
            return DropdownMenuItem(
              value: value,
              child: Text(value.toString()),
            );
          }).toList(),
          onChanged: (value) {
            setState(() {
              key1.currentState!.reset();
              departvalue = value.toString();
              
              fetchcoursedata();
            });   
          },
           validator: (values) {
            if(values == null)
            {
              return "Please Select Department";
            }
            return null;
            
          },
         
        ),),
        const SizedBox(width: 10,),
        
        Expanded(child: DropdownButtonFormField(
                            key: key1,
                        decoration: const InputDecoration(
    prefixIcon: Icon(Icons.school_sharp,),
     border: OutlineInputBorder(
                    borderRadius: BorderRadius.all(
                      Radius.circular(30.0),
                    ),
      ),
      
  ),
          icon: const Icon(Icons.arrow_downward),
          hint: const Text("Course"),
          items: course,
          onChanged: (value) {
            setState(() {
              coursevalue = value.toString();
              
            });
          },
           validator: (values) {
            if(values == null)
            {
              return "Please Select Course";
            }
            return null;
          },
          
        ),
        ),
  ],
),
   const SizedBox(height: 10,),
          Row(
            children: [
              Expanded(child: 
               DropdownButtonFormField
                               ( 
                                
                                decoration: const InputDecoration(
    prefixIcon: Icon(Icons.notes,),
    
     border: OutlineInputBorder(
                    borderRadius: BorderRadius.all(
                      Radius.circular(30.0),
                    ),

      ),
  ),
          icon: const Icon(Icons.arrow_downward),
          hint: const Text("Semester"),
          items: semesters.map((int value) {
            return DropdownMenuItem(
              value: value,
              child: Text(value.toString()),
            );
          }).toList(),
          onChanged: (value) {
            setState(() {
              semvalue = value;
            });
          },
          validator: (values) {
            if(values == null)
            {
              return "Please Select Semester";
            }
            return null;
          },
         
        ),),
         const SizedBox(width: 10,),
      SizedBox(
 width: MediaQuery.of(context).size.width * 0.45,
  child: ElevatedButton(
    style: ElevatedButton.styleFrom(
      padding: const EdgeInsets.symmetric(horizontal: 80.0, vertical: 20.0),
      backgroundColor: const Color.fromARGB(255, 86, 129, 188),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(30.0),
      ),
    ),
    onPressed: () {
      if(Key2.currentState!.validate()){
      fetchFilteredData();
      Key2.currentState!.reset();
      }
    },
    child: const Icon(Icons.search)),
  ),
          


            ],
          )
                              
],
            ),),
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
                        mainAxisExtent: 270),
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
                              al[i].name,
                              style: const TextStyle(
                                  fontSize: 18, fontWeight: FontWeight.bold),
                            ),
                            const SizedBox(height: 8.0),
                            Text(
                              'Rollno: ${al[i].rollNo.toString()}',
                              style: const TextStyle(fontSize: 14),
                            ),
                            const SizedBox(height: 8.0),
                            Text(
                              'Phone: ${al[i].phonenumber.toString()}',
                              style: const TextStyle(fontSize: 14),
                            ),
                            const SizedBox(height: 8.0),
                            Text(
                              'Email: ${al[i].email}',
                              style: const TextStyle(fontSize: 14),
                            ),
                            const SizedBox(height: 8.0),
                            Text(
                              'Department: ${al[i].departmentname}',
                              style: const TextStyle(fontSize: 14),
                            ),
                            const SizedBox(height: 8.0),
                            Text(
                              'Course: ${al[i].coursename}',
                              style: const TextStyle(fontSize: 14),
                            ),
                            const SizedBox(height: 8.0),
                            Text(
                              'Semester: ${al[i].semesters.toString()}',
                              style: const TextStyle(fontSize: 14),
                            ),
                            const SizedBox(height: 8.0),
                            Text(
                              'Fee: ${al[i].fee.toString()}',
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
            content: const Text('Are you sure you want to delete this Student?'),
            actions: [
              TextButton(
                child: const Text('Cancel'),
                onPressed: () {
                  Navigator.of(context).pop(); 
                },
              ),
              TextButton(
                child: const Text('Delete'),
                onPressed: () {
                 deleteStudent(al[i].docid);
                    // newCount --;
                    // updateTeacherCount();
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
                                       isEdit = true;
                                      setState(() {
                                        nameController.text = al[i].name;
                                        emailController.text = al[i].email;
                                        phoneController.text =
                                            al[i].phonenumber.toString();
                                       
                                        mydocid = al[i].docid;
                                        showmydialog();
                                      });
                                    },
                                    icon: const Icon(
                                      Icons.edit,
                                      color: Color.fromARGB(255, 15, 87, 120),
                                    )),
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
        )
      ),
    );
  }
}