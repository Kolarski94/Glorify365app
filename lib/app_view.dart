import 'package:apk2/blocs/authentication_bloc/authentication_bloc.dart';
import 'package:apk2/screens/admin/admin_menu_screen.dart';
import 'package:apk2/screens/admin/users_admin_screen.dart';
import 'package:apk2/screens/auth/blocs/sing_in_bloc/sign_in_bloc.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:apk2/screens/auth/views/welcome_screen.dart';
import 'package:apk2/screens/admin/books_admin_screen.dart';

class MyAppView extends StatelessWidget {
  const MyAppView({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Adventist Hub',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.light(
          surface: Colors.grey.shade200,
          onSurface: Colors.black,
          primary: Colors.blue,
          onPrimary: Colors.white,
        ),
      ),
      routes: {
        '/admin/books': (_) => const BooksAdminScreen(),
        '/admin/users': (_) => const UsersAdminScreen(),
      },
      home: BlocBuilder<AuthenticationBloc, AuthenticationState>(
        builder: ((context, state) {
          if (state.status == AuthenticationStatus.authenticated) {
            return BlocProvider<SignInBloc>(
              create: (context) =>
                  SignInBloc(context.read<AuthenticationBloc>().userRepository),
              child: const AdminMenuScreen(),
            );
          } else {
            return const WelcomeScreen();
          }
        }),
      ),
    );
  }
}
