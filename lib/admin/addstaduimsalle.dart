import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

class Addstaduim2 extends StatefulWidget {
  final String salleId;

  const Addstaduim2({super.key, required this.salleId});

  @override
  State<Addstaduim2> createState() => _AddstaduimState();
}

class _AddstaduimState extends State<Addstaduim2> {
  final name = TextEditingController();
  final playernumber = TextEditingController();
  final price = TextEditingController();

  CollectionReference get staduims =>
      FirebaseFirestore.instance.collection('stadiums');

  Future<void> addstaduims() {
    if (name.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please enter stadium name'),
          backgroundColor: Colors.red,
        ),
      );
      return Future.value();
    }

    return staduims
        .add({
          'name': name.text.trim(),
          'playernumber': int.tryParse(playernumber.text) ?? 0,
          'price': int.tryParse(price.text) ?? 0,
          'salleId': widget.salleId,
          'status': 'pending', // Add status field
          'createdAt': FieldValue.serverTimestamp(),
        })
        .then((value) {
          print('Stadium added with ID: ${value.id}');
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: const Row(
                children: [
                  Icon(Icons.check_circle, color: Colors.white),
                  SizedBox(width: 8),
                  Text('Stadium submitted for approval'),
                ],
              ),
              backgroundColor: Colors.orange,
              behavior: SnackBarBehavior.floating,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
          );
          Navigator.pop(context, true);
        })
        .catchError((error) {
          print('Error adding stadium: $error');
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Error adding stadium: $error'),
              backgroundColor: Colors.red,
            ),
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
          icon: const Icon(Icons.arrow_back),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Center(
              child: Text(
                'Add Stadium',
                style: TextStyle(fontSize: 30, fontWeight: FontWeight.bold),
              ),
            ),
            const SizedBox(height: 40),
            const Text(
              'Stadium name',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 10),
            TextFormField(
              controller: name,
              decoration: InputDecoration(
                hintText: 'Enter stadium name',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
            ),
            const SizedBox(height: 20),
            const Text(
              'Player number',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 10),
            TextFormField(
              controller: playernumber,
              keyboardType: TextInputType.number,
              decoration: InputDecoration(
                hintText: 'Enter number of players',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
            ),
            const SizedBox(height: 20),
            const Text(
              'Price (DA)',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 10),
            TextFormField(
              controller: price,
              keyboardType: TextInputType.number,
              decoration: InputDecoration(
                hintText: 'Enter price',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
            ),
            const SizedBox(height: 40),
            Center(
              child: SizedBox(
                width: 180,
                child: MaterialButton(
                  onPressed: addstaduims,
                  minWidth: 180,
                  height: 50,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                  color: const Color(0xFF14AE5C),
                  child: const Text(
                    'Submit for Approval',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
