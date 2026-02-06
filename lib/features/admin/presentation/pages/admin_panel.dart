import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:go_router/go_router.dart';
import 'package:studdyappv2/core/services/notification_service.dart';

class AdminPanel extends ConsumerStatefulWidget {
  const AdminPanel({super.key});

  @override
  ConsumerState<AdminPanel> createState() => _AdminPanelState();
}

class _AdminPanelState extends ConsumerState<AdminPanel> {
  final _formKey = GlobalKey<FormState>();

  // Subject fields
  final _subjectNameController = TextEditingController();
  final _subjectDescController = TextEditingController();
  final _subjectCategoryController = TextEditingController();
  final _broadcastTitleController = TextEditingController();
  final _broadcastMessageController = TextEditingController();

  int _selectedTab = 0; // 0: Subject, 1: Broadcast, 2: Users

  @override
  void initState() {
    super.initState();
    _checkAccess();
  }

  Future<void> _checkAccess() async {
    final user = Supabase.instance.client.auth.currentUser;
    if (user != null) {
      final data = await Supabase.instance.client
          .from('profiles')
          .select('role')
          .eq('id', user.id)
          .single();

      if (mounted) {
        final role = data['role'] as String? ?? 'Student';
        if (role != 'Owner') {
          context.pop(); // Double safety
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Akses Dibatalkan: Fitur khusus Pemilik Aplikasi'),
              backgroundColor: Colors.red,
            ),
          );
        }
      }
    }
  }

  @override
  void dispose() {
    _subjectNameController.dispose();
    _subjectDescController.dispose();
    _subjectCategoryController.dispose();
    _broadcastTitleController.dispose();
    _broadcastMessageController.dispose();
    super.dispose();
  }

  Future<void> _saveSubject() async {
    if (_subjectNameController.text.isEmpty) return;
    try {
      await Supabase.instance.client.from('subjects').insert({
        'name': _subjectNameController.text,
        'description': _subjectDescController.text,
        'summary': _subjectDescController.text, // Sync description to summary
        'category': _subjectCategoryController.text.isEmpty
            ? 'General'
            : _subjectCategoryController.text,
        'created_at': DateTime.now().toIso8601String(),
      });
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Subject ${_subjectNameController.text.toString()} saved!',
            ),
          ),
        );
        _subjectNameController.clear();
        _subjectDescController.clear();
        _subjectCategoryController.clear();
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Error: $e')));
      }
    }
  }

  Future<void> _sendBroadcast() async {
    if (_broadcastTitleController.text.isEmpty ||
        _broadcastMessageController.text.isEmpty) {
      return;
    }

    try {
      await Supabase.instance.client.from('announcements').insert({
        'title': _broadcastTitleController.text,
        'message': _broadcastMessageController.text,
        'created_at': DateTime.now().toIso8601String(),
      });

      if (mounted) {
        // Trigger OneSignal Push Notification
        await NotificationService().sendGlobalNotification(
          _broadcastTitleController.text,
          _broadcastMessageController.text,
        );

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Broadcast ${_broadcastTitleController.text.toString()} sent successfully!',
            ),
          ),
        );
        _broadcastTitleController.clear();
        _broadcastMessageController.clear();
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Error: $e')));
      }
    }
  }

  Future<void> _showNotificationDialog() async {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: const Color(0xFF1E1E2C),
        title: Text(
          'Kirim Notifikasi Baru',
          style: GoogleFonts.poppins(
            color: Colors.white,
            fontWeight: FontWeight.bold,
          ),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextFormField(
              controller: _broadcastTitleController,
              style: const TextStyle(color: Colors.white),
              decoration: _inputDecoration('Judul Notifikasi'),
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _broadcastMessageController,
              style: const TextStyle(color: Colors.white),
              maxLines: 3,
              decoration: _inputDecoration('Pesan Notifikasi'),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Batal', style: TextStyle(color: Colors.white54)),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              _sendBroadcast();
            },
            style: ElevatedButton.styleFrom(backgroundColor: Colors.orange),
            child: const Text(
              'Kirim Sekarang',
              style: TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _updateUserRole(String userId, String newRole) async {
    try {
      await Supabase.instance.client
          .from('profiles')
          .update({'role': newRole})
          .eq('id', userId);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('User role updated to ${newRole.toString()}')),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error updating role: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        title: Text(
          'Admin Panel',
          style: GoogleFonts.poppins(fontWeight: FontWeight.bold),
        ),
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: [
                    _buildTabButton("Subject", 0),
                    const SizedBox(width: 12),
                    _buildTabButton("Broadcast", 1),
                    const SizedBox(width: 12),
                    _buildTabButton("Users", 2),
                  ],
                ),
              ),
              const SizedBox(height: 30),

              if (_selectedTab == 0) ...[
                Text(
                  'Create Subject',
                  style: GoogleFonts.poppins(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 20),
                TextFormField(
                  controller: _subjectNameController,
                  style: const TextStyle(color: Colors.white),
                  decoration: _inputDecoration('Subject Name'),
                  validator: (val) => val?.isEmpty ?? true ? 'Required' : null,
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _subjectDescController,
                  style: const TextStyle(color: Colors.white),
                  maxLines: 3,
                  decoration: _inputDecoration('Description / Summary'),
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _subjectCategoryController,
                  style: const TextStyle(color: Colors.white),
                  decoration: _inputDecoration(
                    'Category (e.g. Matematika, Fisika)',
                  ),
                ),
                const SizedBox(height: 24),
                _buildActionButton('Save Subject', _saveSubject),
              ] else if (_selectedTab == 1) ...[
                Text(
                  'Broadcast System',
                  style: GoogleFonts.poppins(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 20),
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.05),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: Colors.white10),
                  ),
                  child: Column(
                    children: [
                      const Icon(
                        Icons.notifications_active_outlined,
                        size: 50,
                        color: Colors.orange,
                      ),
                      const SizedBox(height: 16),
                      Text(
                        'Gunakan fitur ini untuk mengirimkan notifikasi penting kepada seluruh pengguna aplikasi.',
                        textAlign: TextAlign.center,
                        style: GoogleFonts.poppins(
                          color: Colors.white70,
                          fontSize: 13,
                        ),
                      ),
                      const SizedBox(height: 24),
                      _buildActionButton(
                        'Kirim Notifikasi ke Semua User',
                        _showNotificationDialog,
                        color: Colors.orange,
                      ),
                    ],
                  ),
                ),
              ] else ...[
                Text(
                  'User Management',
                  style: GoogleFonts.poppins(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 20),
                StreamBuilder<List<Map<String, dynamic>>>(
                  stream: Supabase.instance.client
                      .from('profiles')
                      .stream(primaryKey: ['id'])
                      .order('full_name', ascending: true),
                  builder: (context, snapshot) {
                    if (snapshot.connectionState == ConnectionState.waiting) {
                      return const Center(child: CircularProgressIndicator());
                    }
                    if (snapshot.hasError) {
                      return Text(
                        'Error: ${snapshot.error}',
                        style: const TextStyle(color: Colors.red),
                      );
                    }

                    final users = snapshot.data ?? [];

                    if (users.isEmpty) {
                      return const Center(
                        child: Text(
                          'No users found.',
                          style: TextStyle(color: Colors.white54),
                        ),
                      );
                    }

                    return ListView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: users.length,
                      itemBuilder: (context, index) {
                        final user = users[index];
                        final role = user['role'] as String? ?? 'Student';
                        final email = user['email'] as String? ?? 'No Email';
                        final name = user['full_name'] as String? ?? 'Unknown';

                        return Container(
                          margin: const EdgeInsets.only(bottom: 12),
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.05),
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: Colors.white10),
                          ),
                          child: Row(
                            children: [
                              CircleAvatar(
                                backgroundColor: Colors.blueAccent.withValues(
                                  alpha: 0.2,
                                ),
                                child: Text(
                                  name.isNotEmpty ? name[0].toUpperCase() : '?',
                                  style: const TextStyle(
                                    color: Colors.blueAccent,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      name,
                                      style: const TextStyle(
                                        color: Colors.white,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                    Text(
                                      email,
                                      style: const TextStyle(
                                        color: Colors.white54,
                                        fontSize: 12,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              DropdownButton<String>(
                                value:
                                    [
                                      'Student',
                                      'Expert',
                                      'Owner',
                                    ].contains(role)
                                    ? role
                                    : 'Student',
                                dropdownColor: Colors.grey[900],
                                style: const TextStyle(color: Colors.white),
                                underline: Container(),
                                icon: const Icon(
                                  Icons.arrow_drop_down,
                                  color: Colors.blueAccent,
                                ),
                                items: ['Student', 'Expert', 'Owner'].map((
                                  String value,
                                ) {
                                  return DropdownMenuItem<String>(
                                    value: value,
                                    child: Text(value),
                                  );
                                }).toList(),
                                onChanged: (String? newValue) {
                                  if (newValue != null && newValue != role) {
                                    _updateUserRole(user['id'], newValue);
                                  }
                                },
                              ),
                            ],
                          ),
                        );
                      },
                    );
                  },
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTabButton(String label, int index) {
    final active = _selectedTab == index;
    return GestureDetector(
      onTap: () => setState(() => _selectedTab = index),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
        decoration: BoxDecoration(
          color: active ? Colors.blue : Colors.white10,
          borderRadius: BorderRadius.circular(25),
        ),
        child: Text(
          label,
          style: GoogleFonts.poppins(
            color: active ? Colors.white : Colors.white54,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }

  InputDecoration _inputDecoration(String label) {
    return InputDecoration(
      labelText: label,
      labelStyle: const TextStyle(color: Colors.white70),
      filled: true,
      fillColor: Colors.white.withValues(alpha: 0.05),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(15),
        borderSide: BorderSide.none,
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(15),
        borderSide: BorderSide.none,
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(15),
        borderSide: const BorderSide(color: Colors.blue),
      ),
    );
  }

  Widget _buildActionButton(
    String label,
    VoidCallback onPressed, {
    Color color = Colors.blue,
  }) {
    return SizedBox(
      width: double.infinity,
      height: 55,
      child: ElevatedButton(
        onPressed: onPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: color,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(15),
          ),
        ),
        child: Text(
          label,
          style: GoogleFonts.poppins(
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
      ),
    );
  }
}
