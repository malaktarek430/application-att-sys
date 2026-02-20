import 'package:mongo_dart/mongo_dart.dart';

class CourseEnrollmentModel {
  ObjectId? id;
  String courseId;
  String studentId;
  DateTime enrolledAt;

  CourseEnrollmentModel({
    this.id,
    required this.courseId,
    required this.studentId,
    required this.enrolledAt,
  });

  factory CourseEnrollmentModel.fromJson(Map<String, dynamic> json) {
    return CourseEnrollmentModel(
      id: json['_id'] as ObjectId?,
      courseId: json['courseId'] as String,
      studentId: json['studentId'] as String,
      enrolledAt: json['enrolledAt'] is DateTime
          ? json['enrolledAt']
          : DateTime.parse(json['enrolledAt'].toString()),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      if (id != null) '_id': id,
      'courseId': courseId,
      'studentId': studentId,
      'enrolledAt': enrolledAt.toIso8601String(),
    };
  }
}
