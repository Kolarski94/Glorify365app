import 'package:flutter/material.dart';
import 'package:apk2/components/custom_navbar.dart';
import 'package:apk2/screens/home/views/home_screen.dart';
import 'package:apk2/screens/home/views/explore_screen.dart';
import 'package:apk2/screens/home/views/bookmark_screen.dart';
import 'package:apk2/screens/home/views/profile_info_screen.dart';

class MainScaffold extends StatefulWidget {
  const MainScaffold({super.key});

  @override
  State<MainScaffold> createState() => _MainScaffoldState();
}

class _MainScaffoldState extends State<MainScaffold> {
  int _currentIndex = 0;

  final List<Widget> _screens = [
    const HomeScreen(),
    const ExploreScreen(),
    const BookmarkScreen(),
    const ProfileInfoScreen(),
  ];

  void _onItemTapped(int index) {
    setState(() {
      _currentIndex = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(
        index: _currentIndex,
        children: _screens,
      ),
      bottomNavigationBar: CustomNavbar(
        currentIndex: _currentIndex,
        onTap: _onItemTapped,
      ),
    );
  }
}
