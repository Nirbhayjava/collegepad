import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

import 'studentdatawisedata.dart';

// ignore: must_be_immutable
class Studentattendencedatewise extends StatefulWidget {
    final String? docid;
  Map<String,String> subjectmap = {};
   Studentattendencedatewise({super.key,required this.docid,required this.subjectmap});

  @override
  State<Studentattendencedatewise> createState() => StudentattendencedatewiseState();
}

class StudentattendencedatewiseState extends State<Studentattendencedatewise> {

  List<Studentdatawise> al =  [];
  final GlobalKey<FormFieldState> key1 = GlobalKey<FormFieldState>();
  bool isLoading = false;
  @override
  void initState() {
    super.initState();
    dateController.text = DateTime.now().toIso8601String().split("T")[0];
    getsubjectattendence();
  }

//   void getsubjectattendence() async{
//      setState(() {
//     isLoading = true;
//   });
// al.clear();
//   for(var data in widget.subjectmap.entries){
    
//  final response2 = await FirebaseFirestore.instance.collection("Attendence").where("subjectdocid",isEqualTo: data.value).where("Date",isEqualTo: dateController.text).get();
// final response1 = await FirebaseFirestore.instance.collection("Coursestudent").doc(widget.docid).collection("Attendence").where("subjectdocid",isEqualTo: data.value).where("Date",isEqualTo: dateController.text).get();

// if (response1.docs.isNotEmpty && response2.docs.isNotEmpty)  {

//       setState(() {
//              String subjectname = data.key;
//              String status = "Present";

//              al.add(Studentdatawise(subjectname, status));
//       });
  
//     }
//     else if(response2.docs.isEmpty && response1.docs.isEmpty)
//     {
//  setState(() {
//              String subjectname = data.key;
//              String status = "NA";

//              al.add(Studentdatawise(subjectname, status));
//       });

//     }
//     else if(response2.docs.isNotEmpty && response1.docs.isEmpty){
//  setState(() {
//              String subjectname = data.key;
//              String status = "Absent";

//              al.add(Studentdatawise(subjectname, status));
//       });

//     }
//      else{
//        setState(() {
//              String subjectname = data.key;
//              String status = "NA";

//              al.add(Studentdatawise(subjectname, status));
//       });
//      }   
// }
//  setState(() {
//     isLoading = false;
//   });
//   }
void getsubjectattendence() {
  setState(() {
    isLoading = true;
  });
  al.clear();

  for (var data in widget.subjectmap.entries) {
    CollectionReference attendenceCollection =
        FirebaseFirestore.instance.collection("Attendence");

    CollectionReference courseStudentCollection =
        FirebaseFirestore.instance.collection("Coursestudent");

    attendenceCollection.where("subjectdocid", isEqualTo: data.value).where("Date", isEqualTo: dateController.text).snapshots().listen((QuerySnapshot response2) async {
      final response1 = await courseStudentCollection
          .doc(widget.docid)
          .collection("Attendence")
          .where("subjectdocid", isEqualTo: data.value)
          .where("Date", isEqualTo: dateController.text)
          .get();

      if (response1.docs.isNotEmpty && response2.docs.isNotEmpty) {
        setState(() {
          String subjectname = data.key;
          String status = "Present";

          al.add(Studentdatawise(subjectname, status));
        });
      } else if (response2.docs.isEmpty && response1.docs.isEmpty) {
        setState(() {
          String subjectname = data.key;
          String status = "NA";

          al.add(Studentdatawise(subjectname, status));
        });
      } else if (response2.docs.isNotEmpty && response1.docs.isEmpty) {
        setState(() {
          String subjectname = data.key;
          String status = "Absent";

          al.add(Studentdatawise(subjectname, status));
        });
      } else {
        setState(() {
          String subjectname = data.key;
          String status = "NA";

          al.add(Studentdatawise(subjectname, status));
        });
      }
    });
  }

  setState(() {
    isLoading = false;
  });
}

  TextEditingController dateController = TextEditingController();
  @override
  Widget build(BuildContext context) {
    return Scaffold(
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
                          Text("Daily Attendence",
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
Row(
  children: [
   Expanded(child:   GestureDetector(
      key: key1,
                                        onTap: (

                                        ) async {
                                          final selectedDate =
                                              await showDatePicker(
                                            context: context,
                                            initialDate: DateTime.now(),
                                            firstDate: DateTime(1900),
                                            lastDate: DateTime.now(),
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
                        hintText: "Pick Date",
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.all(Radius.circular(50)),
                        ),
                        prefixIcon: Icon(Icons.date_range),
                        
                      ),
                    ),
                                        ),
                                      ),
    ),
    
    ),
SizedBox(
 width: MediaQuery.of(context).size.width * 0.40,
  child: ElevatedButton(
  onPressed: () {
    getsubjectattendence();
  },
  style: ElevatedButton.styleFrom(
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(50.0),
    ), backgroundColor: const Color.fromARGB(255, 73, 133, 219), 
       padding: const EdgeInsets.symmetric(
                            horizontal: 40.0, vertical: 20.0),
  ),
  child: const Icon(Icons.search),
),
),
const SizedBox(width: 16,),
  ],
),

isLoading ? const RefreshProgressIndicator() : 

                Padding(
                padding: const EdgeInsets.only(
                    left: 22, right: 22, bottom: 22, top: 10),
                child: Column(children: [
                  GridView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount:
                            (MediaQuery.of(context).size.width > 600) ? 4 : 2,
                        mainAxisSpacing: 22,
                        crossAxisSpacing: 22,
                        mainAxisExtent: 100),
                    itemCount: al.length,
                    itemBuilder: (context, i) {
                       Color gridColor;
    if (al[i].status == 'Present') {
      gridColor = const Color.fromARGB(255, 201, 255, 218) ; 
    } else if (al[i].status == 'Absent') {
      gridColor = const Color.fromARGB(255, 255, 197, 193);
    } else if ( al[i].status == 'NA') {
gridColor = const Color.fromARGB(255, 180, 220, 255);
    }
     else {
      gridColor = Colors.transparent; 
    }
                      return Container(
                        // margin: const EdgeInsets.all(8.0),
                        padding: const EdgeInsets.only(top: 10),
                        decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(16),
                            color:  gridColor,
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
                              al[i].subjectname,
                              style: const TextStyle(
                                  fontSize: 16, fontWeight: FontWeight.bold),
                            ),
                            const SizedBox(height: 8.0),
                            Text(
                              'Status : ${al[i].status}',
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