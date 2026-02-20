import 'package:flutter/material.dart';
import '../../models/course_model.dart';
import '../../models/session.dart';
import '../../providers/course_provider.dart';
import '../../providers/auth_provider.dart';
import 'package:provider/provider.dart';
import 'session_detail_screen.dart';

class CourseSessionsScreen extends StatefulWidget {
  final CourseModel course;

  const CourseSessionsScreen({super.key, required this.course});

  @override
  State<CourseSessionsScreen> createState() => _CourseSessionsScreenState();
}

class _CourseSessionsScreenState extends State<CourseSessionsScreen> {
  final TextEditingController _sessionTitleController = TextEditingController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<CourseProvider>(context, listen: false)
          .fetchSessions(widget.course.id!.toHexString());
    });
  }

  void _createSession() async {
    final title = await showDialog<String>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('New Session'),
          content: TextField(
            controller: _sessionTitleController,
            decoration: const InputDecoration(labelText: 'Session Title'),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () => Navigator.pop(context, _sessionTitleController.text),
              child: const Text('Create'),
            ),
          ],
        );
      },
    );

    if (title != null && title.isNotEmpty) {
      final session = SessionModel(
        courseId: widget.course.id!.toHexString(),
        instructorId: Provider.of<AuthProvider>(context, listen: false).currentUser!.id!.toHexString(),
        sessionTitle: title,
        date: DateTime.now(),
        startTime: TimeOfDay.now().format(context),
        endTime: TimeOfDay.now().replacing(hour: TimeOfDay.now().hour + 1).format(context),
        qrCodeData: DateTime.now().toIso8601String(), // Simple QR data
        qrExpireTime: DateTime.now().add(const Duration(minutes: 15)),
        status: 'active',
      );

      await Provider.of<CourseProvider>(context, listen: false).createSession(session);
    }
  }

  @override
  Widget build(BuildContext context) {
    final courseProvider = Provider.of<CourseProvider>(context);

    return Scaffold(
      appBar: AppBar(title: Text(widget.course.courseName)),
      floatingActionButton: FloatingActionButton(
        onPressed: _createSession,
        child: const Icon(Icons.add),
      ),
      body: courseProvider.isLoading
          ? const Center(child: CircularProgressIndicator())
          : courseProvider.sessions.isEmpty
              ? const Center(child: Text("No sessions yet."))
              : ListView.builder(
                  itemCount: courseProvider.sessions.length,
                  itemBuilder: (context, index) {
                    final session = courseProvider.sessions[index];
                    return ListTile(
                      title: Text(session.sessionTitle),
                      subtitle: Text(session.date.toString().split(' ')[0]),
                      trailing: session.status == 'active'
                          ? const Icon(Icons.qr_code, color: Colors.green)
                          : const Icon(Icons.done_all),
                      onTap: () {
                        // Navigate to QR display or attendance list
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => SessionDetailScreen(session: session),
                          ),
                        );
                      },
                    );
                  },
                ),
    );
  }
}
