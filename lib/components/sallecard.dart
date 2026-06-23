import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:foottime/admin/editsalle.dart';
import 'package:foottime/adminreal.dart/detailsallsalles.dart';

class Sallecard extends StatelessWidget {
  final String nameSalle;
  final String province;

  const Sallecard({super.key, required this.nameSalle, required this.province});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      child: Container(
        width: 140,
        height: 80,
        margin: const EdgeInsets.symmetric(horizontal: 6),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(15),
          color: Colors.grey[100], // Fond clair
          boxShadow: [
            BoxShadow(
              color: Colors.black12,
              blurRadius: 4,
              offset: Offset(0, 2),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // IMAGE EN HAUT
            ClipRRect(
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(15),
                topRight: Radius.circular(15),
              ),
              child: Image.asset(
                'assets/images/logo.jpg',
                width: double.infinity,
                height: 90,
                fit: BoxFit.cover,
              ),
            ),

            // INFOS EN BAS
            Padding(
              padding: const EdgeInsets.all(8.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Center(
                    child: Text(
                      nameSalle,
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 14,
                      ),
                    ),
                  ),
                  SizedBox(height: 4),

                  Text(
                    province,
                    style: TextStyle(fontSize: 12, color: Colors.grey[600]),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class Sallecard2 extends StatefulWidget {
  final String nameSalle;

  final String province;
  final String id;

  const Sallecard2({
    super.key,

    required this.nameSalle,
    required this.province,
    required this.id,
  });

  @override
  State<Sallecard2> createState() => _Sallecard2State();
}

class _Sallecard2State extends State<Sallecard2> {
  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      child: Container(
        width: 240,
        height: 160,
        margin: const EdgeInsets.symmetric(horizontal: 6),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(15),
          color: Colors.grey[100], // Fond clair
          boxShadow: [
            BoxShadow(
              color: Colors.black12,
              blurRadius: 4,
              offset: Offset(0, 2),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // IMAGE EN HAUT
            ClipRRect(
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(15),
                topRight: Radius.circular(15),
              ),
              child: Image.asset(
                'assets/images/logo.jpg',
                width: double.infinity,
                height: 90,
                fit: BoxFit.cover,
              ),
            ),

            // INFOS EN BAS
            Padding(
              padding: const EdgeInsets.all(8.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Center(
                    child: Text(
                      "Salle ${widget.nameSalle}",
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 14,
                      ),
                    ),
                  ),
                  SizedBox(height: 20),

                  Row(
                    children: [
                      Text(
                        widget.province,
                        style: TextStyle(fontSize: 12, color: Colors.grey[600]),
                      ),
                      Spacer(),

                      MaterialButton(
                        onPressed: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder:
                                  (context) => Editsalle(
                                    location: widget.province,
                                    name: widget.nameSalle,
                                    uid: widget.id,
                                  ),
                            ),
                          );
                        },
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(15),
                        ),
                        minWidth: 55,
                        color: Color(0xFF2ABC56),
                        animationDuration: Duration(seconds: 3),
                        child: Text(
                          'Edit',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),

                      SizedBox(width: 5),
                      MaterialButton(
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
                                      onPressed:
                                          () => Navigator.pop(context, false),
                                      child: const Text("Cancel"),
                                    ),
                                    ElevatedButton(
                                      style: ElevatedButton.styleFrom(
                                        backgroundColor: Colors.red,
                                      ),
                                      onPressed:
                                          () => Navigator.pop(context, true),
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
                                  (context) => const Center(
                                    child: CircularProgressIndicator(),
                                  ),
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
                              Navigator.pushNamedAndRemoveUntil(
                                context,
                                '/homeadmin',
                                (Route<dynamic> route) =>
                                    false, // Supprime toutes les routes précédentes
                              );
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text("Error: $e"),
                                  backgroundColor: Colors.red,
                                ),
                              );
                            }
                          }
                        },
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(15),
                        ),
                        minWidth: 5,
                        color: Color.fromARGB(255, 252, 19, 11),
                        animationDuration: Duration(seconds: 3),
                        child: Text(
                          'Delete',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class Sallecard3 extends StatefulWidget {
  final String salleId;
  final String nameStaduim;
  final String provinceStaduim;
  final int numPlayer;
  final int price;
  final String status;
  final VoidCallback? onStatusChanged;

  const Sallecard3({
    super.key,
    required this.salleId,
    required this.nameStaduim,
    required this.numPlayer,
    required this.price,
    required this.provinceStaduim,
    this.status = 'pending',
    this.onStatusChanged,
  });

  @override
  State<Sallecard3> createState() => _Sallecard3State();
}

class _Sallecard3State extends State<Sallecard3> {
  bool isLoading = false;

  // Helper method to send notifications
  Future<void> _sendNotificationToUser(
    String userId,
    String title,
    String message,
    String type,
    String relatedId,
  ) async {
    try {
      await FirebaseFirestore.instance.collection('notifications').add({
        'userId': userId,
        'title': title,
        'message': message,
        'type': type,
        'relatedId': relatedId,
        'isRead': false,
        'createdAt': FieldValue.serverTimestamp(),
      });
    } catch (e) {
      print('Error sending notification: $e');
    }
  }

  Future<void> _updateSalleStatus(String newStatus) async {
    setState(() {
      isLoading = true;
    });

    try {
      // First get the salle data to know the owner
      DocumentSnapshot salleDoc =
          await FirebaseFirestore.instance
              .collection('salles')
              .doc(widget.salleId)
              .get();

      Map<String, dynamic> salleData = salleDoc.data() as Map<String, dynamic>;
      String ownerId = salleData['userId']; // Get the owner ID

      // Update the salle status
      await FirebaseFirestore.instance
          .collection('salles')
          .doc(widget.salleId)
          .update({
            'status': newStatus,
            'updatedAt': FieldValue.serverTimestamp(),
          });

      // Send notification to the owner
      await _sendNotificationToUser(
        ownerId,
        'Salle ${newStatus == 'approved' ? 'Approved' : 'Declined'}',
        'Your salle "${widget.nameStaduim}" has been ${newStatus == 'approved' ? 'approved' : 'declined'} by admin.',
        'salle',
        widget.salleId,
      );

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            newStatus == 'approved'
                ? 'Salle approved successfully'
                : 'Salle declined successfully',
          ),
          backgroundColor: newStatus == 'approved' ? Colors.green : Colors.red,
        ),
      );

      if (widget.onStatusChanged != null) {
        widget.onStatusChanged!();
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error updating status: $e'),
          backgroundColor: Colors.red,
        ),
      );
    } finally {
      setState(() {
        isLoading = false;
      });
    }
  }

