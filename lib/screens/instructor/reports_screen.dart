import 'package:flutter/material.dart';
import '../../providers/course_provider.dart';
import '../../providers/attendance_provider.dart';
import 'package:provider/provider.dart';

class InstructorReportsScreen extends StatefulWidget {
  const InstructorReportsScreen({super.key});

  @override
  State<InstructorReportsScreen> createState() => _InstructorReportsScreenState();
}

class _InstructorReportsScreenState extends State<InstructorReportsScreen> {
  // Simple Report: Just list courses and total sessions
  
  @override
  Widget build(BuildContext context) {
    final courseProvider = Provider.of<CourseProvider>(context);

    return Scaffold(
      appBar: AppBar(title: const Text("Reports")),
      body: courseProvider.instructorCourses.isEmpty
          ? const Center(child: Text("No data available"))
          : ListView.builder(
              itemCount: courseProvider.instructorCourses.length,
              itemBuilder: (context, index) {
                final course = courseProvider.instructorCourses[index];
                return Card(
                  child: ListTile(
                    title: Text(course.courseName),
                    subtitle: Text("${course.courseCode}\nSessions created: ? (Need fetch count logic)"),
                    isThreeLine: true,
                    // In a real app we'd fetch stats here
                    onTap: () {
                      // Navigate to details if needed
                    },
                  ),
                );
              },
            ),
    );
  }
}
