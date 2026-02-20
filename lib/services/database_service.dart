import 'dart:developer';
import 'package:mongo_dart/mongo_dart.dart';

class DatabaseService {
  static final DatabaseService _instance = DatabaseService._internal();

  factory DatabaseService() {
    return _instance;
  }

  DatabaseService._internal();
  
  static const String _connectionString = "mongodb+srv://mti_user:1820m12maql@cluster0.0bgc35c.mongodb.net/attendance_db?retryWrites=true&w=majority&appName=Cluster0";
  
  Db? _db;
  
  // Collections
  late DbCollection usersCollection;
  late DbCollection coursesCollection;
  late DbCollection courseEnrollmentCollection;
  late DbCollection courseInstructorCollection;
  late DbCollection sessionsCollection;
  late DbCollection attendanceCollection;

  Future<void> connect() async {
    try {
      _db = await Db.create(_connectionString);
      await _db!.open();
      
      usersCollection = _db!.collection('users');
      coursesCollection = _db!.collection('courses');
      courseEnrollmentCollection = _db!.collection('course_enrollment');
      courseInstructorCollection = _db!.collection('course_instructor');
      sessionsCollection = _db!.collection('sessions');
      attendanceCollection = _db!.collection('attendance');
      
      log('Connected to MongoDB');
    } catch (e) {
      log('Error connecting to MongoDB: $e');
      rethrow;
    }
  }

  Future<void> close() async {
    await _db?.close();
  }
}
