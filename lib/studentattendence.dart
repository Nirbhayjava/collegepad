import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

import 'attendencemarked.dart';

// ignore: must_be_immutable
class Studentattendence extends StatefulWidget {
  final String? docid;
  Map<String,String> subjectmap = {};
 
   Studentattendence({super.key,required this.docid,required this.subjectmap});

  @override
  State<Studentattendence> createState() => StudentattendenceState();
}

class StudentattendenceState extends State<Studentattendence> {
   List<Attendencemarked> al=[];
   bool isLoading = false;

  @override
  void initState() {
    getstudentlecture();
    super.initState();
  }
  double overallAttendance() {
  if (al.isEmpty) {
    return 0.0;
  }

  int totalAttended = 0;
  int totalLectures = 0;

  for (var subject in al) {
    totalAttended += subject.attendedlecture;
    totalLectures += subject.total;
  }

  return totalLectures > 0 ? totalAttended / totalLectures : 0.0;
  

}

// void getstudentlecture () async{
//   setState(() {
//     isLoading = true;
//   });
//   al.clear();
//   String name = "";
//   int attended = 0;
//   int total = 0;
//   for(var data in widget.subjectmap.entries){
    
//      final response2 = await FirebaseFirestore.instance.collection("Subject").doc(data.value).collection("Lecture").get();
// final response1 = await FirebaseFirestore.instance.collection("Coursestudent").doc(widget.docid).collection("Lecture").where("subjectdocid",isEqualTo: data.value).get();

  

// if (response1.docs.isNotEmpty) {

//       setState(() {
//               for (var data1 in response1.docs) {
//           int attendedlecture = data1["Lectures"];
//           String subjectdocid = data1["subjectdocid"]; 
//           attended = attendedlecture;
//           name = data.key;
//           print("@@@@@@@@@@@@@@@@@@@@@@@@@@$attendedlecture");
//           print(subjectdocid);
     
//         }
//       });
  
//     }
//     else
//     {
//       setState(() {
//           attended = 0;
//           name = data.key;
//       });
//     }
//     if (response2.docs.isNotEmpty) {
//       setState(() {
//         for (var data1 in response2.docs) {
//           int lecture = data1["Lectures"];
//           print("@@@@@@@@@@@@@@@@@@@@@@@@@@$lecture");
//           total = lecture;
//         }
  
//       });
        
//     }
//     else{
//       setState(() {
//         total = 0;
//       });
//     }


//    setState(() {
      
//       al.add(Attendencemarked(name, attended, total));
//    });
   
    
// }

// setState(() {
//   isLoading = false;
// });

// }
void getstudentlecture() {
  setState(() {
    isLoading = true;
  });
  al.clear();
  String name = "";
  int attended = 0;
  int total = 0;

  for (var data in widget.subjectmap.entries) {
    CollectionReference lectureCollection =
        FirebaseFirestore.instance.collection("Subject").doc(data.value).collection("Lecture");

    CollectionReference courseStudentCollection =
        FirebaseFirestore.instance.collection("Coursestudent").doc(widget.docid).collection("Lecture");

    lectureCollection.snapshots().listen((QuerySnapshot response2) async {
      final response1 = await courseStudentCollection
          .where("subjectdocid", isEqualTo: data.value)
          .get();

      if (response1.docs.isNotEmpty) {
        setState(() {
          for (var data1 in response1.docs) {
            int attendedlecture = data1["Lectures"];
            String subjectdocid = data1["subjectdocid"];
            attended = attendedlecture;
            name = data.key;
            print("@@@@@@@@@@@@@@@@@@@@@@@@@@$attendedlecture");
            print(subjectdocid);
          }
        });
      } else {
        setState(() {
          attended = 0;
          name = data.key;
        });
      }

      if (response2.docs.isNotEmpty) {
        setState(() {
          for (var data1 in response2.docs) {
            int lecture = data1["Lectures"];
            print("@@@@@@@@@@@@@@@@@@@@@@@@@@$lecture");
            total = lecture;
          }
        });
      } else {
        setState(() {
          total = 0;
        });
      }

      setState(() {
        al.add(Attendencemarked(name, attended, total));
      });
    });
  }

  setState(() {
    isLoading = false;
  });
}

  
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      
      body: ListView(
        children:   [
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
                child: SingleChildScrollView(
                  child: Column(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                          Text("Overall Attendence",
                        style: Theme.of(context).textTheme.titleMedium!.merge(
                              const TextStyle(
                                fontWeight: FontWeight.w700,
                                fontSize: 18.0,
                              ),
                            ),
                      ),
                    
                    const SizedBox(width: 10,),
                      ],
                    ),
                  ],
                ),
                ),
              ),
            ),
             const SizedBox(height: 8,),
