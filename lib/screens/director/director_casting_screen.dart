import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../services/casting_service.dart';

class DirectorCastingScreen extends StatefulWidget {
  final String castingId;
  final String castingTitle;

  const DirectorCastingScreen({
    Key? key,
    required this.castingId,
    required this.castingTitle,
  }) : super(key: key);

  @override
  State<DirectorCastingScreen> createState() =>
      _DirectorCastingScreenState();
}

class _DirectorCastingScreenState
    extends State<DirectorCastingScreen> {
  final CastingService _castingService = CastingService();

  /// Match color function (ONLY ONE VERSION)
  Color _getMatchColor(double match) {
    if (match >= 80) return Colors.green;
    if (match >= 60) return Colors.orange;
    return Colors.red;
  }

  /// Update status
  Future<void> _updateStatus(
      String applicationId, String status) async {
    await _castingService.updateApplicationStatus(
      projectId: widget.castingId,
      applicationId: applicationId,
      status: status,
    );

    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text("Application $status")),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Applications"),
      ),
      body: FutureBuilder<DocumentSnapshot>(
        future: FirebaseFirestore.instance
            .collection('projects')
            .doc(widget.castingId)
            .get(),
        builder: (context, snapshot) {
          if (snapshot.connectionState ==
              ConnectionState.waiting) {
            return const Center(
                child: CircularProgressIndicator());
          }

          if (!snapshot.hasData || !snapshot.data!.exists) {
            return const Center(
                child: Text("Project not found"));
          }

          return StreamBuilder<QuerySnapshot>(
            stream: FirebaseFirestore.instance
                .collection('projects')
                .doc(widget.castingId)
                .collection('applications')
                .snapshots(),
            builder: (context, appSnapshot) {
              if (!appSnapshot.hasData) {
                return const Center(
                    child: CircularProgressIndicator());
              }

              final applications =
                  appSnapshot.data!.docs;

              if (applications.isEmpty) {
                return const Center(
                    child: Text("No applications yet"));
              }

              return ListView.builder(
                itemCount: applications.length,
                itemBuilder: (context, index) {
                  final data = applications[index]
                      .data() as Map<String, dynamic>;

                  final actorName =
                      data['actorName'] ?? 'Unknown';
                  final match =
                      (data['matchPercentage'] ?? 0)
                          .toDouble();
                  final status =
                      data['status'] ?? 'pending';

                  return Card(
                    margin: const EdgeInsets.all(10),
                    child: Padding(
                      padding:
                          const EdgeInsets.all(12),
                      child: Column(
                        crossAxisAlignment:
                            CrossAxisAlignment.start,
                        children: [
                          Text(
                            actorName,
                            style: const TextStyle(
                                fontSize: 18,
                                fontWeight:
                                    FontWeight.bold),
                          ),
                          const SizedBox(height: 5),
                          Text(
                            "Match: ${match.toStringAsFixed(1)}%",
                            style: TextStyle(
                              color:
                                  _getMatchColor(match),
                            ),
                          ),
                          const SizedBox(height: 5),
                          Text("Status: $status"),
                          const SizedBox(height: 10),

                          Row(
                            children: [
                              ElevatedButton(
                                onPressed: () =>
                                    _updateStatus(
                                        applications[
                                                index]
                                            .id,
                                        "shortlisted"),
                                child:
                                    const Text("Shortlist"),
                              ),
                              const SizedBox(width: 10),
                              ElevatedButton(
                                onPressed: () =>
                                    _updateStatus(
                                        applications[
                                                index]
                                            .id,
                                        "rejected"),
                                style: ElevatedButton
                                    .styleFrom(
                                        backgroundColor:
                                            Colors.red),
                                child:
                                    const Text("Reject"),
                              ),
                            ],
                          )
                        ],
                      ),
                    ),
                  );
                },
              );
            },
          );
        },
      ),
    );
  }
}
