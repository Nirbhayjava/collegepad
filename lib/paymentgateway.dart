import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
// import 'package:razorpay_flutter/razorpay_flutter.dart';
import 'package:razorpay_web/razorpay_web.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'paymentfail.dart';
import 'paymentsuccess.dart';
import 'studentfeedata.dart';

// ignore: must_be_immutable
class MyWidget1 extends StatefulWidget {
  final String? docid;

  const MyWidget1({super.key, required this.docid});

  @override
  State<MyWidget1> createState() => _MyWidgetState();
}

class _MyWidgetState extends State<MyWidget1> {
  late Razorpay _razorpay;
  bool isLoading = false;
  List<Studentfeedata> al = [];

  @override
  void initState() {
    fetchUserData();

    super.initState();
    _razorpay = Razorpay();
    _razorpay.on(Razorpay.EVENT_PAYMENT_SUCCESS, _handlePaymentSuccess);
    _razorpay.on(Razorpay.EVENT_PAYMENT_ERROR, _handlePaymentError);
    _razorpay.on(Razorpay.EVENT_EXTERNAL_WALLET, _handleExternalWallet);
  }

  void fetchUserData() async {
    setState(() {
      isLoading = true;
    });

    SharedPreferences sharedpref = await SharedPreferences.getInstance();
    String? uid1 = sharedpref.getString("uid");
    // final userd = FirebaseAuth.instance.currentUser;
    CollectionReference test =
        FirebaseFirestore.instance.collection("Coursestudent");
    test
        .where("uid", isEqualTo: uid1)
        .snapshots()
        .listen((QuerySnapshot snapshot) {
      setState(() {
        if (snapshot.docs.isNotEmpty) {
          al.clear();
          for (var data1 in snapshot.docs) {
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
            String feestatus = data1["feestatus"];
            al.add(Studentfeedata(
                docid,
                email,
                name,
                phonenumber,
                departmentname,
                coursename,
                semesters,
                uid,
                rollno,
                studenttoken,
                fee,
                feestatus));
          }
        }
      });
    });

    setState(() {
      isLoading = false;
    });
  }

  @override
  void dispose() {
    super.dispose();
    _razorpay.clear();
  }

  void openPaymentPortal() async {
    int finalfee = al[0].fee * 100;
    var options = {
      'key': 'rzp_test_abHik7bpW2XS0D',
      'amount': finalfee,
      'name': al[0].name,
      'description': 'Payment',
      'prefill': {'contact': al[0].phonenumber, 'email': al[0].email},
      'external': {
        'wallets': ['paytm']
      }
    };
    try {
      _razorpay.open(options);
    } catch (e) {
      debugPrint(e.toString());
    }
  }

  void _handlePaymentSuccess(PaymentSuccessResponse response) {
    Navigator.push(
        context,
        MaterialPageRoute(
            builder: (_) => Paymentsuccess(
                docid: widget.docid,
                name: al[0].name,
                email: al[0].email,
                rollno: al[0].rollNo,
                department: al[0].departmentname,
                course: al[0].coursename,
                semester: al[0].semesters,
                phonenumber: al[0].phonenumber,
                fee: al[0].fee)));
  }

  void _handlePaymentError(PaymentFailureResponse response) {
    Navigator.push(
        context, MaterialPageRoute(builder: (_) => const Paymentfail()));
  }

