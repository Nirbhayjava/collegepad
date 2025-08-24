import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

import 'chatdata.dart';
import 'test.dart';

class Studentchat extends StatefulWidget {
  final String studentdocid;
      final String departmentName;
  final String course;
  final String subjectname;
  final int semester;
  final String studentname;
 final String studenttoken;
  const Studentchat({super.key,required this.studentdocid,
   required this.departmentName,
    required this.course,
    required this.semester,
    required this.subjectname,
  required this.studentname,
  required this.studenttoken
    });

  @override
  State<Studentchat> createState() => _StudentchatState();
}

class _StudentchatState extends State<Studentchat> {
List<Chatdata> al =[];
List<Chatdata> from =[];
List<Chatdata> to =[];
List <String> al2 = [];
 String mydate = "";
 String mytime= "";
  int messageId = 0;
  DateTime datetoday = DateTime.now();
bool isLoading = false;
CollectionReference? chatCollection;
 TextEditingController chatController = TextEditingController();
  @override
  void initState() {
    mydate = datetoday.toString().substring(0,10);
    
print(widget.studenttoken);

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
    
   fetchAssignteacherdata();
    super.initState();
  }

       void fetchAssignteacherdata() async {
    setState(() {
      isLoading = true;
    });
    al2.clear();
    final response =
        await FirebaseFirestore.instance.collection("Assignteacher").where("departmentname",isEqualTo: widget.departmentName).where("course",isEqualTo: widget.course).where("subject",isEqualTo: widget.subjectname).where("semester",isEqualTo: widget.semester).get();

    if (response.docs.isNotEmpty) {
      setState(() {
        for (var data1 in response.docs) {
            String docid = data1.id;
            al2.add(docid);
          
        }
      });
    }
    setState(() {
      isLoading = false;
      fetchmessage();
    });
  }
 
void fetchmessage() async{
   chatCollection = FirebaseFirestore.instance
      .collection("Assignteacher")
      .doc(al2[0])
      .collection("chat");

  chatCollection!
      .where("from", isEqualTo: widget.studentdocid).where("to",isEqualTo:al2[0])
      .snapshots()
      .listen((QuerySnapshot snapshot) async {
      

    if (snapshot.docs.isNotEmpty) {
      setState(() {
        al.clear();
       from.clear();
        for (var data1 in snapshot.docs) {
          String date = data1["date"];
          String message = data1["message"];
          String msgid = data1["timestamp"].toString();
 print("1----- $msgid --------- $message");
           from.add(Chatdata(date, message, "student", "teacher", msgid));
        }

      fetchmessage1();
      });
      al = from+to;
        al.sort((a, b) => a.msgid.compareTo(b.msgid));
    }
    else{
      setState(() {
        fetchmessage1();
      });
    }

  });
}




void fetchmessage1() {
  chatCollection!
      .where("to", isEqualTo: widget.studentdocid).where("from",isEqualTo: al2[0])
      .snapshots()
      .listen((QuerySnapshot snapshot) {
      

    if (snapshot.docs.isNotEmpty) {
      setState(() {
        al.clear();
        to.clear();
        for (var data1 in snapshot.docs) {
          String date = data1["date"];
          String message = data1["message"];
          String msgid = data1["timestamp"].toString();
 print("2----- $msgid --------- $message");
          to.add(Chatdata(date, message, "teacher", "student", msgid));
        }
        al = from+to;
        al.sort((a, b) => a.msgid.compareTo(b.msgid));
      });
    }
    else{
      setState(() {
        fetchmessage();
      });
    }

  });
}


    void sendMessage() async{
        await FirebaseFirestore.instance.collection("Assignteacher").doc(al2[0]).collection("chat").add({
          "message" : chatController.text,
          "from" : al2[0],
          "to" : widget.studentdocid,
          "date" : mydate,
          "timestamp" : DateTime.now().microsecondsSinceEpoch,
        });
 Fcm().sendFCMMessage(widget.studenttoken,chatController.text,"${widget.subjectname} Teacher,$mytime");
        setState(() {
          chatController = TextEditingController();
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
                          Text(widget.studentname,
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
            // for (int i = 0; i < al.length; i++)
            // (al[i].from == "student") ?
             Expanded(
            child: ListView.builder(
              itemCount: al.length,
              itemBuilder: (context, index) {
                return (al[index].from == "student")
                    ?
                ListTile(
                  leading:Column(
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
            al[index].message,
            style: const TextStyle(color: Colors.white),
          ),
           const SizedBox(height: 3,),
          Text(
            al[index].date,
            style: const TextStyle(color: Colors.white,fontSize: 10), 
          ),
        ],
      ),
    ),
  ],
)

                ) :  ListTile(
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
            al[index].message,
            style: const TextStyle(color: Colors.white),
          ),
          const SizedBox(height: 3,),
          Text(
            al[index].date,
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
                Padding(padding: const EdgeInsets.all(15),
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
       width: MediaQuery.of(context).size.width * 0.20,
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
       child: const Icon(Icons.send_rounded)
       )
       )
  ],
),
),
      ],
    )
  
    );
  }
}