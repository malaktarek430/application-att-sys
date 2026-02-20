import 'package:mongo_dart/mongo_dart.dart';

class SessionModel {
  ObjectId? id;
  String courseId;
  String instructorId;
  String sessionTitle;
  DateTime date;
  String startTime;
  String endTime;
  String qrCodeData;
  DateTime qrExpireTime;
  String status; // "active", "expired", "cancelled"

  SessionModel({
    this.id,
    required this.courseId,
    required this.instructorId,
    required this.sessionTitle,
    required this.date,
    required this.startTime,
    required this.endTime,
    required this.qrCodeData,
    required this.qrExpireTime,
    required this.status,
  });

  factory SessionModel.fromJson(Map<String, dynamic> json) {
    return SessionModel(
      id: json['_id'] as ObjectId?,
      courseId: json['courseId'] as String,
      instructorId: json['instructorId'] as String,
      sessionTitle: json['sessionTitle'] as String,
      date: json['date'] is DateTime
          ? json['date']
          : DateTime.parse(json['date'].toString()),
      startTime: json['startTime'] as String,
      endTime: json['endTime'] as String,
      qrCodeData: json['qrCodeData'] as String,
      qrExpireTime: json['qrExpireTime'] is DateTime
          ? json['qrExpireTime']
          : DateTime.parse(json['qrExpireTime'].toString()),
      status: json['status'] as String,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      if (id != null) '_id': id,
      'courseId': courseId,
      'instructorId': instructorId,
      'sessionTitle': sessionTitle,
      'date': date,
      'startTime': startTime,
      'endTime': endTime,
      'qrCodeData': qrCodeData,
      'qrExpireTime': qrExpireTime,
      'status': status,
    };
  }
}
