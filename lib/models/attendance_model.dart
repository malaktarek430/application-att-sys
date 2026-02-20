import 'package:mongo_dart/mongo_dart.dart';

class AttendanceModel {
  ObjectId? id;
  String sessionId;
  String courseId;
  String studentId;
  DateTime checkInTime;
  String status; // "present", "absent"

  AttendanceModel({
    this.id,
    required this.sessionId,
    required this.courseId,
    required this.studentId,
    required this.checkInTime,
    required this.status,
  });

  factory AttendanceModel.fromJson(Map<String, dynamic> json) {
    return AttendanceModel(
      id: json['_id'] as ObjectId?,
      sessionId: json['sessionId'] as String,
      courseId: json['courseId'] as String,
      studentId: json['studentId'] as String,
      checkInTime: json['checkInTime'] is DateTime
          ? json['checkInTime']
          : DateTime.parse(json['checkInTime'].toString()),
      status: json['status'] as String,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      if (id != null) '_id': id,
      'sessionId': sessionId,
      'courseId': courseId,
      'studentId': studentId,
      'checkInTime': checkInTime.toIso8601String(),
      'status': status,
    };
  }
}
