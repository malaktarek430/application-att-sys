import 'package:mongo_dart/mongo_dart.dart';

class CourseInstructorModel {
  ObjectId? id;
  String courseId;
  String instructorId;
  String semester;
  String year;

  CourseInstructorModel({
    this.id,
    required this.courseId,
    required this.instructorId,
    required this.semester,
    required this.year,
  });

  factory CourseInstructorModel.fromJson(Map<String, dynamic> json) {
    return CourseInstructorModel(
      id: json['_id'] as ObjectId?,
      courseId: json['courseId'] as String,
      instructorId: json['instructorId'] as String,
      semester: json['semester'] as String,
      year: json['year'] as String,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      if (id != null) '_id': id,
      'courseId': courseId,
      'instructorId': instructorId,
      'semester': semester,
      'year': year,
    };
  }
}
