import 'package:camera/camera.dart';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:google_mlkit_face_detection/google_mlkit_face_detection.dart';
import 'dart:async';
import '../../../core/constants/app_colors.dart';
import '../../../core/database/database_helper.dart';
import '../../../core/models/employee.dart';
import 'recognition_service.dart';

class FaceScanScreen extends StatefulWidget {
  const FaceScanScreen({super.key});

  @override
  State<FaceScanScreen> createState() => _FaceScanScreenState();
}

class _FaceScanScreenState extends State<FaceScanScreen> {
  CameraController? _cameraController;
  bool _isCameraInitialized = false;
  bool _isScanning = false;
  String _statusText = 'Position your face in the frame';
  Color _statusColor = Colors.white;
  
  final FaceDetector _faceDetector = FaceDetector(
    options: FaceDetectorOptions(
      enableContours: true,
      enableLandmarks: true,
    ),
  );

  @override
  void initState() {
    super.initState();
    _initializeCamera();
  }

  Future<void> _initializeCamera() async {
    final cameras = await availableCameras();
    final frontCamera = cameras.firstWhere(
      (camera) => camera.lensDirection == CameraLensDirection.front,
      orElse: () => cameras.first,
    );

    _cameraController = CameraController(
      frontCamera,
      ResolutionPreset.high,
      enableAudio: false,
    );

    try {
      await _cameraController!.initialize();
      setState(() => _isCameraInitialized = true);
      _startScanning();
    } catch (e) {
      debugPrint('Camera initialization failed: $e');
    }
  }

  // Optimized for POC: Capture image every 1 second and scan
  Timer? _scanTimer;
  void _startScanning() {
    _scanTimer = Timer.periodic(const Duration(seconds: 1), (timer) async {
      if (_isScanning || !_isCameraInitialized) return;
      
      try {
        final image = await _cameraController!.takePicture();
        final inputImage = InputImage.fromFilePath(image.path);
        final faces = await _faceDetector.processImage(inputImage);
        
        if (faces.isNotEmpty) {
          _handleFaceDetected(faces.first, image.path);
        }
      } catch (e) {
        debugPrint('Scan error: $e');
      }
    });
  }
  
  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
  }

  Future<void> _handleFaceDetected(Face detectedFace, String imagePath) async {
    if (_isScanning) return;
    
    final currentEmbedding = FaceRecognitionService.getFaceEmbedding(detectedFace);
    if (currentEmbedding == null) return;

    setState(() {
      _isScanning = true;
      _statusText = 'Recognizing...';
      _statusColor = AppColors.accent;
    });

    // Get all employees and find best match
    final employees = await DatabaseHelper().getAllEmployees();
    Employee? bestMatch;
    double minDistance = 999.0;

    for (var emp in employees) {
      if (emp.faceEmbedding != null) {
        double dist = FaceRecognitionService.compare(currentEmbedding, emp.faceEmbedding!);
        if (dist < minDistance && dist < FaceRecognitionService.threshold) {
          minDistance = dist;
          bestMatch = emp;
        }
      }
    }
    
    if (bestMatch != null) {
      if (mounted) {
        setState(() {
          _statusText = 'Recognized! Welcome, ${bestMatch!.fullName}';
          _statusColor = AppColors.success;
        });
        
        await Future.delayed(const Duration(milliseconds: 500));
        
        if (mounted) {
          Navigator.pushReplacementNamed(
            context,
            '/punch-code',
            arguments: bestMatch,
          );
        }
      }
    } else {
      if (mounted) {
        setState(() {
          _isScanning = false;
          _statusText = 'User not found. Register first.';
          _statusColor = AppColors.error;
        });
      }
    }
  }

  @override
  void dispose() {
    _scanTimer?.cancel();
    _cameraController?.dispose();
    _faceDetector.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        children: [
          if (_isCameraInitialized)
            SizedBox.expand(
              child: CameraPreview(_cameraController!),
            )
          else
            const Center(child: CircularProgressIndicator()),
          
          // Face Oval Overlay
          _buildOverlay().animate(
            onPlay: (controller) => controller.repeat(reverse: true),
          ).scale(
            begin: const Offset(1.0, 1.0),
            end: const Offset(1.05, 1.05),
            duration: 1000.ms,
            curve: Curves.easeInOut,
          ),
          
          // Back Button
          Positioned(
            top: 40,
            left: 16,
            child: IconButton(
              icon: const Icon(Icons.arrow_back, color: Colors.white, size: 30),
              onPressed: () => Navigator.pop(context),
            ),
          ),
          
          // Status Text
          Positioned(
            bottom: 100,
            left: 0,
            right: 0,
            child: Center(
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                decoration: BoxDecoration(
                  color: Colors.black54,
                  borderRadius: BorderRadius.circular(30),
                  border: Border.all(color: _statusColor, width: 2),
                ),
                child: Text(
                  _statusText,
                  style: TextStyle(
                    color: _statusColor,
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
          ),

          // Manual Entry Fallback
          Positioned(
            bottom: 40,
            left: 0,
            right: 0,
            child: Center(
              child: TextButton(
                onPressed: _showManualEntry,
                child: const Text(
                  'Manual Entry (Fallback)',
                  style: TextStyle(color: Colors.white70, decoration: TextDecoration.underline),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _showManualEntry() async {
    final employees = await DatabaseHelper().getAllEmployees();
    if (mounted) {
      showModalBottomSheet(
        context: context,
        builder: (context) => ListView.builder(
          itemCount: employees.length,
          itemBuilder: (context, index) => ListTile(
            leading: const Icon(Icons.person),
            title: Text(employees[index].fullName),
            subtitle: Text(employees[index].employeeId),
            onTap: () {
              Navigator.pop(context);
              Navigator.pushReplacementNamed(
                context,
                '/punch-code',
                arguments: employees[index],
              );
            },
          ),
        ),
      );
    }
  }

  Widget _buildOverlay() {
    return Center(
      child: Container(
        width: 300,
        height: 400,
        decoration: BoxDecoration(
          border: Border.all(
            color: _isScanning ? _statusColor : Colors.white.withOpacity(0.5),
            width: 4,
          ),
          borderRadius: BorderRadius.all(Radius.elliptical(300, 400)),
        ),
      ),
    );
  }
}
