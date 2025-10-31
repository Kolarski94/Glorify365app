import 'package:flutter/material.dart';

class UsersAdminScreen extends StatelessWidget {
  const UsersAdminScreen({super.key});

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
            title: const Text('Manage Users'),
          ),
          body: const Center(
            child: Text('User management will be implemented here.'),
          ),
        ),
      ),
    );
  }
}
