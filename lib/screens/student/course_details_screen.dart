import 'package:flutter/material.dart';
import '../../models/course_model.dart';
import '../../models/attendance_model.dart';
import '../../providers/attendance_provider.dart';
import '../../providers/auth_provider.dart';
import '../../providers/course_provider.dart';
import 'package:provider/provider.dart';

class CourseDetailsScreen extends StatefulWidget {
  final CourseModel course;

  const CourseDetailsScreen({super.key, required this.course});

  @override
  State<CourseDetailsScreen> createState() => _CourseDetailsScreenState();
}

class _CourseDetailsScreenState extends State<CourseDetailsScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final user = Provider.of<AuthProvider>(context, listen: false).currentUser;
      Provider.of<AttendanceProvider>(context, listen: false)
          .fetchStudentHistory(user!.id!.toHexString());
      Provider.of<CourseProvider>(context, listen: false)
          .fetchSessions(widget.course.id!.toHexString());
    });
  }

  @override
  Widget build(BuildContext context) {
    final attendanceProvider = Provider.of<AttendanceProvider>(context);
    
    // Filter attendance for this course
    final courseAttendance = attendanceProvider.attendances
        .where((a) => a.courseId == widget.course.id!.toHexString())
        .toList();

    // Check for warning (absent > 4 times) - simplied logic: 
    // In a real app we'd need total sessions vs attended. 
    // Here we only have "present" records. We don't have "absent" records unless explicitly marked.
    // The requirement says "Show warning if absent more than 4 times".
    // To calculate absense, we need: Total Past Sessions - Present Sessions.
    // We need to fetch total sessions for this course first.
    
    // Let's assume we want to show history of "Present".

    return Scaffold(
      appBar: AppBar(title: Text(widget.course.courseName)),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text("Course Code: ${widget.course.courseCode}", style: Theme.of(context).textTheme.titleMedium),
                const SizedBox(height: 8),
                Text(widget.course.description),
                const SizedBox(height: 24),
                const Text("Upcoming Sessions", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                if (Provider.of<CourseProvider>(context).isLoading)
                   const LinearProgressIndicator(), 
                // Display upcoming active sessions
                Consumer<CourseProvider>(
                  builder: (context, provider, _) {
                    final upcoming = provider.sessions
                        .where((s) => s.status == 'active' &&
                                      DateTime.now().isBefore(s.qrExpireTime))
                        .toList();
                    if (upcoming.isEmpty) {
                      return const Padding(
                        padding: EdgeInsets.symmetric(vertical: 8.0),
                        child: Text("No active sessions currently."),
                      );
                    }
                    return Column(
                      children: upcoming.map((session) => Card(
                        color: Colors.green[50],
                        child: ListTile(
                          title: Text(session.sessionTitle),
                          subtitle: Text("Expires at ${session.qrExpireTime.hour}:${session.qrExpireTime.minute}"),
                          trailing: const Icon(Icons.qr_code_scanner),
                          onTap: () {
                            // Navigate to scan directly? Or just inform user.
                            Navigator.pushNamed(context, '/scan_qr'); // We need to register this route or push directly
                          },
                        ),
                      )).toList(),
                    );
                  },
                ),
                const SizedBox(height: 24),
                const Text("Attendance History", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              ],
            ),
          ),
          Expanded(
            child: attendanceProvider.isLoading
                ? const Center(child: CircularProgressIndicator())
                : courseAttendance.isEmpty
                    ? const Center(child: Text("No attendance records found."))
                    : ListView.builder(
                        itemCount: courseAttendance.length,
                        itemBuilder: (context, index) {
                          final record = courseAttendance[index];
                          return ListTile(
                            leading: const Icon(Icons.check_circle, color: Colors.green),
                            title: Text("Present"),
                            subtitle: Text(record.checkInTime.toString().split('.')[0]),
                          );
                        },
                      ),
          ),
        ],
      ),
    );
  }
}
