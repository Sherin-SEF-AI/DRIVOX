import 'package:permission_handler/permission_handler.dart';

class DrivoxPermissions {
  static Future<bool> requestAll() async {
    final statuses = await [
      Permission.camera,
      Permission.microphone,
      Permission.location,
      Permission.storage,
      Permission.notification,
    ].request();

    return statuses.values.every((status) => status.isGranted);
  }
}
