import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:camera/camera.dart';
import 'package:google_mlkit_face_detection/google_mlkit_face_detection.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:io';
import 'package:path_provider/path_provider.dart';

abstract class CameraEvent {}
class InitializeCameraEvent extends CameraEvent {}
class TakePhotoEvent extends CameraEvent {
  final String name;
  TakePhotoEvent(this.name);
}
class DetectFaceEvent extends CameraEvent {
  final String name;
  DetectFaceEvent(this.name);
}

abstract class CameraState {}
class CameraInitial extends CameraState {}
class CameraLoading extends CameraState {}
class CameraReady extends CameraState {
  final CameraController controller;
  CameraReady(this.controller);
}
class PhotoTaken extends CameraState {}
class FaceDetected extends CameraState {}
class FaceNotDetected extends CameraState {}
class CameraError extends CameraState {
  final String message;
  CameraError(this.message);
}

class CameraBloc extends Bloc<CameraEvent, CameraState> {
  CameraController? _controller;
  final FaceDetector _faceDetector = FaceDetector(options: FaceDetectorOptions());

  CameraBloc() : super(CameraInitial()) {
    on<InitializeCameraEvent>((event, emit) async {
      emit(CameraLoading());
      try {
        final cameras = await availableCameras();
        _controller = CameraController(cameras.first, ResolutionPreset.medium);
        await _controller!.initialize();
        emit(CameraReady(_controller!));
      } catch (e) {
        emit(CameraError(e.toString()));
      }
    });

    on<TakePhotoEvent>((event, emit) async {
      if (_controller == null) return;
      try {
        final image = await _controller!.takePicture();
        final directory = await getApplicationDocumentsDirectory();
        final imagePath = '${directory.path}/${event.name}.jpg';
        await File(image.path).copy(imagePath);
        
        final prefs = await SharedPreferences.getInstance();
        await prefs.setBool('user_${event.name}', true);
        
        emit(PhotoTaken());
      } catch (e) {
        emit(CameraError(e.toString()));
      }
    });

    on<DetectFaceEvent>((event, emit) async {
      if (_controller == null) return;
      try {
        final image = await _controller!.takePicture();
        final inputImage = InputImage.fromFilePath(image.path);
        final faces = await _faceDetector.processImage(inputImage);
        
        if (faces.isNotEmpty) {
          emit(FaceDetected());
        } else {
          emit(FaceNotDetected());
        }
      } catch (e) {
        emit(CameraError(e.toString()));
      }
    });
  }

  @override
  Future<void> close() {
    _controller?.dispose();
    _faceDetector.close();
    return super.close();
  }
}