import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:camera/camera.dart';
import '../blocs/camera_bloc.dart';
import '../blocs/attendance_bloc.dart';
import '../blocs/auth_bloc.dart';
import 'login_page.dart';

class AttendancePage extends StatelessWidget {
  final String name;

  AttendancePage({required this.name});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Absensi'),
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
      body: MultiBlocProvider(
        providers: [
          BlocProvider(create: (_) => CameraBloc()),
          BlocProvider(create: (_) => AttendanceBloc()),
        ],
        child: MultiBlocListener(
          listeners: [
            BlocListener<CameraBloc, CameraState>(
              listener: (context, state) {
                if (state is FaceDetected) {
                  context.read<AttendanceBloc>().add(MarkAttendanceEvent(name));
                } else if (state is FaceNotDetected) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('Absensi Gagal! Wajah tidak terdeteksi')),
                  );
                }
              },
            ),
            BlocListener<AttendanceBloc, AttendanceState>(
              listener: (context, state) {
                if (state is AttendanceSuccess) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('Absensi Berhasil!')),
                  );
                }
              },
            ),
          ],
          child: Padding(
            padding: EdgeInsets.all(16),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  'Halo $name!',
                  style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                ),
                SizedBox(height: 40),
                BlocBuilder<CameraBloc, CameraState>(
                  builder: (context, state) {
                    if (state is CameraReady) {
                      return Column(
                        children: [
                          Container(
                            height: 300,
                            child: CameraPreview(state.controller),
                          ),
                          SizedBox(height: 20),
                          ElevatedButton(
                            onPressed: () {
                              context.read<CameraBloc>().add(DetectFaceEvent(name));
                            },
                            child: Text('Absen Sekarang'),
                          ),
                        ],
                      );
                    }
                    return Column(
                      children: [
                        ElevatedButton(
                          onPressed: () {
                            context.read<CameraBloc>().add(InitializeCameraEvent());
                          },
                          child: Text('Absen Sekarang'),
                        ),
                        if (state is CameraLoading) ...[
                          SizedBox(height: 20),
                          CircularProgressIndicator(),
                        ],
                      ],
                    );
                  },
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}