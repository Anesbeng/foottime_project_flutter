import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:foottime/components/staduimcard.dart';

class Detailssalle extends StatefulWidget {
  final String data;
  final String id;
  final String location;
  const Detailssalle({
    super.key,
    required this.data,
    required this.id,
    required this.location,
  });

  @override
  State<Detailssalle> createState() => _DetailssalleState();
}

class _DetailssalleState extends State<Detailssalle> {
  List<QueryDocumentSnapshot> allStadiums = [];
  bool isLoadingUser = true;
  Map<String, dynamic>? userData;

  getdata() async {
    try {
      print('Fetching stadiums for salle ID: ${widget.id}');

      QuerySnapshot querySnapshot =
          await FirebaseFirestore.instance
              .collection('stadiums')
              .where('salleId', isEqualTo: widget.id)
              .get();

      print('Found ${querySnapshot.docs.length} stadiums');

      allStadiums.clear();
      allStadiums.addAll(querySnapshot.docs);

      // Debug: Print each stadium
      for (var doc in querySnapshot.docs) {
        print('Stadium: ${doc.id} - ${doc.data()}');
      }

      setState(() {});
    } catch (e) {
      print('Error fetching stadiums: $e');
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Error loading stadiums: $e')));
    }
  }

  @override
  void initState() {
    super.initState();

    getdata();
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
              widget.data,
              style: TextStyle(
                color: Colors.black,
                fontSize: 28,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          SizedBox(height: 10),
          Expanded(
            child:
                allStadiums.isEmpty
                    ? const Center(
                      child: Text(
                        'No stadiums found',
                        style: TextStyle(fontSize: 18, color: Colors.grey),
                      ),
                    )
                    : ListView.builder(
                      itemCount: allStadiums.length,
                      itemBuilder: (BuildContext context, int index) {
                        var stadium =
                            allStadiums[index].data() as Map<String, dynamic>;

                        return Staduimcard(
                          id: allStadiums[index].id,
                          provinceStaduim: widget.location,
                          nameStaduim: stadium['name'] ?? "No name",
                          numPlayer: stadium['playernumber'] ?? 0,
                          price: stadium['price'] ?? 0, // Pass refresh function
                        );
                      },
                    ),
          ),
        ],
      ),
    );
  }
}
