import 'package:mongo_dart/mongo_dart.dart';

class UserModel {
  ObjectId? id;
  String name;
  String email;
  String passwordHash;
  String role; // "instructor" | "student"
  String userId;
  DateTime createdAt;

  UserModel({
    this.id,
    required this.name,
    required this.email,
    required this.passwordHash,
    required this.role,
    required this.userId,
    required this.createdAt,
  });

  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      id: json['_id'] as ObjectId?,
      name: json['name'] as String,
      email: json['email'] as String,
      passwordHash: json['passwordHash'] as String,
      role: json['role'] as String,
      userId: json['userId'] as String,
      createdAt: json['createdAt'] is DateTime
          ? json['createdAt']
          : DateTime.parse(json['createdAt'].toString()),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      if (id != null) '_id': id,
      'name': name,
      'email': email,
      'passwordHash': passwordHash,
      'role': role,
      'userId': userId,
      'createdAt': createdAt,
    };
  }

  bool get isInstructor => role == 'instructor';
}
