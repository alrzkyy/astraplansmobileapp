import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:glass_kit/glass_kit.dart';
import 'package:go_router/go_router.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:studdyappv2/features/video_tasks/data/models/video_task_model.dart';
import 'package:google_fonts/google_fonts.dart';

class VideoTaskListScreen extends ConsumerStatefulWidget {
  const VideoTaskListScreen({super.key});

  @override
  ConsumerState<VideoTaskListScreen> createState() =>
      _VideoTaskListScreenState();
}

class _VideoTaskListScreenState extends ConsumerState<VideoTaskListScreen>
    with SingleTickerProviderStateMixin {
  List<VideoTask> _allTasks = [];
  List<VideoTask> _filteredTasks = [];
  bool _isLoading = true;
  late TabController _tabController;

  final List<String> _subjects = [
    'All',
    'Mathematics',
    'Physics',
    'Chemistry',
    'History',
    'English',
    'Japan',
  ];

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: _subjects.length, vsync: this);
    _tabController.addListener(_onTabChanged);
    _loadTasks();
  }

  @override
  void dispose() {
    _tabController.removeListener(_onTabChanged);
    _tabController.dispose();
    super.dispose();
  }

  void _onTabChanged() {
    if (_tabController.indexIsChanging) return;
    _filterTasks();
  }

  void _filterTasks() {
    final selectedSubject = _subjects[_tabController.index];
    setState(() {
      if (selectedSubject == 'All') {
        _filteredTasks = List.from(_allTasks);
      } else {
        _filteredTasks = _allTasks
            .where((task) => task.subject == selectedSubject)
            .toList();
      }
    });
  }

  Future<void> _loadTasks() async {
    setState(() => _isLoading = true);

    try {
      // Try to load from Supabase (assuming 'subject' column exists or is ignored if selecting json maps)
      // If the table schema doesn't match, this might error out or return partial data.
      // For now, if Supabase fails (likely due to missing column), we fall back to mock.
      final response = await Supabase.instance.client
          .from('video_tasks')
          .select()
          .order('created_at', ascending: false);

      final tasks = (response as List)
          .map((json) => VideoTask.fromJson(json))
          .toList();

      if (mounted) {
        setState(() {
          _allTasks = tasks;
          _isLoading = false;
          _filterTasks(); // Filter after loading
        });
      }
    } catch (e) {
      // Fallback to mock data
      if (mounted) {
        setState(() {
          _allTasks = _getMockTasks();
          _isLoading = false;
          _filterTasks();
        });
      }
    }
  }

  List<VideoTask> _getMockTasks() {
    return [
      // Mathematics
      VideoTask(
        id: '1',
        title: 'Calculus Intro',
        videoUrl:
            'https://cdn.pixabay.com/video/2023/09/24/182082-867807090_large.mp4',
        description: 'Introduction to calculus derivatives.',
        xpReward: 60,
        subject: 'Mathematics',
      ),
      VideoTask(
        id: '2',
        title: 'Linear Algebra',
        videoUrl:
            'https://cdn.pixabay.com/video/2023/09/24/182082-867807090_large.mp4',
        description: 'Matrices and vectors explained.',
        xpReward: 50,
        subject: 'Mathematics',
      ),

      // Physics
      VideoTask(
        id: '3',
        title: 'Quantum Basics',
        videoUrl:
            'https://cdn.pixabay.com/video/2024/02/09/199958-911694865_large.mp4',
        description: 'Learn quantum physics basics.',
        xpReward: 50,
        subject: 'Physics',
      ),
      VideoTask(
        id: '4',
        title: 'Newton\'s Laws',
        videoUrl:
            'https://cdn.pixabay.com/video/2024/02/09/199958-911694865_large.mp4',
        description: 'Motion and forces.',
        xpReward: 40,
        subject: 'Physics',
      ),

      // Chemistry
      VideoTask(
        id: '5',
        title: 'Chemical Bonding',
        videoUrl:
            'https://cdn.pixabay.com/video/2023/10/26/186638-878456363_large.mp4',
        description: 'Ionic and Covalent bonds.',
        xpReward: 40,
        subject: 'Chemistry',
      ),
      VideoTask(
        id: '6',
        title: 'Periodic Table',
        videoUrl:
            'https://cdn.pixabay.com/video/2023/10/26/186638-878456363_large.mp4',
        description: 'Understanding the elements.',
        xpReward: 30,
        subject: 'Chemistry',
      ),

      // History
      VideoTask(
        id: '7',
        title: 'World War II',
        videoUrl:
            'https://cdn.pixabay.com/video/2023/10/26/186638-878456363_large.mp4',
        description: 'Key events of WWII.',
        xpReward: 50,
        subject: 'History',
      ),
      VideoTask(
        id: '8',
        title: 'Ancient Rome',
        videoUrl:
            'https://cdn.pixabay.com/video/2023/10/26/186638-878456363_large.mp4',
        description: 'Rise and fall of the empire.',
        xpReward: 45,
        subject: 'History',
      ),

      // English
      VideoTask(
        id: '9',
        title: 'Grammar Essentials',
        videoUrl:
            'https://cdn.pixabay.com/video/2023/09/24/182082-867807090_large.mp4',
        description: 'Mastering tenses and verbs.',
        xpReward: 30,
        subject: 'English',
      ),
      VideoTask(
        id: '10',
        title: 'Shakespeare',
        videoUrl:
            'https://cdn.pixabay.com/video/2023/09/24/182082-867807090_large.mp4',
        description: 'Introduction to Hamlet.',
        xpReward: 40,
        subject: 'English',
      ),

      // Japan
      VideoTask(
        id: '11',
        title: 'Hiragana Basics',
        videoUrl:
            'https://cdn.pixabay.com/video/2023/09/24/182082-867807090_large.mp4',
        description: 'Learn the Japanese alphabet.',
        xpReward: 35,
        subject: 'Japan',
      ),
      VideoTask(
        id: '12',
        title: 'Kanji for Beginners',
        videoUrl:
            'https://cdn.pixabay.com/video/2023/09/24/182082-867807090_large.mp4',
        description: 'Common Kanji characters.',
        xpReward: 50,
        subject: 'Japan',
      ),
    ];
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        title: Text(
          'Video Library',
          style: GoogleFonts.poppins(
            color: Colors.white,
            fontWeight: FontWeight.bold,
          ),
        ),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(50),
          child: Container(
            height: 50,
            color: Colors.black, // Background for tabs
            child: TabBar(
              controller: _tabController,
              isScrollable: true,
              indicatorColor: Colors.blueAccent,
              labelColor: Colors.white,
              unselectedLabelColor: Colors.white54,
              labelStyle: GoogleFonts.poppins(fontWeight: FontWeight.bold),
              tabs: _subjects.map((subject) => Tab(text: subject)).toList(),
            ),
          ),
        ),
      ),
      body: _isLoading
          ? const Center(
              child: CircularProgressIndicator(color: Colors.blueAccent),
            )
          : _filteredTasks.isEmpty
          ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.video_library_outlined,
                    size: 60,
                    color: Colors.white24,
                  ),
                  const SizedBox(height: 16),
                  Text(
                    "No videos found for ${_subjects[_tabController.index]}",
                    style: GoogleFonts.poppins(color: Colors.white54),
                  ),
                ],
              ),
            )
          : Padding(
              padding: const EdgeInsets.all(16.0),
              child: GridView.builder(
                gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: MediaQuery.of(context).size.width > 600
                      ? 3
                      : 1,
                  childAspectRatio: 2.5,
                  crossAxisSpacing: 16,
                  mainAxisSpacing: 16,
                ),
                itemCount: _filteredTasks.length,
                itemBuilder: (context, index) {
                  final task = _filteredTasks[index];
                  return GestureDetector(
                    onTap: () async {
                      final result = await context.push(
                        '/video-player',
                        extra: task,
                      );
                      if (result != null) {
                        _loadTasks(); // Refresh list to update XP/Completed status
                      }
                    },
                    child: GlassContainer.clearGlass(
                      height: 100,
                      width: double.infinity,
                      borderRadius: BorderRadius.circular(16),
                      borderColor: task.isCompleted
                          ? Colors.greenAccent
                          : Colors.white24,
                      child: Padding(
                        padding: const EdgeInsets.all(16.0),
                        child: Row(
                          children: [
                            Stack(
                              alignment: Alignment.center,
                              children: [
                                Container(
                                  width: 60,
                                  height: 60,
                                  decoration: BoxDecoration(
                                    color: Colors.black54,
                                    borderRadius: BorderRadius.circular(8),
                                    image: DecorationImage(
                                      image: const AssetImage(
                                        'assets/images/placeholder.png',
                                      ), // Placeholder or thumb if we had it
                                      fit: BoxFit.cover,
                                      opacity: 0.6,
                                    ),
                                  ),
                                ),
                                Icon(
                                  task.isCompleted
                                      ? Icons.check_circle
                                      : Icons.play_circle_fill,
                                  color: task.isCompleted
                                      ? Colors.greenAccent
                                      : Colors.white,
                                  size: 30,
                                ),
                              ],
                            ),
                            const SizedBox(width: 16),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Text(
                                    task.title,
                                    style: GoogleFonts.poppins(
                                      color: Colors.white,
                                      fontSize: 16,
                                      fontWeight: FontWeight.bold,
                                    ),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    task.subject,
                                    style: GoogleFonts.poppins(
                                      color: Colors.blueAccent,
                                      fontSize: 12,
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                  Text(
                                    "${task.xpReward} XP",
                                    style: GoogleFonts.poppins(
                                      color: Colors.white70,
                                      fontSize: 12,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
    );
  }
}
