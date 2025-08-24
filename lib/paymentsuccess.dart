import 'dart:convert';
import 'dart:io';
import 'package:universal_html/html.dart' as test;
import 'package:open_file/open_file.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:syncfusion_flutter_pdf/pdf.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:path_provider/path_provider.dart';
import 'package:permission_handler/permission_handler.dart';
class InvoiceData {
  final String invoiceNumber;
  final String date;
  final String recipientName;
  final String email;
  final String course;
  final String department;
  final int semester;
  final int rollno;
  final int phonenumber;

  final List<Item> items;
  final String totalAmount;

  InvoiceData({
    required this.invoiceNumber,
    required this.date,
    required this.recipientName,
    required this.email,
    required this.course,
    required this.department,
    required this.semester,
    required this.rollno,
    required this.phonenumber,
    required this.items,
    required this.totalAmount,
  });
}

class Item {
  final String coursename;
  final String fee;

  Item({
    required this.coursename,
    required this.fee,
    
  });
}

class Paymentsuccess extends StatefulWidget {
  final String? docid;
  final String? name;
  final String? email;
  final int? rollno;
  final String department;
  final String course;
  final int? semester;
  final int? phonenumber;
  final int? fee;

  const Paymentsuccess({super.key,required this.docid , required this.name, required this.email,required this.rollno,required this.department, required this.course, required this.semester,required this.phonenumber,required this.fee});

  @override
  State<Paymentsuccess> createState() => _PaymentsuccessState();
}

class _PaymentsuccessState extends State<Paymentsuccess> {
  String mydate = "";
  String mytime= "";
  DateTime datetoday = DateTime.now();
@override
  void initState() {
    mydate = datetoday.toString().substring(0,10);
    updatefeestatus();
    _checkPermissionStatus();
    super.initState();
  }
  void updatefeestatus() async {
 await FirebaseFirestore.instance.collection("Coursestudent").doc(widget.docid).update({
    "feestatus": "Paid"
  });
  }
  

  
  Future<void> _checkPermissionStatus() async {
    var status = await Permission.storage.status;
    if (!status.isGranted) {
      // If permissions have not been granted yet, request them
      await _requestPermissions();
    }
  }

  Future<void> _requestPermissions() async {
    var status = await Permission.storage.request();
    if (!status.isGranted) {
      // Handle if permission is denied
      // You can display a message or request the permission again
    }
  }


  Future<void> _createPDF() async {
    //Create a PDF document.
    PdfDocument document = PdfDocument();
    //Add a page and draw text
    document.pages.add().graphics.drawString(
          'Hello World!',
          PdfStandardFont(PdfFontFamily.helvetica, 20),
          brush: PdfSolidBrush(PdfColor(0, 0, 0)),
          bounds: const Rect.fromLTWH(20, 60, 150, 30),
        );
    //Save the document
    List<int> bytes = await document.save();
    //Dispose the document
    document.dispose();

    test.AnchorElement(
      href:
          "data:application/octet-stream;charset=utf-16le;base64,${base64.encode(bytes)}",
    )
      ..setAttribute("download", "output.pdf")
      ..click();
  }

