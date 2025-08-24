import 'package:flutter/material.dart';

class Paymentfail extends StatefulWidget {
  const Paymentfail({super.key});

  @override
  State<Paymentfail> createState() => _PaymentfailState();
}

class _PaymentfailState extends State<Paymentfail> {
  @override
  Widget build(BuildContext context) {
    return  Scaffold(
       appBar: AppBar(  title: const Text("EDU MOSAIC", style: TextStyle(color: Colors.white
       ),),
          backgroundColor: const Color.fromRGBO(8, 83, 124, 1),
          centerTitle: true,
           leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () {
            Navigator.of(context).pop();
          },),
        ),
body:
const Center(
  child:
  Column(
    mainAxisAlignment: MainAxisAlignment.center,
    children: [
      
      Image(
    image: AssetImage('assets/decline.png'),
  ),
  SizedBox(
    height: 25,
  ),
 Text("Payment Fail !!",style: TextStyle(fontSize: 20,fontWeight: FontWeight.bold),),
    ],
  )
 
),
 );
  }
}