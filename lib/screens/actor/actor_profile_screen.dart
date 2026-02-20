import 'dart:io';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:image_picker/image_picker.dart';
import '../../providers/auth_provider.dart';
import '../../providers/portfolio_provider.dart';
import '../../models/user_model.dart';
import '../../models/project_model.dart';
import '../../services/social_service.dart';
import '../../services/public_post_service.dart';
import '../common/edit_profile_screen.dart';
import 'add_project_screen.dart';

class ActorProfileScreen extends StatefulWidget {
  const ActorProfileScreen({super.key});

  @override
  State<ActorProfileScreen> createState() => _ActorProfileScreenState();
}

class _ActorProfileScreenState extends State<ActorProfileScreen> {
  final SocialService _socialService = SocialService();
  final PublicPostService _postService = PublicPostService();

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
                _pickAndUploadImage(ImageSource.gallery);
              },
            ),
            ListTile(
              leading: const Icon(Icons.camera_alt),
              title: const Text('Camera'),
              onTap: () {
                Navigator.pop(context);
                _pickAndUploadImage(ImageSource.camera);
              },
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _pickAndUploadImage(ImageSource source) async {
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
    final user = context.watch<AuthProvider>().user;
    if (user == null) return const Center(child: CircularProgressIndicator());

    return Scaffold(
      backgroundColor: Colors.white,
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 20),
            _buildHeader(context, user),
            const SizedBox(height: 16),
            _buildBio(user),
            const SizedBox(height: 24),
            _buildActionButtons(context, user),
            const SizedBox(height: 32),
            _buildExperienceGrid(user),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const AddProjectScreen())),
        backgroundColor: const Color(0xFF1B4965),
        child: const Icon(Icons.add, color: Colors.white),
      ),
    );
  }

  Widget _buildHeader(BuildContext context, UserModel user) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Row(
        children: [
          GestureDetector(
            onTap: () => _showImageSourceActionSheet(context),
            child: Stack(
              children: [
                CircleAvatar(
                  radius: 40,
                  backgroundColor: Colors.grey[200],
                  backgroundImage: user.profileImage != null ? NetworkImage(user.profileImage!) : null,
                  child: user.profileImage == null
                      ? Text(user.name.isNotEmpty ? user.name[0].toUpperCase() : "A", 
                             style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold))
                      : null,
                ),
                Positioned(
                  bottom: 0,
                  right: 0,
                  child: Container(
                    padding: const EdgeInsets.all(4),
                    decoration: const BoxDecoration(color: Color(0xFF1B4965), shape: BoxShape.circle),
                    child: const Icon(Icons.camera_alt, size: 14, color: Colors.white),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 32),
          Expanded(
            child: StreamBuilder<Map<String, int>>(
              stream: user.uid.isEmpty 
                ? Stream.value({'followers': 0, 'following': 0}) 
                : _socialService.getFollowStats(user.uid),
              builder: (context, snapshot) {
                final stats = snapshot.data ?? {'followers': 0, 'following': 0};
                return StreamBuilder<List<Map<String, dynamic>>>(
                  stream: user.uid.isEmpty 
                    ? Stream.value([]) 
                    : _postService.getActorPosts(user.uid),
                  builder: (context, psnap) {
                    final postCount = psnap.data?.length ?? 0;
                    return Row(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: [
                        _buildStatItem(postCount.toString(), "Posts"),
                        _buildStatItem(stats['followers'].toString(), "Followers"),
                        _buildStatItem(stats['following'].toString(), "Following"),
                      ],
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

  Widget _buildStatItem(String count, String label) {
    return Column(
      children: [
        Text(count, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
        Text(label, style: TextStyle(fontSize: 12, color: Colors.grey[600])),
      ],
    );
  }

  Widget _buildBio(UserModel user) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(user.name, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
          const SizedBox(height: 4),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(color: Colors.blue.withOpacity(0.1), borderRadius: BorderRadius.circular(4)),
            child: const Text("🎭 ACTOR", style: TextStyle(color: Colors.blue, fontSize: 10, fontWeight: FontWeight.bold, letterSpacing: 1)),
          ),
          const SizedBox(height: 8),
          Text(user.experience.isNotEmpty ? user.experience : "Professional Talent", style: const TextStyle(fontSize: 14)),
          if (user.location.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(top: 4),
              child: Row(
                children: [
                  const Icon(Icons.location_on_outlined, size: 14, color: Colors.grey),
                  const SizedBox(width: 4),
                  Text(user.location, style: const TextStyle(color: Colors.grey, fontSize: 14)),
                ],
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildActionButtons(BuildContext context, UserModel user) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Row(
        children: [
          Expanded(
            child: ElevatedButton(
              onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => EditProfileScreen(user: user))),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.grey[100], foregroundColor: Colors.black, elevation: 0,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
              ),
              child: const Text("Edit Profile"),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildExperienceGrid(UserModel user) {
    return Column(
      children: [
        const Divider(height: 1),
        const Padding(
          padding: EdgeInsets.symmetric(vertical: 12),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.grid_on, size: 20),
              SizedBox(width: 32),
              Icon(Icons.video_collection_outlined, size: 20, color: Colors.grey),
            ],
          ),
        ),
        StreamBuilder<List<Map<String, dynamic>>>(
          stream: _postService.getActorPosts(user.uid),
          builder: (context, snapshot) {
            final posts = snapshot.data ?? [];
            if (posts.isEmpty) {
              return Padding(
                padding: const EdgeInsets.all(40),
                child: Center(child: Column(children: [Icon(Icons.movie_filter_outlined, size: 48, color: Colors.grey[300]), const SizedBox(height: 16), Text("No experience added yet", style: TextStyle(color: Colors.grey[500]))])),
              );
            }
            return GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: 3, crossAxisSpacing: 2, mainAxisSpacing: 2),
              itemCount: posts.length,
              itemBuilder: (context, index) {
                final url = posts[index]['imageUrl'];
                return Container(
                  color: Colors.grey[100],
                  child: url != null 
                    ? Image.network(url, fit: BoxFit.cover, errorBuilder: (_, __, ___) => const Center(child: Icon(Icons.movie)))
                    : Container(
                        color: Colors.blue.withValues(alpha: 0.1),
                        child: Center(child: Icon(Icons.movie, color: Colors.blue.withValues(alpha: 0.3))),
                      ),
                );
              },
            );
          },
        ),
      ],
    );
  }
}
