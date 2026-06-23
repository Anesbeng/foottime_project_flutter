import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class DateTimeSelectionPage extends StatefulWidget {
  final String salleId;
  final String salleName;

  const DateTimeSelectionPage({
    Key? key,
    required this.salleId,
    required this.salleName,
  }) : super(key: key);

  @override
  _DateTimeSelectionPageState createState() => _DateTimeSelectionPageState();
}

class _DateTimeSelectionPageState extends State<DateTimeSelectionPage> {
  DateTime selectedDate = DateTime.now();
  DateTime currentMonth = DateTime.now();
  String? selectedTime;
  bool isLoading = false;
  List<Map<String, dynamic>> reservations = [];

  final List<String> weekDays = ['S', 'M', 'T', 'W', 'T', 'F', 'S'];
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
    _updateAvailableTimeSlots();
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

      setState(() {
        reservations =
            snapshot.docs.map((doc) {
              Map<String, dynamic> data = doc.data() as Map<String, dynamic>;
              data['id'] = doc.id;
              return data;
            }).toList();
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

  List<String> getAvailableTimesForDate(DateTime date) {
    if (date.weekday == 6) {
      return [
        '10:00 AM',
        '11:00 AM',
        '12:00 PM',
        '1:00 PM',
        '2:00 PM',
        '3:00 PM',
        '4:00 PM',
        '5:00 PM',
      ];
    } else if (date.weekday == 7) {
      return [
        '11:00 AM',
        '12:00 PM',
        '1:00 PM',
        '2:00 PM',
        '3:00 PM',
        '4:00 PM',
      ];
    }

    if (date.isBefore(DateTime.now().subtract(Duration(days: 1)))) {
      return [];
    }

    return ['6:00 PM', '7:00 PM', '8:00 PM', '9:00 PM', '10:00 PM'];
  }

  List<String> getReservedTimesForDate(DateTime date) {
    String dateKey =
        '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';
    return reservations
        .where((reservation) => reservation['date'] == dateKey)
        .map((reservation) => reservation['time'] as String)
        .toList();
  }

  bool isTimeSlotAvailable(String timeSlot) {
    List<String> reserved = getReservedTimesForDate(selectedDate);
    return !reserved.contains(timeSlot);
  }

  void _updateAvailableTimeSlots() {
    List<String> availableSlots = getAvailableTimesForDate(selectedDate);
    List<String> availableAndNotReserved =
        availableSlots.where((slot) => isTimeSlotAvailable(slot)).toList();

    if (selectedTime != null &&
        !availableAndNotReserved.contains(selectedTime)) {
      selectedTime = null;
    }

    if (selectedTime == null && availableAndNotReserved.isNotEmpty) {
      selectedTime = availableAndNotReserved.first;
    }
  }

  Future<Map<String, String?>> _getCurrentUserData() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) {
      throw Exception('User not logged in');
    }

    String? customerName = user.displayName;
    String? phoneNumber = user.phoneNumber;

    try {
      DocumentSnapshot userDoc =
          await FirebaseFirestore.instance
              .collection('users')
              .doc(user.uid)
              .get();

      if (userDoc.exists) {
        Map<String, dynamic> userData = userDoc.data() as Map<String, dynamic>;

        customerName =
            userData['name']?.toString() ??
            userData['displayName']?.toString() ??
            userData['fullName']?.toString() ??
            userData['username']?.toString() ??
            customerName;

        dynamic phoneValue = userData['phone'];
        if (phoneValue != null) {
          phoneNumber = phoneValue.toString();
        } else {
          phoneNumber =
              userData['phoneNumber']?.toString() ??
              userData['mobile']?.toString() ??
              userData['contactNumber']?.toString() ??
              phoneNumber;
        }
      }
    } catch (e) {
      print('Error fetching user profile: $e');
    }

    customerName ??= user.email?.split('@').first ?? 'Unknown User';

    return {'name': customerName, 'phone': phoneNumber ?? 'No phone provided'};
  }