  void _showApprovalDialog(String action) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text('${action == 'approve' ? 'Approve' : 'Decline'} Salle'),
          content: Text(
            'Are you sure you want to ${action} "${widget.nameStaduim}"?',
          ),
          actions: [
            TextButton(
              child: Text('Cancel'),
              onPressed: () => Navigator.of(context).pop(),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor:
                    action == 'approve' ? Colors.green : Colors.red,
              ),
              child: Text(
                action == 'approve' ? 'Approve' : 'Decline',
                style: TextStyle(color: Colors.white),
              ),
              onPressed: () {
                Navigator.of(context).pop();
                _updateSalleStatus(
                  action == 'approve' ? 'approved' : 'declined',
                );
              },
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 400,
      height: 180,
      margin: const EdgeInsets.symmetric(horizontal: 6),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(15),
        color: Colors.grey[100],
        boxShadow: [
          BoxShadow(color: Colors.black12, blurRadius: 4, offset: Offset(0, 2)),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // IMAGE EN HAUT
          ClipRRect(
            borderRadius: const BorderRadius.only(
              topLeft: Radius.circular(15),
              topRight: Radius.circular(15),
            ),
            child: Image.asset(
              'assets/images/logo.jpg',
              width: double.infinity,
              height: 90,
              fit: BoxFit.cover,
            ),
          ),

          // INFOS EN BAS
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: Text(
                    widget.nameStaduim,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 14,
                    ),
                  ),
                ),
                SizedBox(height: 4),

