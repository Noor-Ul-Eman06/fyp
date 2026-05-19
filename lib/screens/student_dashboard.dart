import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'add_project_screen.dart';
import 'project_details_screen.dart';
import 'update_progress_screen.dart';
import 'view_feedback_screen.dart';
import 'profile_screen.dart';
import 'login_screen.dart';

class StudentDashboard extends StatelessWidget {
  const StudentDashboard({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Student Dashboard'),
        backgroundColor: Colors.blue[800],
        actions: [
          IconButton(
            icon: const Icon(Icons.account_circle),
            tooltip: "My Profile",
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const ProfileScreen()),
              );
            },
          ),
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () async {
              await FirebaseAuth.instance.signOut();
              if (context.mounted) {
                Navigator.pushReplacement(
                  context,
                  MaterialPageRoute(builder: (context) => const LoginScreen()),
                );
              }
            },
          ),
        ],
      ),
      body: SingleChildScrollView(
        // Outer safety view
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Welcome, Student!',
                style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 16),
              GridView.count(
                crossAxisCount: 2,
                crossAxisSpacing: 12,
                mainAxisSpacing: 12,
                childAspectRatio:
                    2.2, // Width aur height ratio ko adjust kiya takay cards chote hon aur scroll na karna paray
                shrinkWrap: true, // Takes only required height
                physics:
                    const NeverScrollableScrollPhysics(), // Disables inner grid scrolling
                children: [
                  _buildDashboardCard(
                    context,
                    icon: Icons.add_circle_outline,
                    title: "Add FYP",
                    color: Colors.blue,
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => const AddProjectScreen(),
                      ),
                    ),
                  ),
                  _buildDashboardCard(
                    context,
                    icon: Icons.assignment_outlined,
                    title: "Project Details",
                    color: Colors.orange,
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => const ProjectDetailsScreen(),
                      ),
                    ),
                  ),
                  _buildDashboardCard(
                    context,
                    icon: Icons.track_changes,
                    title: "Progress Tracking",
                    color: Colors.green,
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => const UpdateProgressScreen(),
                      ),
                    ),
                  ),
                  _buildDashboardCard(
                    context,
                    icon: Icons.comment_bank_outlined,
                    title: "Supervisor Feedback",
                    color: Colors.purple,
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => const ViewFeedbackScreen(),
                      ),
                    ),
                  ),
                  _buildDashboardCard(
                    context,
                    icon: Icons.person_outline,
                    title: "My Profile",
                    color: Colors.indigo,
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => const ProfileScreen(),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildDashboardCard(
    BuildContext context, {
    required IconData icon,
    required String title,
    required Color color,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      child: Card(
        elevation: 3,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 26, color: color),
            const SizedBox(height: 6),
            Text(
              title,
              style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}
