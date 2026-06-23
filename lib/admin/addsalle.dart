import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

class Addsalle extends StatefulWidget {
  const Addsalle({super.key});

  @override
  State<Addsalle> createState() => _AddsalleState();
}

class _AddsalleState extends State<Addsalle> {
  final name = TextEditingController();
  final location = TextEditingController();
  CollectionReference salles = FirebaseFirestore.instance.collection('salles');

  Future<void> salleadd() {
    final userId = FirebaseAuth.instance.currentUser?.uid;
    return salles
        .add({
          "name": name.text,
          "location ": location.text,
          'userId': userId,
          'status': 'pending',
        })
        .then((value) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: const Row(
                children: [
                  Icon(Icons.check_circle, color: Colors.white),
                  SizedBox(width: 8),
                  Text('succesful add'),
                ],
              ),
              backgroundColor: Colors.green,
              behavior: SnackBarBehavior.floating,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
          );
          Navigator.pushNamedAndRemoveUntil(
            context,
            '/homeadmin',
            (Route<dynamic> route) =>
                false, // Supprime toutes les routes précédentes
          );
        });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          onPressed: () {
            Navigator.pop(context);
          },
          icon: Icon(Icons.arrow_back),
        ),
      ),
      body: Column(
        children: [
          Center(
            child: Text(
              'Add salle',
              style: TextStyle(fontSize: 30, fontWeight: FontWeight.bold),
            ),
          ),
          SizedBox(height: 40),
          Align(
            alignment: Alignment.topLeft,
            child: Text(
              '   salle name',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
          ),
          SizedBox(height: 10),
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 8.0),
            child: TextFormField(
              controller: name,
              decoration: InputDecoration(
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
            ),
          ),
          SizedBox(height: 20),
          Align(
            alignment: Alignment.topLeft,
            child: Text(
              '    location',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
          ),
          SizedBox(height: 10),
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 8.0),
            child: TextFormField(
              controller: location,
              decoration: InputDecoration(
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
            ),
          ),
          SizedBox(height: 20),

          SizedBox(height: 120),
          SizedBox(
            width: 180,
            child: MaterialButton(
              onPressed: salleadd,
              minWidth: 180,
              height: 40,
              shape: RoundedRectangleBorder(
                side: BorderSide(color: Colors.black),
                borderRadius: BorderRadius.circular(10),
              ),
              color: Color(0xFF14AE5C),
              child: Text(
                'Add salle',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
