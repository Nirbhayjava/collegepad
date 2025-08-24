import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'Studentdata.dart';

class Markattendence extends StatefulWidget {
  final String departmentName;
   final String subjectname;
  final String courseName;
  final int semester;
  final String subjectdocid;
  const Markattendence({super.key,required this.departmentName,
    required this.courseName,
    required this.semester,required this.subjectname,required this.subjectdocid});

  @override
  State<Markattendence> createState() => _MarkattendenceState();
}

class _MarkattendenceState extends State<Markattendence> {
  List <String> presentstudent = [];
  Map<String, bool> attendanceStatus = {};
  bool isMarked = false;
  DateTime datetoday = DateTime.now();
  String mydate = "";
    List<Studentdata> al = [];
  bool isLoading = true;
  String? email;
  String? userName;
  int totalpresentstudent = 0;
  int lecturecount = 0;
  
  
    Future<void> loadUserName() async {
    SharedPreferences sharedpref = await SharedPreferences.getInstance();
    setState(() {
      userName = sharedpref.getString("userName");
email = sharedpref.getString("email");
    });
  }
  void showAttendanceSnackbar() {
  ScaffoldMessenger.of(context).showSnackBar(
    const SnackBar(
      content: Text('Attendance Marked'),
      duration: Duration(seconds: 2), 
    ),
  );
  fetchattendence();
}

  @override
  void initState() {
    loadUserName();
      mydate = datetoday.toString().substring(0,10);
      fetchattendence();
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
          if (data1["departmentname"] == widget.departmentName && data1["course"] == widget.courseName && data1["semester"] == widget.semester) {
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
            al.add(Studentdata(docid,email,name,phonenumber,departmentname,coursename,semesters,uid,rollno,studenttoken,fee));
            
          }
        }
        al.sort((a, b) => a.rollNo.compareTo(b.rollNo));
      });
    }
    setState(() {
      isLoading = false;
    });
  }
