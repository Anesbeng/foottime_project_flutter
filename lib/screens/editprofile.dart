// ignore_for_file: must_be_immutable

import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class Editprofile extends StatefulWidget {
  String name;
  String email;
  String id;
  String cardid;
  int numphone;

  Editprofile({
    required this.numphone,
    required this.cardid,
    required this.email,
    required this.name,
    required this.id,
    super.key,
  });

  @override
  State<Editprofile> createState() => _EditprofileState();
}

class _EditprofileState extends State<Editprofile> {
  final _formKey = GlobalKey<FormState>(); // 👈 Added form key
  final namecont = TextEditingController();
  final emailcont = TextEditingController();
  final numbercont = TextEditingController();

  @override
  void initState() {
    super.initState();
    namecont.text = widget.name; // pre-fill text
    emailcont.text = widget.email;
    numbercont.text = widget.numphone.toString();
  }

  Future<void> updateProfile() async {
    if (!_formKey.currentState!.validate()) {
      // 👈 Validate before updating
      return;
    }

    try {
      await FirebaseFirestore.instance
          .collection('users')
          .doc(widget.id)
          .update({
            'name': namecont.text,
            'email': emailcont.text,
            'phone': int.tryParse(numbercont.text),
          });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Row(
            children: [
              Icon(Icons.check_circle, color: Colors.white),
              SizedBox(width: 8),
              Text('Profile updated successfully'),
            ],
          ),
          backgroundColor: Colors.green,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      );

      Navigator.pop(context); // go back after saving
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error updating profile: $e'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          onPressed: () {
            Navigator.pop(context);
          },
          icon: Icon(Icons.arrow_back, size: 28),
        ),
      ),
      body: Padding(
        padding: EdgeInsets.all(10),
        child: Form(
          // 👈 Wrap everything inside a Form
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Text(
                  'Edit Profile',
                  style: TextStyle(
                    color: Colors.black,
                    fontSize: 30,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              SizedBox(height: 40),
              Text(
                " Name",
                style: TextStyle(
                  color: Colors.black,
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
              SizedBox(height: 5),

              TextFormField(
                controller: namecont,
                decoration: InputDecoration(
                  hintText: 'Enter name',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
              ),
              SizedBox(height: 10),
              Text(
                " Email",
                style: TextStyle(
                  color: Colors.black,
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
              SizedBox(height: 5),

              TextFormField(
                controller: emailcont,
                decoration: InputDecoration(
                  hintText: 'Enter email',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Veuillez entrer votre email';
                  }
                  if (!RegExp(
                    r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$',
                  ).hasMatch(value)) {
                    return 'Veuillez entrer un email valide';
                  }
                  return null;
                },
              ),
              SizedBox(height: 10),
              Text(
                " Number",
                style: TextStyle(
                  color: Colors.black,
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
              SizedBox(height: 5),

              TextFormField(
                controller: numbercont,
                keyboardType: TextInputType.number,
                decoration: InputDecoration(
                  hintText: 'Enter number',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Veuillez entrer votre numéro de telephone';
                  }
                  if (!(value.startsWith('5') ||
                      value.startsWith('6') ||
                      value.startsWith('7'))) {
                    return 'Le numéro doit commencer par "5", "6" ou "7"';
                  }

                  if (value.length != 9) {
                    return 'Le numéro doit contenir exactement 9 caractères';
                  }
                  return null;
                },
              ),
              SizedBox(height: 10),
              Text(
                " Card id",
                style: TextStyle(
                  color: Colors.black,
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
              SizedBox(height: 5),

              TextFormField(
                readOnly: true, // 👈 makes it non-editable
                initialValue: widget.cardid, // 👈 display your card ID
                decoration: InputDecoration(
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
              ),

              SizedBox(height: 40),
              Align(
                alignment: Alignment.center,
                child: TextButton(
                  onPressed: updateProfile,
                  style: ButtonStyle(
                    fixedSize: MaterialStateProperty.all(Size(150, 30)),
                    backgroundColor: MaterialStateProperty.all(
                      Color(0xFF2ABC56),
                    ),
                    foregroundColor: MaterialStateProperty.all(Colors.white),
                  ),
                  child: Text('save', style: TextStyle(fontSize: 20)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
