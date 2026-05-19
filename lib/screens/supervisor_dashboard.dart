import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'login_screen.dart';

class SupervisorDashboard extends StatelessWidget {
  const SupervisorDashboard({super.key});

  void addFeedback(BuildContext context, String docId) {
    final feedbackController = TextEditingController();
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Give Feedback'),
        content: TextField(
          controller: feedbackController,
          decoration: const InputDecoration(hintText: 'Enter comment here'),
        ),
        actions: [
          TextButton(
            onPressed: () async {
              await FirebaseFirestore.instance
                  .collection('projects')
                  .doc(docId)
                  .update({'feedback': feedbackController.text.trim()});
              if (context.mounted) {
                Navigator.pop(context);
              }
            },
            child: const Text('Submit'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Supervisor Dashboard'),
        backgroundColor: Colors.blue[800],
        actions: [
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
      body: StreamBuilder(
        stream: FirebaseFirestore.instance.collection('projects').snapshots(),
        builder: (context, AsyncSnapshot<QuerySnapshot> snapshot) {
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.data!.docs.isEmpty) {
            return const Center(child: Text('No Student Submissions Yet.'));
          }

          return ListView.builder(
            itemCount: snapshot.data!.docs.length,
            itemBuilder: (context, index) {
              var projectDoc = snapshot.data!.docs[index];

              // Line 73 Fixed: Added block curly braces to satisfy the linter structure
              if (!projectDoc.exists || projectDoc.data() == null) {
                return const SizedBox.shrink();
              }

              var project = projectDoc.data() as Map<String, dynamic>;

              String title = project['title'] ?? 'Untitled Project';
              String description =
                  project['description'] ?? 'No Description Provided';
              String status = project['status'] ?? 'Pending';
              String feedback = project['feedback'] ?? 'No feedback yet';

              String weeklyUpdate =
                  project['weeklyUpdate'] ?? 'No updates logged yet.';
              String completedTasks =
                  project['completedTasks'] ?? 'No tasks completed yet.';

              return Card(
                margin: const EdgeInsets.all(12.0),
                elevation: 4,
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: Colors.blue,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text("Description: $description"),
                      const SizedBox(height: 8),

                      Container(
                        padding: const EdgeInsets.all(10),
                        width: double.infinity,
                        decoration: BoxDecoration(
                          color: Colors.grey[100],
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              "Latest Weekly Work: $weeklyUpdate",
                              style: const TextStyle(
                                fontWeight: FontWeight.w500,
                                color: Colors.black87,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              "Completed Tasks: $completedTasks",
                              style: const TextStyle(color: Colors.black54),
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(height: 8),
                      Text(
                        "Current Status: $status",
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          color: Colors.indigo,
                        ),
                      ),
                      Text(
                        "Feedback: $feedback",
                        style: const TextStyle(
                          color: Colors.grey,
                          fontStyle: FontStyle.italic,
                        ),
                      ),
                      const Divider(),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          ElevatedButton.icon(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.green,
                            ),
                            icon: const Icon(
                              Icons.check,
                              size: 14,
                              color: Colors.white,
                            ),
                            label: const Text(
                              "Approve",
                              style: TextStyle(
                                fontSize: 11,
                                color: Colors.white,
                              ),
                            ),
                            onPressed: () {
                              FirebaseFirestore.instance
                                  .collection('projects')
                                  .doc(projectDoc.id)
                                  .update({'status': 'Approved'});
                            },
                          ),
                          const SizedBox(width: 6),
                          ElevatedButton.icon(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.red,
                            ),
                            icon: const Icon(
                              Icons.close,
                              size: 14,
                              color: Colors.white,
                            ),
                            label: const Text(
                              "Reject",
                              style: TextStyle(
                                fontSize: 11,
                                color: Colors.white,
                              ),
                            ),
                            onPressed: () {
                              FirebaseFirestore.instance
                                  .collection('projects')
                                  .doc(projectDoc.id)
                                  .update({'status': 'Rejected'});
                            },
                          ),
                          const SizedBox(width: 6),
                          ElevatedButton.icon(
                            icon: const Icon(Icons.comment, size: 14),
                            label: const Text(
                              "Feedback",
                              style: TextStyle(fontSize: 11),
                            ),
                            onPressed: () =>
                                addFeedback(context, projectDoc.id),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
