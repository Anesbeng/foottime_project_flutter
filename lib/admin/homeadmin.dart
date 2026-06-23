// ignore_for_file: library_private_types_in_public_api

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:foottime/admin/addsalle.dart';
import 'package:foottime/admin/addstaduim.dart';
import 'package:foottime/components/bottomnavig.dart';
import 'package:foottime/components/sallecard.dart';
import 'package:foottime/components/staduimcard.dart';
import 'package:foottime/notifications/notificationpage.dart';

class Homeadmin extends StatefulWidget {
  const Homeadmin({super.key});

  @override
  _HomeadminState createState() => _HomeadminState();
}

class _HomeadminState extends State<Homeadmin> {
  List<QueryDocumentSnapshot> allSalles = [];

  // Liste pour stocker les stades
  List<QueryDocumentSnapshot> allStadiums = [];
  bool isLoading = true; // 👈 Ajouté
  getdatasalle() async {
    try {
      final userId = FirebaseAuth.instance.currentUser?.uid;
      if (userId == null) {
        print("User  not logged in");
        return;
      }

      QuerySnapshot querySnapshot =
          await FirebaseFirestore.instance
              .collection('salles')
              .where('userId', isEqualTo: userId)
              .where('status', isEqualTo: 'approved')
              .get();
      allSalles = querySnapshot.docs;
    } catch (e) {
      print("Erreur Firestore: $e");
    } finally {
      setState(() {
        isLoading = false; // 👈 arrêter le loader
      });
    }
  }

  getdata() async {
    setState(() {
      isLoading = true; // start loader
    });

    try {
      final userId = FirebaseAuth.instance.currentUser?.uid;
      if (userId == null) {
        print("User  not logged in");
        return;
      }

      QuerySnapshot querySnapshot =
          await FirebaseFirestore.instance
              .collection('Staduims')
              .where('userId', isEqualTo: userId)
              .where('status', isEqualTo: 'approved')
              .get();

      allStadiums = querySnapshot.docs;
    } catch (e) {
      print("Erreur Firestore: $e");
    } finally {
      setState(() {
        isLoading = false; // stop loader
      });
    }
  }

  @override
  void initState() {
    super.initState();
    getdata();
    getdatasalle();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        actions: [
          StreamBuilder<QuerySnapshot>(
            stream:
                FirebaseFirestore.instance
                    .collection('notifications')
                    .where(
                      'userId',
                      isEqualTo: FirebaseAuth.instance.currentUser!.uid,
                    )
                    .where('isRead', isEqualTo: false)
                    .snapshots(),
            builder: (context, snapshot) {
              int unreadCount =
                  snapshot.hasData ? snapshot.data!.docs.length : 0;

              return Stack(
                children: [
                  IconButton(
                    icon: const Icon(Icons.notifications),
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => const NotificationsPage(),
                        ),
                      );
                    },
                  ),
                  if (unreadCount > 0)
                    Positioned(
                      right: 8,
                      top: 8,
                      child: Container(
                        padding: const EdgeInsets.all(2),
                        decoration: BoxDecoration(
                          color: Colors.red,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        constraints: const BoxConstraints(
                          minWidth: 16,
                          minHeight: 16,
                        ),
                        child: Text(
                          unreadCount.toString(),
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 10,
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ),
                    ),
                ],
              );
            },
          ),
        ],

        backgroundColor: Colors.white,
        elevation: 0,
        title: Row(
          children: [
            Flexible(
              child: Text(
                "Creno",
                style: TextStyle(
                  color: Colors.black,
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                ),
                overflow: TextOverflow.ellipsis,
              ),
            ),
            Flexible(
              child: Text(
                "Foot",
                style: TextStyle(
                  color: Color(0xFF2ABC56),
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                ),
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: CustomBottomNavBar2(
        context: context,
        selectedIndex: 0,
      ),
      body:
          isLoading
              ? const Center(
                child: CircularProgressIndicator(color: Color(0xFF2ABC56)),
              )
              : RefreshIndicator(
                onRefresh: () async {
                  // 👇 Recharge les données Firestore
                  setState(() {
                    isLoading = true;
                  });
                  await getdata();
                },
                child: Column(
                  children: [
                    Align(
                      alignment: Alignment.topLeft,
                      child: Text(
                        '  Salles',
                        style: TextStyle(
                          color: Colors.black,
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    Row(
                      children: [
                        Center(
                          child: IconButton(
                            onPressed: () {
                              Navigator.of(context).push(
                                MaterialPageRoute(
                                  builder: (context) => Addsalle(),
                                ),
                              );
                            },
                            icon: Icon(Icons.add, size: 80),
                          ),
                        ),
                        SizedBox(width: 15),
                        Expanded(
                          child: SizedBox(
                            height: 200,
                            child: ListView.builder(
                              scrollDirection: Axis.horizontal,
                              itemCount: allSalles.length,
                              itemBuilder: (BuildContext context, int index) {
                                return InkWell(
                                  child: Sallecard2(
                                    id: allSalles[index].id,
                                    nameSalle: allSalles[index]['name'],
                                    province: allSalles[index]['location '],
                                  ),
                                );
                              },
                            ),
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: 30),
                    Align(
                      alignment: Alignment.topLeft,
                      child: Text(
                        '   Staduims',
                        style: TextStyle(
                          color: Colors.black,
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    Center(
                      child: IconButton(
                        onPressed: () {
                          Navigator.of(context).push(
                            MaterialPageRoute(
                              builder: (context) => Addstaduim(),
                            ),
                          );
                        },
                        icon: Icon(Icons.add, size: 80),
                      ),
                    ),
                    SizedBox(width: 15),
                    Expanded(
                      child:
                          allStadiums.isEmpty
                              ? Center(
                                child: Text(
                                  "Aucun staduim trouvé",
                                  style: TextStyle(
                                    fontSize: 16,
                                    color: Colors.grey,
                                  ),
                                ),
                              )
                              : ListView.builder(
                                itemCount: allStadiums.length,
                                itemBuilder: (BuildContext context, int index) {
                                  return InkWell(
                                    child: Staduimcard2(
                                      id: allStadiums[index].id,
                                      nameStaduim: allStadiums[index]['name'],
                                      numPlayer:
                                          allStadiums[index]['playernumber'],
                                      price: allStadiums[index]['price'],
                                      provinceStaduim:
                                          allStadiums[index]['location'],
                                    ),
                                  );
                                },
                              ),
                    ),
                  ],
                ),
              ),
    );
  }
}