void fetchattendence() async{
  final response = await FirebaseFirestore.instance.collection("Attendence").where("Date",isEqualTo: (mydate)).where(
    "Department",isEqualTo: (widget.departmentName)).where("Semester",isEqualTo: (widget.semester)).where("Course",isEqualTo: (widget.courseName)).where("Subject",isEqualTo: (widget.subjectname)).get();
  if (response.docs.isNotEmpty) {
setState(() {
  isMarked = true;
isLoading = false;
});
  }
  else{
    setState(() {
      isMarked = false;
fetchdata();
    });
  }
}
  void uploadattendence() async {
   await FirebaseFirestore.instance.collection("Attendence").add({
       "Date" : mydate,
       "Department" : widget.departmentName,
       "Course": widget.courseName,
       "Semester" : widget.semester,
       "subjectdocid" : widget.subjectdocid,
       "Subject": widget.subjectname,
       "Teachername" : userName,
       "Teacheremail" : email,
       "TotalStudents" : al.length,
       "Totalpresent" :  presentstudent.length,
       });

       studentattendence();
       subjectattendence();
       subjectstudenceattendence();
  }

  void studentattendence() async{
     for (int i = 0; i < presentstudent.length; i++){
final response = FirebaseFirestore.instance.collection("Coursestudent");
  response.doc(presentstudent[i]).collection("Attendence").add({
       "Date" : mydate,
     "subjectdocid" : widget.subjectdocid,
  });
  }
  }
    void subjectattendence() async{
  final response1 = await FirebaseFirestore.instance.collection("Subject").doc(widget.subjectdocid).collection("Lecture").get();
if(response1.docs.isEmpty){
final response = FirebaseFirestore.instance.collection("Subject");
  response.doc(widget.subjectdocid).collection("Lecture").add({
    "Lectures" : 1,
  });
  } else{
    for(var data in response1.docs)
    {
      int count = data["Lectures"];
      print("------> ${count++}");
 // ignore: unused_local_variable
 final response = await FirebaseFirestore.instance.collection("Subject").doc(widget.subjectdocid).collection("Lecture").doc(data.id).update({
    "Lectures" : count++
 });
    }
  }   
    }
    void subjectstudenceattendence() async{
       for (int i = 0; i < presentstudent.length; i++){
  final response1 = await FirebaseFirestore.instance.collection("Coursestudent").doc(presentstudent[i]).collection("Lecture").where("subjectdocid",isEqualTo: widget.subjectdocid).get();
if(response1.docs.isEmpty){
final response = FirebaseFirestore.instance.collection("Coursestudent");
  response.doc(presentstudent[i]).collection("Lecture").add({
    "Lectures" : 1,
    "subjectdocid" : widget.subjectdocid,
  });
  } else{
    for(var data in response1.docs)
    {
      int count = data["Lectures"];
      print("------> ${count++}");
 // ignore: unused_local_variable
 final response = await FirebaseFirestore.instance.collection("Coursestudent").doc(presentstudent[i]).collection("Lecture").doc(data.id).update({
    "Lectures" : count++,
    "subjectdocid" : widget.subjectdocid,
 });
    }
  }
    }
    }
  bool light = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
       appBar: AppBar(  title: const Text("EDU MOSAIC",style: TextStyle(color: Colors.white),),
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
                     Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                    Column(
                      children: [
                        Padding(
                      padding:
                          const EdgeInsets.only(top: 3, left: 5, bottom: 15),
                      child: Text(
                        "Mark Student Attendance",
                        style: Theme.of(context).textTheme.titleMedium!.merge(
                              const TextStyle(
                                fontWeight: FontWeight.w700,
                                fontSize: 18.0,
                              ),
                            ),
                      ),
                    ),
                    Padding(
          padding: const EdgeInsets.only(bottom: 5),
          child: Text(
            "Date: $mydate ",
            style: const TextStyle(
              fontSize: 14,
              color: Colors.black54,
            ),
          ),
          
        ),
                      ],
                    ),
                    const SizedBox(width: 20,),
                     Badge(
                    largeSize: 20,
                      textStyle: const TextStyle(fontSize: 15),
label: Text(al.length.toString()),
backgroundColor: Colors.lightBlue
                    ),
                      ],
                     ),
                    
             const SizedBox(height: 10,)
                  ],
                ),
              ),
            ),
            isLoading? const CircularProgressIndicator():
            (isMarked)?Padding ( padding: const EdgeInsets.all(16),
            child: Container(
    padding: const EdgeInsets.all(16.0),
    decoration: BoxDecoration(
      borderRadius: BorderRadius.circular(16),
      color: const Color.fromARGB(255, 180, 220, 255),
    ),
    child: const Text(
      'Attendance Marked',
      style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
    ),
  ),
            ):
            (al.isEmpty)?
  const Center(child: Padding(padding: EdgeInsets.all(15),
  child: Text("No Data Found"),
  ))
  :
           Padding(
  padding: const EdgeInsets.only(left: 22, right: 22, bottom: 22, top: 22),
  child: Column(
    children: [
      GridView.builder(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: (MediaQuery.of(context).size.width > 600) ? 4 : 1,
          mainAxisSpacing: 22,
          crossAxisSpacing: 22,
          mainAxisExtent: 110,
        ),
        itemCount: al.length,
        itemBuilder: (context, i) {
          return Padding(
            padding: const EdgeInsets.all(0),
            child: InkWell(
              borderRadius: BorderRadius.circular(16),
              splashColor: const Color.fromARGB(255, 205, 214, 255),
              onTap: () {
                // Handle onTap action
              },
              child: Ink(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(16.0),
                  color: const Color.fromARGB(255, 226, 243, 251),
                  boxShadow: const [
                    BoxShadow(
                      color: Color.fromARGB(255, 226, 226, 226),
                      blurRadius: 1,
                      offset: Offset(1, 3),
                    )
                  ],
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const SizedBox(height: 8.0),
                    Text(
                      al[i].name,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 8.0),
                    Text(
                      'Rollno: ${al[i].rollNo}',
                      style: const TextStyle(
                        fontSize: 14,
                      ),
                    ),
                    const SizedBox(height: 8.0),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Text("Absent"),
                  Switch(
                                  value: attendanceStatus[al[i].docid] ?? false,
                                  activeColor: Colors.green,
                                  onChanged: (bool value) {
                                    setState(() {
                                      attendanceStatus[al[i].docid] = value;
                                      if (value) {
                                        presentstudent.add(al[i].docid);
                                        print("!!!!!!!!!!!!!!!!!!!${presentstudent.length}");
                                      } else {
                                        presentstudent.remove(al[i].docid);
                                        print("@@@@@@@@@@@@@@@@@@@${presentstudent.length}");
                                      }
                                    });
                                  },
                                ),
     const Text("Present"),
                    ],
                  )


                  ],
                ),
              ),
            ),
          );
        },
      ),
      const SizedBox(
        height: 15,
      ),
      ElevatedButton.icon(onPressed: (){
uploadattendence();
showAttendanceSnackbar();

}, icon: const Icon(Icons.upload), label: const Text("Submit"), style: ButtonStyle(
    backgroundColor: WidgetStateProperty.all(const Color.fromARGB(255, 18, 111, 193), ),  shape: WidgetStateProperty.all(
      RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12.0), 
      ),
    ),)
    ,
    )
    
    ],
  ),
)

    ],
  )
],
      ),
    );
  }
}