isLoading ? const RefreshProgressIndicator() : 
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
                        mainAxisExtent: 120),
                    itemCount: al.length,
                    itemBuilder: (context, i) {
    //                   double attendancePercentage = (al[i].attendedlecture / al[i].total * 100);
    // Color cardColor = (attendancePercentage >= 75 )
    //     ? const Color.fromARGB(255, 226, 243, 251) 
    //     : const Color.fromARGB(255, 255, 113, 103);
      double attendancePercentage = (al[i].total > 0)
        ? (al[i].attendedlecture / al[i].total * 100)
        : 100.0; 

    Color cardColor = (attendancePercentage >= 75)
        ? const Color.fromARGB(255, 201, 255, 218) 
        : const Color.fromARGB(255, 255, 197, 193);

                      return Container(
                        // margin: const EdgeInsets.all(8.0),
                        padding: const EdgeInsets.only(top: 10),
                        decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(16),
                            color:cardColor,
                            boxShadow: const [
                              BoxShadow(
                                  color: Color.fromARGB(255, 226, 226, 226),
                                  blurRadius: 1,
                                  offset: Offset(1, 3)),
                            ]
                            // Add a border for separation
                            ),
                        child: SingleChildScrollView(
                          child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              al[i].subjectname,
                              style: const TextStyle(fontSize: 16,fontWeight: FontWeight.bold),
                            ),
                            const SizedBox(height: 8.0),
                            Text(
                               'Percentage: ${(al[i].attendedlecture / al[i].total * 100).toStringAsFixed(2)}%',
                              style: const TextStyle(fontSize: 14,fontWeight: FontWeight.bold),
                            ),
                            const SizedBox(height: 8.0),
                            Text(
                              'Attended Lecture: ${al[i].attendedlecture}',
                              style: const TextStyle(fontSize: 14),
                            ),
                             const SizedBox(height: 8.0),
Text(
                              'Total Lecture: ${al[i].total}',
                              style: const TextStyle(fontSize: 14),
                            ),
                            const SizedBox(height: 8.0),
                            
                          ],
                        ),
                        )
                      );
                    },
                  ),
                  const SizedBox( height: 28,),
                 Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                     Container(
    padding: const EdgeInsets.all(36.0),
    decoration: BoxDecoration(
      borderRadius: BorderRadius.circular(16),
      color: const Color.fromARGB(255, 204, 230, 255),
      boxShadow: const [
                              BoxShadow(
                                  color: Color.fromARGB(255, 226, 226, 226),
                                  blurRadius: 1,
                                  offset: Offset(1, 3)),
                            ]
    ),
    child: Row(
      children: [
        const Text(
      'Overall Attendance  :  ',
      style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
    ),
      
                  const SizedBox( width: 22,),
                   Stack(
                    
                        alignment: Alignment.center,
                        children: [
                          CircularProgressIndicator(
                            value: overallAttendance(),
                            backgroundColor: Colors.grey[200],
                            strokeWidth: 10,
                          strokeAlign: 4,
                            valueColor: const AlwaysStoppedAnimation<Color>(Colors.blue),
                          ),
                          Text(
                            '${(overallAttendance() * 100).toStringAsFixed(2)}%',
                            style: const TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.bold,
                              color: Colors.black,
                            ),
                          ),
                        ],
                      ),
                      ],
    )
  ),
                  ],
                 )
                  
                ])),
  ],
)
        ],
      ),
    );
  }
}