import 'dart:io';
import 'package:flutter/material.dart';
import 'package:path/path.dart' as p;
import '../../services/storage_manager.dart';
import '../theme/drivox_theme.dart';
import 'video_player_screen.dart';

class ClipsScreen extends StatefulWidget {
  const ClipsScreen({super.key});

  @override
  State<ClipsScreen> createState() => _ClipsScreenState();
}

class _ClipsScreenState extends State<ClipsScreen> {
  final StorageManager _storageManager = StorageManager();
  List<FileSystemEntity> _clips = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _loadClips();
  }

  Future<void> _loadClips() async {
    final loopDir = await _storageManager.getDir('loop');
    final incidentsDir = await _storageManager.getDir('incidents');
    
    // For simplicity, just list everything in incidents/ and loop/ for now
    final List<FileSystemEntity> allClips = [];
    
    if (await incidentsDir.exists()) {
      final incidentDirs = await incidentsDir.list().toList();
      for (var dir in incidentDirs) {
        if (dir is Directory) {
          final clip = File(p.join(dir.path, 'clip.mp4'));
          if (await clip.exists()) allClips.add(clip);
        }
      }
    }

    if (await loopDir.exists()) {
      final loopFiles = await loopDir.list().toList();
      allClips.addAll(loopFiles.whereType<File>().where((f) => f.path.endsWith('.mp4')));
    }

    // Sort by modified time
    allClips.sort((a, b) => b.statSync().modified.compareTo(a.statSync().modified));

    setState(() {
      _clips = allClips;
      _loading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: DrivoxTheme.bg,
      appBar: AppBar(
        backgroundColor: DrivoxTheme.surface,
        title: Text('CLIPS & INCIDENTS', style: DrivoxTheme.monoStyle(fontSize: 16)),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _loadClips,
          ),
        ],
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator(color: DrivoxTheme.green))
          : _clips.isEmpty
              ? _buildEmptyState()
              : ListView.separated(
                  padding: const EdgeInsets.all(16.0),
                  itemCount: _clips.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 12),
                  itemBuilder: (context, index) {
                    final clip = _clips[index] as File;
                    final isIncident = clip.path.contains('incidents');
                    final fileName = p.basename(isIncident ? p.dirname(clip.path) : clip.path);
                    final stats = clip.statSync();
                    
                    return _buildClipCard(
                      context,
                      fileName,
                      '${stats.modified.day}/${stats.modified.month} ${stats.modified.hour}:${stats.modified.minute.toString().padLeft(2, '0')}',
                      '${(clip.lengthSync() / (1024 * 1024)).toStringAsFixed(1)} MB',
                      isIncident ? DrivoxTheme.red : DrivoxTheme.blue,
                      clip.path,
                    );
                  },
                ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.video_library_outlined, size: 64, color: DrivoxTheme.textTertiary),
          const SizedBox(height: 16),
          Text(
            'NO CLIPS RECORDED',
            style: DrivoxTheme.monoStyle(color: DrivoxTheme.textSecondary),
          ),
        ],
      ),
    );
  }

  Widget _buildClipCard(
    BuildContext context,
    String id,
    String subtitle,
    String stats,
    Color tagColor,
    String filePath,
  ) {
    return GestureDetector(
      onTap: () => Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => VideoPlayerScreen(filePath: filePath, title: id),
        ),
      ),
      child: Container(
        decoration: BoxDecoration(
          color: DrivoxTheme.surfaceHi,
          border: Border.all(color: DrivoxTheme.border),
        ),
        padding: const EdgeInsets.all(12.0),
        child: Row(
          children: [
            Container(
              width: 80,
              height: 50,
              color: Colors.black,
              child: const Icon(Icons.play_arrow, color: DrivoxTheme.textTertiary, size: 32),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(id, style: DrivoxTheme.monoStyle(fontSize: 13), overflow: TextOverflow.ellipsis),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      Container(
                        width: 4,
                        height: 4,
                        decoration: BoxDecoration(color: tagColor, shape: BoxShape.circle),
                      ),
                      const SizedBox(width: 6),
                      Text(
                        subtitle,
                        style: DrivoxTheme.sansStyle(fontSize: 11, color: DrivoxTheme.textSecondary),
                      ),
                    ],
                  ),
                  const SizedBox(height: 2),
                  Text(
                    stats,
                    style: DrivoxTheme.monoStyle(fontSize: 10, color: DrivoxTheme.textTertiary),
                  ),
                ],
              ),
            ),
            const Icon(Icons.chevron_right, color: DrivoxTheme.textTertiary),
          ],
        ),
      ),
    );
  }
}
