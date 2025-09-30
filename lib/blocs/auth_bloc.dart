import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared_preferences/shared_preferences.dart';

abstract class AuthEvent {}
class CheckUserEvent extends AuthEvent {
  final String name;
  CheckUserEvent(this.name);
}

abstract class AuthState {}
class AuthInitial extends AuthState {}
class AuthLoading extends AuthState {}
class UserExists extends AuthState {
  final String name;
  UserExists(this.name);
}
class UserNotExists extends AuthState {
  final String name;
  UserNotExists(this.name);
}

class AuthBloc extends Bloc<AuthEvent, AuthState> {
  AuthBloc() : super(AuthInitial()) {
    on<CheckUserEvent>((event, emit) async {
      emit(AuthLoading());
      final prefs = await SharedPreferences.getInstance();
      final userExists = prefs.getBool('user_${event.name}') ?? false;
      
      if (userExists) {
        emit(UserExists(event.name));
      } else {
        emit(UserNotExists(event.name));
      }
    });
  }
}