  Future<void> generateInvoice() async {
    // Prepare invoice data
    // (Your existing InvoiceData and Item classes)

      // Prepare invoice data
    InvoiceData data = InvoiceData(
      invoiceNumber: widget.rollno.toString(),
      date: mydate,
      recipientName: widget.name.toString(),
      email: widget.email.toString(),
      course: widget.course,
      department: widget.department,
      semester: widget.semester!.toInt(),
      rollno: widget.rollno!.toInt(),
      phonenumber: widget.phonenumber!.toInt(),
      items: [
        Item(coursename: widget.course, fee: widget.fee.toString(),),
        
      ],
      totalAmount: widget.fee.toString(),
    );

    // Create a PDF document
    final pdf = pw.Document();

    // Add content to the PDF
    pdf.addPage(
      pw.MultiPage(
        build: (pw.Context context) {
          return [
            pw.Header(level: 0, text: 'Edu Mosaic Invoice', textStyle: const pw.TextStyle(fontSize: 30)),
            pw.Padding(padding: const pw.EdgeInsets.only(top: 20)),
            pw.Row(
              mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
              children: [
                pw.Text('Invoice Number: ${data.invoiceNumber}'),
                pw.Text('Date: ${data.date}'),
              ],
            ),
            pw.Padding(padding: const pw.EdgeInsets.only(top: 20)),
            pw.Text('Recipient:', style: pw.TextStyle(fontWeight: pw.FontWeight.bold)),
            pw.Text("Name : ${data.recipientName}"),
            pw.Text("Email : ${data.email}"),
            pw.Text("Course : ${data.course}"),
            pw.Text("Department : ${data.department}"),
            pw.Text("Semester : ${data.semester.toString()}"),
            pw.Text("Roll No. : ${data.rollno.toString()}"),
            pw.Text("Phone No. : ${data.phonenumber.toString()}"),
            pw.Padding(padding: const pw.EdgeInsets.only(top: 20)),
            pw.Text('Fees', style: pw.TextStyle(fontWeight: pw.FontWeight.bold)),
            pw.Table.fromTextArray(
              context: context,
              headerAlignment: pw.Alignment.centerLeft,
              cellAlignment: pw.Alignment.centerLeft,
              cellStyle: pw.TextStyle(fontWeight: pw.FontWeight.normal),
              headerStyle: pw.TextStyle(fontWeight: pw.FontWeight.bold),
              headers: [ 'Fees', 'Total'],
              data: [
                for (var item in data.items)
                  ['Rs.${item.fee}','Rs.${item.fee}'],
              ],
            ),
            pw.Padding(padding: const pw.EdgeInsets.only(top: 20)),
            pw.Row(
              mainAxisAlignment: pw.MainAxisAlignment.end,
              children: [
                pw.Text('Total Amount: Rs.${data.totalAmount}', style: pw.TextStyle(fontWeight: pw.FontWeight.bold)),
              ],
            ),
          ];
        },
      ),
    );

    // Add content to the PDF
    // (Your existing PDF generation code)

    // Get the document directory using path_provider package
    // final directory = await getApplicationDocumentsDirectory();
    // final path = '${directory.path}/invoice.pdf';

    // // Save the PDF file
    // final File file = File(path);
    // await file.writeAsBytes(await pdf.save());
final List<int> bytes = await pdf.save();
     final String path = (await getApplicationSupportDirectory()).path;
      final String filename = '$path/Feereceipt.pdf';
      final File file = File(filename);
      await file.writeAsBytes(bytes, flush: true);

      // Open the file
      OpenFile.open(filename);

    // return file;
  }

  Future<void> openGeneratedPDF() async {
    await generateInvoice();
    // OpenFile.open(invoice.path);
  }

  @override
  Widget build(BuildContext context) {
    return  Scaffold(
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
   Center(
    child: Column(
    mainAxisAlignment: MainAxisAlignment.center,
    crossAxisAlignment: CrossAxisAlignment.center,
    children: [
      
      const Image(
    image: AssetImage('assets/sucess.png'),
  ),
  const SizedBox(
    height: 25,
  ),
 const Text("Payment Successfull !!",style: TextStyle(fontSize: 20,fontWeight: FontWeight.bold),),
   const SizedBox(
    height: 15,
  ),
  ElevatedButton(
              style:  ElevatedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 50.0, vertical: 20.0),
                             backgroundColor: 
                             const Color.fromARGB(255, 42, 104, 190),
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(20.0))),
              onPressed: (kIsWeb) ? _createPDF : openGeneratedPDF,
              child: const Text(
                'Download E-receipt',
                style: TextStyle(color: Colors.white),
                 
              ),
            ),
             const SizedBox(
    height: 15,
  ),
 ElevatedButton(style:  ElevatedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 40.0, vertical: 20.0),
                             backgroundColor: 
                             const Color.fromARGB(255, 42, 104, 190),
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(20.0))),onPressed: (){
  
    Navigator.of(context).pop();
 }, child: const Text("Done")),
    ],
  ),
  )
 );
  }
}