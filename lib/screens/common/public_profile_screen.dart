import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/user_model.dart';
import '../../services/user_service.dart';
import '../../services/social_service.dart';
import '../../services/public_post_service.dart';
import '../../services/chat_service.dart';
import '../../providers/auth_provider.dart';
import 'chat_messages_screen.dart';

class PublicProfileScreen extends StatefulWidget {
  final String uid;
  const PublicProfileScreen({super.key, required this.uid});

  @override
  State<PublicProfileScreen> createState() => _PublicProfileScreenState();
}

class _PublicProfileScreenState extends State<PublicProfileScreen> {
  final UserService _userService = UserService();
  final SocialService _socialService = SocialService();
  final PublicPostService _postService = PublicPostService();
  final ChatService _chatService = ChatService();

  @override
  Widget build(BuildContext context) {
    final currentUserId = context.watch<AuthProvider>().user?.uid;

    return StreamBuilder<UserModel?>(
      stream: _userService.getUserProfile(widget.uid),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(body: Center(child: CircularProgressIndicator()));
        }

        final user = snapshot.data;
        if (user == null) {
          return const Scaffold(body: Center(child: Text("User not found")));
        }

        return Scaffold(
          backgroundColor: Colors.white,
          appBar: AppBar(
            backgroundColor: Colors.white,
            elevation: 0,
            leading: IconButton(
              icon: const Icon(Icons.arrow_back, color: Colors.black),
              onPressed: () => Navigator.pop(context),
            ),
            title: Text(
              user.username.isEmpty ? "profile" : user.username,
              style: const TextStyle(color: Colors.black, fontWeight: FontWeight.bold),
            ),
          ),
          body: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildHeader(context, user, currentUserId),
                const SizedBox(height: 16),
                _buildBio(user),
                const SizedBox(height: 24),
                _buildActionButtons(context, user, currentUserId),
                const SizedBox(height: 32),
                _buildPostsSection(user),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildHeader(BuildContext context, UserModel user, String? currentUserId) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Row(
        children: [
          CircleAvatar(
            radius: 40,
            backgroundColor: Colors.grey[200],
            backgroundImage: user.profileImage != null ? NetworkImage(user.profileImage!) : null,
            child: user.profileImage == null
                ? Text(user.name.isNotEmpty ? user.name[0].toUpperCase() : "?", 
                       style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold))
                : null,
          ),
          const SizedBox(width: 32),
          Expanded(
            child: StreamBuilder<Map<String, int>>(
              stream: _socialService.getFollowStats(user.uid),
              builder: (context, snapshot) {
                final stats = snapshot.data ?? {'followers': 0, 'following': 0};
                return Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    _buildStatItem("0", "Posts"), 
                    _buildStatItem(stats['followers'].toString(), "Followers"),
                    _buildStatItem(stats['following'].toString(), "Following"),
                  ],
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
          Text(user.role, style: const TextStyle(color: Colors.blue, fontWeight: FontWeight.w500)),
          const SizedBox(height: 4),
          if (user.location.isNotEmpty)
            Row(
              children: [
                const Icon(Icons.location_on_outlined, size: 14, color: Colors.grey),
                const SizedBox(width: 4),
                Text(user.location, style: const TextStyle(color: Colors.grey, fontSize: 14)),
              ],
            ),
        ],
      ),
    );
  }

  Widget _buildActionButtons(BuildContext context, UserModel user, String? currentUserId) {
    if (currentUserId == null || currentUserId == user.uid) return const SizedBox();

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Row(
        children: [
          Expanded(
            child: StreamBuilder<bool>(
              stream: _socialService.isFollowing(currentUserId, user.uid),
              builder: (context, snapshot) {
                final following = snapshot.data ?? false;
                return ElevatedButton(
                  onPressed: () {
                    if (following) {
                      _socialService.unfollowUser(currentUserId, user.uid);
                    } else {
                      _socialService.followUser(currentUserId, user.uid);
                    }
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: following ? Colors.grey[200] : const Color(0xFF1B4965),
                    foregroundColor: following ? Colors.black : Colors.white,
                    elevation: 0,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                  ),
                  child: Text(following ? "Following" : "Follow"),
                );
              },
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: OutlinedButton(
              onPressed: () => _initiateChat(context, currentUserId, user),
              style: OutlinedButton.styleFrom(
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                side: const BorderSide(color: Colors.grey),
              ),
              child: const Text("Message", style: TextStyle(color: Colors.black)),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPostsSection(UserModel user) {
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
          stream: _postService.getUserPosts(user.uid),
          builder: (context, snapshot) {
            final posts = snapshot.data ?? [];
            if (posts.isEmpty) {
              return Padding(
                padding: const EdgeInsets.only(top: 60),
                child: Center(
                  child: Column(
                    children: [
                      const Icon(Icons.camera_alt_outlined, size: 48, color: Colors.grey),
                      const SizedBox(height: 16),
                      Text("No Posts Yet", style: TextStyle(color: Colors.grey[500])),
                    ],
                  ),
                ),
              );
            }

            return GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 3,
                crossAxisSpacing: 2,
                mainAxisSpacing: 2,
              ),
              itemCount: posts.length,
              itemBuilder: (context, index) {
                final url = posts[index]['imageUrl'];
                return Container(
                  color: Colors.grey[100],
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      url != null
                        ? Image.network(url, fit: BoxFit.cover)
                        : Image.network(
                            'https://picsum.photos/400?random=${posts[index].hashCode}',
                            fit: BoxFit.cover,
                          ),
                      const Positioned(
                        top: 8,
                        right: 8,
                        child: Icon(Icons.play_circle_outline, color: Colors.white, size: 20),
                      ),
                    ],
                  ),
                );
              },
            );
          },
        ),
      ],
    );
  }

  Future<void> _initiateChat(BuildContext context, String currentUserId, UserModel otherUser) async {
    try {
      final chatId = await _chatService.createOrGetChat(currentUserId, otherUser.uid);
      if (mounted) {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => ChatMessagesScreen(
              chatId: chatId,
              otherUserId: otherUser.uid,
              otherUserName: otherUser.name,
            ),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("Error opening chat: $e")));
      }
    }
  }
}