                Row(
                  children: [
                    // Status badge
                    Container(
                      padding: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color:
                            widget.status == 'approved'
                                ? Colors.green.withOpacity(0.1)
                                : widget.status == 'declined'
                                ? Colors.red.withOpacity(0.1)
                                : Colors.orange.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color:
                              widget.status == 'approved'
                                  ? Colors.green
                                  : widget.status == 'declined'
                                  ? Colors.red
                                  : Colors.orange,
                        ),
                      ),
                      child: Text(
                        widget.status.toUpperCase(),
                        style: TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                          color:
                              widget.status == 'approved'
                                  ? Colors.green
                                  : widget.status == 'declined'
                                  ? Colors.red
                                  : Colors.orange,
                        ),
                      ),
                    ),

                    SizedBox(width: 8),

                    Text(
                      widget.provinceStaduim,
                      style: TextStyle(fontSize: 12, color: Colors.grey[600]),
                    ),

                    Spacer(),

                    if (widget.status == 'pending') ...[
                      // Accept Button
                      MaterialButton(
                        onPressed:
                            isLoading
                                ? null
                                : () => _showApprovalDialog('approve'),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(15),
                        ),
                        minWidth: 70,
                        color: Color(0xFF2ABC56),
                        child:
                            isLoading
                                ? SizedBox(
                                  width: 16,
                                  height: 16,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    valueColor: AlwaysStoppedAnimation<Color>(
                                      Colors.white,
                                    ),
                                  ),
                                )
                                : Text(
                                  'Accept',
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 14,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                      ),
                      SizedBox(width: 5),

                      // Decline Button
                      MaterialButton(
                        onPressed:
                            isLoading
                                ? null
                                : () => _showApprovalDialog('decline'),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(15),
                        ),
                        minWidth: 70,
                        color: Color.fromARGB(255, 252, 19, 11),
                        child: Text(
                          'Decline',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ] else ...[
                      // Show status for approved/declined items
                      Container(
                        padding: EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color:
                              widget.status == 'approved'
                                  ? Colors.green
                                  : Colors.red,
                          borderRadius: BorderRadius.circular(15),
                        ),
                        child: Text(
                          widget.status == 'approved' ? 'APPROVED' : 'DECLINED',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class Sallecard4 extends StatefulWidget {
  final String nameSalle;

  final String province;
  final String id;
  final String userId;

  const Sallecard4({
    super.key,

    required this.nameSalle,
    required this.province,
    required this.id,
    required this.userId,
  });

  @override
  State<Sallecard4> createState() => _Sallecard4State();
}

class _Sallecard4State extends State<Sallecard4> {
  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      child: Container(
        width: 400,
        height: 180,
        margin: const EdgeInsets.symmetric(horizontal: 6),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(15),
          color: Colors.grey[100], // Fond clair
          boxShadow: [
            BoxShadow(
              color: Colors.black12,
              blurRadius: 4,
              offset: Offset(0, 2),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // IMAGE EN HAUT
            ClipRRect(
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(15),
                topRight: Radius.circular(15),
              ),
              child: Image.asset(
                'assets/images/logo.jpg',
                width: double.infinity,
                height: 90,
                fit: BoxFit.cover,
              ),
            ),

            // INFOS EN BAS
            Padding(
              padding: const EdgeInsets.all(8.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Center(
                    child: Text(
                      widget.nameSalle,
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 14,
                      ),
                    ),
                  ),
                  SizedBox(height: 10),

                  Row(
                    children: [
                      Text(
                        widget.province,
                        style: TextStyle(fontSize: 12, color: Colors.grey[600]),
                      ),
                      Spacer(),
                      Flexible(
                        child: MaterialButton(
                          onPressed: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder:
                                    (context) => Detailsallsalles(
                                      id: widget.id,
                                      nameSalle: widget.nameSalle,
                                      province: widget.province,
                                      userId: widget.userId,
                                    ),
                              ),
                            );
                          },
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(15),
                          ),
                          minWidth: 55,
                          color: Color(0xFF2ABC56),
                          animationDuration: Duration(seconds: 3),
                          child: Text(
                            'details',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ),
                      SizedBox(width: 5),

                      MaterialButton(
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
                                      onPressed:
                                          () => Navigator.pop(context, false),
                                      child: const Text("Cancel"),
                                    ),
                                    ElevatedButton(
                                      style: ElevatedButton.styleFrom(
                                        backgroundColor: Colors.red,
                                      ),
                                      onPressed:
                                          () => Navigator.pop(context, true),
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
                                  (context) => const Center(
                                    child: CircularProgressIndicator(),
                                  ),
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
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(15),
                        ),
                        minWidth: 5,
                        color: Color.fromARGB(255, 252, 19, 11),
                        animationDuration: Duration(seconds: 3),
                        child: Text(
                          'Delete',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
