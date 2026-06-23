import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:foottime/ecommerce/detailsecom.dart';

class Homeecom extends StatefulWidget {
  const Homeecom({super.key});

  @override
  State<Homeecom> createState() => _HomeecomState();
}

class _HomeecomState extends State<Homeecom> {
  List categories = [
    {'iconname': Icons.computer, 'title': 'computer'},

    {'iconname': Icons.phone, 'title': 'phone'},

    {'iconname': Icons.computer, 'title': 'computer'},

    {'iconname': Icons.phone, 'title': 'phone'},

    {'iconname': Icons.computer, 'title': 'computer'},
  ];

  List cards = [
    {'image': 'assets/images/logo.jpg', 'title': 'messi', 'subtitle': 'goat'},
    {
      'image': 'assets/images/logo.jpg',
      'title': 'ronaldo',
      'subtitle': 'super',
    },
    {'image': 'assets/images/logo.jpg', 'title': 'neymar', 'subtitle': 'magic'},
    {'image': 'assets/images/logo.jpg', 'title': 'lamine', 'subtitle': 'baby'},
    {'image': 'assets/images/logo.jpg', 'title': 'rachford', 'subtitle': 'b'},
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      bottomNavigationBar: BottomNavigationBar(
        backgroundColor: Colors.grey[100],
        iconSize: 40,
        items: [
          BottomNavigationBarItem(icon: Icon(Icons.home), label: '*'),
          BottomNavigationBarItem(icon: Icon(Icons.shop), label: '*'),
          BottomNavigationBarItem(icon: Icon(Icons.person), label: '*'),
        ],
      ),
      body: Container(
        padding: EdgeInsets.all(20),
        child: ListView(
          children: [
            Row(
              children: [
                Expanded(
                  child: TextFormField(
                    decoration: InputDecoration(
                      fillColor: Colors.grey[200],
                      filled: true,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(15),
                      ),
                      prefixIcon: Icon(Icons.search),
                      hintText: "search",
                    ),
                  ),
                ),
                SizedBox(width: 10),

                IconButton(onPressed: () {}, icon: Icon(Icons.menu)),
              ],
            ),
            SizedBox(height: 15),
            Text(
              "Categories",
              style: TextStyle(fontSize: 25, fontWeight: FontWeight.bold),
            ),
            SizedBox(height: 20),
            Container(
              height: 80,
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                itemCount: categories.length,

                itemBuilder:
                    (context, index) => SizedBox(
                      height: 10,
                      width: 85,
                      child: Column(
                        children: [
                          Container(
                            decoration: BoxDecoration(
                              color: Colors.grey[200],
                              borderRadius: BorderRadius.circular(100),
                            ),
                            child: Icon(
                              categories[index]['iconname'],
                              size: 40,
                            ),
                          ),
                          Text(categories[index]['title']),
                        ],
                      ),
                    ),
              ),
            ),

            Text(
              'best seling',
              style: TextStyle(fontSize: 25, fontWeight: FontWeight.bold),
            ),
            SizedBox(height: 10),
            GridView.builder(
              physics: NeverScrollableScrollPhysics(),
              shrinkWrap: true,
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                mainAxisExtent: 200,
              ),
              itemCount: cards.length,
              itemBuilder: (context, index) {
                return InkWell(
                  onTap: () {
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (context) => Detailsecom(data: cards[index]),
                      ),
                    );
                  },
                  child: Card(
                    child: Column(
                      children: [
                        Container(
                          width: 200,
                          color: Colors.grey[200],
                          child: Image.asset(
                            cards[index]['image'],
                            height: 120,
                            fit: BoxFit.fill,
                          ),
                        ),
                        Text(cards[index]['title']),
                        Text(cards[index]['subtitle']),
                      ],
                    ),
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}
