import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:apk2/app.dart';
import 'package:apk2/simple_bloc_observer.dart';
import 'package:user_repository/user_repository.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:supabase_flutter/supabase_flutter.dart';
import 'firebase_options.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // !! IMPORTANT: REPLACE WITH YOUR SUPABASE CREDENTIALS !!
  await Supabase.initialize(
    url: 'https://wixzrmunteaxqcsmucek.supabase.co',
    anonKey:
        'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6IndpeHpybXVudGVheHFjc211Y2VrIiwicm9sZSI6ImFub24iLCJpYXQiOjE3NTU2NDA4MzIsImV4cCI6MjA3MTIxNjgzMn0.41Po5XTKZFwRd7PsnSsS33DBdJt1rIC8L3KZmE8mZVg',
  );

  if (kIsWeb) {
    // On web, Firebase requires explicit options.
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
  } else {
    await Firebase.initializeApp();
  }
  Bloc.observer = SimpleBlocObserver();
  runApp(MyApp(FirebaseUserRepo()));
}
