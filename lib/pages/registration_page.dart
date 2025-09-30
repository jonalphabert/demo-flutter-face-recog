import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:camera/camera.dart';
import '../blocs/camera_bloc.dart';
import '../blocs/auth_bloc.dart';
import 'attendance_page.dart';
import 'login_page.dart';

class RegistrationPage extends StatelessWidget {
  final String name;

  RegistrationPage({required this.name});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Registrasi'),
        actions: [
          IconButton(
            onPressed: () {
              Navigator.pushAndRemoveUntil(
                context,
                MaterialPageRoute(
                  builder: (_) => BlocProvider(
                    create: (_) => AuthBloc(),
                    child: LoginPage(),
                  ),
                ),
                (route) => false,
              );
            },
            icon: Icon(Icons.logout),
          ),
        ],
      ),
      body: BlocProvider(
        create: (_) => CameraBloc()..add(InitializeCameraEvent()),
        child: BlocListener<CameraBloc, CameraState>(
          listener: (context, state) {
            if (state is PhotoTaken) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text('Registrasi Berhasil!')),
              );
              Navigator.pushReplacement(
                context,
                MaterialPageRoute(builder: (_) => AttendancePage(name: name)),
              );
            } else if (state is CameraError) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text('Error: ${state.message}')),
              );
            }
          },
          child: BlocBuilder<CameraBloc, CameraState>(
            builder: (context, state) {
              if (state is CameraLoading) {
                return Center(child: CircularProgressIndicator());
              } else if (state is CameraReady) {
                return Column(
                  children: [
                    Expanded(
                      child: CameraPreview(state.controller),
                    ),
                    Padding(
                      padding: EdgeInsets.all(16),
                      child: ElevatedButton(
                        onPressed: () {
                          context.read<CameraBloc>().add(TakePhotoEvent(name));
                        },
                        child: Text('Ambil Foto'),
                      ),
                    ),
                  ],
                );
              } else if (state is CameraError) {
                return Center(child: Text('Error: ${state.message}'));
              }
              return Center(child: CircularProgressIndicator());
            },
          ),
        ),
      ),
    );
  }
}