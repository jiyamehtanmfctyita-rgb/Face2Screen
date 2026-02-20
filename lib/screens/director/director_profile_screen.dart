import 'dart:io';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:image_picker/image_picker.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_storage/firebase_storage.dart';
import '../../providers/auth_provider.dart';
import '../../models/user_model.dart';
import '../../services/post_service.dart';
import '../../services/casting_service.dart';
import '../common/edit_profile_screen.dart';

class DirectorProfileScreen extends StatefulWidget {
  const DirectorProfileScreen({super.key});

  @override
  State<DirectorProfileScreen> createState() => _DirectorProfileScreenState();
}

class _DirectorProfileScreenState extends State<DirectorProfileScreen> {
  final PostService _postService = PostService();
  final CastingService _castingService = CastingService();

  Future<void> _showImageSourceActionSheet(BuildContext context) async {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (context) => SafeArea(
        child: Wrap(
          children: [
            ListTile(
              leading: const Icon(Icons.photo_library),
              title: const Text('Gallery'),
              onTap: () {
                Navigator.pop(context);
                _pickProfileImage(ImageSource.gallery);
              },
            ),
            ListTile(
              leading: const Icon(Icons.camera_alt),
              title: const Text('Camera'),
              onTap: () {
                Navigator.pop(context);
                _pickProfileImage(ImageSource.camera);
              },
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _pickProfileImage(ImageSource source) async {
    final picker = ImagePicker();
    try {
      final image = await picker.pickImage(source: source, imageQuality: 70);
      if (image != null && mounted) {
        await context.read<AuthProvider>().uploadProfileImage(image);
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text("Profile picture updated!"), backgroundColor: Colors.green),
          );
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Error: $e"), backgroundColor: Colors.red),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final authProvider = context.watch<AuthProvider>();
    final user = authProvider.user;

    if (user == null) return const Center(child: CircularProgressIndicator());

    return Scaffold(
      backgroundColor: Colors.white,
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showCreatePostBottomSheet(context, user),
        backgroundColor: const Color(0xFF1B4965),
        child: const Icon(Icons.add, color: Colors.white),
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            _buildHeader(user),
            _buildStatsRow(user.uid),
            const Divider(height: 1, thickness: 1),
            _buildBioSection(user),
            const Divider(height: 1, thickness: 1),
            _buildPostsSection(user.uid),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader(UserModel user) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 40),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Colors.blue.withValues(alpha: 0.05), Colors.white],
        ),
      ),
      child: Column(
        children: [
          GestureDetector(
            onTap: () => _showImageSourceActionSheet(context),
            child: Stack(
              children: [
                CircleAvatar(
                  radius: 50,
                  backgroundColor: Colors.grey[200],
                  backgroundImage: user.profileImage != null ? NetworkImage(user.profileImage!) : null,
                  child: user.profileImage == null
                      ? Text(user.name.isNotEmpty ? user.name[0].toUpperCase() : 'D',
                          style: const TextStyle(fontSize: 32, fontWeight: FontWeight.bold))
                      : null,
                ),
                Positioned(
                  bottom: 0,
                  right: 0,
                  child: Container(
                    padding: const EdgeInsets.all(4),
                    decoration: const BoxDecoration(color: Color(0xFF1B4965), shape: BoxShape.circle),
                    child: const Icon(Icons.camera_alt, color: Colors.white, size: 18),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          Text(user.name, style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
          const SizedBox(height: 4),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
            decoration: BoxDecoration(color: Colors.blue.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(20)),
            child: const Text("🎬 Director", style: TextStyle(color: Colors.blue, fontWeight: FontWeight.w600, fontSize: 12)),
          ),
          const SizedBox(height: 20),
          ElevatedButton(
            onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => EditProfileScreen(user: user))),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.white,
              foregroundColor: Colors.black,
              side: BorderSide(color: Colors.grey[300]!),
              elevation: 0,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
              padding: const EdgeInsets.symmetric(horizontal: 32),
            ),
            child: const Text("Edit Profile"),
          ),
        ],
      ),
    );
  }

  Widget _buildStatsRow(String uid) {
    return FutureBuilder<Map<String, int>>(
      future: _castingService.getDirectorStats(uid),
      builder: (context, snapshot) {
        final postsCount = snapshot.data?['posts'] ?? 0;
        final appsCount = snapshot.data?['applications'] ?? 0;
        final projectsCount = snapshot.data?['projects'] ?? 0;
        return Padding(
          padding: const EdgeInsets.symmetric(vertical: 20),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              _buildStatItem(postsCount.toString(), "Posts"),
              _buildStatItem(appsCount.toString(), "Applications"),
              _buildStatItem(projectsCount.toString(), "Projects"),
            ],
          ),
        );
      }
    );
  }

  Widget _buildStatItem(String value, String label) {
    return Column(
      children: [
        Text(value, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
        Text(label, style: const TextStyle(color: Colors.grey, fontSize: 12)),
      ],
    );
  }

  Widget _buildBioSection(UserModel user) {
    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text("Bio", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
          const SizedBox(height: 8),
          Text(user.experience.isNotEmpty ? user.experience : "No bio added yet.", style: TextStyle(color: Colors.grey[800], height: 1.5)),
          const SizedBox(height: 16),
          _infoRow(Icons.location_on_outlined, user.location.isNotEmpty ? user.location : "Location not set"),
          const SizedBox(height: 8),
          _infoRow(Icons.work_outline, user.role),
        ],
      ),
    );
  }

