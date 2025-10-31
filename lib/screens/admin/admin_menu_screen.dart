import 'package:apk2/screens/auth/blocs/sing_in_bloc/sign_in_bloc.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter/material.dart';

class AdminMenuScreen extends StatelessWidget {
  const AdminMenuScreen({super.key});

  ThemeData _darkTheme(BuildContext context) {
    final base = ThemeData.dark();
    final scheme = base.colorScheme;
    return base.copyWith(
      inputDecorationTheme: base.inputDecorationTheme.copyWith(
        filled: true,
        fillColor: scheme.surfaceContainerHighest.withOpacity(0.08),
        labelStyle: TextStyle(
          fontWeight: FontWeight.w700,
          color: scheme.onSurface,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: BorderSide(color: scheme.outlineVariant.withOpacity(0.4)),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: BorderSide(color: scheme.outlineVariant.withOpacity(0.4)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide:
              BorderSide(color: scheme.primary.withOpacity(0.8), width: 1.2),
        ),
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return MediaQuery(
      data: MediaQuery.of(context)
          .copyWith(textScaler: const TextScaler.linear(1.08)),
      child: Theme(
        data: _darkTheme(context),
        child: Scaffold(
          appBar: AppBar(
            title: const Text('Admin Menu'),
          ),
          body: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 400),
              child: ListView(
                shrinkWrap: true,
                padding: const EdgeInsets.all(24),
                children: [
                  _MenuButton(
                    icon: Icons.book,
                    label: 'Manage Books',
                    onPressed: () {
                      Navigator.pushNamed(context, '/admin/books');
                    },
                  ),
                  const SizedBox(height: 16),
                  _MenuButton(
                    icon: Icons.person,
                    label: 'Manage Users',
                    onPressed: () {
                      Navigator.pushNamed(context, '/admin/users');
                    },
                  ),
                  const SizedBox(height: 16),
                  const _MenuButton(
                    icon: Icons.palette,
                    label: 'Manage App Look',
                    onPressed: null, // Disabled
                  ),
                  const SizedBox(height: 32),
                  _MenuButton(
                    icon: CupertinoIcons.arrow_right_to_line,
                    label: 'Sign Out',
                    onPressed: () {
                      context.read<SignInBloc>().add(SignOutRequired());
                    },
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _MenuButton extends StatelessWidget {
  const _MenuButton({
    required this.icon,
    required this.label,
    this.onPressed,
  });

  final IconData icon;
  final String label;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    return FilledButton.tonal(
      onPressed: onPressed,
      style: FilledButton.styleFrom(
        padding: const EdgeInsets.symmetric(vertical: 20),
        textStyle: const TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon),
          const SizedBox(width: 12),
          Text(label),
        ],
      ),
    );
  }
}
