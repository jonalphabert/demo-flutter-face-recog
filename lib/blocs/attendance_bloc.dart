import 'package:flutter_bloc/flutter_bloc.dart';

abstract class AttendanceEvent {}
class MarkAttendanceEvent extends AttendanceEvent {
  final String name;
  MarkAttendanceEvent(this.name);
}

abstract class AttendanceState {}
class AttendanceInitial extends AttendanceState {}
class AttendanceSuccess extends AttendanceState {}
class AttendanceFailed extends AttendanceState {}

class AttendanceBloc extends Bloc<AttendanceEvent, AttendanceState> {
  AttendanceBloc() : super(AttendanceInitial()) {
    on<MarkAttendanceEvent>((event, emit) async {
      emit(AttendanceSuccess());
    });
  }
}