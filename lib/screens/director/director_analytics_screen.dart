import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/auth_provider.dart';
import '../../services/director_service.dart';

class DirectorAnalyticsScreen extends StatefulWidget {
  const DirectorAnalyticsScreen({super.key});

  @override
  State<DirectorAnalyticsScreen> createState() => _DirectorAnalyticsScreenState();
}

class _DirectorAnalyticsScreenState extends State<DirectorAnalyticsScreen> {
  final DirectorService _directorService = DirectorService();

  @override
  Widget build(BuildContext context) {
    final user = context.watch<AuthProvider>().user;
    if (user == null) return const Center(child: CircularProgressIndicator());

    return Scaffold(
      backgroundColor: Colors.grey[50], // Light background for analytics
      body: FutureBuilder<Map<String, dynamic>>(
        future: _directorService.getAnalyticsData(user.uid),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return Center(child: Text("Error: ${snapshot.error}"));
          }

          final data = snapshot.data ?? {};
          final appsPerProject = data['appsPerProject'] as Map<String, int>? ?? {};
          final locations = data['locations'] as Map<String, int>? ?? {};
          final skills = data['skills'] as Map<String, int>? ?? {};

          if (appsPerProject.isEmpty && locations.isEmpty) {
            return const Center(child: Text("Not enough data for analytics yet."));
          }

          return SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text("Casting Insights", style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold)),
                const SizedBox(height: 8),
                const Text("Performance metrics for your projects", style: TextStyle(color: Colors.grey)),
                const SizedBox(height: 32),

                // Applications per Project Chart
                _buildSectionTitle("Applications per Project"),
                const SizedBox(height: 16),
                _buildBarChart(appsPerProject),
                const SizedBox(height: 32),

                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _buildSectionTitle("Top Locations"),
                          const SizedBox(height: 16),
                          _buildListCard(locations, Icons.location_on, Colors.blue),
                        ],
                      ),
                    ),
                    const SizedBox(width: 24),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _buildSectionTitle("Most Demanded Skills"),
                          const SizedBox(height: 16),
                          _buildListCard(skills, Icons.star, Colors.orange),
                        ],
                      ),
                    ),
                  ],
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Text(title, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold));
  }

  Widget _buildBarChart(Map<String, int> data) {
    int maxVal = 0;
    data.forEach((k, v) { if (v > maxVal) maxVal = v; });
    if (maxVal == 0) maxVal = 1;

    return Container(
      height: 250,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16),  boxShadow: [BoxShadow(color: Colors.grey.withOpacity(0.05), blurRadius: 10)]),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: data.entries.map((e) {
          final heightPct = e.value / maxVal;
          return Column(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              Text(e.value.toString(), style: const TextStyle(fontWeight: FontWeight.bold, color: Color(0xFF1B4965))),
              const SizedBox(height: 8),
              Container(
                width: 40,
                height: 150 * heightPct,
                decoration: BoxDecoration(
                  color: const Color(0xFF1B4965),
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              const SizedBox(height: 8),
              SizedBox(
                width: 60,
                child: Text(e.key, maxLines: 1, overflow: TextOverflow.ellipsis, textAlign: TextAlign.center, style: const TextStyle(fontSize: 10, color: Colors.grey)),
              ),
            ],
          );
        }).toList(),
      ),
    );
  }

  Widget _buildListCard(Map<String, int> data, IconData icon, Color color) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16), boxShadow: [BoxShadow(color: Colors.grey.withOpacity(0.05), blurRadius: 10)]),
      child: Column(
        children: data.entries.map((e) {
          return Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: Row(
              children: [
                Container(padding: const EdgeInsets.all(8), decoration: BoxDecoration(color: color.withOpacity(0.1), shape: BoxShape.circle), child: Icon(icon, size: 16, color: color)),
                const SizedBox(width: 12),
                Expanded(child: Text(e.key, style: const TextStyle(fontWeight: FontWeight.w500))),
                Text(e.value.toString(), style: const TextStyle(fontWeight: FontWeight.bold)),
              ],
            ),
          );
        }).toList(),
      ),
    );
  }
}
