import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:foottime/admin/editstaduim.dart';
import 'package:foottime/admin/viewresarvation.dart';
import 'package:foottime/adminreal.dart/detailsallstaduims.dart';
import 'package:foottime/screens/reserve.dart';

// ignore: must_be_immutable
class Staduimcard extends StatelessWidget {
  String nameStaduim;
  String provinceStaduim;
  int numPlayer;
  int price;
  final String id;

  Staduimcard({
    super.key,
    required this.id,

    required this.nameStaduim,
    required this.numPlayer,
    required this.price,
    required this.provinceStaduim,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      margin: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(15),
        color: Colors.grey[100],
        boxShadow: [
          BoxShadow(color: Colors.black12, blurRadius: 4, offset: Offset(0, 2)),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          ClipRRect(
            borderRadius: BorderRadius.only(
              topLeft: Radius.circular(15),
              topRight: Radius.circular(15),
            ),
            child: Image.asset(
              'assets/images/stade.jpg',
              height: 120,
              width: double.infinity,
              fit: BoxFit.cover,
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  nameStaduim,
                  style: TextStyle(
                    color: Colors.black,
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                  overflow: TextOverflow.ellipsis,
                  maxLines: 1,
                ),
                SizedBox(height: 4),
                Text(
                  provinceStaduim,
                  style: TextStyle(color: Colors.grey[800], fontSize: 14),
                  overflow: TextOverflow.ellipsis,
                  maxLines: 1,
                ),
                SizedBox(height: 4),
                Text(
                  'Joueurs: $numPlayer',
                  style: TextStyle(color: Colors.grey[700], fontSize: 14),
                  overflow: TextOverflow.ellipsis,
                ),

                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Flexible(
                      child: Text(
                        '$price DA',
                        style: TextStyle(
                          color: Colors.green[700],
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    Spacer(),
                    MaterialButton(
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder:
                                (context) => DateTimeSelectionPage(
                                  salleId: id,
                                  salleName: nameStaduim,
                                ),
                          ),
                        );
                      },
                      color: Color(0xFF2ABC56),
                      animationDuration: Duration(seconds: 3),
                      child: Text(
                        'Reserve',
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
    );
  }
}

// ignore: must_be_immutable
class Staduimcard2 extends StatefulWidget {
  String nameStaduim;
  String provinceStaduim;
  int numPlayer;
  int price;
  final String id;

  Staduimcard2({
    super.key,

    required this.nameStaduim,
    required this.numPlayer,
    required this.price,
    required this.provinceStaduim,
    required this.id,
  });

  @override
  State<Staduimcard2> createState() => _Staduimcard2State();
}

class _Staduimcard2State extends State<Staduimcard2> {
  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      margin: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(15),
        color: Colors.grey[100],
        boxShadow: [
          BoxShadow(color: Colors.black12, blurRadius: 4, offset: Offset(0, 2)),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          ClipRRect(
            borderRadius: BorderRadius.only(
              topLeft: Radius.circular(15),
              topRight: Radius.circular(15),
            ),
            child: Image.asset(
              'assets/images/stade.jpg',
              height: 120,
              width: double.infinity,
              fit: BoxFit.cover,
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  widget.nameStaduim,
                  style: TextStyle(
                    color: Colors.black,
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                  overflow: TextOverflow.ellipsis,
                  maxLines: 1,
                ),
                SizedBox(height: 4),
                Text(
                  widget.provinceStaduim,
                  style: TextStyle(color: Colors.grey[800], fontSize: 14),
                  overflow: TextOverflow.ellipsis,
                  maxLines: 1,
                ),
                SizedBox(height: 4),
                Text(
                  'Joueurs: ${widget.numPlayer}',
                  style: TextStyle(color: Colors.grey[700], fontSize: 14),
                  overflow: TextOverflow.ellipsis,
                ),

                Row(
                  children: [
                    Text(
                      '${widget.price} DA',
                      style: TextStyle(
                        color: Colors.green[700],
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                    ),

                    const Spacer(), // Push buttons to the right
                    // Edit button
                    Flexible(
                      child: MaterialButton(
                        onPressed: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder:
                                  (context) => Editstaduim(
                                    staduimname: widget.nameStaduim,
                                    location: widget.provinceStaduim,
                                    playernumber: widget.numPlayer,
                                    price: widget.price,
                                    uid: widget.id,
                                  ),
                            ),
                          );
                        },
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(15),
                        ),
                        minWidth: 70,
                        color: const Color(0xFF2ABC56),
                        child: const Text(
                          'Edit',
                          overflow:
                              TextOverflow.ellipsis, // avoid overflow text
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ),

                    const SizedBox(width: 6),

                    // View button
                    Flexible(
                      child: MaterialButton(
                        onPressed: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder:
                                  (context) => ViewReservation(
                                    salleId: widget.id,
                                    salleName: widget.nameStaduim,
                                  ),
                            ),
                          );
                        },
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(15),
                        ),
                        minWidth: 70,
                        color: const Color(0xFF2ABC56),
                        child: const Text(
                          'View',
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ),

                    const SizedBox(width: 6),

                    // Delete button
                    Flexible(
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
                                  .collection('Staduims')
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
                        minWidth: 70,
                        color: const Color.fromARGB(255, 252, 19, 11),
                        child: const Text(
                          'Delete',
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                          ),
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
    );
  }
}

// ignore: must_be_immutable

class Staduimcard3 extends StatefulWidget {
  final String stadiumId;
  final String nameStaduim;
  final String provinceStaduim;
  final int numPlayer;
  final int price;
  final String status;
  final VoidCallback? onStatusChanged;

  const Staduimcard3({
    super.key,
    required this.stadiumId,
    required this.nameStaduim,
    required this.numPlayer,
    required this.price,
    required this.provinceStaduim,
    this.status = 'pending',
    this.onStatusChanged,
  });

  @override
  State<Staduimcard3> createState() => _Staduimcard3State();
}

class _Staduimcard3State extends State<Staduimcard3> {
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
      print('Notification sent successfully to user: $userId');
    } catch (e) {
      print('Error sending notification: $e');
    }
  }

  Future<void> _updateStadiumStatus(String newStatus) async {
    setState(() {
      isLoading = true;
    });

    try {
      print('Updating stadium: ${widget.stadiumId}');

      // First get the stadium data to know the owner
      DocumentSnapshot stadiumDoc =
          await FirebaseFirestore.instance
              .collection('Staduims')
              .doc(widget.stadiumId)
              .get();

      if (!stadiumDoc.exists) {
        print('Stadium document does not exist');
        throw Exception('Stadium not found');
      }

      Map<String, dynamic> stadiumData =
          stadiumDoc.data() as Map<String, dynamic>;
      print('Stadium data: $stadiumData');

      // Check if userId exists and is a string
      if (!stadiumData.containsKey('userId') ||
          stadiumData['userId'] is! String) {
        print('userId field missing or incorrect type in stadium data');
        throw Exception('Invalid user ID format');
      }

      String ownerId = stadiumData['userId'] as String;
      print('Owner ID: $ownerId');

      // Update the stadium status
      await FirebaseFirestore.instance
          .collection('Staduims')
          .doc(widget.stadiumId)
          .update({
            'status': newStatus,
            'updatedAt': FieldValue.serverTimestamp(),
          });

      // Send notification to the owner
      await _sendNotificationToUser(
        ownerId,
        'Stadium ${newStatus == 'approved' ? 'Approved' : 'Declined'}',
        'Your stadium "${widget.nameStaduim}" has been ${newStatus == 'approved' ? 'approved' : 'declined'} by admin.',
        'stadium',
        widget.stadiumId,
      );

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            newStatus == 'approved'
                ? 'Stadium approved successfully'
                : 'Stadium declined successfully',
          ),
          backgroundColor: newStatus == 'approved' ? Colors.green : Colors.red,
        ),
      );

      if (widget.onStatusChanged != null) {
        widget.onStatusChanged!();
      }
    } catch (e) {
      print('Detailed error in _updateStadiumStatus: $e');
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
          title: Text('${action == 'approve' ? 'Approve' : 'Decline'} Stadium'),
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
                _updateStadiumStatus(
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
      width: double.infinity,
      margin: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(15),
        color: Colors.grey[100],
        boxShadow: [
          BoxShadow(color: Colors.black12, blurRadius: 4, offset: Offset(0, 2)),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          ClipRRect(
            borderRadius: BorderRadius.only(
              topLeft: Radius.circular(15),
              topRight: Radius.circular(15),
            ),
            child: Image.asset(
              'assets/images/stade.jpg',
              height: 120,
              width: double.infinity,
              fit: BoxFit.cover,
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        widget.nameStaduim,
                        style: TextStyle(
                          color: Colors.black,
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                        overflow: TextOverflow.ellipsis,
                        maxLines: 1,
                      ),
                    ),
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
                  ],
                ),
                SizedBox(height: 4),
                Text(
                  widget.provinceStaduim,
                  style: TextStyle(color: Colors.grey[800], fontSize: 14),
                  overflow: TextOverflow.ellipsis,
                  maxLines: 1,
                ),
                SizedBox(height: 4),
                Text(
                  'Players: ${widget.numPlayer}',
                  style: TextStyle(color: Colors.grey[700], fontSize: 14),
                  overflow: TextOverflow.ellipsis,
                ),
                SizedBox(height: 8),
                Row(
                  children: [
                    Text(
                      '${widget.price} DA',
                      style: TextStyle(
                        color: Colors.green[700],
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    Spacer(),
                    if (widget.status == 'pending') ...[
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
                      SizedBox(width: 8),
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

// ignore: must_be_immutable
class Staduimcard4 extends StatefulWidget {
  String nameStaduim;
  String provinceStaduim;
  int numPlayer;
  int price;
  String id;
  String userId;

  Staduimcard4({
    super.key,

    required this.nameStaduim,
    required this.numPlayer,
    required this.price,
    required this.provinceStaduim,
    required this.id,
    required this.userId,
  });

  @override
  State<Staduimcard4> createState() => _Staduimcard4State();
}

class _Staduimcard4State extends State<Staduimcard4> {
  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      margin: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(15),
        color: Colors.grey[100],
        boxShadow: [
          BoxShadow(color: Colors.black12, blurRadius: 4, offset: Offset(0, 2)),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          ClipRRect(
            borderRadius: BorderRadius.only(
              topLeft: Radius.circular(15),
              topRight: Radius.circular(15),
            ),
            child: Image.asset(
              'assets/images/stade.jpg',
              height: 120,
              width: double.infinity,
              fit: BoxFit.cover,
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  widget.nameStaduim,
                  style: TextStyle(
                    color: Colors.black,
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                  overflow: TextOverflow.ellipsis,
                  maxLines: 1,
                ),
                SizedBox(height: 4),
                Text(
                  widget.provinceStaduim,
                  style: TextStyle(color: Colors.grey[800], fontSize: 14),
                  overflow: TextOverflow.ellipsis,
                  maxLines: 1,
                ),
                SizedBox(height: 4),
                Text(
                  'Joueurs: ${widget.numPlayer}',
                  style: TextStyle(color: Colors.grey[700], fontSize: 14),
                  overflow: TextOverflow.ellipsis,
                ),

                Row(
                  children: [
                    Text(
                      '${widget.price} DA',
                      style: TextStyle(
                        color: Colors.green[700],
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    Spacer(),

                    SizedBox(width: 60),
                    MaterialButton(
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder:
                                (context) => Detailsallstaduims(
                                  id: widget.id,
                                  nameStaduim: widget.nameStaduim,
                                  numPlayer: widget.numPlayer,
                                  price: widget.price,
                                  provinceStaduim: widget.provinceStaduim,
                                  userId: widget.userId,
                                ),
                          ),
                        );
                      },
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(15),
                      ),
                      minWidth: 80,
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
                    SizedBox(width: 10),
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
                                .collection('Staduims')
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
                      minWidth: 80,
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
    );
  }
}

// ignore: must_be_immutable
class Staduimcard5 extends StatefulWidget {
  final String nameStaduim;
  final int numPlayer;
  final int price;
  final String id;
  final VoidCallback? onDelete; // Optional callback for refreshing parent

  const Staduimcard5({
    super.key,
    required this.nameStaduim,
    required this.numPlayer,
    required this.price,
    required this.id,
    this.onDelete,
  });

  @override
  State<Staduimcard5> createState() => _Staduimcard5State();
}

class _Staduimcard5State extends State<Staduimcard5> {
  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(15),
        color: Colors.grey[100],
        boxShadow: const [
          BoxShadow(color: Colors.black12, blurRadius: 4, offset: Offset(0, 2)),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          ClipRRect(
            borderRadius: const BorderRadius.only(
              topLeft: Radius.circular(15),
              topRight: Radius.circular(15),
            ),
            child: Image.asset(
              'assets/images/stade.jpg',
              height: 120,
              width: double.infinity,
              fit: BoxFit.cover,
              errorBuilder: (context, error, stackTrace) {
                return Container(
                  height: 120,
                  color: Colors.grey[300],
                  child: const Icon(
                    Icons.stadium,
                    size: 50,
                    color: Colors.grey,
                  ),
                );
              },
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  widget.nameStaduim,
                  style: const TextStyle(
                    color: Colors.black,
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                  overflow: TextOverflow.ellipsis,
                  maxLines: 1,
                ),
                const SizedBox(height: 4),
                Text(
                  'Players: ${widget.numPlayer}',
                  style: TextStyle(color: Colors.grey[700], fontSize: 14),
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Text(
                      '${widget.price} DA',
                      style: TextStyle(
                        color: Colors.green[700],
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const Spacer(),
                    // Edit button
                    Flexible(
                      child: MaterialButton(
                        onPressed: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder:
                                  (context) => Editstaduim2(
                                    staduimname: widget.nameStaduim,
                                    playernumber: widget.numPlayer,
                                    price: widget.price,
                                    uid: widget.id,
                                  ),
                            ),
                          ).then((_) {
                            // Refresh parent when returning from edit
                            if (widget.onDelete != null) {
                              widget.onDelete!();
                            }
                          });
                        },
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(15),
                        ),
                        minWidth: 70,
                        color: const Color(0xFF2ABC56),
                        child: const Text(
                          'Edit',
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 6),
                    // View button
                    Flexible(
                      child: MaterialButton(
                        onPressed: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder:
                                  (context) => ViewReservation(
                                    salleId: widget.id,
                                    salleName: widget.nameStaduim,
                                  ),
                            ),
                          );
                        },
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(15),
                        ),
                        minWidth: 70,
                        color: const Color(0xFF2ABC56),
                        child: const Text(
                          'View',
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 6),
                    // Delete button
                    Flexible(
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
                            // Show loading dialog
                            showDialog(
                              context: context,
                              barrierDismissible: false,
                              builder:
                                  (context) => const Center(
                                    child: CircularProgressIndicator(),
                                  ),
                            );

                            try {
                              // Delete from correct collection
                              await FirebaseFirestore.instance
                                  .collection('stadiums')
                                  .doc(widget.id)
                                  .delete();

                              Navigator.pop(context); // Close loading dialog
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                  content: Text("Stadium deleted successfully"),
                                  backgroundColor: Colors.green,
                                ),
                              );

                              // Call refresh callback
                              if (widget.onDelete != null) {
                                widget.onDelete!();
                              }
                            } catch (e) {
                              Navigator.pop(context); // Close loading dialog
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text("Error deleting stadium: $e"),
                                  backgroundColor: Colors.red,
                                ),
                              );
                            }
                          }
                        },
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(15),
                        ),
                        minWidth: 70,
                        color: const Color.fromARGB(255, 252, 19, 11),
                        child: const Text(
                          'Delete',
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                          ),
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
    );
  }
}

class Staduimcard6 extends StatefulWidget {
  final String nameStaduim;
  final int numPlayer;
  final int price;
  final String id;
  final VoidCallback? onDelete; // Optional callback for refreshing parent

  const Staduimcard6({
    super.key,
    required this.nameStaduim,
    required this.numPlayer,
    required this.price,
    required this.id,
    this.onDelete,
  });

  @override
  State<Staduimcard6> createState() => _Staduimcard6State();
}

class _Staduimcard6State extends State<Staduimcard6> {
  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(15),
        color: Colors.grey[100],
        boxShadow: const [
          BoxShadow(color: Colors.black12, blurRadius: 4, offset: Offset(0, 2)),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          ClipRRect(
            borderRadius: const BorderRadius.only(
              topLeft: Radius.circular(15),
              topRight: Radius.circular(15),
            ),
            child: Image.asset(
              'assets/images/stade.jpg',
              height: 120,
              width: double.infinity,
              fit: BoxFit.cover,
              errorBuilder: (context, error, stackTrace) {
                return Container(
                  height: 120,
                  color: Colors.grey[300],
                  child: const Icon(
                    Icons.stadium,
                    size: 50,
                    color: Colors.grey,
                  ),
                );
              },
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  widget.nameStaduim,
                  style: const TextStyle(
                    color: Colors.black,
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                  overflow: TextOverflow.ellipsis,
                  maxLines: 1,
                ),
                const SizedBox(height: 4),
                Text(
                  'Players: ${widget.numPlayer}',
                  style: TextStyle(color: Colors.grey[700], fontSize: 14),
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Text(
                      '${widget.price} DA',
                      style: TextStyle(
                        color: Colors.green[700],
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const Spacer(),
                    // Edit button

                    // View button
                    Flexible(
                      child: MaterialButton(
                        onPressed: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder:
                                  (context) => Detailsallstaduims2(
                                    id: widget.id,
                                    nameStaduim: widget.nameStaduim,
                                    numPlayer: widget.numPlayer,
                                    price: widget.price,
                                  ),
                            ),
                          );
                        },
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(15),
                        ),
                        minWidth: 70,
                        color: const Color(0xFF2ABC56),
                        child: const Text(
                          'details',
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 6),
                    // Delete button
                    Flexible(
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
                            // Show loading dialog
                            showDialog(
                              context: context,
                              barrierDismissible: false,
                              builder:
                                  (context) => const Center(
                                    child: CircularProgressIndicator(),
                                  ),
                            );

                            try {
                              // Delete from correct collection
                              await FirebaseFirestore.instance
                                  .collection('stadiums')
                                  .doc(widget.id)
                                  .delete();

                              Navigator.pop(context); // Close loading dialog
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                  content: Text("Stadium deleted successfully"),
                                  backgroundColor: Colors.green,
                                ),
                              );

                              // Call refresh callback
                              if (widget.onDelete != null) {
                                widget.onDelete!();
                              }
                            } catch (e) {
                              Navigator.pop(context); // Close loading dialog
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text("Error deleting stadium: $e"),
                                  backgroundColor: Colors.red,
                                ),
                              );
                            }
                          }
                        },
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(15),
                        ),
                        minWidth: 70,
                        color: const Color.fromARGB(255, 252, 19, 11),
                        child: const Text(
                          'Delete',
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                          ),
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
    );
  }
}
