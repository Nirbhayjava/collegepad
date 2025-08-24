

// ignore: unused_import
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'login.dart';
import 'studentdashboard.dart';

// ignore: must_be_immutable
class Next extends StatefulWidget {
  final SharedPreferences sharedpref;
  const Next({super.key,required this.sharedpref});
  @override
  State<Next> createState() => NextState();
}
  class NextState extends State<Next> with TickerProviderStateMixin
   {
 // ignore: unused_field
 TabController? _tabController;


@override
void initState(){
  _tabController = TabController(length: 2, vsync: this);
  super.initState();
}
int currentPageIndex = 0;
void signout(BuildContext context,SharedPreferences sharedpref){
  sharedpref.setBool("isLogged",false);
Navigator.push(context, MaterialPageRoute(builder: (_)=>     Loginform(sharedpref: sharedpref,)));
}
  @override
  Widget build(BuildContext context) {
    return   MaterialApp(
      
      home: Scaffold(
        appBar: AppBar(title: const Text("EDU MOSAIC", style: TextStyle(color: Colors.white)),
        centerTitle: true,
        backgroundColor: const Color.fromRGBO(8, 83, 124, 1),
        ),
        drawer: Drawer(child: ListView(
          children: [
            const SizedBox(
                height: 70, 
                width: double.infinity, 
                child: DrawerHeader(
  decoration: BoxDecoration(color: Color.fromRGBO(8, 83, 124, 1)),
  child: Row(
    children: [
      
      Icon(Icons.person_2_rounded, color: Colors.white, size: 24),
      SizedBox(width: 16), 
      Text(
        'Hello User',
        style: TextStyle(color: Colors.white, fontSize: 20),
      ),
    ],
  ),
)

              ),
            ListTile(
              leading: const Icon(Icons.dashboard),
              title: const Text ("Student Dashboard"),
              onTap: () {
                Navigator.push(context,MaterialPageRoute(builder: (_)=> Studentdashboard(sharedpref: widget.sharedpref)));
              },
            ),
            ListTile(
              leading: const Icon(Icons.list),
              title: const Text ("Teacher Dashboard"),
              onTap: () {
              },
            ),
            ListTile(
              leading: const Icon(Icons.payment),
              title: const Text ("Admin Dashboard"),
              onTap: () {
              },
            ),
            ListTile(
              leading: const Icon(Icons.settings),
              title: const Text ("Settings"),
              onTap: () {
              },
            ),
             ListTile(
              leading: const Icon(Icons.logout),
              title: const Text ("LogOut"),
              onTap: (){
                signout(context, widget.sharedpref);
              }
            )
          ],
        )),
        bottomNavigationBar: NavigationBar(
        onDestinationSelected: (int index) {
          setState(() {
            currentPageIndex = index;
          });
        },
        indicatorColor: Colors.lightBlue,
        selectedIndex: currentPageIndex,
        destinations: const <Widget>[
          NavigationDestination(
            selectedIcon: Icon(Icons.home),
            icon: Icon(Icons.home_outlined),
            label: 'Home',
          ),
          NavigationDestination(
            selectedIcon: Icon(Icons.design_services),
            icon: Icon(Icons.design_services_outlined),
            label: 'Services',
          ),
          NavigationDestination(
            selectedIcon: Icon(Icons.person_2),
            icon: Icon(Icons.person_2_outlined),
            label: 'Profile',
          ),
        ],
      ),
      body: <Widget>[
        Container(
          
          alignment: Alignment.center,
          child: const Text('HOME'),
        ),
        Container(
          
          alignment: Alignment.center,
          child: const Text('SERVICES'),
        ),
        Container(
          
          alignment: Alignment.center,
          child: const Text('PROFILE'),
        ),
      ][currentPageIndex],
    ),
    );
  }
}
//         body:
//          Column(
//           children: [
            
//          TabBar(
//           automaticIndicatorColorAdjustment: false,
//           labelColor: Colors.black,
//           controller:_tabController, 
//           tabs: const [
//             Tab(
//               child: Text("Home"),
//             ),
// Tab(
//               child: Text("About"),
//             ),
//           ],
//         ),
//         Expanded(child: Container(
//           child: TabBarView(
//             controller: _tabController,
//             children: const [
             
//               SizedBox(
//                 height: 400,
//                 width: 400,
//                 child: Image(image:AssetImage('assets/issajatt.jpg')),
                
                
//               ) ,
              
//               SizedBox(
//                 height: 400,
//                 width: 400,
//                 child: Image(image:AssetImage('assets/lg2.png')),
                
                
//               ) ,
//           ]),

//         ),)
//           ]
//       ),
//     )
//     );
//   }
// }