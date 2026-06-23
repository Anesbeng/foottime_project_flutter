import 'package:flutter/material.dart';
import 'package:foottime/admin/addsalle.dart';
import 'package:foottime/admin/addstaduim.dart';
import 'package:foottime/components/bottomnavig.dart';

class Adminadd extends StatelessWidget {
  const Adminadd({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      bottomNavigationBar: CustomBottomNavBar2(
        context: context,
        selectedIndex: 1,
      ),
      body: Column(
        children: [
          SizedBox(height: 150),
          Center(
            child: Text(
              'choose type',
              style: TextStyle(fontSize: 25, fontWeight: FontWeight.bold),
            ),
          ),
          SizedBox(height: 30),
          InkWell(
            onTap: () {
              Navigator.of(
                context,
              ).push(MaterialPageRoute(builder: (context) => Addstaduim()));
            },
            child: Container(
              decoration: BoxDecoration(
                color: Color(0xFF14AE5C),
                borderRadius: BorderRadius.circular(10),
              ),
              height: 150,
              width: 200,

              child: Center(
                child: Text(
                  'staduim',
                  style: TextStyle(
                    fontSize: 25,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
              ),
            ),
          ),
          SizedBox(height: 10),

          Center(
            child: Text(
              'or',
              style: TextStyle(fontSize: 25, fontWeight: FontWeight.bold),
            ),
          ),
          SizedBox(height: 30),
          InkWell(
            onTap: () {
              Navigator.of(
                context,
              ).push(MaterialPageRoute(builder: (context) => Addsalle()));
            },
            child: Container(
              decoration: BoxDecoration(
                color: Color(0xFF14AE5C),
                borderRadius: BorderRadius.circular(10),
              ),
              height: 150,
              width: 200,
              child: Center(
                child: Text(
                  'salle',

                  style: TextStyle(
                    fontSize: 25,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
