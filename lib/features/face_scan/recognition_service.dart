import 'dart:math' as math;
import 'package:google_mlkit_face_detection/google_mlkit_face_detection.dart';

class FaceRecognitionService {
  /// Calculates a feature vector (ratios) from face landmarks
  static List<double>? getFaceEmbedding(Face face) {
    final landmarks = face.landmarks;
    
    final leftEye = landmarks[FaceLandmarkType.leftEye]?.position;
    final rightEye = landmarks[FaceLandmarkType.rightEye]?.position;
    final leftMouth = landmarks[FaceLandmarkType.leftMouth]?.position;
    final rightMouth = landmarks[FaceLandmarkType.rightMouth]?.position;
    final nose = landmarks[FaceLandmarkType.noseBase]?.position;
    
    if (leftEye == null || rightEye == null || leftMouth == null || 
        rightMouth == null || nose == null) {
      return null;
    }

    final faceWidth = face.boundingBox.width;
    final faceHeight = face.boundingBox.height;

    // Calculate significant distances
    double eyeDist = _dist(leftEye, rightEye);
    double mouthWidth = _dist(leftMouth, rightMouth);
    double noseToLeftEye = _dist(nose, leftEye);
    double noseToRightEye = _dist(nose, rightEye);
    double noseToMouth = _dist(nose, math.Point((leftMouth.x + rightMouth.x) / 2, (leftMouth.y + rightMouth.y) / 2));

    // Generate ratios (normalized by face dimensions to handle distance from camera)
    return [
      eyeDist / faceWidth,
      mouthWidth / faceWidth,
      noseToLeftEye / faceHeight,
      noseToRightEye / faceHeight,
      noseToMouth / faceHeight,
    ];
  }

  static double _dist(math.Point p1, math.Point p2) {
    return math.sqrt(math.pow(p1.x - p2.x, 2) + math.pow(p1.y - p2.y, 2));
  }

  /// Compares two embeddings and returns a similarity score (0.0 to 1.0)
  /// Lower score means more similar
  static double compare(List<double> v1, List<double> v2) {
    if (v1.length != v2.length) return 1.0;
    
    double distance = 0;
    for (int i = 0; i < v1.length; i++) {
      distance += math.pow(v1[i] - v2[i], 2);
    }
    return math.sqrt(distance);
  }

  /// Threshold for matching. Lower is stricter.
  static const double threshold = 0.08; 
}
