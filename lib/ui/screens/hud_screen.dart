import 'dart:async';
import 'package:camera/camera.dart';
import 'package:flutter/material.dart';
import 'package:flutter_foreground_task/flutter_foreground_task.dart';
import 'package:provider/provider.dart';
import '../../state/drivox_state.dart';
import '../../services/camera_service.dart';
import '../../services/sensor_service.dart';
import '../../services/foreground_service_manager.dart';
import '../../services/inference_engine.dart';
import '../../services/storage_manager.dart';
import '../../services/loop_recorder.dart';
import '../../services/incident_manager.dart';
import '../../core/permissions.dart';
import '../../models/detection_result.dart';
import '../theme/drivox_theme.dart';
import '../widgets/status_bar.dart';
import '../widgets/speed_readout.dart';
import '../widgets/alert_banner.dart';
import '../widgets/detection_overlay.dart';
import 'clips_screen.dart';
import 'settings_screen.dart';

class HUDScreen extends StatefulWidget {
  const HUDScreen({super.key});

  @override
  State<HUDScreen> createState() => _HUDScreenState();
}

class _HUDScreenState extends State<HUDScreen> {
  final CameraService _cameraService = CameraService();
  final SensorService _sensorService = SensorService();
  final InferenceEngine _inferenceEngine = InferenceEngine();
  final StorageManager _storageManager = StorageManager();
  
  LoopRecorder? _loopRecorder;
  IncidentManager? _incidentManager;

  bool _initialized = false;
  AlertLevel? _currentAlert;
  String? _alertMessage;
  Timer? _alertTimer;
  DetectionResult? _lastDetection;

  @override
  void initState() {
    super.initState();
    _initSystem();
  }

  Future<void> _initSystem() async {
    final granted = await DrivoxPermissions.requestAll();
    if (granted) {
      // Start Background service for sensors/persistence
      await ForegroundServiceManager.init();
      await ForegroundServiceManager.start();
      
      // Initialize Systems in UI Isolate to own the Camera hardware
      await _cameraService.init();
      await _sensorService.start();
      await _inferenceEngine.init();
      
      if (_cameraService.controller != null) {
        _loopRecorder = LoopRecorder(
          controller: _cameraService.controller!,
          storageManager: _storageManager,
        );
        _incidentManager = IncidentManager(_storageManager, _loopRecorder);
        
        await _loopRecorder!.startLooping();
        
        // Start Inference Loop on Camera Frames
        _cameraService.controller!.startImageStream((image) async {
          final result = await _inferenceEngine.runFrame(image);
          if (mounted) {
            setState(() {
              _lastDetection = result;
              
              // Handle Alerts
              if (_lastDetection!.ttcMs > 0 && _lastDetection!.ttcMs < 2.5 && _currentAlert == null) {
                _showAlert(AlertLevel.warning, 'FORWARD COLLISION WARNING');
              }
              if (_lastDetection!.lateralOffset.abs() > 0.6 && _currentAlert == null) {
                _showAlert(AlertLevel.warning, 'LANE DEPARTURE WARNING');
              }

              // Sync to Global State
              context.read<DrivoxState>().setSpeedLimit(result.speedLimit);
            });
          }
          _incidentManager?.processDetection(result);
        });
      }

      _sensorService.gpsStream.listen((point) {
        if (mounted) {
          final state = context.read<DrivoxState>();
          state.setSpeed(point.speed);
          state.setGpsLock(true);
        }
      });

      setState(() {
        _initialized = true;
      });
      
      context.read<DrivoxState>().setRecording(true);
    }
  }

  void _showAlert(AlertLevel level, String message) {
    setState(() {
      _currentAlert = level;
      _alertMessage = message;
    });
    _alertTimer?.cancel();
    _alertTimer = Timer(const Duration(seconds: 4), () {
      if (mounted) {
        setState(() {
          _currentAlert = null;
          _alertMessage = null;
        });
      }
    });
  }

  @override
  void dispose() {
    _loopRecorder?.stopLooping();
    _cameraService.dispose();
    _sensorService.stop();
    _inferenceEngine.dispose();
    _alertTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        fit: StackFit.expand,
        children: [
          // Camera Preview
          if (_initialized && _cameraService.controller != null) ...[
            CameraPreview(_cameraService.controller!),
            DetectionOverlay(result: _lastDetection),
          ] else
            Container(
              color: Colors.black,
              child: const Center(
                child: Text(
                  'INITIALIZING CAMERA...',
                  style: TextStyle(color: DrivoxTheme.textTertiary),
                ),
              ),
            ),

          // HUD Overlay
          SafeArea(
            child: Column(
              children: [
                if (_currentAlert != null)
                  AlertBanner(level: _currentAlert!, message: _alertMessage!),
                const DrivoxStatusBar(),
                const Spacer(),
                _buildBottomHUD(context),
              ],
            ),
          ),
          
          // Navigation Buttons (Temporary for dev)
          Positioned(
            right: 16,
            bottom: 120,
            child: Column(
              children: [
                IconButton(
                  icon: const Icon(Icons.warning_amber, color: DrivoxTheme.amber),
                  onPressed: () => _showAlert(AlertLevel.warning, 'FORWARD COLLISION WARNING'),
                ),
                IconButton(
                  icon: const Icon(Icons.video_library, color: DrivoxTheme.textSecondary),
                  onPressed: () => Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const ClipsScreen()),
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.settings, color: DrivoxTheme.textSecondary),
                  onPressed: () => Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const SettingsScreen()),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBottomHUD(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16.0),
      decoration: BoxDecoration(
        color: Colors.black.withOpacity(0.4),
        border: const Border(
          top: BorderSide(color: DrivoxTheme.border, width: 1),
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          const SpeedReadout(),
          const SizedBox(width: 48),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                _buildInfoChip('LANE ✓', DrivoxTheme.green),
                const SizedBox(height: 8),
                _buildInfoChip('FCW CLEAR', DrivoxTheme.blue),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                children: [
                  _buildMiniChip('PEDESTRIAN ×0'),
                  const SizedBox(width: 8),
                  _buildMiniChip('STORAGE 68%'),
                  const SizedBox(width: 8),
                  _buildMiniChip('TEMP 41°C'),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildInfoChip(String label, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        border: Border.all(color: DrivoxTheme.border),
      ),
      child: Text(
        label,
        style: DrivoxTheme.monoStyle(fontSize: 14, color: color),
      ),
    );
  }

  Widget _buildMiniChip(String label) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
      decoration: BoxDecoration(
        border: Border.all(color: DrivoxTheme.border),
      ),
      child: Text(
        label,
        style: DrivoxTheme.monoStyle(fontSize: 10, color: DrivoxTheme.textSecondary),
      ),
    );
  }
}