  void _handleExternalWallet(ExternalWalletResponse response) {
    // Handle external wallet response if needed
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      home: Scaffold(
        appBar: AppBar(
          title: const Text("Edu Mosaic",
              style: TextStyle(
                  color: Colors.white,
                  fontSize: 20,
                  fontWeight: FontWeight.bold)),
          backgroundColor: const Color.fromRGBO(8, 83, 124, 1),
          centerTitle: true,
          leading: IconButton(
            icon: const Icon(Icons.arrow_back, color: Colors.white),
            onPressed: () {
              Navigator.of(context).pop();
            },
          ),
        ),
        body: SingleChildScrollView(
          child: Column(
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
                          "PAY YOUR FEE",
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
              isLoading
                  ? const CircularProgressIndicator()
                  : Padding(
                      padding: const EdgeInsets.only(
                          left: 22, right: 22, bottom: 22, top: 22),
                      child: Column(children: [
                        GridView.builder(
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          gridDelegate:
                              SliverGridDelegateWithFixedCrossAxisCount(
                                  crossAxisCount:
                                      (MediaQuery.of(context).size.width > 600)
                                          ? 1
                                          : 1,
                                  mainAxisSpacing: 22,
                                  crossAxisSpacing: 22,
                                  mainAxisExtent: 530),
                          itemCount: al.length,
                          itemBuilder: (context, i) {
                            return Container(
                                // margin: const EdgeInsets.all(8.0),
                                padding: const EdgeInsets.only(
                                    top: 20, left: 13, right: 13),
                                decoration: BoxDecoration(
                                    borderRadius: BorderRadius.circular(16),
                                    color: const Color.fromARGB(
                                        255, 212, 235, 255),
                                    boxShadow: const [
                                      BoxShadow(
                                          color: Color.fromARGB(
                                              255, 226, 226, 226),
                                          blurRadius: 1,
                                          offset: Offset(1, 3)),
                                    ]
                                    // Add a border for separation
                                    ),
                                child: SingleChildScrollView(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.center,
                                    children: [
                                      Table(
                                        border: TableBorder.all(),
                                        columnWidths: const {
                                          0: FlexColumnWidth(0.5),
                                          1: FlexColumnWidth(1),
                                        },
                                        children: [
                                          TableRow(
                                            children: [
                                              const TableCell(
                                                child: Padding(
                                                  padding: EdgeInsets.all(6.0),
                                                  child: Text(
                                                    ' Name',
                                                    style: TextStyle(
                                                        fontSize: 16,
                                                        fontWeight:
                                                            FontWeight.bold),
                                                  ),
                                                ),
                                              ),
                                              TableCell(
                                                child: Padding(
                                                  padding:
                                                      const EdgeInsets.all(6.0),
                                                  child: Text(
                                                    "  ${al[0].name}",
                                                    style: const TextStyle(
                                                        fontSize: 16),
                                                  ),
                                                ),
                                              ),
                                            ],
                                          ),
                                          TableRow(
                                            children: [
                                              const TableCell(
                                                child: Padding(
                                                  padding: EdgeInsets.all(6.0),
                                                  child: Text(
                                                    ' Rollno',
                                                    style: TextStyle(
                                                        fontSize: 16,
                                                        fontWeight:
                                                            FontWeight.bold),
                                                  ),
                                                ),
                                              ),
                                              TableCell(
                                                child: Padding(
                                                  padding:
                                                      const EdgeInsets.all(6.0),
                                                  child: Text(
                                                    "  ${al[0].rollNo.toString()}",
                                                    style: const TextStyle(
                                                        fontSize: 16),
                                                  ),
                                                ),
                                              ),
                                            ],
                                          ),
                                          TableRow(
                                            children: [
                                              const TableCell(
                                                child: Padding(
                                                  padding: EdgeInsets.all(6.0),
                                                  child: Text(
                                                    ' Phone',
                                                    style: TextStyle(
                                                        fontSize: 16,
                                                        fontWeight:
                                                            FontWeight.bold),
                                                  ),
                                                ),
                                              ),
                                              TableCell(
                                                child: Padding(
                                                  padding:
                                                      const EdgeInsets.all(6.0),
                                                  child: Text(
                                                    "  ${al[0].phonenumber}",
                                                    style: const TextStyle(
                                                        fontSize: 16),
                                                  ),
                                                ),
                                              ),
                                            ],
                                          ),
                                          TableRow(
                                            children: [
                                              const TableCell(
                                                child: Padding(
                                                  padding: EdgeInsets.all(6.0),
                                                  child: Text(
                                                    ' Email',
                                                    style: TextStyle(
                                                        fontSize: 16,
                                                        fontWeight:
                                                            FontWeight.bold),
                                                  ),
                                                ),
                                              ),
                                              TableCell(
                                                child: Padding(
                                                  padding:
                                                      const EdgeInsets.all(6.0),
                                                  child: Text(
                                                    "  ${al[0].email}",
                                                    style: const TextStyle(
                                                        fontSize: 16),
                                                  ),
                                                ),
                                              ),
                                            ],
                                          ),
                                          TableRow(
                                            children: [
                                              const TableCell(
                                                child: Padding(
                                                  padding: EdgeInsets.all(6.0),
                                                  child: Text(
                                                    ' Course',
                                                    style: TextStyle(
                                                        fontSize: 16,
                                                        fontWeight:
                                                            FontWeight.bold),
                                                  ),
                                                ),
                                              ),
                                              TableCell(
                                                child: Padding(
                                                  padding:
                                                      const EdgeInsets.all(6.0),
                                                  child: Text(
                                                    "  ${al[0].coursename}",
                                                    style: const TextStyle(
                                                        fontSize: 16),
                                                  ),
                                                ),
                                              ),
                                            ],
                                          ),
                                          TableRow(
                                            children: [
                                              const TableCell(
                                                child: Padding(
                                                  padding: EdgeInsets.all(6.0),
                                                  child: Text(
                                                    ' Department',
                                                    style: TextStyle(
                                                        fontSize: 16,
                                                        fontWeight:
                                                            FontWeight.bold),
                                                  ),
                                                ),
                                              ),
                                              TableCell(
                                                child: Padding(
                                                  padding:
                                                      const EdgeInsets.all(6.0),
                                                  child: Text(
                                                    "  ${al[0].departmentname}",
                                                    style: const TextStyle(
                                                        fontSize: 16),
                                                  ),
                                                ),
                                              ),
                                            ],
                                          ),
                                          TableRow(
                                            children: [
                                              const TableCell(
                                                child: Padding(
                                                  padding: EdgeInsets.all(6.0),
                                                  child: Text(
                                                    ' Semester',
                                                    style: TextStyle(
                                                        fontSize: 16,
                                                        fontWeight:
                                                            FontWeight.bold),
                                                  ),
                                                ),
                                              ),
                                              TableCell(
                                                child: Padding(
                                                  padding:
                                                      const EdgeInsets.all(6.0),
                                                  child: Text(
                                                    "  ${al[0].semesters.toString()}",
                                                    style: const TextStyle(
                                                        fontSize: 16),
                                                  ),
                                                ),
                                              ),
                                            ],
                                          ),
                                          TableRow(
                                            children: [
                                              const TableCell(
                                                child: Padding(
                                                  padding: EdgeInsets.all(6.0),
                                                  child: Text(
                                                    ' Fee',
                                                    style: TextStyle(
                                                        fontSize: 16,
                                                        fontWeight:
                                                            FontWeight.bold),
                                                  ),
                                                ),
                                              ),
                                              TableCell(
                                                child: Padding(
                                                  padding:
                                                      const EdgeInsets.all(6.0),
                                                  child: Text(
                                                    "  ${al[0].fee.toString()}",
                                                    style: const TextStyle(
                                                        fontSize: 16),
                                                  ),
                                                ),
                                              ),
                                            ],
                                          ),
                                          TableRow(
                                            children: [
                                              const TableCell(
                                                child: Padding(
                                                  padding: EdgeInsets.all(6.0),
                                                  child: Text(
                                                    ' Fee Status',
                                                    style: TextStyle(
                                                        fontSize: 16,
                                                        fontWeight:
                                                            FontWeight.bold),
                                                  ),
                                                ),
                                              ),
                                              TableCell(
                                                child: Padding(
                                                  padding:
                                                      const EdgeInsets.all(6.0),
                                                  child: Text(
                                                    "  ${al[0].feestatus}",
                                                    style: const TextStyle(
                                                        fontSize: 16),
                                                  ),
                                                ),
                                              ),
                                            ],
                                          ),
                                        ],
                                      ),
                                      const SizedBox(
                                        height: 52,
                                      ),
                                      (al[i].feestatus == "Paid")
                                          ? ElevatedButton.icon(
                                              onPressed: null,
                                              style: ElevatedButton.styleFrom(
                                                shape: RoundedRectangleBorder(
                                                  borderRadius:
                                                      BorderRadius.circular(
                                                          50.0),
                                                ),
                                                backgroundColor:
                                                    const Color.fromARGB(
                                                        255, 73, 133, 219),
                                                padding:
                                                    const EdgeInsets.symmetric(
                                                        horizontal: 15.0,
                                                        vertical: 15.0),
                                              ),
                                              icon: const Icon(Icons.payment),
                                              label: const Text("Pay Now"),
                                            )
                                          : ElevatedButton.icon(
                                              onPressed: () {
                                                openPaymentPortal();
                                              },
                                              style: ElevatedButton.styleFrom(
                                                shape: RoundedRectangleBorder(
                                                  borderRadius:
                                                      BorderRadius.circular(
                                                          50.0),
                                                ),
                                                backgroundColor:
                                                    const Color.fromARGB(
                                                        255, 73, 133, 219),
                                                padding:
                                                    const EdgeInsets.symmetric(
                                                        horizontal: 15.0,
                                                        vertical: 15.0),
                                              ),
                                              icon: const Icon(Icons.payment),
                                              label: const Text("Pay Now"),
                                            ),
                                    ],
                                  ),
                                ));
                          },
                        )
                      ])),
            ],
          ),
        ),
      ),
    );
  }
}
