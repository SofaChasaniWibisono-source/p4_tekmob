import 'package:flutter/material.dart';

void main() {
  runApp(MyApp());
}

class MyApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      home: HomePage(),
    );
  }
}

class HomePage extends StatefulWidget {
  @override
  _HomePageState createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  int selectedTab = 0;
  PageController _pageController = PageController();

  // 🔥 DATA STREAM
  List<Map<String, dynamic>> data = [
    {
      "title": "Assignment 1",
      "desc": "Kerjakan layout Flutter",
      "icon": Icons.assignment,
      "color": Colors.grey,
      "comments": 2,
      "opened": false,
    },
    {
      "title": "Quiz Review",
      "desc": "Pelajari Row & Column",
      "icon": Icons.quiz,
      "color": Colors.blue,
      "comments": 1,
      "opened": false,
    },
  ];

  // 🔥 DATA PEOPLE
  List<String> people = [
    "Wibi",
    "Andi",
    "Sinta",
    "Rina",
    "Dodi"
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[200],

      appBar: AppBar(
        title: Text("Praktikum 3"),
        backgroundColor: Colors.green,
      ),

      body: Column(
        children: [

          // 🔥 TAB (klik + animasi)
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              tabItem("Stream", 0),
              tabItem("Classwork", 1),
              tabItem("People", 2),
            ],
          ),

          // 🔥 PAGEVIEW (BISA DI SWIPE)
          Expanded(
            child: PageView(
              controller: _pageController,
              onPageChanged: (index) {
                setState(() {
                  selectedTab = index;
                });
              },
              children: [
                buildStream(),
                buildClasswork(),
                buildPeople(),
              ],
            ),
          )
        ],
      ),
    );
  }

  // 🔹 TAB ITEM
  Widget tabItem(String title, int index) {
    return GestureDetector(
      onTap: () {
        _pageController.animateToPage(
          index,
          duration: Duration(milliseconds: 300),
          curve: Curves.easeInOut,
        );
      },
      child: AnimatedContainer(
        duration: Duration(milliseconds: 300),
        padding: EdgeInsets.all(10),
        decoration: BoxDecoration(
          border: Border(
            bottom: BorderSide(
              color: selectedTab == index ? Colors.green : Colors.transparent,
              width: 3,
            ),
          ),
        ),
        child: Text(
          title,
          style: TextStyle(
            fontWeight: FontWeight.bold,
            color: selectedTab == index ? Colors.green : Colors.grey,
          ),
        ),
      ),
    );
  }

  // 🔥 STREAM PAGE
  Widget buildStream() {
    return ListView.builder(
      itemCount: data.length,
      itemBuilder: (context, index) {
        final item = data[index];

        return GestureDetector(
          onTap: () {
            setState(() {
              item["opened"] = true; // 🔥 badge hilang
            });

            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => DetailPage(item: item),
              ),
            );
          },

          child: Container(
            margin: EdgeInsets.all(10),

            child: Card(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(15),
              ),

              child: Padding(
                padding: EdgeInsets.all(12),

                // 🔥 ROW UTAMA (WAJIB PRAKTIKUM)
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [

                    // 🔥 AVATAR + BADGE
                    Stack(
                      children: [
                        CircleAvatar(
                          backgroundColor: item["color"],
                          child: Icon(item["icon"], color: Colors.white),
                        ),

                        if (!item["opened"] && item["comments"] > 0)
                          Positioned(
                            right: 0,
                            top: 0,
                            child: Container(
                              padding: EdgeInsets.all(4),
                              decoration: BoxDecoration(
                                color: Colors.red,
                                shape: BoxShape.circle,
                              ),
                              child: Text(
                                item["comments"].toString(),
                                style: TextStyle(
                                    color: Colors.white, fontSize: 10),
                              ),
                            ),
                          )
                      ],
                    ),

                    SizedBox(width: 10),

                    // 🔥 EXPANDED (WAJIB)
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [

                          Text(item["title"],
                              style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 16)),

                          SizedBox(height: 5),

                          Text(item["desc"]),

                          SizedBox(height: 10),

                          // 🔥 ROW + SPACER (WAJIB)
                          Row(
                            children: [
                              Text("Comments: ${item["comments"]}"),

                              Spacer(),

                              Icon(Icons.arrow_forward_ios, size: 16),
                            ],
                          )
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  // 🔥 CLASSWORK PAGE
  Widget buildClasswork() {
    return ListView(
      children: [
        ListTile(
          leading: Icon(Icons.assignment),
          title: Text("Tugas 1"),
          subtitle: Text("Deadline besok"),
        ),
        ListTile(
          leading: Icon(Icons.quiz),
          title: Text("Quiz Flutter"),
          subtitle: Text("Materi Row & Column"),
        ),
      ],
    );
  }

  // 🔥 PEOPLE PAGE (BISA KOMEN)
  Widget buildPeople() {
    return ListView.builder(
      itemCount: people.length,
      itemBuilder: (context, index) {
        return ListTile(
          leading: CircleAvatar(
            child: Text(people[index][0]),
          ),
          title: Text(people[index]),

          trailing: IconButton(
            icon: Icon(Icons.comment),

            onPressed: () {
              setState(() {
                data[0]["comments"]++; // 🔥 masuk ke stream
                data[0]["opened"] = false;
              });

              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text("${people[index]} memberi komentar"),
                ),
              );
            },
          ),
        );
      },
    );
  }
}

// 🔥 HALAMAN DETAIL
class DetailPage extends StatelessWidget {
  final Map item;

  DetailPage({required this.item});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(item["title"]),
        backgroundColor: item["color"],
      ),

      body: Padding(
        padding: EdgeInsets.all(16),

        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [

            Text(item["title"],
                style: TextStyle(
                    fontSize: 22, fontWeight: FontWeight.bold)),

            SizedBox(height: 10),

            Text(item["desc"]),

            SizedBox(height: 20),

            Text("Total Komentar: ${item["comments"]}"),

            SizedBox(height: 20),

            ElevatedButton(
              onPressed: () {},
              child: Text("View Task"),
            )
          ],
        ),
      ),
    );
  }
}