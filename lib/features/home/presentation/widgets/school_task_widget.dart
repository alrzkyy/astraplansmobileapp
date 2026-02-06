import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'dart:async';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:studdyappv2/features/home/data/models/school_task.dart';
import 'package:studdyappv2/core/services/notification_service.dart';
import 'package:timezone/timezone.dart' as tz;

class SchoolTaskWidget extends StatefulWidget {
  const SchoolTaskWidget({super.key});

  @override
  State<SchoolTaskWidget> createState() => _SchoolTaskWidgetState();
}

class _SchoolTaskWidgetState extends State<SchoolTaskWidget> {
  late Stream<tz.TZDateTime> _timerStream;
  final _supabase = Supabase.instance.client;

  @override
  void initState() {
    super.initState();
    final jakarta = tz.getLocation('Asia/Jakarta');
    _timerStream = Stream.periodic(
      const Duration(seconds: 1),
      (_) => tz.TZDateTime.now(jakarta),
    ).asBroadcastStream();
  }

  Future<void> _addTask() async {
    final subjectController = TextEditingController();
    final infoController = TextEditingController();
    final jakarta = tz.getLocation('Asia/Jakarta');
    DateTime? selectedDate;

    await showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: const Color(0xFF1E1E1E),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text(
          "Tambah Deadline Baru",
          style: GoogleFonts.poppins(
            color: Colors.white,
            fontWeight: FontWeight.bold,
          ),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: subjectController,
              style: const TextStyle(color: Colors.white),
              decoration: InputDecoration(
                labelText: "Nama Mapel",
                labelStyle: const TextStyle(color: Colors.white54),
                filled: true,
                fillColor: Colors.black26,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: infoController,
              style: const TextStyle(color: Colors.white),
              decoration: InputDecoration(
                labelText: "Info Tugas",
                labelStyle: const TextStyle(color: Colors.white54),
                filled: true,
                fillColor: Colors.black26,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
            const SizedBox(height: 20),
            ElevatedButton.icon(
              onPressed: () async {
                final now = tz.TZDateTime.now(jakarta);
                final date = await showDatePicker(
                  context: context,
                  initialDate: now,
                  firstDate: now,
                  lastDate: now.add(const Duration(days: 365)),
                );
                if (date != null) {
                  final time = await showTimePicker(
                    context: context,
                    initialTime: TimeOfDay.fromDateTime(now),
                  );
                  if (time != null) {
                    selectedDate = tz.TZDateTime(
                      jakarta,
                      date.year,
                      date.month,
                      date.day,
                      time.hour,
                      time.minute,
                    );
                  }
                }
              },
              icon: const Icon(Icons.event),
              label: const Text("Pilih Deadline"),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.blueAccent.withValues(alpha: 0.2),
                foregroundColor: Colors.blueAccent,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text("Batal", style: TextStyle(color: Colors.white54)),
          ),
          ElevatedButton(
            onPressed: () async {
              final subject = subjectController.text.trim();
              final info = infoController.text.trim();
              if (subject.isEmpty) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text("Nama mapel tidak boleh kosong!"),
                  ),
                );
                return;
              }
              if (selectedDate == null) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text("Pilih tanggal deadline dulu Bre!"),
                  ),
                );
                return;
              }

