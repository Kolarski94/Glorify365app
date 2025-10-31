import 'dart:async';

import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:user_repository/user_repository.dart';
import 'package:firebase_auth/firebase_auth.dart' as fb_auth;

part 'authentication_event.dart';
part 'authentication_state.dart';

class AuthenticationBloc
    extends Bloc<AuthenticationEvent, AuthenticationState> {
  final UserRepository userRepository;
  late final StreamSubscription<MyUser?> _userSubscription;

  AuthenticationBloc({required this.userRepository})
      : super(const AuthenticationState.unknown()) {
    _userSubscription = userRepository.user.listen((user) {
      add(AuthenticationUserChanged(user));
    });

    on<AuthenticationUserChanged>((event, emit) async {
      if (event.user != MyUser.empty && event.user != null) {
        MyUser user = event.user!;

        // Refresh token and read custom claims for admin flag
        try {
          final fbUser = fb_auth.FirebaseAuth.instance.currentUser;
          await fbUser?.getIdToken(true);
          final claims = await fbUser?.getIdTokenResult();
          final isAdmin = (claims?.claims?['admin'] == true);
          user = user.copyWith(isAdmin: isAdmin);
        } catch (_) {
          // ignore claim fetch errors; default isAdmin=false
        }
        DateTime now = DateTime.now();
        DateTime today = DateTime(now.year, now.month, now.day);

        if (user.lastLoginDate == null) {
          // First login or lastLoginDate was never set
          user = user.copyWith(currentStreak: 1, lastLoginDate: today);
        } else {
          DateTime lastLogin = DateTime(user.lastLoginDate!.year,
              user.lastLoginDate!.month, user.lastLoginDate!.day);
          if (today.difference(lastLogin).inDays == 1) {
            // Consecutive login
            user = user.copyWith(
                currentStreak: user.currentStreak + 1, lastLoginDate: today);
          } else if (today.difference(lastLogin).inDays > 1) {
            // Streak broken
            user = user.copyWith(currentStreak: 1, lastLoginDate: today);
          }
          // If today.difference(lastLogin).inDays == 0, it's the same day, do nothing to streak
        }

        if (user.currentStreak > user.longestStreak) {
          user = user.copyWith(longestStreak: user.currentStreak);
        }

        // Persist updated user data
        // We do this directly here because this logic is specific to login/user change,
        // not a generic user data update initiated from UI.
        try {
          await userRepository.setUserData(user);
          emit(AuthenticationState.authenticated(user));
        } catch (e) {
          print("Error updating user data on login: $e");
          // Emit the original user state if update fails, or handle error appropriately
          emit(AuthenticationState.authenticated(user));
        }
      } else {
        emit(const AuthenticationState.unauthenticated());
      }
    });

    on<UpdateUserData>((event, emit) async {
      // Optimistically emit the state if the current status is authenticated.
      if (state.status == AuthenticationStatus.authenticated) {
        // When explicitly updating user data, we assume the provided user object
        // has all the correct streak info (e.g., if it's an update from a profile screen).
        // The login-specific streak logic is handled in AuthenticationUserChanged.
        emit(AuthenticationState.authenticated(event.user));
      }

      try {
        await userRepository.setUserData(event.user);
        // The user stream (_userSubscription) will eventually pick up the persisted change
        // from the repository and emit AuthenticationUserChanged.
        // This will re-evaluate streak logic if lastLoginDate changed, or just re-emit.
      } catch (e) {
        print("Error updating user data: $e");
        // Consider re-emitting the previous state or an error state.
        // For now, relying on the stream to correct if necessary.
      }
    });
  }

  @override
  Future<void> close() {
    _userSubscription.cancel();
    return super.close();
  }
}
