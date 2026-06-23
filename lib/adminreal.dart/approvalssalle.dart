import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:foottime/components/sallecard.dart';

class Approvalssalle extends StatefulWidget {
  const Approvalssalle({super.key});

  @override
  State<Approvalssalle> createState() => _ApprovalssalleState();
}

class _ApprovalssalleState extends State<Approvalssalle> {
  List<Map<String, dynamic>> pendingSalles = [];
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadPendingSalles();
  }

  Future<void> _loadPendingSalles() async {
    setState(() {
      isLoading = true;
    });

    try {
      QuerySnapshot snapshot =
          await FirebaseFirestore.instance
              .collection('salles')
              .where('status', isEqualTo: 'pending')
              // Remove orderBy temporarily until index is created
              // .orderBy('createdAt', descending: true)
              .get();

      setState(() {
        pendingSalles =
            snapshot.docs.map((doc) {
              Map<String, dynamic> data = doc.data() as Map<String, dynamic>;
              data['id'] = doc.id;
              return data;
            }).toList();
      });
    } catch (e) {
      print("Error loading pending salles: $e");
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text("Error loading data: $e"),
          backgroundColor: Colors.red,
        ),
      );
    } finally {
      setState(() {
        isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          "Approvals Salle",
          style: TextStyle(fontSize: 25, fontWeight: FontWeight.bold),
        ),
        leading: IconButton(
          onPressed: () {
            Navigator.pop(context);
          },
          icon: Icon(Icons.arrow_back_ios_new),
        ),
        actions: [
          IconButton(icon: Icon(Icons.refresh), onPressed: _loadPendingSalles),
        ],
      ),
      body:
          isLoading
              ? Center(
                child: CircularProgressIndicator(
                  valueColor: AlwaysStoppedAnimation<Color>(Color(0xFF4CAF50)),
                ),
              )
              : RefreshIndicator(
                onRefresh: _loadPendingSalles,
                child:
                    pendingSalles.isEmpty
                        ? Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                Icons.check_circle_outline,
                                size: 64,
                                color: Colors.grey[400],
                              ),
                              SizedBox(height: 16),
                              Text(
                                'No pending approvals',
                                style: TextStyle(
                                  fontSize: 18,
                                  color: Colors.grey[600],
                                ),
                              ),
                            ],
                          ),
                        )
                        : ListView.builder(
                          padding: EdgeInsets.all(8),
                          itemCount: pendingSalles.length,
                          itemBuilder: (context, index) {
                            var salle = pendingSalles[index];
                            return Sallecard3(
                              salleId: salle['id'],
                              nameStaduim: salle['name'] ?? 'Unknown',
                              // Use 'location' instead of 'province'
                              provinceStaduim:
                                  salle['location '] ?? 'Unknown Location',
                              // Provide default values for missing fields
                              numPlayer:
                                  0, // Default value since field doesn't exist
                              price:
                                  0, // Default value since field doesn't exist
                              status: salle['status'] ?? 'pending',
                              onStatusChanged: _loadPendingSalles,
                            );
                          },
                        ),
              ),
    );
  }
}