              try {
                final userId = _supabase.auth.currentUser?.id;
                if (userId == null) {
                  throw Exception("User ID not found. Mohon login ulang.");
                }

                final insertResponse = await _supabase
                    .from('school_schedule')
                    .insert({
                      'subject_name': subject,
                      'task_info': info,
                      'deadline': selectedDate!.toIso8601String(),
                      'user_id': userId,
                    })
                    .select()
                    .single();

                // Schedule Notifications
                final taskId =
                    int.tryParse(insertResponse['id'].toString()) ?? 0;
                await _NotificationService().scheduleDeadlineNotifications(
                  taskId: taskId,
                  taskTitle: subject,
                  deadline: selectedDate!,
                );

                if (mounted) {
                  Navigator.pop(ctx);
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(
                        "Tugas ${subject.toString()} berhasil ditambahkan!",
                      ),
                      backgroundColor: Colors.green,
                    ),
                  );
                }
              } catch (e) {
                debugPrint("Error adding task: $e");
                if (mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text("Gagal: $e"),
                      backgroundColor: Colors.redAccent,
                    ),
                  );
                }
              }
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.blueAccent,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            child: const Text("Simpan"),
          ),
        ],
      ),
    );
  }

  String _formatDuration(Duration duration) {
    if (duration.isNegative) return "EXPIRED";
    int days = duration.inDays;
    int hours = duration.inHours % 24;
    int minutes = duration.inMinutes % 60;
    int seconds = duration.inSeconds % 60;

    if (days > 0) return "${days}h ${hours}j";

    // For tasks < 24h, use the requested format
    return "Mepet Bre! ${hours.toString().padLeft(2, '0')}:${minutes.toString().padLeft(2, '0')}:${seconds.toString().padLeft(2, '0')}";
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: Colors.white.withValues(alpha: 0.05)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                "School Deadlines",
                style: GoogleFonts.poppins(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
              IconButton(
                onPressed: _addTask,
                icon: const Icon(
                  Icons.add_circle,
                  color: Colors.blueAccent,
                  size: 24,
                ),
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints(),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Expanded(
            child: StreamBuilder<List<Map<String, dynamic>>>(
              stream: _supabase
                  .from('school_schedule')
                  .stream(primaryKey: ['id'])
                  .eq('user_id', _supabase.auth.currentUser?.id ?? '')
                  .order('deadline', ascending: true),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(
                    child: CircularProgressIndicator(strokeWidth: 2),
                  );
                }

                final jakarta = tz.getLocation('Asia/Jakarta');
                final now = tz.TZDateTime.now(jakarta);
                final tasks =
                    snapshot.data
                        ?.map((e) => SchoolTask.fromJson(e))
                        .where((task) => task.deadline.isAfter(now))
                        .toList() ??
                    [];

                if (tasks.isEmpty) {
                  return const Center(
                    child: Text(
                      "Santai, nggak ada tugas Bre! 🎉",
                      style: TextStyle(color: Colors.white30, fontSize: 12),
                    ),
                  );
                }

                return ListView.builder(
                  shrinkWrap: true,
                  padding: EdgeInsets.zero,
                  itemCount: tasks.length,
                  itemBuilder: (context, index) {
                    final task = tasks[index];
                    return StreamBuilder<DateTime>(
                      stream: _timerStream,
                      builder: (context, timerSnapshot) {
                        final now = timerSnapshot.data ?? DateTime.now();
                        final diff = task.deadline.difference(now);
                        final isUrgent = diff.inHours < 24 && !diff.isNegative;
                        final isExpired = diff.isNegative;

                        Widget timeWidget = Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: isExpired
                                ? Colors.white10
                                : (isUrgent
                                      ? Colors.redAccent.withValues(alpha: 0.2)
                                      : Colors.white10),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Text(
                            _formatDuration(diff),
                            style: TextStyle(
                              color: isExpired
                                  ? Colors.white30
                                  : (isUrgent
                                        ? Colors.redAccent
                                        : Colors.white70),
                              fontSize: 10,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        );

                        if (isUrgent) {
                          timeWidget = timeWidget
                              .animate(
                                onPlay: (controller) =>
                                    controller.repeat(reverse: true),
                              )
                              .shimmer(duration: 1000.ms, color: Colors.white30)
                              .fade(duration: 500.ms, begin: 0.7, end: 1.0);
                        }

                        return Container(
                          margin: const EdgeInsets.only(bottom: 8),
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            color: Colors.black26,
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(
                              color: isUrgent
                                  ? Colors.redAccent.withValues(alpha: 0.3)
                                  : Colors.transparent,
                            ),
                          ),
                          child: Row(
                            children: [
                              Container(
                                padding: const EdgeInsets.all(6),
                                decoration: BoxDecoration(
                                  color: isUrgent
                                      ? Colors.redAccent.withValues(alpha: 0.1)
                                      : Colors.blueAccent.withValues(
                                          alpha: 0.1,
                                        ),
                                  shape: BoxShape.circle,
                                ),
                                child: Icon(
                                  isExpired
                                      ? Icons.block
                                      : (isUrgent
                                            ? Icons.timer
                                            : Icons.calendar_today),
                                  color: isExpired
                                      ? Colors.white24
                                      : (isUrgent
                                            ? Colors.redAccent
                                            : Colors.blueAccent),
                                  size: 14,
                                ),
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      task.subjectName,
                                      style: TextStyle(
                                        color: isExpired
                                            ? Colors.white24
                                            : Colors.white,
                                        fontWeight: FontWeight.bold,
                                        fontSize: 12,
                                        decoration: isExpired
                                            ? TextDecoration.lineThrough
                                            : null,
                                      ),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                    if (task.taskInfo.isNotEmpty)
                                      Text(
                                        task.taskInfo,
                                        style: TextStyle(
                                          color: isExpired
                                              ? Colors.white12
                                              : Colors.white54,
                                          fontSize: 10,
                                        ),
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                    Text(
                                      DateFormat(
                                        'MMM dd, HH:mm',
                                      ).format(task.deadline),
                                      style: const TextStyle(
                                        color: Colors.white30,
                                        fontSize: 9,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(width: 6),
                              timeWidget,
                            ],
                          ),
                        );
                      },
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _NotificationService {
  final _service = NotificationService();
  Future<void> scheduleDeadlineNotifications({
    required int taskId,
    required String taskTitle,
    required DateTime deadline,
  }) async {
    await _service.scheduleDeadlineNotifications(
      taskId: taskId,
      taskTitle: taskTitle,
      deadline: deadline,
    );
  }
}
