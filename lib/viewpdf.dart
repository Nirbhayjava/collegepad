import 'package:flutter/material.dart';
// import 'package:flutter_pdfview/flutter_pdfview.dart';
import 'package:syncfusion_flutter_pdfviewer/pdfviewer.dart';

class Viewpdf extends StatefulWidget {
  final String uri;
   const Viewpdf({super.key,required this.uri});
  @override
  State<Viewpdf> createState() => ViewpdfState();
}

class ViewpdfState extends State<Viewpdf> {

String mypath = "";
  final GlobalKey<SfPdfViewerState> _pdfViewerKey = GlobalKey();
  @override
  void initState() {
  //  MyPdf().loadPDF(widget.uri).then((value) => {
  //    mypath = value,
  //    print("!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!$mypath")
  //  }
  //  );


super.initState();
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
  // ignore: unnecessary_null_comparison
  // body: mypath !=null ? PDFView(
  //   filePath: mypath,
  // ): const Center(
  //     child :
  //      CircularProgressIndicator()
  //    ),
body: SfPdfViewer.network(
        widget.uri,
        key: _pdfViewerKey,
      ),
),
    );
  }
}