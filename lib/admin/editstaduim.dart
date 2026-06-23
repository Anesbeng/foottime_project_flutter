import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

// ignore: must_be_immutable
class Editstaduim extends StatefulWidget {
  String staduimname;
  int price;

  String location;
  int playernumber;
  String uid;

  Editstaduim({
    super.key,
    required this.uid,
    required this.staduimname,
    required this.price,
    required this.location,
    required this.playernumber,
  });

  @override
  State<Editstaduim> createState() => _EditstaduimState();
}

class _EditstaduimState extends State<Editstaduim> {
  final namecon = TextEditingController();
  final locationcon = TextEditingController();
  final playernumbercon = TextEditingController();
  final pricecon = TextEditingController();
  final _formKey = GlobalKey<FormState>();

  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  @override
  void initState() {
    super.initState();
    namecon.text = widget.staduimname;
    locationcon.text = widget.location;
    playernumbercon.text = widget.playernumber.toString();
    pricecon.text = widget.price.toString();
  }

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
      body: Form(
        key: _formKey,
        child: Column(
          children: [
            Center(
              child: Text(
                'Edit staduim',
                style: TextStyle(fontSize: 30, fontWeight: FontWeight.bold),
              ),
            ),
            SizedBox(height: 40),
            Align(
              alignment: Alignment.topLeft,
              child: Text(
                '   staduim name',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
              ),
            ),
            SizedBox(height: 10),
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 8.0),
              child: TextFormField(
                controller: namecon,
                decoration: InputDecoration(
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
              ),
            ),
            SizedBox(height: 20),
            Align(
              alignment: Alignment.topLeft,
              child: Text(
                '    location',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
              ),
            ),
            SizedBox(height: 10),
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 8.0),
              child: TextFormField(
                controller: locationcon,
                decoration: InputDecoration(
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
              ),
            ),
            SizedBox(height: 20),
            Align(
              alignment: Alignment.topLeft,
              child: Text(
                '    player number',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
              ),
            ),
            SizedBox(height: 10),
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 8.0),
              child: TextFormField(
                controller: playernumbercon,
                keyboardType: TextInputType.numberWithOptions(),
                decoration: InputDecoration(
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
              ),
            ),
            SizedBox(height: 20),
            Align(
              alignment: Alignment.topLeft,
              child: Text(
                '    price',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
              ),
            ),
            SizedBox(height: 10),
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 8.0),
              child: TextFormField(
                controller: pricecon,
                decoration: InputDecoration(
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
              ),
            ),

            SizedBox(height: 80),
            SizedBox(
              width: 180,
              child: MaterialButton(
                onPressed: update,
                minWidth: 180,
                height: 40,
                shape: RoundedRectangleBorder(
                  side: BorderSide(color: Colors.black),
                  borderRadius: BorderRadius.circular(10),
                ),
                color: Color(0xFF14AE5C),
                child: Text(
                  'apply edit',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  update() async {
    // Wrap your fields in a Form with _formKey first
    if (_formKey.currentState!.validate()) {
      try {
        await _firestore.collection('Staduims').doc(widget.uid).update({
          'name': namecon.text.trim(),
          'location': locationcon.text.trim(),
          'playernumber': int.tryParse(playernumbercon.text) ?? 0,
          'price': int.tryParse(pricecon.text) ?? 0,
        });

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Stadium updated successfully ✅")),
        );
        Navigator.pushNamedAndRemoveUntil(
          context,
          '/homeadmin',
          (Route<dynamic> route) =>
              false, // Supprime toutes les routes précédentes
        ); // go back after saving
      } catch (e) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text("Error: $e")));
      }
    }
  }
}

// ignore: must_be_immutable
class Editstaduim2 extends StatefulWidget {
  String staduimname;
  int price;

  int playernumber;
  String uid;

  Editstaduim2({
    super.key,
    required this.uid,
    required this.staduimname,
    required this.price,
    required this.playernumber,
  });

  @override
  State<Editstaduim2> createState() => _EditstaduimState2();
}

class _EditstaduimState2 extends State<Editstaduim2> {
  final namecon = TextEditingController();
  final playernumbercon = TextEditingController();
  final pricecon = TextEditingController();
  final _formKey = GlobalKey<FormState>();

  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  @override
  void initState() {
    super.initState();
    namecon.text = widget.staduimname;
    playernumbercon.text = widget.playernumber.toString();
    pricecon.text = widget.price.toString();
  }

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
      body: Form(
        key: _formKey,
        child: Column(
          children: [
            Center(
              child: Text(
                'Edit staduim',
                style: TextStyle(fontSize: 30, fontWeight: FontWeight.bold),
              ),
            ),
            SizedBox(height: 40),
            Align(
              alignment: Alignment.topLeft,
              child: Text(
                '   staduim name',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
              ),
            ),
            SizedBox(height: 10),
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 8.0),
              child: TextFormField(
                controller: namecon,
                decoration: InputDecoration(
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
              ),
            ),
            SizedBox(height: 20),

            Align(
              alignment: Alignment.topLeft,
              child: Text(
                '    player number',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
              ),
            ),
            SizedBox(height: 10),
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 8.0),
              child: TextFormField(
                controller: playernumbercon,
                keyboardType: TextInputType.numberWithOptions(),
                decoration: InputDecoration(
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
              ),
            ),
            SizedBox(height: 20),
            Align(
              alignment: Alignment.topLeft,
              child: Text(
                '    price',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
              ),
            ),
            SizedBox(height: 10),
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 8.0),
              child: TextFormField(
                controller: pricecon,
                decoration: InputDecoration(
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
              ),
            ),

            SizedBox(height: 80),
            SizedBox(
              width: 180,
              child: MaterialButton(
                onPressed: update,
                minWidth: 180,
                height: 40,
                shape: RoundedRectangleBorder(
                  side: BorderSide(color: Colors.black),
                  borderRadius: BorderRadius.circular(10),
                ),
                color: Color(0xFF14AE5C),
                child: Text(
                  'apply edit',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  update() async {
    // Wrap your fields in a Form with _formKey first
    if (_formKey.currentState!.validate()) {
      try {
        await _firestore.collection('stadiums').doc(widget.uid).update({
          'name': namecon.text.trim(),
          'playernumber': int.tryParse(playernumbercon.text) ?? 0,
          'price': int.tryParse(pricecon.text) ?? 0,
        });

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Stadium updated successfully ✅")),
        );
        Navigator.pop(context); // go back after saving
      } catch (e) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text("Error: $e")));
      }
    }
  }
}
