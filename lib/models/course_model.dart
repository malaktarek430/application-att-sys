import 'package:mongo_dart/mongo_dart.dart';

class CourseModel {
  ObjectId? id;
  String courseName;
  String courseCode;
  String description;
  DateTime createdAt;

  CourseModel({
    this.id,
    required this.courseName,
    required this.courseCode,
    required this.description,
    required this.createdAt,
  });

  factory CourseModel.fromJson(Map<String, dynamic> json) {
    return CourseModel(
      id: json['_id'] as ObjectId?,
      courseName: json['courseName'] as String,
      courseCode: json['courseCode'] as String,
      description: json['description'] as String,
      createdAt: json['createdAt'] is DateTime
          ? json['createdAt']
          : DateTime.parse(json['createdAt'].toString()),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      if (id != null) '_id': id,
      'courseName': courseName,
      'courseCode': courseCode,
      'description': description,
      'createdAt': createdAt,
    };
  }
}
