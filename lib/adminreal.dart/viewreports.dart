import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class ViewReportDetails extends StatefulWidget {
  final String reportId;
  final Map<String, dynamic> report;

  const ViewReportDetails({
    super.key,
    required this.reportId,
    required this.report,
  });

  @override
  // ignore: library_private_types_in_public_api
  _ViewReportDetailsState createState() => _ViewReportDetailsState();
}

class _ViewReportDetailsState extends State<ViewReportDetails> {
  bool _isLoading = false;
  bool _isResolved = false;
  final Color primaryRed = const Color(0xffDB3333);
  String? _userId;

  @override
  void initState() {
    super.initState();
    _isResolved = widget.report['status'] == 'resolved';
    _findUserId();
  }

  // Try to find user ID when the screen loads
  Future<void> _findUserId() async {
    // First check if we already have a customerId
    if (widget.report['customerId'] != null) {
      setState(() {
        _userId = widget.report['customerId'];
      });
      return;
    }

    // Try to find user by phone number
    final phoneNumber = widget.report['phoneNumber']?.toString();
    if (phoneNumber != null && phoneNumber.isNotEmpty) {
      final foundUserId = await _findUserIdByPhone(phoneNumber);
      if (foundUserId != null) {
        setState(() {
          _userId = foundUserId;
        });

        // Update the report with the found user ID
        await FirebaseFirestore.instance
            .collection('reports')
            .doc(widget.reportId)
            .update({'customerId': foundUserId});
      }
    }
  }

  String _formatDate(Timestamp timestamp) {
    DateTime date = timestamp.toDate();
    return '${date.day} ${_getMonthName(date.month)} ${date.year}';
  }

  String _getMonthName(int month) {
    final months = [
      'January',
      'February',
      'March',
      'April',
      'May',
      'June',
      'July',
      'August',
      'September',
      'October',
      'November',
      'December',
    ];
    return months[month - 1];
  }

