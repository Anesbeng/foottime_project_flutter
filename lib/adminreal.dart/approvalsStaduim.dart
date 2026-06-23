import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:foottime/components/staduimcard.dart';

class Approvalsstaduim extends StatefulWidget {
  const Approvalsstaduim({super.key});

  @override
  State<Approvalsstaduim> createState() => _ApprovalsstaduimState();
}

class _ApprovalsstaduimState extends State<Approvalsstaduim> {
  List<Map<String, dynamic>> pendingStadiums = [];
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadPendingStadiums();
  }

  Future<void> _loadPendingStadiums() async {
    setState(() {
      isLoading = true;
    });

    try {
      QuerySnapshot snapshot =
          await FirebaseFirestore.instance
              .collection('Staduims')
              .where('status', isEqualTo: 'pending')
              .orderBy('createdAt', descending: true)
              .get();

      setState(() {
        pendingStadiums =
            snapshot.docs.map((doc) {
              Map<String, dynamic> data = doc.data() as Map<String, dynamic>;
              data['id'] = doc.id;
              return data;
            }).toList();
      });
    } catch (e) {
      print("Error loading pending stadiums: $e");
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
          "Approvals Stadiums",
          style: TextStyle(fontSize: 25, fontWeight: FontWeight.bold),
        ),
        leading: IconButton(
          onPressed: () {
            Navigator.pop(context);
          },
          icon: Icon(Icons.arrow_back_ios_new),
        ),
        actions: [
          IconButton(
            icon: Icon(Icons.refresh),
            onPressed: _loadPendingStadiums,
          ),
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
                onRefresh: _loadPendingStadiums,
                child:
                    pendingStadiums.isEmpty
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
                          itemCount: pendingStadiums.length,
                          itemBuilder: (context, index) {
                            var stadium = pendingStadiums[index];
                            return Staduimcard3(
                              stadiumId: stadium['id'],
                              nameStaduim: stadium['name'] ?? 'Unknown',
                              provinceStaduim: stadium['location'] ?? 'Unknown',
                              numPlayer: stadium['playernumber'] ?? 0,
                              price: stadium['price'] ?? 0,
                              status: stadium['status'] ?? 'pending',
                              onStatusChanged: _loadPendingStadiums,
                            );
                          },
                        ),
              ),
    );
  }
}
