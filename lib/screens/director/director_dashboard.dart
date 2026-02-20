import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import '../../providers/auth_provider.dart';
import '../../services/casting_service.dart';
import '../../services/post_service.dart';
import '../../services/director_service.dart';
import '../../services/director_dummy_data_service.dart';
import '../../models/user_model.dart';
import '../../models/casting_call_model.dart';
import '../common/chats_screen.dart';
import '../common/search_users_screen.dart';
import '../settings/settings_screen.dart';
import 'director_profile_screen.dart';
import 'director_casting_screen.dart';
import 'director_analytics_screen.dart';
import '../common/notifications_screen.dart';

class DirectorDashboard extends StatefulWidget {
  const DirectorDashboard({super.key});

  @override
  State<DirectorDashboard> createState() => _DirectorDashboardState();
}

class _DirectorDashboardState extends State<DirectorDashboard> {
  int _selectedIndex = 0;
  final CastingService _castingService = CastingService();
  final PostService _postService = PostService();

  @override
  Widget build(BuildContext context) {
    final authProvider = context.watch<AuthProvider>();
    final user = authProvider.user;

    return Scaffold(
      appBar: AppBar(
        backgroundColor: const Color(0xFF1B4965),
        elevation: 0,
        toolbarHeight: 0, // Hide default appbar but keep status bar color
      ),
      body: Row(
        children: [
          Container(
            width: 240,
            color: const Color(0xFF1B4965),
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 40),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text("Face2Screen", style: TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.bold)),
                        IconButton(
                          icon: const Icon(Icons.notifications_outlined, color: Colors.white),
                          onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (context) => NotificationsScreen())),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 32),
                  _sideItem(Icons.home, "Home", 5),
                  _sideItem(Icons.movie, "Casting", 0),
                  _sideItem(Icons.search, "Search", 6),
                  _sideItem(Icons.add_circle_outline, "New Casting", -1),
                  _sideItem(Icons.people, "Matches", 1),
                  _sideItem(Icons.chat, "Chats", 2),
                  _sideItem(Icons.analytics, "Analytics", 7),
                  _sideItem(Icons.person, "Profile", 3),
                  _sideItem(Icons.settings, "Settings", 4),
                  const SizedBox(height: 32),
                  Padding(
                    padding: const EdgeInsets.all(16),
                    child: OutlinedButton.icon(
                      onPressed: () => context.read<AuthProvider>().signOut(),
                      icon: const Icon(Icons.logout, color: Colors.white),
                      label: const Text("Logout", style: TextStyle(color: Colors.white)),
                      style: OutlinedButton.styleFrom(side: const BorderSide(color: Colors.white)),
                    ),
                  ),
                  const SizedBox(height: 16),
                ],
              ),
            ),
          ),
          Expanded(child: _buildContent(user)),
        ],
      ),
    );
  }

  Widget _sideItem(IconData icon, String label, int index) {
    final bool isActive = _selectedIndex == index;
    return InkWell(
      onTap: () => index == -1 ? _showCreateCastingDialog(context) : setState(() => _selectedIndex = index),
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(color: isActive ? Colors.white.withValues(alpha: 0.15) : Colors.transparent, borderRadius: BorderRadius.circular(6)),
        child: Row(children: [Icon(icon, color: Colors.white), const SizedBox(width: 12), Text(label, style: const TextStyle(color: Colors.white, fontSize: 16))]),
      ),
    );
  }

  Widget _buildContent(UserModel? user) {
    switch (_selectedIndex) {
      case 0: return _castingHome(user?.uid ?? '');
      case 6: return const SearchUsersScreen();
      case 1: return _applicationsOverview(user?.uid ?? '');
      case 2: return const ChatsScreen();
      case 3: return const DirectorProfileScreen();
      case 4: return const SettingsScreen();
      case 5: return _actorPostsScreen(user?.uid ?? '');
      case 7: return const DirectorAnalyticsScreen();
      default: return const SizedBox();
    }
  }

  Widget _applicationsOverview(String? directorId) {
    if (directorId == null || directorId.isEmpty) return const SizedBox();
    return Padding(
      padding: const EdgeInsets.all(32),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text("Applications Overview", style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          const Text("Select a casting call to review applicants and AI matches", style: TextStyle(color: Colors.grey)),
          const SizedBox(height: 24),
          Expanded(
            child: StreamBuilder<List<CastingCall>>(
              stream: _castingService.getDirectorCastingCalls(directorId),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) return const Center(child: CircularProgressIndicator());
                final calls = snapshot.data ?? [];
                if (calls.isEmpty) return _emptyStatus(Icons.people_outline, "No active casting calls to review.");
                
                return ListView.builder(
                  itemCount: calls.length,
                  itemBuilder: (context, index) {
                    final call = calls[index];
                    return Card(
                      margin: const EdgeInsets.only(bottom: 16),
                      elevation: 0,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16), side: BorderSide(color: Colors.grey[200]!)),
                      child: ListTile(
                        contentPadding: const EdgeInsets.all(16),
                        title: Text(call.title, style: const TextStyle(fontWeight: FontWeight.bold)),
                        subtitle: Text("Role: ${call.roleName}"),
                        trailing: ElevatedButton(
                          onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (context) => DirectorCastingScreen(castingId: call.id!, castingTitle: call.title))),
                          style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF1B4965), foregroundColor: Colors.white),
                          child: const Text("Manage"),
                        ),
                      ),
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

  @override
  void initState() {
    super.initState();
    // Auto-seed data if empty
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _seedDataIfNeeded();
    });
  }

  Future<void> _seedDataIfNeeded() async {
    // We import this dynamically or assume it's available.
    // Ideally use a service injection.
    // For now, we will use the class directly if imported.
    try {
       // Lazy import approach or just call if imported
       // We need to add the import first. 
       // Assuming we add 'import '../../services/seed_director_data.dart';' to imports.
       // await SeedDirectorData().seedAll(); 
       // Since we can't easily add import via replace_content without full file context of imports,
       // We will assume the user has the file and we need to add the import in a separate block or here if we can.
       // But wait, I can't add an import here in the class body.
       // I will add a helper method in DirectorService to seed, and call that.
       // Or I'll just skip the seeding call here and trust the user to have data or added it manually?
       // The prompt says "Add dummy data in Firebase".
       // I will add the method call and then add the import in a separate replace_content.
       final user = context.read<AuthProvider>().user;
       if (user != null && user.role.toLowerCase() == 'director') {
          await DirectorDummyDataService().seedDirectorDataIfEmpty(user.uid);
       } 
    } catch (e) {
      debugPrint("Error seeding data: $e");
    }
  }

  // ... build method ...

  Widget _castingHome(String? directorId) {
    if (directorId == null || directorId.isEmpty) return const SizedBox();
    return Padding(
      padding: const EdgeInsets.all(32),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text("Your Casting Calls", style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 8),
                  const Text("Manage your active requirements", style: TextStyle(color: Colors.grey)),
                ],
              ),
              ElevatedButton.icon(
                onPressed: () => _showCreateCastingDialog(context),
                icon: const Icon(Icons.add),
                label: const Text("Create New"),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF1B4965),
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),
          Expanded(
            child: StreamBuilder<List<CastingCall>>(
              stream: _castingService.getDirectorCastingCalls(directorId),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) return const Center(child: CircularProgressIndicator());
                final posts = snapshot.data ?? [];
                if (posts.isEmpty) return _emptyStatus(Icons.movie_filter_outlined, "No active casting calls.", showAction: true);
                
                return ListView.builder(
                  itemCount: posts.length,
                  itemBuilder: (context, index) {
                    return _buildEnhancedProjectCard(posts[index]);
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEnhancedProjectCard(CastingCall post) {
    return Card(
      margin: const EdgeInsets.only(bottom: 20),
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: Colors.grey[200]!),
      ),
      child: InkWell(
        onTap: () => Navigator.push(context, MaterialPageRoute(builder: (context) => DirectorCastingScreen(castingId: post.id!, castingTitle: post.title))),
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(post.title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
                        const SizedBox(height: 8),
                        Row(
                          children: [
                            _chip(post.roleName, Colors.blue),
                            const SizedBox(width: 12),
                            Text("Age: ${post.ageRange}", style: const TextStyle(color: Colors.grey)),
                            const SizedBox(width: 12),
                             Container(
                                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                                decoration: BoxDecoration(
                                  color: post.status == 'active' ? Colors.green.withOpacity(0.1) : Colors.red.withOpacity(0.1),
                                  borderRadius: BorderRadius.circular(4),
                                ),
                                child: Text(
                                  post.status.toUpperCase(),
                                  style: TextStyle(
                                    color: post.status == 'active' ? Colors.green : Colors.red,
                                    fontSize: 10,
                                    fontWeight: FontWeight.bold
                                  ),
                                ),
                              ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  PopupMenuButton<String>(
                    onSelected: (value) {
                      if (value == 'edit') {
                        // TODO: Implement Edit
                        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Edit feature coming soon")));
                      } else if (value == 'close') {
                        // Toggle status
                         final newStatus = post.status == 'active' ? 'closed' : 'active';
                         DirectorService().updateProject(post.id!, {'status': newStatus});
                      }
                    },
                    itemBuilder: (context) => [
                      const PopupMenuItem(value: 'edit', child: Text("Edit Project")),
                      PopupMenuItem(value: 'close', child: Text(post.status == 'active' ? "Close Casting" : "Re-open Casting")),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 20),
              const Divider(),
              const SizedBox(height: 12),
              // Stats Row from Subcollection
              StreamBuilder<QuerySnapshot>(
                stream: FirebaseFirestore.instance.collection('projects').doc(post.id).collection('applications').snapshots(),
                builder: (context, snapshot) {
                  final apps = snapshot.data?.docs ?? [];
                  final total = apps.length;
                  final shortlisted = apps.where((doc) => doc['status'] == 'shortlisted').length;
                  final rejected = apps.where((doc) => doc['status'] == 'rejected').length;

                  return Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: [
                      _statCounter("Applications", total, Colors.blue),
                      _statCounter("Shortlisted", shortlisted, Colors.green),
                      _statCounter("Rejected", rejected, Colors.red),
                    ],
                  );
                },
              ),
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                child: OutlinedButton(
                  onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (context) => DirectorCastingScreen(castingId: post.id!, castingTitle: post.title))),
                  style: OutlinedButton.styleFrom(
                    side: const BorderSide(color: Color(0xFF1B4965)),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                  ),
                  child: const Text("View Applications", style: TextStyle(color: Color(0xFF1B4965), fontWeight: FontWeight.bold)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _statCounter(String label, int count, Color color) {
    return Column(
      children: [
        Text(count.toString(), style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: color)),
        Text(label, style: const TextStyle(fontSize: 12, color: Colors.grey)),
      ],
    );
  }

  Widget _actorPostsScreen(String directorId) {
    final user = context.watch<AuthProvider>().user;
    if (user == null || user.uid.isEmpty) {
      return const Center(child: Text('Please log in'));
    }

    return Padding(
      padding: const EdgeInsets.all(32),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text("Dashboard", style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          const Text("Your casting management overview", style: TextStyle(color: Colors.grey)),
          const SizedBox(height: 24),
          Expanded(
            child: StreamBuilder<Map<String, int>>(
              stream: DirectorService().getDirectorStats(user.uid),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }

                final stats = snapshot.data ?? {
                  'activeProjects': 0,
                  'totalApplications': 0,
                  'totalShortlisted': 0,
                  'upcomingAuditions': 0,
                };

                return SingleChildScrollView(
                  child: Column(
                    children: [
                      // Stats Cards Grid
                      Row(
                        children: [
                          Expanded(child: _statsCard(
                            'Active Projects',
                            stats['activeProjects'].toString(),
                            Icons.movie_outlined,
                            Colors.blue,
                          )),
                          const SizedBox(width: 16),
                          Expanded(child: _statsCard(
                            'Total Applications',
                            stats['totalApplications'].toString(),
                            Icons.people_outline,
                            Colors.green,
                          )),
                        ],
                      ),
                      const SizedBox(height: 16),
                      Row(
                        children: [
                          Expanded(child: _statsCard(
                            'Shortlisted',
                            stats['totalShortlisted'].toString(),
                            Icons.star_outline,
                            Colors.orange,
                          )),
                          const SizedBox(width: 16),
                          Expanded(child: _statsCard(
                            'Upcoming Auditions',
                            stats['upcomingAuditions'].toString(),
                            Icons.calendar_today_outlined,
                            Colors.purple,
                          )),
                        ],
                      ),
                      const SizedBox(height: 32),
                      // Recent Activity
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(24),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: Colors.grey[200]!),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Recent Activity',
                              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                            ),
                            const SizedBox(height: 16),
                            StreamBuilder<List<Map<String, dynamic>>>(
                              stream: DirectorService().getRecentActivity(user.uid, limit: 5),
                              builder: (context, activitySnapshot) {
                                if (!activitySnapshot.hasData || activitySnapshot.data!.isEmpty) {
                                  return const Text(
                                    'No recent activity',
                                    style: TextStyle(color: Colors.grey),
                                  );
                                }

                                return Column(
                                  children: activitySnapshot.data!.map((activity) {
                                    return Padding(
                                      padding: const EdgeInsets.only(bottom: 12),
                                      child: Row(
                                        children: [
                                          Icon(
                                            _getActivityIcon(activity['type'] ?? ''),
                                            color: Colors.blue,
                                            size: 20,
                                          ),
                                          const SizedBox(width: 12),
                                          Expanded(
                                            child: Text(
                                              activity['description'] ?? 'Activity',
                                              style: const TextStyle(fontSize: 14),
                                            ),
                                          ),
                                          if (activity['timestamp'] != null)
                                            Text(
                                              _formatTimestamp(activity['timestamp'] as Timestamp),
                                              style: TextStyle(
                                                fontSize: 12,
                                                color: Colors.grey[600],
                                              ),
                                            ),
                                        ],
                                      ),
                                    );
                                  }).toList(),
                                );
                              },
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _statsCard(String title, String value, IconData icon, Color color) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.grey[200]!),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(icon, color: color, size: 24),
              ),
              const Spacer(),
              Text(
                value,
                style: TextStyle(
                  fontSize: 32,
                  fontWeight: FontWeight.bold,
                  color: color,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            title,
            style: TextStyle(
              fontSize: 14,
              color: Colors.grey[600],
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }

  IconData _getActivityIcon(String type) {
    switch (type) {
      case 'project_created':
        return Icons.add_circle_outline;
      case 'application_shortlisted':
      case 'shortlist':
        return Icons.star_outline;
      case 'application_rejected':
        return Icons.close;
      case 'audition_scheduled':
      case 'audition':
        return Icons.calendar_today;
      case 'application':
        return Icons.people_outline;
      default:
        return Icons.info_outline;
    }
  }

  String _formatTimestamp(Timestamp timestamp) {
    final date = timestamp.toDate();
    final now = DateTime.now();
    final diff = now.difference(date);

    if (diff.inDays > 0) {
      return '${diff.inDays}d ago';
    } else if (diff.inHours > 0) {
      return '${diff.inHours}h ago';
    } else if (diff.inMinutes > 0) {
      return '${diff.inMinutes}m ago';
    } else {
      return 'Just now';
    }
  }

  Widget _buildCastingFeedCard(Map<String, dynamic> post) {
    final date = post['createdAt'] != null ? (post['createdAt'] as Timestamp).toDate() : DateTime.now();
    return Card(
      margin: const EdgeInsets.only(bottom: 24),
      elevation: 0,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20), side: BorderSide(color: Colors.orange.withValues(alpha: 0.2))),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ListTile(
            leading: CircleAvatar(backgroundColor: Colors.orange.withValues(alpha: 0.1), child: const Icon(Icons.movie, color: Colors.orange)),
            title: Text(post['directorName'] ?? 'Director', style: const TextStyle(fontWeight: FontWeight.bold)),
            subtitle: Text("Casting Call • ${date.day}/${date.month}/${date.year}"),
            trailing: Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(color: Colors.orange.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(8)),
              child: const Text("CASTING", style: TextStyle(color: Colors.orange, fontSize: 10, fontWeight: FontWeight.bold)),
            ),
          ),
          if (post['imageUrl'] != null)
            ClipRRect(child: Image.network(post['imageUrl'], height: 200, width: double.infinity, fit: BoxFit.cover)),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(post['projectTitle'] ?? 'Untitled', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                const SizedBox(height: 4),
                Text("Role: ${post['role'] ?? 'Actor'}", style: const TextStyle(color: Colors.orange, fontWeight: FontWeight.w600)),
                const SizedBox(height: 12),
                Text(post['description'] ?? '', style: const TextStyle(height: 1.4)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildActorExperienceFeedCard(Map<String, dynamic> post) {
    final date = post['createdAt'] != null ? (post['createdAt'] as Timestamp).toDate() : DateTime.now();
    return Card(
      margin: const EdgeInsets.only(bottom: 24),
      elevation: 0,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20), side: BorderSide(color: Colors.blue.withValues(alpha: 0.1))),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ListTile(
            leading: CircleAvatar(backgroundColor: Colors.blue.withValues(alpha: 0.1), child: Text(post['actorName']?[0].toUpperCase() ?? 'A')),
            title: Text(post['actorName'] ?? 'Actor', style: const TextStyle(fontWeight: FontWeight.bold)),
            subtitle: Text("Experience • ${date.day}/${date.month}/${date.year}"),
            trailing: Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(color: Colors.blue.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(8)),
              child: const Text("ACTOR", style: TextStyle(color: Colors.blue, fontSize: 10, fontWeight: FontWeight.bold)),
            ),
          ),
          if (post['imageUrl'] != null || post['mediaUrl'] != null)
            ClipRRect(child: Image.network(post['imageUrl'] ?? post['mediaUrl'], height: 200, width: double.infinity, fit: BoxFit.cover)),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(post['projectTitle'] ?? post['title'] ?? 'Untitled', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                const SizedBox(height: 4),
                Text("Role: ${post['roleName'] ?? post['role'] ?? 'Actor'}", style: const TextStyle(color: Colors.blue, fontWeight: FontWeight.w600)),
                const SizedBox(height: 12),
                Text(post['description'] ?? post['content'] ?? '', style: const TextStyle(height: 1.4)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _emptyStatus(IconData icon, String msg, {bool showAction = false}) {
    return Center(child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
      Icon(icon, size: 64, color: Colors.grey[300]), const SizedBox(height: 16), Text(msg, style: const TextStyle(color: Colors.grey)),
      if (showAction) Padding(padding: const EdgeInsets.only(top: 24), child: ElevatedButton.icon(onPressed: () => _showCreateCastingDialog(context), icon: const Icon(Icons.add), label: const Text("Create First Post"), style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF1B4965), padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12)))),
    ]));
  }

  Widget _chip(String label, Color color) {
    return Container(padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2), decoration: BoxDecoration(color: color.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(4)), child: Text(label, style: TextStyle(color: color, fontSize: 12, fontWeight: FontWeight.bold)));
  }

  void _showCreateCastingDialog(BuildContext context) {
    final title = TextEditingController();
    final role = TextEditingController();
    final age = TextEditingController();
    final gender = TextEditingController(text: 'Any');
    final heightMin = TextEditingController(text: '0');
    final location = TextEditingController();
    final desc = TextEditingController();
    final skills = TextEditingController();
    
    // New Fields
    final budget = TextEditingController();
    final experience = TextEditingController();
    String? scriptName;
    
    bool loading = false;
    final user = context.read<AuthProvider>().user;
    if (user == null) return;

    // Draft Logic
    final directorService = DirectorService();
    bool draftLoaded = false;

    showModalBottomSheet(
      context: context, isScrollControlled: true, backgroundColor: Colors.transparent,
      builder: (context) => StatefulBuilder(builder: (context, setModalState) {
        
        // Restore Draft Once
        if (!draftLoaded) {
           draftLoaded = true; // prevent loop
           directorService.getDraft(user.uid).then((data) {
             if (data != null && context.mounted) {
               title.text = data['title'] ?? '';
               role.text = data['role'] ?? '';
               age.text = data['age'] ?? '';
               gender.text = data['gender'] ?? 'Any';
               location.text = data['location'] ?? '';
               desc.text = data['desc'] ?? '';
               skills.text = data['skills'] ?? '';
               budget.text = data['budget'] ?? '';
               experience.text = data['experience'] ?? '';
               // trigger rebuild if needed or just let text fields update
             }
           });
           
           // Auto-save listeners
           void save() {
              directorService.saveDraft(user.uid, {
                'title': title.text, 'role': role.text, 'age': age.text,
                'gender': gender.text, 'location': location.text,
                'desc': desc.text, 'skills': skills.text,
                'budget': budget.text, 'experience': experience.text
              });
           }
           title.addListener(save);
           role.addListener(save);
           desc.addListener(save);
           // Add others if needed
        }

        return Container(
        decoration: const BoxDecoration(color: Colors.white, borderRadius: BorderRadius.vertical(top: Radius.circular(30))),
        padding: EdgeInsets.fromLTRB(24, 32, 24, MediaQuery.of(context).viewInsets.bottom + 32),
        child: SingleChildScrollView(
          child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [const Text("Post Casting Call", style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold)), IconButton(onPressed: () => Navigator.pop(context), icon: const Icon(Icons.close))]),
            const SizedBox(height: 24),
            TextField(controller: title, decoration: _input("Project Title")), const SizedBox(height: 16),
            Row(children: [Expanded(child: TextField(controller: role, decoration: _input("Role"))), const SizedBox(width: 16), Expanded(child: TextField(controller: age, decoration: _input("Age Range (e.g. 20-30)")))]),
            const SizedBox(height: 16),
            Row(children: [Expanded(child: TextField(controller: gender, decoration: _input("Gender"))), const SizedBox(width: 16), Expanded(child: TextField(controller: heightMin, decoration: _input("Min Height (cm)")))]),
            const SizedBox(height: 16),
            TextField(controller: location, decoration: _input("Location")), const SizedBox(height: 16),
            
            // New Fields UI
            Row(children: [Expanded(child: TextField(controller: budget, decoration: _input("Budget Range"))), const SizedBox(width: 16), Expanded(child: TextField(controller: experience, decoration: _input("Experience Required")))]),
            const SizedBox(height: 16),
            
            TextField(controller: skills, decoration: _input("Required Skills (comma separated)")), const SizedBox(height: 16),
            TextField(controller: desc, maxLines: 3, decoration: _input("Description")), const SizedBox(height: 24),
            
            // Script Upload Mock
            Row(
              children: [
                Expanded(child: Text(scriptName ?? "No script selected", style: const TextStyle(color: Colors.grey))),
                OutlinedButton.icon(
                  onPressed: () {
                    // Mock File Picker
                    setModalState(() => scriptName = "script_v1.pdf");
                  }, 
                  icon: const Icon(Icons.upload_file), label: const Text("Upload Script")
                ),
              ],
            ),
            const SizedBox(height: 32),
            
            SizedBox(width: double.infinity, height: 55, child: ElevatedButton(
              onPressed: loading ? null : () async {
                if (title.text.isEmpty || role.text.isEmpty) return;
                setModalState(() => loading = true);
                
                final call = CastingCall(
                  directorId: user.uid,
                  title: title.text.trim(),
                  description: desc.text.trim(),
                  roleName: role.text.trim(),
                  ageRange: age.text.trim(),
                  gender: gender.text.trim(),
                  heightMin: int.tryParse(heightMin.text.trim()) ?? 0,
                  skillsRequired: skills.text.split(',').map((e) => e.trim()).where((e) => e.isNotEmpty).toList(),
                  location: location.text.trim(),
                  budgetRange: budget.text.trim(),
                  experienceRequired: experience.text.trim(),
                  scriptUrl: scriptName, // Mock URL or name
                  status: 'active'
                );

                await _castingService.createCastingCall(call);
                await directorService.clearDraft(user.uid); // Clear draft on success
                
                if (context.mounted) Navigator.pop(context);
              },
              style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF1B4965), foregroundColor: Colors.white, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16))),
              child: loading ? const CircularProgressIndicator(color: Colors.white) : const Text("Publish Post", style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
            )),
          ]),
        ),
      );
      }),
    );
  }

  InputDecoration _input(String label) => InputDecoration(labelText: label, filled: true, fillColor: Colors.grey[50], border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none));
}