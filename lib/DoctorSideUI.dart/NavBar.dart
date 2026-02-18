
import 'package:flutter/material.dart';
import 'package:healthcare_app/DoctorSideUI.dart/Profilescreen1.dart';
import 'package:healthcare_app/homescreen.dart';
import 'Appoinment.dart';
import 'HomeScreen.dart';
import 'NotificationScreen.dart';


void main() {
  runApp(MaterialApp(
    home: const NavBar(),
    theme: ThemeData(primarySwatch: Colors.teal),
  ));
}

class NavBar extends StatefulWidget {
  const NavBar({super.key});

  @override
  State<NavBar> createState() => _NavBarState();
}

class _NavBarState extends State<NavBar> {
  int _selectedIndex = 0;

  final List<Widget> _screens = [
    const DoctorsHomeScreen(),
    const AppointmentsScreen(),
    const NotificationScreen(),
    const DoctorsProfileScreen(),
    
  ];

  void _onItemTapped(int index) {
    setState(() {
      _selectedIndex = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: _screens[_selectedIndex],
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _selectedIndex,
        onTap: _onItemTapped,
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.dashboard),
            label: 'Home',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.calendar_today),
            label: 'Appointments',
          ),
           BottomNavigationBarItem(
            icon: Icon(Icons.notifications),
            label: 'Notifications',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.person),
            label: 'Profile',
          ),
        ],
        selectedItemColor: Colors.purple,
        unselectedItemColor: Colors.grey,
      ),
    );
  }
}