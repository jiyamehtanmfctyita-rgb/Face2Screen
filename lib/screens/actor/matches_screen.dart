import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../providers/auth_provider.dart';
import '../../models/user_model.dart';
import '../../models/casting_call_model.dart';
import '../../services/casting_service.dart';
import '../../services/matching_service.dart';

class MatchesScreen extends StatefulWidget {
  const MatchesScreen({super.key});

  @override
  State<MatchesScreen> createState() => _MatchesScreenState();
}

class _MatchesScreenState extends State<MatchesScreen> {
  final CastingService _castingService = CastingService();

  @override
  Widget build(BuildContext context) {
    final authProvider = context.watch<AuthProvider>();
    final actor = authProvider.user;

    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FA),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        title: const Text(
          "Matches",
          style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold),
        ),
      ),
      body: actor == null
          ? const Center(child: CircularProgressIndicator())
          : _buildContent(actor),
    );
  }

  Widget _buildContent(UserModel actor) {
    return StreamBuilder<List<CastingCall>>(
      stream: _castingService.getAllCastingCalls(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }

        var castings = snapshot.data ?? [];

        // 3️⃣ DUMMY DATA FALLBACK
        if (castings.isEmpty) {
          castings = _getDummyCastings();
        }

        return StreamBuilder<List<Map<String, dynamic>>>(
          stream: _castingService.getActorApplications(actor.uid),
          builder: (context, appSnapshot) {
            final applications = appSnapshot.data ?? [];
            final appliedCastingIds =
                applications.map((a) => a['castingId']).toSet();

            return ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: castings.length,
              itemBuilder: (context, index) {
                final casting = castings[index];
                
                // 2️⃣ KEEP MATCHING LOGIC INTACT
                final matchPercentage =
                    MatchingService.calculateMatchPercentage(actor, casting);

                final isApplied = appliedCastingIds.contains(casting.id);

                final appStatus = isApplied
                    ? applications.firstWhere(
                        (a) => a['castingId'] == casting.id)['status']
                    : null;

                return _buildMatchCard(
                  actor,
                  casting,
                  matchPercentage,
                  isApplied,
                  appStatus,
                );
              },
            );
          },
        );
      },
    );
  }

  List<CastingCall> _getDummyCastings() {
    return [
      CastingCall(
        id: 'dummy_1',
        directorId: 'dummy_dir_1',
        title: 'Action Movie Lead',
        description: 'Looking for a fit actor for an upcoming action film. Martial arts experience is a plus.',
        roleName: 'Hero',
        ageRange: '25-35',
        gender: 'Male',
        heightMin: 175,
        skillsRequired: ['Stunts', 'Action'],
        location: 'Mumbai',
        status: 'active',
        createdAt: Timestamp.now(),
      ),
      CastingCall(
        id: 'dummy_2',
        directorId: 'dummy_dir_2',
        title: 'Romantic Drama Series',
        description: 'Lead role for a web series. Looking for someone with strong emotional range.',
        roleName: 'Lover',
        ageRange: '20-30',
        gender: 'Female',
        heightMin: 160,
        skillsRequired: ['Emotional', 'Drama'],
        location: 'Delhi',
        status: 'active',
        createdAt: Timestamp.now(),
      ),
      CastingCall(
        id: 'dummy_3',
        directorId: 'dummy_dir_3',
        title: 'Comedy Commercial',
        description: 'Funny actor needed for a snack brand TVC. Must have good comic timing.',
        roleName: 'Comedian',
        ageRange: '18-40',
        gender: 'Any',
        heightMin: 0,
        skillsRequired: ['Comedy', 'Improv'],
        location: 'Bangalore',
        status: 'active',
        createdAt: Timestamp.now(),
      ),
    ];
  }

  Widget _buildMatchCard(
    UserModel actor,
    CastingCall casting,
    double match,
    bool isApplied,
    String? status,
  ) {
    final bool canApply = match >= 50 && !isApplied;
    final Color matchColor =
        match >= 80 ? Colors.green : (match >= 50 ? Colors.orange : Colors.red);

    return Card(
      margin: const EdgeInsets.only(bottom: 20),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
      ),
      elevation: 0,
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(
                    casting.title,
                    style: const TextStyle(
                        fontSize: 20, fontWeight: FontWeight.bold),
                  ),
                ),
                _matchCircle(match, matchColor),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              casting.location,
              style: const TextStyle(color: Colors.grey),
            ),
            const SizedBox(height: 16),
             Text(
              casting.description,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(color: Colors.black87),
            ),
             const SizedBox(height: 16),

            if (isApplied)
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(vertical: 14),
                decoration: BoxDecoration(
                  color: Colors.green.withOpacity(0.05),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Center(
                  child: Text(
                    "STATUS: ${status?.toUpperCase()}",
                    style: const TextStyle(
                        color: Colors.green,
                        fontWeight: FontWeight.bold),
                  ),
                ),
              )
            else
              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton(
                  onPressed: canApply
                      ? () => _handleApply(casting.id!, actor, match)
                      : null,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF1B4965),
                  ),
                  child: Text(
                    match < 50
                        ? "Match Too Low (<50%)"
                        : "Apply to this Role",
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _matchCircle(double match, Color color) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        shape: BoxShape.circle,
      ),
      child: Text(
        "${match.toInt()}%",
        style: TextStyle(
          color: color,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }

  // 4️⃣ KEEP APPLY FUNCTION WORKING
  Future<void> _handleApply(
      String castingId, UserModel actor, double match) async {
    try {
      await _castingService.applyToCasting(
        castingId: castingId,
        actorId: actor.uid,
        actorName: actor.name,
        matchPercentage: match,
      );

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
              content: Text("Application submitted successfully!")),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(e.toString())));
      }
    }
  }
}
