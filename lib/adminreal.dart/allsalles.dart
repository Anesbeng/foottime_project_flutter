import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:foottime/components/sallecard.dart';

class Allsalles extends StatefulWidget {
  const Allsalles({super.key});

  @override
  State<Allsalles> createState() => _AllsallesState();
}

class _AllsallesState extends State<Allsalles> {
  List<QueryDocumentSnapshot> allSalles = [];
  bool isLoading = true;
  getdata() async {
    try {
      QuerySnapshot querySnapshot =
          await FirebaseFirestore.instance.collection('salles').get();
      allSalles = querySnapshot.docs;
    } catch (e) {
      print("Erreur Firestore: $e");
    } finally {
      setState(() {
        isLoading = false; // 👈 arrêter le loader
      });
    }
  }

  void initState() {
    super.initState();
    getdata();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          "All Salles",
          style: TextStyle(fontSize: 25, fontWeight: FontWeight.bold),
        ),
        leading: IconButton(
          onPressed: () {
            Navigator.pop(context);
          },
          icon: Icon(Icons.arrow_back_ios_new),
        ),
      ),
      body:
          allSalles.isEmpty
              ? Center(
                child: Text(
                  "Aucun salle trouvé",
                  style: TextStyle(fontSize: 16, color: Colors.grey),
                ),
              )
              : ListView.builder(
                itemCount: allSalles.length,
                itemBuilder: (BuildContext context, int index) {
                  return InkWell(
                    child: Sallecard4(
                      userId: allSalles[index]['userId'],
                      id: allSalles[index].id,
                      nameSalle: allSalles[index]["name"],
                      province: allSalles[index]["location "],
                    ),
                  );
                },
              ),
    );
  }
}
