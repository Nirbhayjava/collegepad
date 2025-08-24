
import 'package:file_picker/file_picker.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
class Uploadfiles extends StatefulWidget {
  const Uploadfiles({super.key});

  @override
  State<Uploadfiles> createState() => _UploadfilesState();
}

class _UploadfilesState extends State<Uploadfiles> {

List<String> al = [];

PlatformFile? myfile;

    void pickFile() async{
    final result = await FilePicker.platform.pickFiles();

    if(result == null) return;

    setState(() {
      myfile = result.files.first;
      print(myfile);
    });
    
  }


  void upload() async {
   Uint8List filesbytes = myfile!.bytes!;

  // File f = File(myfile!.path!);

  try {
    final ref = FirebaseStorage.instance.ref().child("SubjectNotes").child("test1.png");
    
    final uploadTask =  ref.putData(filesbytes);

    await uploadTask.whenComplete(() async {
     
      final uri = await ref.getDownloadURL();

      print(uri);

      // await FirebaseFirestore.instance.collection("SubjectNotes").add({
      //   // "Department" : widget.departmentName,
      //   // "Course": widget.courseName,
      //   // "Semester" : widget.semester,
      //   // "Subject": widget.subjectname,
      //   // "Heading": headingController.text,
      //   // "Description": descriptionController.text,
      //   "downloadurl": uri,
      // });

      // setState(() {
      //   headingController.text = ""; 
      //   descriptionController.text = "";
      //   fetchdata();
      // });
    });
  } 
  
  catch (error) {
    print(error);
  }
}

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: ListView(
children: [
  ElevatedButton(onPressed: (){
    pickFile();
  }, child: const Text("Pick")),
  ElevatedButton(onPressed: (){
    upload();
  }, child: const Text("Upload"))
//  for (int i = 0; i < al.length; i++)
//                 ListTile(
//                   title: Text(al[i].),
//                   ),
                
],
      ),
    );
  }
}