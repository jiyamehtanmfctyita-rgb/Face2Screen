import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart' as fb;

import '../../services/post_service.dart';
import '../../services/casting_service.dart';
import '../../services/chat_service.dart';
import '../../services/matching_service.dart';
import '../../models/user_model.dart';
import '../../models/casting_call_model.dart';
import '../common/chat_messages_screen.dart';
import '../../providers/auth_provider.dart';

class ActorHomeScreen extends StatefulWidget {
  const ActorHomeScreen({super.key});

  @override
  State<ActorHomeScreen> createState() => _ActorHomeScreenState();
}

class _ActorHomeScreenState extends State<ActorHomeScreen> {
  final PostService _postService = PostService();
  final CastingService _castingService = CastingService();

  @override
  Widget build(BuildContext context) {
    return Container(
      color: Theme.of(context).scaffoldBackgroundColor,
      child: StreamBuilder(
        stream: FirebaseFirestore.instance
            .collection('posts')
            .orderBy('createdAt', descending: true)
            .snapshots(),
        builder: (context, snapshot) {
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }

          final posts = snapshot.data!.docs;

          if (posts.isEmpty) {
            return const Center(child: Text("No posts available."));
          }

          return ListView.builder(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
            itemCount: posts.length,
            itemBuilder: (context, index) {
              final data = posts[index].data() as Map<String, dynamic>;
              data['postId'] = posts[index].id;

              if (data['postType'] == 'casting') {
                return _buildCastingPostCard(context, data);
              } else {
                return _buildExperiencePostCard(context, data);
              }
            },
          );
        },
      ),
    );
  }

  // ---------------- EXPERIENCE POST ----------------

  Widget _buildExperiencePostCard(
      BuildContext context, Map<String, dynamic> postData) {
    return Card(
      margin: const EdgeInsets.only(bottom: 20),
      child: ListTile(
        title: Text(postData['projectTitle'] ?? "Experience"),
        subtitle: Text(postData['description'] ?? ""),
      ),
    );
  }

  // ---------------- CASTING POST ----------------

  Widget _buildCastingPostCard(
      BuildContext context, Map<String, dynamic> postData) {
    final authProvider = context.watch<AuthProvider>();
    final actor = authProvider.user;

    final casting =
        CastingCall.fromMap(postData, postData['postId'] ?? '');

    final double match =
        actor != null ? MatchingService.calculateMatchPercentage(actor, casting) : 0;

    return Card(
      margin: const EdgeInsets.only(bottom: 20),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(casting.title,
                style: const TextStyle(
                    fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            Text(casting.description),
            const SizedBox(height: 12),
            _buildActionButtons(context, casting, match, actor?.uid),
          ],
        ),
      ),
    );
  }

  // ---------------- ACTION BUTTONS ----------------

  Widget _buildActionButtons(BuildContext context,
      CastingCall casting, double match, String? actorId) {
    return StreamBuilder<List<Map<String, dynamic>>>(
      stream: actorId != null
          ? _castingService.getActorApplications(actorId)
          : const Stream.empty(),
      builder: (context, snapshot) {
        final applications = snapshot.data ?? [];

        final isApplied =
            applications.any((a) => a['castingId'] == casting.id);

        return ElevatedButton(
          onPressed: isApplied
              ? null
              : () => _apply(context, casting, match, actorId),
          child: Text(isApplied ? "APPLIED" : "EXPRESS INTEREST"),
        );
      },
    );
  }

  // ---------------- APPLY FUNCTION (FIXED SAFELY) ----------------

  Future<void> _apply(BuildContext context, CastingCall casting,
      double match, String? actorId) async {
    if (actorId == null) return;

    try {
      final user = fb.FirebaseAuth.instance.currentUser;

      if (user == null) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text("User not logged in")),
          );
        }
        return;
      }

      final actorName = user.displayName ?? "Unknown Actor";

      await _castingService.applyToCasting(
        castingId: casting.id!,
        actorId: actorId,
        actorName: actorName,
        matchPercentage: match,
      );

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Application submitted successfully!")),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text("Error: $e")));
      }
    }
  }

  // ---------------- MESSAGE DIRECTOR ----------------

  Future<void> _messageDirector(
      BuildContext context, CastingCall casting) async {
    final user = context.read<AuthProvider>().user;
    if (user == null) return;

    final chatService = ChatService();
    final chatId =
        await chatService.createOrGetChat(user.uid, casting.directorId);

    if (mounted) {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => ChatMessagesScreen(
            chatId: chatId,
            otherUserId: casting.directorId,
            otherUserName: "Director",
          ),
        ),
      );
    }
  }
}
