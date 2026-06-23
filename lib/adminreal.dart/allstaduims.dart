import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:foottime/components/staduimcard.dart';

class Allstaduims extends StatefulWidget {
  const Allstaduims({super.key});

  @override
  State<Allstaduims> createState() => _AllstaduimsState();
}

class _AllstaduimsState extends State<Allstaduims> {
  List<QueryDocumentSnapshot> allStadiums = [];
  bool isLoading = true;
  getdata() async {
    try {
      QuerySnapshot querySnapshot =
          await FirebaseFirestore.instance.collection('Staduims').get();
      allStadiums = querySnapshot.docs;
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
  }

  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          "All Staduim",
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
          allStadiums.isEmpty
              ? Center(
                child: Text(
                  "Aucun staduim trouvé",
                  style: TextStyle(fontSize: 16, color: Colors.grey),
                ),
              )
              : ListView.builder(
                itemCount: allStadiums.length,
                itemBuilder: (BuildContext context, int index) {
                  return InkWell(
                    child: Staduimcard4(
                      id: allStadiums[index].id,
                      nameStaduim: allStadiums[index]['name'],
                      numPlayer: allStadiums[index]['playernumber'],
                      price: allStadiums[index]['price'],
                      provinceStaduim: allStadiums[index]['location'],
                      userId: allStadiums[index]['userId'],
                    ),
                  );
                },
              ),
    );
  }
}
