import 'package:flutter/material.dart';
import '../../models/session.dart';
import '../../providers/attendance_provider.dart';
import 'package:provider/provider.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'dart:async';

class SessionDetailScreen extends StatefulWidget {
  final SessionModel session;

  const SessionDetailScreen({super.key, required this.session});

  @override
  State<SessionDetailScreen> createState() => _SessionDetailScreenState();
}

class _SessionDetailScreenState extends State<SessionDetailScreen> {
  Timer? _timer;
  late SessionModel _session;

  @override
  void initState() {
    super.initState();
    _session = widget.session;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<AttendanceProvider>(context, listen: false)
          .fetchSessionAttendance(_session.id!.toHexString());
    });
    
    // Auto refresh attendance list every 5 seconds
    _timer = Timer.periodic(const Duration(seconds: 5), (timer) {
      if (mounted) {
        Provider.of<AttendanceProvider>(context, listen: false)
            .fetchSessionAttendance(_session.id!.toHexString());
      }
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final attendanceProvider = Provider.of<AttendanceProvider>(context);
    final isExpired = DateTime.now().isAfter(_session.qrExpireTime);

    return Scaffold(
      appBar: AppBar(title: Text(_session.sessionTitle)),
      body: DefaultTabController(
        length: 2,
        child: Column(
          children: [
            const TabBar(tabs: [
              Tab(icon: Icon(Icons.qr_code), text: "QR Code"),
              Tab(icon: Icon(Icons.list), text: "Attendance List"),
            ]),
            Expanded(
              child: TabBarView(
                children: [
                  // QR Code Tab
                  Center(
                    child: isExpired
                        ? const Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(Icons.timer_off, size: 64, color: Colors.grey),
                              SizedBox(height: 16),
                              Text("Session Expired", style: TextStyle(fontSize: 24)),
                            ],
                          )
                        : Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              QrImageView(
                                data: _session.id!.toHexString(), // Use Session ID as QR data
                                version: QrVersions.auto,
                                size: 280,
                              ),
                              const SizedBox(height: 16),
                              Text("Scan to mark attendance",
                                  style: Theme.of(context).textTheme.headlineSmall),
                              const SizedBox(height: 8),
                              Text("Expires at: ${_session.qrExpireTime.hour}:${_session.qrExpireTime.minute}"),
                            ],
                          ),
                  ),

                  // Attendance List Tab
                  attendanceProvider.isLoading
                      ? const Center(child: CircularProgressIndicator())
                      : attendanceProvider.attendances.isEmpty
                          ? const Center(child: Text("No attendance recorded yet."))
                          : ListView.builder(
                              itemCount: attendanceProvider.attendances.length,
                              itemBuilder: (context, index) {
                                final attendance = attendanceProvider.attendances[index];
                                return ListTile(
                                  leading: CircleAvatar(child: Text("${index + 1}")),
                                  title: Text("Student ID: ${attendance.studentId}"), // Should fetch name
                                  subtitle: Text("Time: ${attendance.checkInTime.hour}:${attendance.checkInTime.minute}"),
                                  trailing: const Icon(Icons.check_circle, color: Colors.green),
                                );
                              },
                            ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
