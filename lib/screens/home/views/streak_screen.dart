import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:apk2/blocs/authentication_bloc/authentication_bloc.dart';
import 'package:intl/intl.dart'; // For date formatting

class StreakScreen extends StatelessWidget {
  const StreakScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final authState = BlocProvider.of<AuthenticationBloc>(context).state;

    int currentStreak = 0;
    int longestStreak = 0;
    DateTime? lastLoginDate;

    if (authState.status == AuthenticationStatus.authenticated &&
        authState.user != null) {
      currentStreak = authState.user!.currentStreak;
      longestStreak = authState.user!.longestStreak;
      lastLoginDate = authState.user!.lastLoginDate;
    }

    return Scaffold(
      backgroundColor: Colors.black, // Background is black
      appBar: AppBar(
        title: const Text('My Streak',
            style: TextStyle(color: Colors.white)), // AppBar title white
        backgroundColor: Colors.black, // AppBar background black
        leading: IconButton(
          icon: const Icon(Icons.arrow_back,
              color: Colors.white), // Back button white
          onPressed: () => Navigator.of(context).pop(),
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: <Widget>[
              const Icon(
                Icons.local_fire_department,
                size: 100,
                color: Colors.orangeAccent, // Remains orange
              ),
              const SizedBox(height: 20),
              Text(
                'Current Streak',
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                      color: Colors.grey[400], // Lighter grey for dark theme
                    ),
              ),
              Text(
                '$currentStreak Day${currentStreak == 1 ? '' : 's'}',
                style: Theme.of(context).textTheme.displayMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: Colors.orangeAccent, // Remains orange
                    ),
              ),
              const SizedBox(height: 40),
              const Divider(color: Colors.grey), // Divider color adjusted
              const SizedBox(height: 20),
              _buildStreakInfoRow(
                context,
                icon: Icons.star_border,
                label: 'Longest Streak',
                value: '$longestStreak Day${longestStreak == 1 ? '' : 's'}',
              ),
              const SizedBox(height: 15),
              _buildStreakInfoRow(
                context,
                icon: Icons.calendar_today,
                label: 'Last Active Day',
                value: lastLoginDate != null
                    ? DateFormat('MMMM dd, yyyy').format(lastLoginDate)
                    : 'Not recorded',
              ),
              const SizedBox(height: 40),
              Text(
                currentStreak > 0
                    ? 'Keep up the great work! Consistency is key.'
                    : 'Start your streak today by engaging with the app!',
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    color: Colors.white70 // Text color for dark theme
                    ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStreakInfoRow(BuildContext context,
      {required IconData icon, required String label, required String value}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Row(
          children: [
            Icon(icon,
                color: Colors.grey[400], size: 24), // Icon color lighter grey
            const SizedBox(width: 15),
            Text(
              label,
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    color: Colors.white70, // Label color for dark theme
                  ),
            ),
          ],
        ),
        Text(
          value,
          style: Theme.of(context).textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.w500,
                color: Colors.white, // Value color white
              ),
        ),
      ],
    );
  }
}
