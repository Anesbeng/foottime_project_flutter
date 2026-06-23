import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:foottime/components/staduimcard.dart';

class Detailsallsalles extends StatefulWidget {
  final String nameSalle;

  final String province;
  final String userId;
  final String id;
  const Detailsallsalles({
    super.key,
    required this.nameSalle,
    required this.province,
    required this.userId,
    required this.id,
  });

  @override
  State<Detailsallsalles> createState() => _DetailsallsallesState();
}

class _DetailsallsallesState extends State<Detailsallsalles> {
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
    fetchUser();
    getdata();
  }

  Future<void> fetchUser() async {
    try {
      DocumentSnapshot doc =
          await FirebaseFirestore.instance
              .collection('users')
              .doc(widget.userId)
              .get();

      if (doc.exists) {
        setState(() {
          userData = doc.data() as Map<String, dynamic>;
        });
      }
      isLoadingUser = false;
    } catch (e) {
      debugPrint("Error fetching user: $e");
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          "details salle",
          style: TextStyle(fontSize: 25, fontWeight: FontWeight.bold),
        ),
        leading: IconButton(
          onPressed: () {
            Navigator.pop(context);
          },
          icon: Icon(Icons.arrow_back_ios_new),
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.all(10.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(height: 30),
            Row(
              children: [
                Text(
                  '  Name : ',
                  style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
                ),
                Text(
                  widget.nameSalle,
                  style: TextStyle(
                    color: Color.fromARGB(255, 133, 128, 128),
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            SizedBox(height: 20),

            Row(
              children: [
                Text(
                  '  location : ',
                  style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
                ),
                Text(
                  widget.province,
                  style: TextStyle(
                    color: Color.fromARGB(255, 133, 128, 128),
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            SizedBox(height: 40),
            Text(
              "  Informations user",
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            SizedBox(height: 20),

            isLoadingUser
                ? Center(child: CircularProgressIndicator())
                : Card(
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Padding(
                    padding: EdgeInsets.symmetric(horizontal: 55, vertical: 15),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Text(
                              'Name : ',
                              style: TextStyle(
                                color: Color(0xffDB3333),
                                fontSize: 20,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            Text(
                              userData!['name'],
                              style: TextStyle(
                                fontSize: 20,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                        SizedBox(height: 10),
                        Row(
                          children: [
                            Text(
                              'Number : ',
                              style: TextStyle(
                                color: Color(0xffDB3333),
                                fontSize: 20,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            Text(
                              "0${userData!['phone'].toString()}",
                              style: TextStyle(
                                fontSize: 20,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                        SizedBox(height: 10),
                        Row(
                          children: [
                            Text(
                              'Id : ',
                              style: TextStyle(
                                color: Color(0xffDB3333),
                                fontSize: 20,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            Text(
                              userData!['cardId'].toString(),
                              style: TextStyle(
                                fontSize: 20,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                      ],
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

                          return Staduimcard6(
                            id: allStadiums[index].id,
                            nameStaduim: stadium['name'] ?? "No name",
                            numPlayer: stadium['playernumber'] ?? 0,
                            price: stadium['price'] ?? 0,
                            onDelete: getdata, // Pass refresh function
                          );
                        },
                      ),
            ),
            SizedBox(height: 50),
            Center(
              child: MaterialButton(
                onPressed: () async {
                  final confirm = await showDialog<bool>(
                    context: context,
                    builder:
                        (context) => AlertDialog(
                          title: const Text("Confirm delete"),
                          content: const Text(
                            "Are you sure you want to delete this stadium?",
                          ),
                          actions: [
                            TextButton(
                              onPressed: () => Navigator.pop(context, false),
                              child: const Text("Cancel"),
                            ),
                            ElevatedButton(
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.red,
                              ),
                              onPressed: () => Navigator.pop(context, true),
                              child: const Text("Delete"),
                            ),
                          ],
                        ),
                  );

                  if (confirm == true) {
                    showDialog(
                      context: context,
                      barrierDismissible: false,
                      builder:
                          (context) =>
                              const Center(child: CircularProgressIndicator()),
                    );

                    try {
                      await FirebaseFirestore.instance
                          .collection('salles')
                          .doc(widget.id)
                          .delete();

                      Navigator.pop(context);
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text("Stadium deleted successfully"),
                          backgroundColor: Colors.green,
                        ),
                      );
                    } catch (e) {
                      Navigator.pop(context);
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text("Error: $e"),
                          backgroundColor: Colors.red,
                        ),
                      );
                    }
                  }
                },
                padding: EdgeInsets.symmetric(horizontal: 60),
                color: Color.fromARGB(255, 252, 19, 11),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  "Delete staduim",
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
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
