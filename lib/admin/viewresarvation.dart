import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class ViewReservation extends StatefulWidget {
  final String salleId;
  final String salleName;

  const ViewReservation({
    Key? key,
    required this.salleId,
    required this.salleName,
  }) : super(key: key);

  @override
  _ViewReservationState createState() => _ViewReservationState();
}

class _ViewReservationState extends State<ViewReservation> {
  DateTime selectedDate = DateTime.now();
  DateTime currentMonth = DateTime.now();
  bool isLoading = true;
  List<Map<String, dynamic>> reservations = [];

  final List<String> weekDays = ['M', 'T', 'W', 'T', 'F', 'S', 'S'];
  final List<String> monthNames = [
    'january',
    'february',
    'march',
    'april',
    'may',
    'june',
    'july',
    'august',
    'september',
    'october',
    'november',
    'december',
  ];

  @override
  void initState() {
    super.initState();
    _loadReservations();
  }

  Future<void> _loadReservations() async {
    setState(() {
      isLoading = true;
    });

    try {
      QuerySnapshot snapshot =
          await FirebaseFirestore.instance
              .collection('reservations')
              .where('salleId', isEqualTo: widget.salleId)
              .get();

      var docs = snapshot.docs;
      docs.sort((a, b) {
        var aTime = a['timestamp'] as Timestamp?;
        var bTime = b['timestamp'] as Timestamp?;
        if (aTime == null || bTime == null) return 0;
        return bTime.compareTo(aTime);
      });

      setState(() {
        reservations =
            docs.map((doc) {
              Map<String, dynamic> data = doc.data() as Map<String, dynamic>;
              data['id'] = doc.id;
              return data;
            }).toList();

        print('Loaded ${reservations.length} reservations');
      });
    } catch (e) {
      print("Error loading reservations: $e");
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text("Error loading reservations: $e")));
    } finally {
      setState(() {
        isLoading = false;
      });
    }
  }

  List<Map<String, dynamic>> getReservationsForDate(DateTime date) {
    String dateKey =
        '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';

    print('Looking for date: $dateKey');

    List<Map<String, dynamic>> results =
        reservations
            .where((reservation) => reservation['date'] == dateKey)
            .toList();

    print('Found ${results.length} reservations for $dateKey');

    return results;
  }

  Future<void> _deleteReservation(String reservationId) async {
    try {
      await FirebaseFirestore.instance
          .collection('reservations')
          .doc(reservationId)
          .delete();

      await _loadReservations();

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text("Reservation deleted successfully"),
          backgroundColor: Colors.green,
        ),
      );
    } catch (e) {
      print("Error deleting reservation: $e");
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text("Error deleting reservation: $e"),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  Future<void> _createReport(Map<String, dynamic> reservation) async {
    try {
      // Try to find user ID by phone number first
      String? customerId;
      final phoneNumber = reservation['phoneNumber']?.toString();
      if (phoneNumber != null && phoneNumber.isNotEmpty) {
        // Use the same phone lookup logic as in ViewReportDetails
        String digitsOnly = phoneNumber.replaceAll(RegExp(r'[^\d]'), '');
        List<String> phoneVariations = [digitsOnly];

        if (digitsOnly.startsWith('0')) {
          phoneVariations.add(digitsOnly.substring(1));
        } else {
          phoneVariations.add('0$digitsOnly');
        }

        for (String phone in phoneVariations) {
          QuerySnapshot userQuery =
              await FirebaseFirestore.instance
                  .collection('users')
                  .where('phoneNumber', isEqualTo: phone)
                  .limit(1)
                  .get();

          if (userQuery.docs.isNotEmpty) {
            customerId = userQuery.docs.first.id;
            break;
          }
        }
      }

      await FirebaseFirestore.instance.collection('reports').add({
        'reservationId': reservation['id'],
        'customerName': reservation['customerName'],
        'phoneNumber': reservation['phoneNumber'],
        'customerId': customerId, // Include the found user ID
        'date': reservation['date'],
        'time': reservation['time'],
        'salleName': widget.salleName,
        'reportedAt': FieldValue.serverTimestamp(),
        'status': 'pending',
        'reportedBy': 'Admin',
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Report created successfully"),
          backgroundColor: Colors.orange,
        ),
      );
    } catch (e) {
      print("Error creating report: $e");
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text("Error creating report: $e"),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  bool hasReservations(DateTime date) {
    return getReservationsForDate(date).isNotEmpty;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.arrow_back, color: Colors.black),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          'view reservations',
          style: TextStyle(
            color: Colors.black,
            fontSize: 20,
            fontWeight: FontWeight.w600,
          ),
        ),
        centerTitle: false,
        actions: [
          IconButton(
            icon: Icon(Icons.refresh, color: Colors.black),
            onPressed: _loadReservations,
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
                onRefresh: _loadReservations,
                child: SingleChildScrollView(
                  padding: EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        width: double.infinity,
                        padding: EdgeInsets.all(15),
                        decoration: BoxDecoration(
                          color: Color(0xFF4CAF50).withOpacity(0.1),
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(
                            color: Color(0xFF4CAF50).withOpacity(0.3),
                          ),
                        ),
                        child: Text(
                          widget.salleName,
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF4CAF50),
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ),
                      SizedBox(height: 20),
                      _buildMonthHeader(),
                      SizedBox(height: 20),
                      _buildCalendar(),
                      SizedBox(height: 20),
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              'Reservations for ${_getSelectedDateString()}',
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          SizedBox(width: 10),
                          Container(
                            padding: EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 6,
                            ),
                            decoration: BoxDecoration(
                              color: Color(0xFF4CAF50),
                              borderRadius: BorderRadius.circular(15),
                            ),
                            child: Text(
                              '${getReservationsForDate(selectedDate).length}',
                              style: TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ],
                      ),
                      SizedBox(height: 10),
                      _buildReservationsList(),
                    ],
                  ),
                ),
              ),
    );
  }

  Widget _buildMonthHeader() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        IconButton(
          icon: Icon(Icons.chevron_left, size: 30),
          onPressed: () {
            setState(() {
              currentMonth = DateTime(
                currentMonth.year,
                currentMonth.month - 1,
              );
            });
          },
        ),
        Expanded(
          child: Text(
            '${monthNames[currentMonth.month - 1]} ${currentMonth.year}',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w500,
              color: Colors.black87,
            ),
            textAlign: TextAlign.center,
          ),
        ),
        IconButton(
          icon: Icon(Icons.chevron_right, size: 30),
          onPressed: () {
            setState(() {
              currentMonth = DateTime(
                currentMonth.year,
                currentMonth.month + 1,
              );
            });
          },
        ),
      ],
    );
  }

  Widget _buildCalendar() {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 5),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children:
                weekDays
                    .map(
                      (day) => Container(
                        width: 32,
                        height: 32,
                        alignment: Alignment.center,
                        child: Text(
                          day,
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w500,
                            color: Colors.black54,
                          ),
                        ),
                      ),
                    )
                    .toList(),
          ),
          SizedBox(height: 10),
          _buildCalendarGrid(),
        ],
      ),
    );
  }

  Widget _buildCalendarGrid() {
    DateTime firstDayOfMonth = DateTime(
      currentMonth.year,
      currentMonth.month,
      1,
    );
    int firstWeekday = firstDayOfMonth.weekday;

    int daysFromPrevMonth = firstWeekday - 1;

    DateTime lastDayOfMonth = DateTime(
      currentMonth.year,
      currentMonth.month + 1,
      0,
    );
    int daysInMonth = lastDayOfMonth.day;

    DateTime prevMonth = DateTime(currentMonth.year, currentMonth.month - 1);
    DateTime lastDayOfPrevMonth = DateTime(
      prevMonth.year,
      prevMonth.month + 1,
      0,
    );
    int daysInPrevMonth = lastDayOfPrevMonth.day;

    int totalCells = 42;

    List<Widget> dayWidgets = [];

    for (int i = 0; i < daysFromPrevMonth; i++) {
      int day = daysInPrevMonth - daysFromPrevMonth + i + 1;
      DateTime date = DateTime(prevMonth.year, prevMonth.month, day);
      dayWidgets.add(_buildCalendarDay(date, isCurrentMonth: false));
    }

    for (int day = 1; day <= daysInMonth; day++) {
      DateTime date = DateTime(currentMonth.year, currentMonth.month, day);
      dayWidgets.add(_buildCalendarDay(date, isCurrentMonth: true));
    }

    int remainingDays = totalCells - dayWidgets.length;
    DateTime nextMonth = DateTime(currentMonth.year, currentMonth.month + 1);
    for (int day = 1; day <= remainingDays; day++) {
      DateTime date = DateTime(nextMonth.year, nextMonth.month, day);
      dayWidgets.add(_buildCalendarDay(date, isCurrentMonth: false));
    }

    List<Widget> rows = [];
    for (int i = 0; i < 6; i++) {
      int start = i * 7;
      int end = (i + 1) * 7;
      if (end > dayWidgets.length) end = dayWidgets.length;

      List<Widget> rowChildren = dayWidgets.sublist(start, end);
      rows.add(
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: rowChildren,
        ),
      );

      if (i < 5) {
        rows.add(SizedBox(height: 5));
      }
    }

    return Column(children: rows);
  }

  Widget _buildCalendarDay(DateTime date, {required bool isCurrentMonth}) {
    bool isSelected =
        date.year == selectedDate.year &&
        date.month == selectedDate.month &&
        date.day == selectedDate.day;
    bool isToday =
        date.year == DateTime.now().year &&
        date.month == DateTime.now().month &&
        date.day == DateTime.now().day;
    bool hasReservationsForDate = hasReservations(date);

    return GestureDetector(
      onTap: () {
        setState(() {
          selectedDate = date;
          if (!isCurrentMonth) {
            currentMonth = DateTime(date.year, date.month);
          }
        });
      },
      child: Container(
        width: 32,
        height: 32,
        margin: EdgeInsets.symmetric(vertical: 2),
        decoration: BoxDecoration(
          color: isSelected ? Color(0xFF4CAF50) : Colors.transparent,
          borderRadius: BorderRadius.circular(16),
          border:
              isToday && !isSelected
                  ? Border.all(color: Color(0xFF4CAF50), width: 1)
                  : null,
        ),
        alignment: Alignment.center,
        child: Stack(
          alignment: Alignment.center,
          children: [
            Text(
              date.day.toString(),
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w500,
                color:
                    isSelected
                        ? Colors.white
                        : isCurrentMonth
                        ? (isToday ? Color(0xFF4CAF50) : Colors.black87)
                        : Colors.grey[400],
              ),
            ),
            if (hasReservationsForDate && !isSelected && isCurrentMonth)
              Positioned(
                bottom: 1,
                child: Container(
                  width: 4,
                  height: 4,
                  decoration: BoxDecoration(
                    color: Colors.orange,
                    shape: BoxShape.circle,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildReservationsList() {
    List<Map<String, dynamic>> dayReservations = getReservationsForDate(
      selectedDate,
    );

    if (dayReservations.isEmpty) {
      return Container(
        height: 150,
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.event_busy, size: 50, color: Colors.grey[400]),
              SizedBox(height: 10),
              Text(
                'No reservations for this date',
                style: TextStyle(fontSize: 14, color: Colors.grey[600]),
              ),
            ],
          ),
        ),
      );
    }

    dayReservations.sort((a, b) {
      return _parseTime(a['time']).compareTo(_parseTime(b['time']));
    });

    return Container(
      height: 300,
      child: ListView.builder(
        itemCount: dayReservations.length,
        itemBuilder: (context, index) {
          Map<String, dynamic> reservation = dayReservations[index];
          return Padding(
            padding: const EdgeInsets.symmetric(vertical: 6.0),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Container(
                  width: 50,
                  child: Text(
                    reservation['time'],
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.grey[100],
                      borderRadius: BorderRadius.circular(10),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.05),
                          blurRadius: 6,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    reservation['customerName'] ?? 'Unknown',
                                    style: const TextStyle(
                                      fontSize: 14,
                                      fontWeight: FontWeight.bold,
                                    ),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                  SizedBox(height: 2),
                                  Text(
                                    '0${reservation['phoneNumber'] ?? 'No phone'}',
                                    style: const TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w500,
                                      color: Colors.black54,
                                    ),
                                  ),
                                  if (reservation['timestamp'] != null) ...[
                                    SizedBox(height: 2),
                                    Text(
                                      'Booked: ${_formatTimestamp(reservation['timestamp'])}',
                                      style: TextStyle(
                                        fontSize: 10,
                                        color: Colors.grey[600],
                                      ),
                                    ),
                                  ],
                                ],
                              ),
                            ),
                            PopupMenuButton<String>(
                              icon: const Icon(Icons.more_vert, size: 18),
                              onSelected: (value) {
                                if (value == 'delete') {
                                  _showDeleteConfirmation(
                                    reservation['id'],
                                    reservation['customerName'] ?? 'Unknown',
                                  );
                                } else if (value == 'details') {
                                  _showReservationDetails(reservation);
                                } else if (value == 'report') {
                                  _showReportDialog(reservation);
                                }
                              },
                              itemBuilder:
                                  (context) => [
                                    const PopupMenuItem(
                                      value: 'details',
                                      child: Row(
                                        children: [
                                          Icon(
                                            Icons.info,
                                            size: 16,
                                            color: Colors.blue,
                                          ),
                                          SizedBox(width: 6),
                                          Text("View Details"),
                                        ],
                                      ),
                                    ),
                                    const PopupMenuItem(
                                      value: 'report',
                                      child: Row(
                                        children: [
                                          Icon(
                                            Icons.report,
                                            size: 16,
                                            color: Colors.orange,
                                          ),
                                          SizedBox(width: 6),
                                          Text("Report"),
                                        ],
                                      ),
                                    ),
                                    const PopupMenuItem(
                                      value: 'delete',
                                      child: Row(
                                        children: [
                                          Icon(
                                            Icons.delete,
                                            size: 16,
                                            color: Colors.red,
                                          ),
                                          SizedBox(width: 6),
                                          Text(
                                            "Delete",
                                            style: TextStyle(color: Colors.red),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  void _showReportDialog(Map<String, dynamic> reservation) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text('Create Report'),
          content: Text(
            'Are you sure you want to create a report for ${reservation['customerName']}?\n\n'
            'This will flag this reservation for review.',
          ),
          actions: [
            TextButton(
              child: Text('Cancel'),
              onPressed: () => Navigator.of(context).pop(),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: Colors.orange),
              child: Text(
                'Create Report',
                style: TextStyle(color: Colors.white),
              ),
              onPressed: () {
                Navigator.of(context).pop();
                _createReport(reservation);
              },
            ),
          ],
        );
      },
    );
  }

  String _getSelectedDateString() {
    String dayName =
        [
          'Monday',
          'Tuesday',
          'Wednesday',
          'Thursday',
          'Friday',
          'Saturday',
          'Sunday',
        ][selectedDate.weekday - 1];
    return '$dayName, ${monthNames[selectedDate.month - 1]} ${selectedDate.day}';
  }

  String _formatTimestamp(dynamic timestamp) {
    if (timestamp == null) return 'Unknown';

    try {
      if (timestamp is Timestamp) {
        DateTime date = timestamp.toDate();
        return '${date.day}/${date.month}/${date.year} ${date.hour}:${date.minute.toString().padLeft(2, '0')}';
      }
    } catch (e) {
      print("Error formatting timestamp: $e");
    }
    return 'Unknown';
  }

  int _parseTime(String timeStr) {
    try {
      String cleanTime = timeStr.replaceAll(RegExp(r'[^\d:]'), '');
      List<String> parts = cleanTime.split(':');
      int hour = int.parse(parts[0]);
      int minute = parts.length > 1 ? int.parse(parts[1]) : 0;

      if (timeStr.toLowerCase().contains('pm') && hour != 12) {
        hour += 12;
      } else if (timeStr.toLowerCase().contains('am') && hour == 12) {
        hour = 0;
      }

      return hour * 60 + minute;
    } catch (e) {
      return 0;
    }
  }

  void _showDeleteConfirmation(String reservationId, String customerName) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text('Delete Reservation'),
          content: Text(
            'Are you sure you want to delete the reservation for $customerName?',
          ),
          actions: [
            TextButton(
              child: Text('Cancel'),
              onPressed: () => Navigator.of(context).pop(),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
              child: Text('Delete', style: TextStyle(color: Colors.white)),
              onPressed: () {
                Navigator.of(context).pop();
                _deleteReservation(reservationId);
              },
            ),
          ],
        );
      },
    );
  }

  void _showReservationDetails(Map<String, dynamic> reservation) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text('Reservation Details'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildDetailRow(
                  'Customer:',
                  reservation['customerName'] ?? 'Unknown',
                ),
                _buildDetailRow(
                  'Phone:',
                  '0${reservation['phoneNumber'] ?? 'No phone'}',
                ),
                _buildDetailRow('Date:', reservation['date'] ?? 'Unknown'),
                _buildDetailRow('Time:', reservation['time'] ?? 'Unknown'),
                _buildDetailRow('Status:', reservation['status'] ?? 'Unknown'),
                if (reservation['timestamp'] != null)
                  _buildDetailRow(
                    'Booked:',
                    _formatTimestamp(reservation['timestamp']),
                  ),
              ],
            ),
          ),
          actions: [
            TextButton(
              child: Text('Close'),
              onPressed: () => Navigator.of(context).pop(),
            ),
          ],
        );
      },
    );
  }

  Widget _buildDetailRow(String label, String value) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 70,
            child: Text(label, style: TextStyle(fontWeight: FontWeight.bold)),
          ),
          Expanded(child: Text(value)),
        ],
      ),
    );
  }
}
