import 'package:camera/camera.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart' show rootBundle;
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Where the shutter gets its JPEG. There is no gallery source on purpose.
abstract class PhotoSource {
  Future<Uint8List> capture();
}

/// A bundled sample photo, chosen in the Demo Control Panel.
class SamplePhotoSource implements PhotoSource {
  SamplePhotoSource(this.assetId);

  final String assetId;

  String get assetPath => 'assets/photos/$assetId.jpg';

  @override
  Future<Uint8List> capture() async =>
      (await rootBundle.load(assetPath)).buffer.asUint8List();
}

/// The live webcam / phone camera. The photo stays in memory only.
class WebcamPhotoSource implements PhotoSource {
  WebcamPhotoSource(this.controller);

  final CameraController controller;

  @override
  Future<Uint8List> capture() async =>
      (await controller.takePicture()).readAsBytes();
}

/// Sample photo id (without `.jpg`) the next shutter press uses.
class PendingSampleNotifier extends Notifier<String?> {
  @override
  String? build() => null;

  void set(String? id) => state = id;
}

final pendingSampleProvider =
    NotifierProvider<PendingSampleNotifier, String?>(PendingSampleNotifier.new);

/// Off in widget tests, where there is no camera plugin.
final webcamEnabledProvider = Provider<bool>((_) => true);
