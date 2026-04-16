import 'dart:convert';
import 'dart:io';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import '../models/clip_metadata.dart';

class StorageManager {
  Future<String> get get_basePath async {
    final dir = await getExternalStorageDirectory();
    return dir?.path ?? (await getApplicationDocumentsDirectory()).path;
  }

  Future<Directory> getDir(String subDir) async {
    final base = await get_basePath;
    final dir = Directory(p.join(base, 'DRIVOX', subDir));
    if (!await dir.exists()) {
      await dir.create(recursive: true);
    }
    return dir;
  }

  Future<void> enforceStorageLimit(double limitGb) async {
    final loopDir = await getDir('loop');
    final files = await loopDir.list().toList();
    files.sort((a, b) => a.statSync().modified.compareTo(b.statSync().modified));

    double currentSizeGb = 0;
    for (var file in files) {
      if (file is File) {
        currentSizeGb += file.lengthSync() / (1024 * 1024 * 1024);
      }
    }

    while (currentSizeGb > limitGb && files.isNotEmpty) {
      final oldest = files.removeAt(0);
      if (oldest is File) {
        currentSizeGb -= oldest.lengthSync() / (1024 * 1024 * 1024);
        await oldest.delete();
      }
    }
  }

  Future<String> lockIncident({
    required String segmentPath,
    required ClipMetadata metadata,
  }) async {
    final incidentsDir = await getDir('incidents');
    final incidentDir = Directory(p.join(incidentsDir.path, 'INC_${metadata.clipId}'));
    await incidentDir.create(recursive: true);

    final clipFile = File(segmentPath);
    if (await clipFile.exists()) {
      await clipFile.copy(p.join(incidentDir.path, 'clip.mp4'));
    }

    final metadataFile = File(p.join(incidentDir.path, 'metadata.json'));
    await metadataFile.writeAsString(jsonEncode(metadata.toJson()), flush: true);

    return incidentDir.path;
  }
}
