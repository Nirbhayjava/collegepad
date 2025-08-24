import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

import 'Studentdata.dart';
import 'studentchat.dart';

class Subjectstudents extends StatefulWidget {
    final String departmentName;
  final String courseName;
  final int semester;
  final String subjectname;

  const Subjectstudents({super.key, 
    required this.departmentName,
    required this.courseName,
    required this.semester,
    required this.subjectname
 
  });


  @override
  State<Subjectstudents> createState() => SubjectstudentsState();
}
class SubjectstudentsState extends State<Subjectstudents> {
  List<Studentdata> al = [];
  bool isLoading = true;

  @override
  void initState() {
    fetchdata();
    super.initState();
  }
  String searchQuery = '';

// List<Studentdata> getFilteredStudents() {
//   return al
//       .where((student) =>
//           student.name.toLowerCase().contains(searchQuery.toLowerCase()) ||
//           student.email.toLowerCase().contains(searchQuery.toLowerCase()))
//       .toList();
// }
List<Studentdata> getFilteredStudents() {
  List<Studentdata> filteredStudents = al
      .where((student) =>
          student.name.toLowerCase().contains(searchQuery.toLowerCase()) ||
          student.email.toLowerCase().contains(searchQuery.toLowerCase()))
      .toList();

  // Sort the students based on roll number
  filteredStudents.sort((a, b) => a.rollNo.compareTo(b.rollNo));

  return filteredStudents;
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
      });
    }
    setState(() {
      isLoading = false;
    });
  }

  void fetchstudentmessage () async{

  }


  @override
  Widget build(BuildContext context) {
    return  MaterialApp(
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
                          Text("Students Queries",
                        style: Theme.of(context).textTheme.titleMedium!.merge(
                              const TextStyle(
                                fontWeight: FontWeight.w700,
                                fontSize: 18.0,
                              ),
                            ),
                      ),
                    
                    const SizedBox(width: 10,),
//                     Badge(
//                     largeSize: 20,
//                       textStyle: const TextStyle(fontSize: 15),
// label: Text(al.length.toString()),
// backgroundColor: Colors.lightBlue
//                     ),



                      ],
                    ),
                   
                  ],
                ),
              ),
            ),
            isLoading? const CircularProgressIndicator():
           (al.isEmpty)?
  const Center(child: Padding(padding: EdgeInsets.all(15),
  child: Text("No Data Found"),
  ))
  :
  Padding(
  padding: const EdgeInsets.only(top: 18,left: 18,right: 18),
  child: TextField(
  onChanged: (value) {
    setState(() {
      searchQuery = value;
    });
  },
  decoration: InputDecoration(
    labelText: 'Search Student',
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
                        mainAxisExtent: 80),
                    itemCount: getFilteredStudents().length,
                    itemBuilder: (context, i) {
                      var filteredStudents = getFilteredStudents();
                      return Padding(
                      padding: const EdgeInsets.all(0),
                      child: InkWell(
                        borderRadius: BorderRadius.circular(16),
                        splashColor: const Color.fromARGB(255, 205, 214, 255),
                        onTap: () {
                           Navigator.push(context, MaterialPageRoute(builder: (_)=>  Studentchat(studentdocid : al[i].docid,departmentName :widget.departmentName,course:widget.courseName,semester : widget.semester, subjectname : widget.subjectname,studentname : filteredStudents[i].name,studenttoken : filteredStudents[i].studenttoken)));
                        },
                        child: Ink(
                          decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(
                                16.0,
                              ),
                              color: const Color.fromARGB(255, 226, 243, 251),
                              boxShadow: const [
                                BoxShadow(
                                    color: Color.fromARGB(255, 226, 226, 226),
                                    blurRadius: 1,
                                    offset: Offset(1, 3))
                              ]),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                               filteredStudents[i].name,
                              style: const TextStyle(
                                  fontSize: 16, fontWeight: FontWeight.bold),
                            ),
                            const SizedBox(height: 8.0),
                              Text(
                               'Rollno: ${filteredStudents[i].rollNo}',
                              style: const TextStyle(
                                  fontSize: 14, ),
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
          ],
        )
      ),
    );
  }
}