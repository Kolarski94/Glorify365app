import 'package:apk2/blocs/authentication_bloc/authentication_bloc.dart';
import 'package:apk2/screens/auth/blocs/sing_in_bloc/sign_in_bloc.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:apk2/screens/home/views/streak_screen.dart'; // Added import for StreakScreen
import 'package:apk2/screens/admin/books_admin_screen.dart';

class ProfileInfoScreen extends StatelessWidget {
  const ProfileInfoScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final user = context.select((AuthenticationBloc bloc) => bloc.state.user);

    // Streak data from user object
    final int currentStreak = user?.currentStreak ?? 0;
    final int longestStreak = user?.longestStreak ?? 0;
    // final DateTime? lastLoginDate = user?.lastLoginDate; // Removed as it's not in the new design

    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black,
        title: const Text('Profile', style: TextStyle(color: Colors.white)),
        actions: [
          IconButton(
            onPressed: () {
              context.read<SignInBloc>().add(SignOutRequired());
            },
            icon: const Icon(CupertinoIcons.arrow_right_to_line,
                color: Colors.white),
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            const SizedBox(
                height:
                    16), // Adjusted spacing if needed, or remove if name/email are centered
            Center(
              child: Text(
                user?.name ?? 'User Name',
                style: const TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: Colors.white),
              ),
            ),
            const SizedBox(height: 8),
            Center(
              child: Text(
                user?.email ?? 'user.email@example.com',
                style: const TextStyle(fontSize: 16, color: Colors.grey),
              ),
            ),
            const SizedBox(height: 32),
            // Streak prikaz
            InkWell(
              // Wrapped Container with InkWell for tap functionality
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => const StreakScreen()),
                );
              },
              child: Container(
                decoration: BoxDecoration(
                  color: const Color(0xFF2A3441), // Changed background color
                  borderRadius: BorderRadius.circular(18),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black
                          .withOpacity(0.3), // Adjusted shadow for dark theme
                      blurRadius: 8,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                padding: const EdgeInsets.symmetric(
                    vertical: 16, horizontal: 16), // Adjusted padding
                child: Row(
                  mainAxisAlignment:
                      MainAxisAlignment.spaceBetween, // Distribute space
                  children: [
                    const Icon(Icons.local_fire_department,
                        color: Colors.orangeAccent,
                        size: 32), // Slightly smaller icon
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment:
                            CrossAxisAlignment.center, // Changed to center
                        mainAxisSize: MainAxisSize.min, // Fit content
                        children: [
                          const Text('Current',
                              style: TextStyle(
                                  color: Colors.white70, fontSize: 14)),
                          Text(
                            '$currentStreak day${currentStreak == 1 ? '' : 's'}',
                            style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                              fontSize: 18,
                            ),
                            overflow: TextOverflow.ellipsis, // Handle overflow
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8), // Spacing before divider
                    Container(
                      // Custom Vertical Divider
                      height: 30, // Adjust height as needed
                      width: 1,
                      color: Colors.white24,
                    ),
                    const SizedBox(width: 8), // Spacing after divider
                    Expanded(
                      child: Column(
                        crossAxisAlignment:
                            CrossAxisAlignment.center, // Changed to center
                        mainAxisSize: MainAxisSize.min, // Fit content
                        children: [
                          const Text('Longest',
                              style: TextStyle(
                                  color: Colors.white70, fontSize: 14)),
                          Text(
                            '$longestStreak day${longestStreak == 1 ? '' : 's'}',
                            style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                              fontSize: 18,
                            ),
                            overflow: TextOverflow.ellipsis, // Handle overflow
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),
            if (user?.isAdmin == true)
              ListTile(
                leading:
                    const Icon(Icons.admin_panel_settings, color: Colors.white),
                title: const Text('Admin: Manage Books',
                    style: TextStyle(color: Colors.white)),
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const BooksAdminScreen()),
                  );
                },
              ),
            // Additional profile options can be added here
            // Example:
            // ListTile(
            //   leading: Icon(Icons.settings, color: Colors.white),
            //   title: Text('Settings', style: TextStyle(color: Colors.white)),
            //   onTap: () {
            //     // Navigate to settings page
            //   },
            // ),
            ListTile(
              leading: const Icon(Icons.logout, color: Colors.white),
              title:
                  const Text('Sign Out', style: TextStyle(color: Colors.white)),
              onTap: () {
                context.read<SignInBloc>().add(SignOutRequired());
              },
            ),
          ],
        ),
      ),
    );
  }
}