  Widget _infoRow(IconData icon, String text) {
    return Row(children: [Icon(icon, size: 18, color: Colors.blue), const SizedBox(width: 8), Text(text)]);
  }

  Widget _buildPostsSection(String uid) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Padding(
          padding: EdgeInsets.fromLTRB(24, 24, 24, 16),
          child: Text("Casting Requirements", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
        ),
        StreamBuilder<List<Map<String, dynamic>>>(
          stream: _postService.getDirectorCastingPosts(uid),
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) return const Center(child: Padding(padding: EdgeInsets.all(20), child: CircularProgressIndicator()));
            final posts = snapshot.data ?? [];
            if (posts.isEmpty) {
              return Center(child: Padding(padding: const EdgeInsets.all(40), child: Column(children: [Icon(Icons.post_add, size: 48, color: Colors.grey[300]), const SizedBox(height: 12), const Text("No requirements posted yet", style: TextStyle(color: Colors.grey))])));
            }
            return ListView.separated(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              padding: const EdgeInsets.symmetric(horizontal: 20),
              itemCount: posts.length,
              separatorBuilder: (context, index) => const SizedBox(height: 12),
              itemBuilder: (context, index) => _buildPostCard(posts[index]),
            );
          },
        ),
        const SizedBox(height: 100),
      ],
    );
  }

  Widget _buildPostCard(Map<String, dynamic> post) {
    final date = post['createdAt'] != null ? (post['createdAt'] as Timestamp).toDate() : DateTime.now();
    return Card(
      elevation: 0,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16), side: BorderSide(color: Colors.grey[200]!)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (post['imageUrl'] != null)
            ClipRRect(
              borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
              child: Image.network(post['imageUrl'], height: 150, width: double.infinity, fit: BoxFit.cover),
            ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(child: Text(post['projectTitle'] ?? 'Untitled', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16))),
                    Text("${date.day}/${date.month}/${date.year}", style: TextStyle(color: Colors.grey[400], fontSize: 12)),
                  ],
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    _chip(post['role'] ?? 'Actor', Colors.blue),
                    const SizedBox(width: 8),
                    Text(post['ageRange'] ?? 'N/A', style: const TextStyle(color: Colors.grey, fontSize: 12)),
                  ],
                ),
                const SizedBox(height: 12),
                Text(post['description'] ?? '', maxLines: 3, overflow: TextOverflow.ellipsis, style: TextStyle(color: Colors.grey[700], fontSize: 14)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _chip(String label, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(color: color.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(4)),
      child: Text(label, style: TextStyle(color: color, fontSize: 12, fontWeight: FontWeight.bold)),
    );
  }

  void _showCreatePostBottomSheet(BuildContext context, UserModel user) {
    final title = TextEditingController();
    final role = TextEditingController();
    final age = TextEditingController();
    final desc = TextEditingController();
    XFile? pickedFile;
    bool uploading = false;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (ctx) => StatefulBuilder(
        builder: (context, setModalState) => Padding(
          padding: EdgeInsets.fromLTRB(24, 24, 24, MediaQuery.of(context).viewInsets.bottom + 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text("Create Casting Post", style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
              const SizedBox(height: 24),
              GestureDetector(
                onTap: () async {
                  final file = await ImagePicker().pickImage(source: ImageSource.gallery, imageQuality: 70);
                  if (file != null) setModalState(() => pickedFile = file);
                },
                child: Container(
                  height: 120,
                  width: double.infinity,
                  decoration: BoxDecoration(color: Colors.grey[100], borderRadius: BorderRadius.circular(12), border: Border.all(color: Colors.grey[300]!)),
                  child: pickedFile == null 
                    ? const Column(mainAxisAlignment: MainAxisAlignment.center, children: [Icon(Icons.add_photo_alternate, size: 40, color: Colors.grey), Text("Add Poster Image")])
                    : Image.file(File(pickedFile!.path), fit: BoxFit.cover),
                ),
              ),
              const SizedBox(height: 16),
              TextField(controller: title, decoration: const InputDecoration(labelText: "Project Title", border: OutlineInputBorder())),
              const SizedBox(height: 16),
              TextField(controller: role, decoration: const InputDecoration(labelText: "Role Needed", border: OutlineInputBorder())),
              const SizedBox(height: 16),
              TextField(controller: age, decoration: const InputDecoration(labelText: "Age Range", border: OutlineInputBorder())),
              const SizedBox(height: 16),
              TextField(controller: desc, maxLines: 3, decoration: const InputDecoration(labelText: "Description", border: OutlineInputBorder())),
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton(
                  onPressed: uploading ? null : () async {
                    if (title.text.isEmpty || role.text.isEmpty) return;
                    setModalState(() => uploading = true);
                    String? url;
                    if (pickedFile != null) {
                      final ref = FirebaseStorage.instance.ref().child('castings').child('${DateTime.now().millisecondsSinceEpoch}.jpg');
                      await ref.putData(await pickedFile!.readAsBytes());
                      url = await ref.getDownloadURL();
                    }
                    await _postService.createCastingPost(
                      directorId: user.uid, directorName: user.name, 
                      projectTitle: title.text.trim(), role: role.text.trim(), 
                      ageRange: age.text.trim(), description: desc.text.trim(), imageUrl: url,
                    );
                    if (context.mounted) Navigator.pop(context);
                  },
                  style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF1B4965), foregroundColor: Colors.white),
                  child: uploading ? const CircularProgressIndicator(color: Colors.white) : const Text("Post Requirement"),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