  Future<void> _saveReservation() async {
    if (selectedTime == null) return;

    setState(() {
      isLoading = true;
    });

    try {
      Map<String, String?> userData = await _getCurrentUserData();
      final user = FirebaseAuth.instance.currentUser!;

      print(
        'Reservation user data - Name: ${userData['name']}, Phone: ${userData['phone']}',
      );
      print('User UID: ${user.uid}');

      String dateKey =
          '${selectedDate.year}-${selectedDate.month.toString().padLeft(2, '0')}-${selectedDate.day.toString().padLeft(2, '0')}';

      print('Saving reservation with phone: ${userData['phone']}');

      await FirebaseFirestore.instance.collection('reservations').add({
        'salleId': widget.salleId,
        'salleName': widget.salleName,
        'date': dateKey,
        'time': selectedTime,
        'customerName': userData['name'],
        'phoneNumber': userData['phone'],
        'customerUserId': user.uid,
        'customerEmail': user.email,
        'timestamp': FieldValue.serverTimestamp(),
        'status': 'confirmed',
      });

      await _loadReservations();
      selectedTime = null;
      _updateAvailableTimeSlots();

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text("Reservation confirmed successfully!"),
          backgroundColor: Color(0xFF4CAF50),
        ),
      );
    } catch (e) {
      print("Error saving reservation: $e");
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text("Error saving reservation: $e"),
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
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.arrow_back, color: Colors.black),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          'select date & time',
          style: TextStyle(
            color: Colors.black,
            fontSize: 20,
            fontWeight: FontWeight.w600,
          ),
        ),
        centerTitle: false,
        actions: [
          if (isLoading)
            Center(
              child: Padding(
                padding: EdgeInsets.all(16.0),
                child: SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    valueColor: AlwaysStoppedAnimation<Color>(
                      Color(0xFF4CAF50),
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
      body: Padding(
        padding: EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildMonthHeader(),
            SizedBox(height: 20),
            Expanded(flex: 3, child: _buildCalendar()),
            SizedBox(height: 20),
            _buildSelectedDateInfo(),
            SizedBox(height: 15),
            _buildAvailableTimeSection(),
            SizedBox(height: 30),
            _buildReserveButton(),
            SizedBox(height: 20),
          ],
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
        Text(
          '${monthNames[currentMonth.month - 1]} ${currentMonth.year}',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w500,
            color: Colors.black87,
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

  Widget _buildSelectedDateInfo() {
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
    String formattedDate =
        '${monthNames[selectedDate.month - 1]} ${selectedDate.day}, ${selectedDate.year}';

    return Container(
      padding: EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: Colors.grey[50],
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: Colors.grey[200]!),
      ),
      child: Row(
        children: [
          Icon(Icons.calendar_today, color: Color(0xFF4CAF50), size: 20),
          SizedBox(width: 10),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                dayName,
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                  color: Colors.black87,
                ),
              ),
              Text(
                formattedDate,
                style: TextStyle(fontSize: 12, color: Colors.grey[600]),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildAvailableTimeSection() {
    List<String> availableSlots = getAvailableTimesForDate(selectedDate);
    List<String> availableAndNotReserved =
        availableSlots.where((slot) => isTimeSlotAvailable(slot)).toList();

    if (availableSlots.isEmpty) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Available Time',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: Colors.black87,
            ),
          ),
          SizedBox(height: 15),
          Container(
            padding: EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Colors.grey[50],
              borderRadius: BorderRadius.circular(10),
            ),
            child: Center(
              child: Text(
                'No available time slots for this date',
                style: TextStyle(color: Colors.grey[600], fontSize: 14),
              ),
            ),
          ),
        ],
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Text(
              'Available Time',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: Colors.black87,
              ),
            ),
            SizedBox(width: 10),
            Container(
              padding: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: Color(0xFF4CAF50),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                '${availableAndNotReserved.length}',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
          ],
        ),
        SizedBox(height: 15),
        _buildTimeSlots(),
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
                        width: 36,
                        height: 36,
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
          SizedBox(height: 8),
          Expanded(child: _buildCalendarGrid()),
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

    DateTime lastDayOfMonth = DateTime(
      currentMonth.year,
      currentMonth.month + 1,
      0,
    );
    int daysInMonth = lastDayOfMonth.day;

    int daysFromPrevMonth = firstWeekday - 1;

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
        rows.add(SizedBox(height: 8));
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
    bool isPast = date.isBefore(DateTime.now().subtract(Duration(days: 1)));
    bool hasAvailableSlots =
        getAvailableTimesForDate(date)
            .where((slot) => !getReservedTimesForDate(date).contains(slot))
            .isNotEmpty;

    return GestureDetector(
      onTap:
          isPast
              ? null
              : () {
                setState(() {
                  selectedDate = date;
                  if (!isCurrentMonth) {
                    currentMonth = DateTime(date.year, date.month);
                  }
                  _updateAvailableTimeSlots();
                });
              },
      child: Container(
        width: 36,
        height: 36,
        margin: EdgeInsets.symmetric(vertical: 2),
        decoration: BoxDecoration(
          color: isSelected ? Color(0xFF4CAF50) : Colors.transparent,
          borderRadius: BorderRadius.circular(18),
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
                    isPast
                        ? Colors.grey[300]
                        : isSelected
                        ? Colors.white
                        : isCurrentMonth
                        ? (isToday ? Color(0xFF4CAF50) : Colors.black87)
                        : Colors.grey[400],
              ),
            ),
            if (hasAvailableSlots && !isSelected && !isPast && isCurrentMonth)
              Positioned(
                bottom: 2,
                child: Container(
                  width: 4,
                  height: 4,
                  decoration: BoxDecoration(
                    color: Color(0xFF4CAF50),
                    shape: BoxShape.circle,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildTimeSlots() {
    List<String> availableSlots = getAvailableTimesForDate(selectedDate);
    List<String> reservedSlots = getReservedTimesForDate(selectedDate);

    return Container(
      height: 100,
      child: GridView.builder(
        scrollDirection: Axis.horizontal,
        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2,
          childAspectRatio: 0.8,
          crossAxisSpacing: 8,
          mainAxisSpacing: 8,
        ),
        itemCount: availableSlots.length,
        itemBuilder: (context, index) {
          String time = availableSlots[index];
          bool isSelected = time == selectedTime;
          bool isReserved = reservedSlots.contains(time);

          return GestureDetector(
            onTap:
                isReserved
                    ? null
                    : () {
                      setState(() {
                        selectedTime = time;
                      });
                    },
            child: Container(
              padding: EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color:
                    isReserved
                        ? Colors.grey[100]
                        : isSelected
                        ? Color(0xFF4CAF50)
                        : Colors.transparent,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color:
                      isReserved
                          ? Colors.grey[300]!
                          : isSelected
                          ? Color(0xFF4CAF50)
                          : Colors.grey[300]!,
                  width: 1,
                ),
              ),
              child: Center(
                child: Text(
                  time,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                    color:
                        isReserved
                            ? Colors.grey[400]
                            : isSelected
                            ? Colors.white
                            : Colors.black87,
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildReserveButton() {
    bool canReserve =
        selectedTime != null &&
        getAvailableTimesForDate(selectedDate).isNotEmpty &&
        isTimeSlotAvailable(selectedTime!);

    return Container(
      width: double.infinity,
      height: 50,
      child: ElevatedButton(
        onPressed:
            canReserve && !isLoading
                ? () {
                  _showReservationConfirmation();
                }
                : null,
        style: ElevatedButton.styleFrom(
          backgroundColor: canReserve ? Color(0xFF4CAF50) : Colors.grey[300],
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
          elevation: 0,
        ),
        child:
            isLoading
                ? SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                  ),
                )
                : Text(
                  canReserve ? 'Reserve' : 'Select Date & Time',
                  style: TextStyle(
                    color: canReserve ? Colors.white : Colors.grey[600],
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                ),
      ),
    );
  }

  void _showReservationConfirmation() async {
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
    String formattedDate =
        '${monthNames[selectedDate.month - 1]} ${selectedDate.day}, ${selectedDate.year}';

    Map<String, String?> userData = await _getCurrentUserData();

    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Row(
            children: [
              Icon(Icons.event_available, color: Color(0xFF4CAF50)),
              SizedBox(width: 10),
              Text('Confirm Reservation'),
            ],
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Please confirm your reservation details:'),
              SizedBox(height: 15),
              Container(
                padding: EdgeInsets.all(15),
                decoration: BoxDecoration(
                  color: Colors.grey[50],
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(Icons.person, size: 16, color: Colors.grey[600]),
                        SizedBox(width: 5),
                        Text('Name: ${userData['name']}'),
                      ],
                    ),
                    SizedBox(height: 5),
                    Row(
                      children: [
                        Icon(Icons.phone, size: 16, color: Colors.grey[600]),
                        SizedBox(width: 5),
                        Text('Phone: ${userData['phone']}'),
                      ],
                    ),
                    SizedBox(height: 5),
                    Row(
                      children: [
                        Icon(
                          Icons.calendar_today,
                          size: 16,
                          color: Colors.grey[600],
                        ),
                        SizedBox(width: 5),
                        Text('$dayName, $formattedDate'),
                      ],
                    ),
                    SizedBox(height: 5),
                    Row(
                      children: [
                        Icon(
                          Icons.access_time,
                          size: 16,
                          color: Colors.grey[600],
                        ),
                        SizedBox(width: 5),
                        Text('$selectedTime'),
                      ],
                    ),
                    SizedBox(height: 5),
                    Row(
                      children: [
                        Icon(Icons.place, size: 16, color: Colors.grey[600]),
                        SizedBox(width: 5),
                        Expanded(child: Text('${widget.salleName}')),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              child: Text('Cancel'),
              onPressed: () => Navigator.of(context).pop(),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: Color(0xFF4CAF50),
              ),
              child: Text(
                'Confirm Reservation',
                style: TextStyle(color: Colors.white),
              ),
              onPressed: () {
                Navigator.of(context).pop();
                _saveReservation();
              },
            ),
          ],
        );
      },
    );
  }
}
