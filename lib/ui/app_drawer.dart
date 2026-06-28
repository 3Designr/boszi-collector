import 'package:flutter/material.dart';
import '../main.dart'; // This connects to your Routes class

class AppDrawer extends StatelessWidget {
  const AppDrawer({super.key, required this.currentRoute});

  final String currentRoute;

  @override
  Widget build(BuildContext context) {
    return Drawer(
      child: ListView(
        padding: EdgeInsets.zero,
        children: [
          // Your DrawerHeader...
          const SizedBox(
            height: 110,
            child: DrawerHeader(
              decoration: BoxDecoration(color: Colors.deepOrange), // Matching your theme
              child: Text(
                'Rendelés rögzítő', // Matching your app title
                style: TextStyle(color: Colors.white, fontSize: 24),
              ),
            ),
          ),
          ListTile(
            leading: const Icon(Icons.home_outlined),
            title: const Text('Kezdőlap'), // 'Homepage'
            selected: currentRoute == Routes.home,
            onTap: () {
              if (currentRoute != Routes.home) {
                Navigator.pushReplacementNamed(context, Routes.home);
              } else {
                Navigator.pop(context); // Just close the drawer
              }
            },
          ),
          ListTile(
            leading: const Icon(Icons.people_alt_outlined),
            title: const Text('Személyek'), // Using 'People' to match 'PeoplePage'
            selected: currentRoute == Routes.people,
            onTap: () {
              if (currentRoute != Routes.people) {
                Navigator.pushReplacementNamed(context, Routes.people);
              } else {
                Navigator.pop(context);
              }
            },
          ),
          ListTile(
            leading: const Icon(Icons.bar_chart_outlined),
            title: const Text('Statisztikák'), // 'Statistics'
            selected: currentRoute == Routes.statistics,
            onTap: () {
              if (currentRoute != Routes.statistics) {
                Navigator.pushReplacementNamed(context, Routes.statistics);
              } else {
                Navigator.pop(context);
              }
            },
          ),
          // ✅ ADDED THIS NEW LISTTILE FOR THE MENU
          ListTile(
            leading: const Icon(Icons.restaurant_menu_outlined),
            title: const Text('Menü'), // 'Menu' in Hungarian
            selected: currentRoute == Routes.menu,
            onTap: () {
              if (currentRoute != Routes.menu) {
                Navigator.pushReplacementNamed(context, Routes.menu);
              } else {
                Navigator.pop(context);
              }
            },
          ),
        ],
      ),
    );
  }
}
