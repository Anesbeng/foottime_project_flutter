import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:foottime/admin/addstaduimsalle.dart';
import 'package:foottime/components/staduimcard.dart';

class Editsalle extends StatefulWidget {
  final String name;
  final String location;
  final String uid;

  const Editsalle({
    super.key,
    required this.name,
    required this.location,
    required this.uid,
  });

  @override
  State<Editsalle> createState() => _EditsalleState();
}

class _EditsalleState extends State<Editsalle> {
  List<QueryDocumentSnapshot> allStadiums = [];
  final namecon = TextEditingController();
  final locationcon = TextEditingController();
  final _formKey = GlobalKey<FormState>();
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  getdata() async {
    try {
      print('Fetching stadiums for salle ID: ${widget.uid}');

      QuerySnapshot querySnapshot =
          await FirebaseFirestore.instance
              .collection('stadiums')
              .where('salleId', isEqualTo: widget.uid)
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

  // Update the navigation to refresh data when returning
  void _navigateToAddStadium() async {
    await Navigator.of(context).push(
      MaterialPageRoute(builder: (context) => Addstaduim2(salleId: widget.uid)),
    );
    // Refresh data when returning from add stadium screen
    getdata();
  }

  @override
  void initState() {
    super.initState();
    namecon.text = widget.name;
    locationcon.text = widget.location;
    getdata();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        actions: [IconButton(onPressed: update, icon: const Icon(Icons.check))],
        leading: IconButton(
          onPressed: () {
            Navigator.pop(context);
          },
          icon: const Icon(Icons.arrow_back),
        ),
      ),
      body: Form(
        key: _formKey,
        child: Column(
          children: [
            const Center(
              child: Text(
                'Edit salle',
                style: TextStyle(fontSize: 30, fontWeight: FontWeight.bold),
              ),
            ),
            const SizedBox(height: 40),
            const Align(
              alignment: Alignment.topLeft,
              child: Text(
                '  salle name',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
              ),
            ),
            const SizedBox(height: 10),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8.0),
              child: TextFormField(
                controller: namecon,
                decoration: InputDecoration(
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 10),
            const Align(
              alignment: Alignment.topLeft,
              child: Text(
                '  location',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
              ),
            ),
            const SizedBox(height: 10),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8.0),
              child: TextFormField(
                controller: locationcon,
                decoration: InputDecoration(
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 20),
            Row(
              children: [
                const Text(
                  '   Add Stadium',
                  style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                ),
                const Spacer(),
                IconButton(
                  onPressed:
                      _navigateToAddStadium, // Fixed: Use the correct function
                  icon: const Icon(Icons.add),
                ),
              ],
            ),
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

                          return Staduimcard5(
                            id: allStadiums[index].id,
                            nameStaduim: stadium['name'] ?? "No name",
                            numPlayer: stadium['playernumber'] ?? 0,
                            price: stadium['price'] ?? 0,
                            onDelete: getdata, // Pass refresh function
                          );
                        },
                      ),
            ),
          ],
        ),
      ),
    );
  }

  update() async {
    if (_formKey.currentState!.validate()) {
      try {
        await _firestore.collection('salles').doc(widget.uid).update({
          'name': namecon.text.trim(),
          'location': locationcon.text.trim(),
        });

        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Salle updated successfully")),
        );
        Navigator.pushNamedAndRemoveUntil(
          context,
          '/homeadmin',
          (Route<dynamic> route) => false,
        );
      } catch (e) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text("Error: $e")));
      }
    }
  }
}
