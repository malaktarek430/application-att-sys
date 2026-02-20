Flutter Attendance System
=========================

A simple Flutter mobile application for an Attendance System using MongoDB Atlas.

## Prerequisites

*   Flutter SDK
*   MongoDB Atlas Account

## Setup

1.  **Clone the repository** (if applicable) or use the provided codebase.
2.  **Install dependencies**:
    ```bash
    flutter pub get
    ```
3.  **Configure MongoDB**:
    *   Open `lib/services/database_service.dart`.
    *   Replace the `_connectionString` value with your actual MongoDB Atlas connection string.
        ```dart
        static const String _connectionString = "mongodb+srv://<username>:<password>@cluster0.mongodb.net/attendance_db?retryWrites=true&w=majority";
        ```
    *   Ensure your MongoDB user has read/write permissions.
    *   Whitelist your IP address in MongoDB Atlas Network Access.

4.  **Database Seeding**:
    *   Since there is no sign-up screen (accounts are pre-created), you must manually insert users into the `users` collection in MongoDB Atlas.
    *   **Instructor Example**:
        ```json
        {
          "name": "Prof. Smith",
          "email": "instructor@test.com",
          "passwordHash": "123456",
          "role": "instructor",
          "userId": "INST001",
          "createdAt": "2023-01-01T00:00:00.000Z"
        }
        ```
    *   **Student Example**:
        ```json
        {
          "name": "John Doe",
          "email": "student@test.com",
          "passwordHash": "123456",
          "role": "student",
          "userId": "STU001",
          "createdAt": "2023-01-01T00:00:00.000Z"
        }
        ```
    *   **Course Example** (in `courses` collection):
        ```json
        {
           "_id": ObjectId("..."),
           "courseName": "Flutter 101",
           "courseCode": "CS101",
           "description": "Intro to Flutter",
           "createdAt": "..."
        }
        ```
    *   **Enrollment Example** (in `course_enrollment` collection):
        ```json
        {
           "courseId": "ObjectId of Course",
           "studentId": "STU001", // Should match userId in users collection or _id depending on logic (Here logic uses `userId` field string for referencing somewhat loosely, but strictly uses `studentId` as string. In code `fetchStudentCourses` uses `studentId` field matching. But `fetchInstructorCourses` uses `instructorId`. Ensure consistency. In `CourseProvider`, it queries `studentId` field in enrollment collection matching the User's `id` (ObjectId) converted to hex string or `userId` string? 
           // Correction: The code uses `user.id!.toHexString()`. So `studentId` in enrollment should be the HEX STRING of the User's `_id` ObjectId.
           "enrolledAt": "..."
        }
        ```
        *   **Crucial Note**: The app code expects `studentId` and `instructorId` in relation collections to serve as foreign keys. The current implementation passes `user.id!.toHexString()` (the MongoDB ObjectId as a string) to the providers. NOT the `userId` field (e.g. "STU001"). So when seeding, copy the `_id` string from the Users collection into `studentId` / `instructorId` fields in other collections.

5.  **Run the App**:
    ```bash
    flutter run
    ```

## Features

*   **Instructor**:
    *   Login
    *   View Assigned Courses
    *   Create Sessions (Generates QR)
    *   View Real-time Attendance List
*   **Student**:
    *   Login
    *   View Enrolled Courses
    *   Scan QR Code to Mark Attendance
    *   View Attendance History

## Troubleshooting

*   **Connection Error**: Check your internet connection and MongoDB connection string. Ensure IP Whitelist on Atlas includes your current IP (or 0.0.0.0/0 for testing).
*   **Login Failed**: Ensure you have created the user in the database with the exact email and password.
