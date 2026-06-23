import 'package:flutter/material.dart';

class Detailsecom extends StatefulWidget {
  final data;
  const Detailsecom({super.key, this.data});

  @override
  State<Detailsecom> createState() => _DetailsecomState();
}

class _DetailsecomState extends State<Detailsecom> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      endDrawer: Drawer(),
      appBar: AppBar(
        title: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [Text('details')],
        ),

        leading: IconButton(
          onPressed: () {
            Navigator.pop(context);
          },
          icon: Icon(Icons.arrow_back),
        ),
      ),
      body: ListView(
        children: [
          Card(
            child: Image.asset(
              widget.data['image'],
              height: 300,
              width: 300,
              fit: BoxFit.fill,
            ),
          ),

          Center(
            child: Text(
              widget.data['title'],
              style: TextStyle(fontSize: 45, fontWeight: FontWeight.bold),
            ),
          ),
          Center(
            child: Text(
              widget.data['subtitle'],
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
          ),
        ],
      ),
    );
  }
}
