import 'dart:io';
import 'package:camera/camera.dart';
import 'package:flutter/material.dart';
import 'package:google_mlkit_face_detection/google_mlkit_face_detection.dart';
import 'package:uuid/uuid.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/roles.dart';
import '../../../core/database/database_helper.dart';
import '../../../core/models/employee.dart';
import '../../face_scan/recognition_service.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _empIdController = TextEditingController();
  final _deptController = TextEditingController();
  String _selectedRole = appRoles.first;
  File? _imageFile;
  List<double>? _faceEmbedding;
  bool _isProcessingFace = false;
  CameraController? _cameraController;
  bool _isCameraInitialized = false;
  bool _isScanning = false;
  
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
    if (cameras.isEmpty) return;
    
    final frontCamera = cameras.firstWhere(
      (camera) => camera.lensDirection == CameraLensDirection.front,
      orElse: () => cameras.first,
    );

    _cameraController = CameraController(
      frontCamera,
      ResolutionPreset.medium,
      enableAudio: false,
    );

    try {
      await _cameraController!.initialize();
      if (mounted) {
        setState(() => _isCameraInitialized = true);
      }
    } catch (e) {
      debugPrint('Camera init error: $e');
    }
  }

  @override
  void dispose() {
    _cameraController?.dispose();
    _faceDetector.close();
    super.dispose();
  }

  Future<void> _startLiveScan() async {
    if (!_isCameraInitialized || _isScanning) return;
    
    setState(() {
      _isScanning = true;
      _isProcessingFace = true;
      _imageFile = null;
    });

    bool faceFound = false;
    int attempts = 0;

    // Scan for face for up to 10 seconds
    while (!faceFound && attempts < 10) {
      attempts++;
      try {
        final XFile image = await _cameraController!.takePicture();
        final inputImage = InputImage.fromFilePath(image.path);
        final faces = await _faceDetector.processImage(inputImage);

        if (faces.isNotEmpty) {
          faceFound = true;
          final embedding = FaceRecognitionService.getFaceEmbedding(faces.first);
          
          if (mounted) {
            setState(() {
              _imageFile = File(image.path);
              _faceEmbedding = embedding;
              _isScanning = false;
              _isProcessingFace = false;
            });
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(embedding != null 
                  ? 'Face captured successfully!' 
                  : 'Face detected but could not get features. Try better lighting.'),
                backgroundColor: embedding != null ? AppColors.success : AppColors.error,
              ),
            );
          }
          break;
        }
      } catch (e) {
        debugPrint('Scan attempt error: $e');
      }
      await Future.delayed(const Duration(milliseconds: 500));
    }

    if (!faceFound && mounted) {
      setState(() {
        _isScanning = false;
        _isProcessingFace = false;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Could not detect face. Try again.'),
          backgroundColor: AppColors.error,
        ),
      );
    }
  }

  Future<void> _saveEmployee() async {
    if (_formKey.currentState!.validate() && _imageFile != null) {
      final employee = Employee(
        id: const Uuid().v4(),
        employeeId: _empIdController.text,
        fullName: _nameController.text,
        role: _selectedRole,
        department: _deptController.text,
        imagePath: _imageFile!.path,
        faceEmbedding: _faceEmbedding,
        registeredAt: DateTime.now(),
      );

      try {
        await DatabaseHelper().insertEmployee(employee);
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Employee Registered Successfully!'),
              backgroundColor: AppColors.success,
            ),
          );
          Navigator.pop(context);
        }
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Error: ${e.toString().contains('UNIQUE') ? 'Employee ID already exists' : e.toString()}'),
              backgroundColor: AppColors.error,
            ),
          );
        }
      }
    } else if (_imageFile == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please capture a profile photo')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Register Employee')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24.0),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Column(
                  children: [
                    Container(
                      width: 200,
                      height: 200,
                      decoration: BoxDecoration(
                        color: Colors.black,
                        borderRadius: BorderRadius.circular(100),
                        border: Border.all(
                          color: _imageFile != null ? AppColors.success : AppColors.primary,
                          width: 3,
                        ),
                      ),
                      clipBehavior: Clip.antiAlias,
                      child: _imageFile != null
                          ? Image.file(_imageFile!, fit: BoxFit.cover)
                          : _isCameraInitialized
                              ? AspectRatio(
                                  aspectRatio: 1,
                                  child: CameraPreview(_cameraController!),
                                )
                              : const Icon(Icons.camera_alt, size: 50, color: Colors.white),
                    ),
                    const SizedBox(height: 16),
                    if (_isScanning)
                      const Text(
                        'Scanning... Keep steady',
                        style: TextStyle(color: AppColors.accent, fontWeight: FontWeight.bold),
                      )
                    else
                      ElevatedButton.icon(
                        onPressed: _startLiveScan,
                        icon: const Icon(Icons.face),
                        label: Text(_imageFile == null ? 'Start Live Scan' : 'Retake Scan'),
                        style: ElevatedButton.styleFrom(
                          minimumSize: const Size(200, 45),
                          backgroundColor: _imageFile == null ? AppColors.primary : Colors.grey,
                        ),
                      ),
                  ],
                ),
              ),
              const SizedBox(height: 32),
              TextFormField(
                controller: _nameController,
                decoration: const InputDecoration(
                  labelText: 'Full Name *',
                  prefixIcon: Icon(Icons.person),
                  border: OutlineInputBorder(),
                ),
                validator: (v) => v!.isEmpty ? 'Required' : null,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _empIdController,
                decoration: const InputDecoration(
                  labelText: 'Employee ID *',
                  prefixIcon: Icon(Icons.badge),
                  border: OutlineInputBorder(),
                ),
                validator: (v) => v!.isEmpty ? 'Required' : null,
              ),
              const SizedBox(height: 16),
              DropdownButtonFormField<String>(
                value: _selectedRole,
                decoration: const InputDecoration(
                  labelText: 'Role *',
                  prefixIcon: Icon(Icons.work),
                  border: OutlineInputBorder(),
                ),
                items: appRoles.map((r) => DropdownMenuItem(value: r, child: Text(r))).toList(),
                onChanged: (v) => setState(() => _selectedRole = v!),
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _deptController,
                decoration: const InputDecoration(
                  labelText: 'Department',
                  prefixIcon: Icon(Icons.business),
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 32),
              ElevatedButton(
                onPressed: _saveEmployee,
                child: const Text('Save & Register'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
