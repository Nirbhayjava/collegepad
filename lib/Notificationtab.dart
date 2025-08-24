
import 'package:flutter/material.dart';

import 'admindashboard.dart';

// ignore: must_be_immutable
class TabDemo1 extends StatefulWidget {
  
   const TabDemo1({super.key});

  @override
  State<TabDemo1> createState() => _TabDemo1State();
}

class _TabDemo1State extends State<TabDemo1> with TickerProviderStateMixin {
  TabController? _tabController;

  @override
  void initState() {
    _tabController = TabController(length: 2, vsync: this);
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      home: Scaffold(
        appBar: AppBar(  title: const Text("EDU MOSAIC", style: TextStyle(color: Colors.white),),
          backgroundColor: const Color.fromRGBO(8, 83, 124, 1),
          centerTitle: true,
           leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () {
            Navigator.of(context).pop();
          },),
        ),

          body:
           Padding(
        padding: const EdgeInsets.all(8.0),
        child:
           Column(
        children: [
          Container(
              height: 45,
              decoration: BoxDecoration(
                color: Colors.grey[300],
                borderRadius: BorderRadius.circular(
                  25.0,
                ),
              ),
              child: TabBar(
                controller: _tabController,
                // give the indicator a decoration (color and border radius)
                indicator: BoxDecoration(
                  borderRadius: BorderRadius.circular(
                    25.0,
                  ),
                  color: const Color.fromARGB(255, 61, 115, 162),
                ),
                labelColor: Colors.white,
                unselectedLabelColor: Colors.black,
                tabs: const [
                  Tab(
                    text: 'Teachers',
                  ),
                  Tab(
                    text: 'Students',
                  ),
                ],
              ),
            ),
          // TabBar(
          //   automaticIndicatorColorAdjustment: false,
          //   labelColor: Colors.black,
          //   controller: _tabController,
          //   tabs: const [
          //     Tab(
          //       child: Text("Datewise",style: TextStyle(fontWeight: FontWeight.bold),),
          //     ),
          //     Tab(
          //       child: Text("Overall",style: TextStyle(fontWeight: FontWeight.bold),),
          //     ),
          //   ],
          // ),
          Expanded(
              // ignore: avoid_unnecessary_containers
              child: Container(
            child: TabBarView(controller: _tabController, children: const [
              SendNotifications(),
              Sendnotificationstudents()
            ]),
          ))
        ],
      )
      ),  
    ),
    );
  }
}