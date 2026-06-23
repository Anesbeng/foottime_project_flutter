import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:foottime/components/bottomnavig.dart';
import 'package:foottime/components/sallecard.dart';
import 'package:foottime/components/staduimcard.dart';
import 'package:foottime/screens/detailsSalle.dart';

class Homepage extends StatefulWidget {
  @override
  _HomepageState createState() => _HomepageState();
}

class _HomepageState extends State<Homepage> {
  List<QueryDocumentSnapshot> allSalles = [];

  // Liste pour stocker les stades
  List<QueryDocumentSnapshot> allStadiums = [];
  bool isLoading = true; // 👈 Ajouté
  getdatasalle() async {
    try {
      QuerySnapshot querySnapshot =
          await FirebaseFirestore.instance
              .collection('Staduims')
              .where('status', isEqualTo: 'approved')
              .get();
      allStadiums = querySnapshot.docs;
    } catch (e) {
      print("Erreur Firestore: $e");
    } finally {
      setState(() {
        isLoading = false; // 👈 arrêter le loader
      });
    }
  }

  getdata() async {
    try {
      QuerySnapshot querySnapshot =
          await FirebaseFirestore.instance
              .collection('salles')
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
          IconButton(onPressed: () {}, icon: Icon(Icons.notifications)),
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
      bottomNavigationBar: CustomBottomNavBar(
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
                        SizedBox(width: 15),
                        Expanded(
                          child: SizedBox(
                            height: 200,
                            child: ListView.builder(
                              scrollDirection: Axis.horizontal,
                              itemCount: allSalles.length,
                              itemBuilder: (BuildContext context, int index) {
                                return GestureDetector(
                                  onTap: () {
                                    Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                        builder:
                                            (context) => Detailssalle(
                                              location:
                                                  allSalles[index]['location '],
                                              data: allSalles[index]['name'],
                                              id: allSalles[index].id,
                                            ),
                                      ),
                                    );
                                  },
                                  child: Sallecard(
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
                                    child: Staduimcard(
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
