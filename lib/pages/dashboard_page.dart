import 'package:absen_amanah/pages/absensi_page.dart';
import 'package:absen_amanah/pages/home_page.dart';
import 'package:flutter/material.dart';

class DashboardPage extends StatelessWidget {
  const DashboardPage({super.key});

  @override
  Widget build(BuildContext context) {
    final List<Map<String, dynamic>> menuItems = [
      {
        "title": "Patroli",
        "icon": Icons.security,
        "color": Colors.blue,
        "menu": const HomePage(),
      },
      {
        "title": "Emergency Call",
        "icon": Icons.phone,
        "color": Colors.red,
        "menu": null,
      },
      {
        "title": "Emergency",
        "icon": Icons.warning,
        "color": Colors.orange,
        "menu": null,
      },
      {
        "title": "Profile",
        "icon": Icons.person,
        "color": Colors.green,
        "menu": AbsensiPage(),
      },
    ];

    return Scaffold(
      appBar: AppBar(
        title: const Text("Lainnya"),
        backgroundColor: Colors.grey,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: GridView.builder(
          itemCount: menuItems.length,
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2, // 2 kolom
            crossAxisSpacing: 16,
            mainAxisSpacing: 16,
            childAspectRatio: 1,
          ),
          itemBuilder: (context, index) {
            final item = menuItems[index];
            return Card(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
              ),
              elevation: 6,
              shadowColor: item["color"].withOpacity(0.4),
              child: InkWell(
                borderRadius: BorderRadius.circular(20),
                onTap: () {
                  if (item["menu"] != null) {
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => item["menu"]),
                    );
                  } else {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(
                          "Menu ${item["title"]} dalam pengembangan",
                        ),
                      ),
                    );
                  }
                },
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    CircleAvatar(
                      backgroundColor: item["color"].withOpacity(0.15),
                      radius: 30,
                      child: Icon(item["icon"], color: item["color"], size: 30),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      item["title"],
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
