import 'package:flutter/material.dart';
import 'package:mongo_dart/mongo_dart.dart';
import '../models/attendance_model.dart';
import '../services/database_service.dart';

class AttendanceProvider with ChangeNotifier {
  final DatabaseService _dbService = DatabaseService();
  
  List<AttendanceModel> _attendances = []; // For history or list
  List<AttendanceModel> get attendances => _attendances;
  
  bool _isLoading = false;
  bool get isLoading => _isLoading;
  String? _errorMessage;
  String? get errorMessage => _errorMessage;

  // Student: Mark attendance
  Future<bool> markAttendance(String sessionId, String studentId) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      // Check if session is active
      final sessionMap = await _dbService.sessionsCollection.findOne(where.id(ObjectId.parse(sessionId)));
      if (sessionMap == null) {
        _errorMessage = "Session not found";
        return false;
      }
      
      if (sessionMap['status'] != 'active') {
        _errorMessage = "Session is not active";
        return false;
      }

      final qrExpireTime = sessionMap['qrExpireTime'] is DateTime
          ? sessionMap['qrExpireTime']
          : DateTime.parse(sessionMap['qrExpireTime'].toString());

      if (DateTime.now().isAfter(qrExpireTime)) {
        _errorMessage = "Session QR Code has expired";
        return false;
      }

      final courseId = sessionMap['courseId'] as String;

      // Check for duplicate
      final existing = await _dbService.attendanceCollection.findOne({
        'sessionId': sessionId,
        'studentId': studentId
      });
      
      if (existing != null) {
        _errorMessage = "Attendance already marked";
        return false;
      }

      // Mark attendance
      final attendance = AttendanceModel(
        sessionId: sessionId,
        courseId: courseId,
        studentId: studentId,
        checkInTime: DateTime.now(),
        status: 'present'
      );

      await _dbService.attendanceCollection.insert(attendance.toJson());
      _errorMessage = null;
      return true;
    } catch (e) {
      _errorMessage = "Error marking attendance: $e";
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Student: Get history
  Future<void> fetchStudentHistory(String studentId) async {
    _isLoading = true;
    notifyListeners();
    try {
      final list = await _dbService.attendanceCollection.find({'studentId': studentId}).toList();
      _attendances = list.map((json) => AttendanceModel.fromJson(json)).toList();
    } catch (e) {
      print("Error fetching history: $e");
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Instructor: Get session attendance
  Future<void> fetchSessionAttendance(String sessionId) async {
    _isLoading = true;
    notifyListeners();
    try {
      final list = await _dbService.attendanceCollection.find({'sessionId': sessionId}).toList();
      _attendances = list.map((json) => AttendanceModel.fromJson(json)).toList();
    } catch (e) {
      print("Error fetching session attendance: $e");
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
}
