import 'package:flutter/material.dart';
import 'package:mongo_dart/mongo_dart.dart';
import '../models/course_model.dart';
import '../models/course_enrollment_model.dart';
import '../models/course_instructor_model.dart';
import '../models/session.dart';
import '../services/database_service.dart';

class CourseProvider with ChangeNotifier {
  final DatabaseService _dbService = DatabaseService();
  
  List<CourseModel> _instructorCourses = [];
  List<CourseModel> _studentCourses = [];
  List<SessionModel> _sessions = [];
  
  // Getters
  List<CourseModel> get instructorCourses => _instructorCourses;
  List<CourseModel> get studentCourses => _studentCourses;
  List<SessionModel> get sessions => _sessions;

  bool _isLoading = false;
  bool get isLoading => _isLoading;

  // Instructor: Get assigned courses
  Future<void> fetchInstructorCourses(String instructorId) async {
    _isLoading = true;
    notifyListeners();

    try {
      final assignments = await _dbService.courseInstructorCollection.find({'instructorId': instructorId}).toList();
      final courseIds = assignments.map((e) => e['courseId']).toList();
      
      final courses = await _dbService.coursesCollection.find({'_id': {'\$in': courseIds}}).toList();
      _instructorCourses = courses.map((json) => CourseModel.fromJson(json)).toList();
    } catch (e) {
      print('Fetch Instructor Courses Error: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Student: Get enrolled courses
  Future<void> fetchStudentCourses(String studentId) async {
    _isLoading = true;
    notifyListeners();

    try {
      final enrollments = await _dbService.courseEnrollmentCollection.find({'studentId': studentId}).toList();
      final courseIds = enrollments.map((e) => e['courseId']).toList();
      
      final courses = await _dbService.coursesCollection.find({'_id': {'\$in': courseIds}}).toList();
      _studentCourses = courses.map((json) => CourseModel.fromJson(json)).toList();
    } catch (e) {
      print('Fetch Student Courses Error: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Both: Get sessions for a course
  Future<void> fetchSessions(String courseId) async {
    _isLoading = true;
    notifyListeners();

    try {
      final sessionList = await _dbService.sessionsCollection.find({'courseId': courseId}).toList();
      _sessions = sessionList.map((json) => SessionModel.fromJson(json)).toList(); 
    } catch (e) {
      print('Fetch Sessions Error: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Instructor: Create Session
  Future<void> createSession(SessionModel session) async {
    try {
      await _dbService.sessionsCollection.insert(session.toJson());
      _sessions.add(session);
      notifyListeners();
    } catch (e) {
      print('Create Session Error: $e');
      rethrow;
    }
  }
}