  Future<void> _resolveReport() async {
    setState(() {
      _isLoading = true;
    });

    try {
      await FirebaseFirestore.instance
          .collection('reports')
          .doc(widget.reportId)
          .update({
            'status': 'resolved',
            'resolvedAt': FieldValue.serverTimestamp(),
            'reviewed': true,
          });

      setState(() {
        _isResolved = true;
        _isLoading = false;
      });

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Report resolved successfully'),
            backgroundColor: Colors.green,
          ),
        );
      }
    } catch (e) {
      setState(() {
        _isLoading = false;
      });

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error resolving report: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  // Function to find user ID by phone number with multiple search strategies
  Future<String?> _findUserIdByPhone(String phoneNumber) async {
    try {
      print('Searching for user with phone: $phoneNumber');

      // Try different phone number formats
      List<String> phoneVariations = [];

      // Original phone number
      phoneVariations.add(phoneNumber);

      // Remove leading zero
      if (phoneNumber.startsWith('0')) {
        phoneVariations.add(phoneNumber.substring(1));
      } else {
        phoneVariations.add('0$phoneNumber');
      }

      // Add international code variations
      phoneVariations.add('+213$phoneNumber');
      phoneVariations.add(
        '+213${phoneNumber.startsWith('0') ? phoneNumber.substring(1) : phoneNumber}',
      );

      // Remove any non-digit characters and try
      String digitsOnly = phoneNumber.replaceAll(RegExp(r'[^\d]'), '');
      phoneVariations.add(digitsOnly);

      if (digitsOnly.startsWith('0')) {
        phoneVariations.add(digitsOnly.substring(1));
      }

      // Remove duplicates
      phoneVariations = phoneVariations.toSet().toList();

      print('Trying phone variations: $phoneVariations');

      // Search for user by each phone number variation
      for (String phone in phoneVariations) {
        QuerySnapshot userQuery =
            await FirebaseFirestore.instance
                .collection('users')
                .where('phoneNumber', isEqualTo: phone)
                .limit(1)
                .get();

        if (userQuery.docs.isNotEmpty) {
          String userId = userQuery.docs.first.id;
          print('Found user with ID: $userId using phone: $phone');
          return userId;
        }
      }

      // If not found by phone, try by name (as a fallback)
      final customerName = widget.report['customerName'];
      if (customerName != null) {
        QuerySnapshot nameQuery =
            await FirebaseFirestore.instance
                .collection('users')
                .where('name', isEqualTo: customerName)
                .limit(5)
                .get();

        if (nameQuery.docs.isNotEmpty) {
          // If multiple users with same name, try to find the one with matching phone
          for (var doc in nameQuery.docs) {
            var userData = doc.data() as Map<String, dynamic>;
            if (userData['phoneNumber'] != null) {
              String userPhone = userData['phoneNumber'].toString();
              // Check if phone numbers are similar (partial match)
              if (userPhone.contains(
                    phoneNumber.replaceAll(RegExp(r'[^\d]'), ''),
                  ) ||
                  phoneNumber.contains(
                    userPhone.replaceAll(RegExp(r'[^\d]'), ''),
                  )) {
                print('Found user by name and phone match: ${doc.id}');
                return doc.id;
              }
            }
          }

          // Return the first user with matching name if no phone match
          print('Found user by name only: ${nameQuery.docs.first.id}');
          return nameQuery.docs.first.id;
        }
      }

      print('No user found with any phone variation');
      return null;
    } catch (e) {
      print('Error finding user by phone: $e');
      return null;
    }
  }

  Future<void> _banUser() async {
    // If we still don't have a user ID, try to find it again
    if (_userId == null) {
      final phoneNumber = widget.report['phoneNumber']?.toString();
      if (phoneNumber != null && phoneNumber.isNotEmpty) {
        _userId = await _findUserIdByPhone(phoneNumber);
      }
    }

    // If still no user ID found, show error
    if (_userId == null) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'Could not find user account to ban. Please ensure the user exists in the system.',
            ),
            backgroundColor: Colors.red,
          ),
        );
      }
      return;
    }

    final confirm = await showDialog<bool>(
      context: context,
      builder:
          (context) => AlertDialog(
            title: const Text('Confirm Ban'),
            content: const Text(
              'Are you sure you want to ban this user? This will:\n'
              '- Prevent them from logging in\n\n'
              'This action is irreversible.',
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(context).pop(false),
                child: const Text('Cancel'),
              ),
              TextButton(
                onPressed: () => Navigator.of(context).pop(true),
                style: TextButton.styleFrom(
                  foregroundColor: Colors.white,
                  backgroundColor: Colors.red,
                ),
                child: const Text('Ban User'),
              ),
            ],
          ),
    );

    if (confirm != true) return;

    setState(() {
      _isLoading = true;
    });

    try {
      final FirebaseFirestore firestore = FirebaseFirestore.instance;
      WriteBatch batch = firestore.batch();

      // 1. Mark user as banned in users collection
      batch.update(firestore.collection('users').doc(_userId), {
        'banned': true,
        'bannedAt': FieldValue.serverTimestamp(),
        'banReason': 'Banned by admin due to report',
        'reportId': widget.reportId,
      });

      // 2. Add to banned_users collection
      batch.set(firestore.collection('banned_users').doc(_userId), {
        'userId': _userId,
        'bannedAt': FieldValue.serverTimestamp(),
        'email': widget.report['customerEmail'] ?? 'Unknown',
        'username': widget.report['customerName'] ?? 'Unknown User',
        'phoneNumber': widget.report['phoneNumber'] ?? 'Unknown',
        'banReason': 'Banned by admin due to report',
        'reportId': widget.reportId,
      });

      // 3. Update report status
      batch.update(firestore.collection('reports').doc(widget.reportId), {
        'status': 'resolved',
        'resolvedAt': FieldValue.serverTimestamp(),
        'reviewed': true,
        'actionTaken': 'user_banned',
        'bannedUserId': _userId,
        'customerId':
            _userId, // Store the user ID in the report for future reference
      });

      // Commit batch operations
      await batch.commit();

      setState(() {
        _isResolved = true;
      });

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('User banned successfully'),
            backgroundColor: Colors.green,
          ),
        );
      }
    } catch (e) {
      print('Error banning user: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error banning user: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final timestamp = widget.report['reportedAt'] as Timestamp?;
    final dateString =
        timestamp != null
            ? DateFormat('MMMM d, yyyy - hh:mm a').format(timestamp.toDate())
            : 'Date unknown';

    return Scaffold(
      appBar: AppBar(
        backgroundColor: primaryRed,
        title: const Text(
          'Report Details',
          style: TextStyle(
            color: Colors.white,
            fontSize: 26,
            fontWeight: FontWeight.bold,
          ),
        ),
        centerTitle: true,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(20.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color:
                      _isResolved
                          ? Colors.green.shade50
                          : Colors.orange.shade50,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color:
                        _isResolved
                            ? Colors.green.shade300
                            : Colors.orange.shade300,
                  ),
                ),
                child: Row(
                  children: [
                    Icon(
                      _isResolved ? Icons.check_circle : Icons.error_outline,
                      color: _isResolved ? Colors.green : Colors.orange,
                      size: 36,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            _isResolved ? 'Report Resolved' : 'Report Pending',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              color:
                                  _isResolved
                                      ? Colors.green.shade800
                                      : Colors.orange.shade800,
                            ),
                          ),
                          Text(
                            _isResolved
                                ? 'This report has been reviewed and resolved'
                                : 'This report is waiting for review',
                            style: TextStyle(
                              color:
                                  _isResolved
                                      ? Colors.green.shade700
                                      : Colors.orange.shade700,
                            ),
                          ),
                          if (_userId == null && !_isResolved) ...[
                            const SizedBox(height: 8),
                            Text(
                              'User account not found - cannot ban',
                              style: TextStyle(
                                fontSize: 14,
                                color: Colors.red.shade700,
                                fontStyle: FontStyle.italic,
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 24),

              const Text(
                'Report Information',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: Color(0xffDB3333),
                ),
              ),
              const SizedBox(height: 16),

              _buildInfoRow(
                'Reported User',
                widget.report['customerName'] ?? 'Unknown',
              ),
              _buildInfoRow(
                'Reported By',
                widget.report['reportedBy'] ?? 'Admin',
              ),
              _buildInfoRow('Date Reported', dateString),
              _buildInfoRow('Report ID', widget.reportId),
              if (_userId != null) _buildInfoRow('User ID', _userId!),

              const SizedBox(height: 24),

              Card(
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Reservation Details',
                        style: TextStyle(
                          color: primaryRed,
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 10),
                      _buildInfoRow('Date', widget.report['date'] ?? 'Unknown'),
                      _buildInfoRow('Time', widget.report['time'] ?? 'Unknown'),
                      _buildInfoRow(
                        'Salle',
                        widget.report['salleName'] ?? 'Unknown',
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 24),

              const Text(
                "User Information",
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: Color(0xffDB3333),
                ),
              ),
              const SizedBox(height: 16),

              Card(
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildInfoRow(
                        'Name',
                        widget.report['customerName'] ?? 'Unknown',
                      ),
                      _buildInfoRow(
                        'Phone',
                        '0${widget.report['phoneNumber'] ?? 'No phone'}',
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 24),

              const Text(
                'Actions',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: Color(0xffDB3333),
                ),
              ),
              const SizedBox(height: 16),

              if (!_isResolved) ...[
                ElevatedButton(
                  onPressed: _isLoading ? null : _resolveReport,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.green,
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                    minimumSize: const Size(double.infinity, 0),
                  ),
                  child:
                      _isLoading
                          ? const SizedBox(
                            height: 20,
                            width: 20,
                            child: CircularProgressIndicator(
                              color: Colors.white,
                              strokeWidth: 2,
                            ),
                          )
                          : const Text(
                            'Mark as Resolved',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                ),
                const SizedBox(height: 12),
              ],

              const SizedBox(height: 12),

              ElevatedButton(
                onPressed: (_isLoading || _userId == null) ? null : _banUser,
                style: ElevatedButton.styleFrom(
                  backgroundColor: _userId == null ? Colors.grey : Colors.red,
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                    side: BorderSide(color: Colors.red.shade700),
                  ),
                  minimumSize: const Size(double.infinity, 0),
                ),
                child:
                    _isLoading
                        ? const SizedBox(
                          height: 20,
                          width: 20,
                          child: CircularProgressIndicator(
                            color: Colors.white,
                            strokeWidth: 2,
                          ),
                        )
                        : Text(
                          _userId == null
                              ? 'Cannot Ban (User Not Found)'
                              : 'Ban User Account',
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildInfoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 120,
            child: Text(
              label,
              style: TextStyle(
                fontWeight: FontWeight.bold,
                color: Colors.grey.shade700,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(fontWeight: FontWeight.w500),
            ),
          ),
        ],
      ),
    );
  }
}
