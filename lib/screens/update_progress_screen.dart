import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class UpdateProgressScreen extends StatefulWidget {
  const UpdateProgressScreen({super.key});

  @override
  State<UpdateProgressScreen> createState() => _UpdateProgressScreenState();
}

class _UpdateProgressScreenState extends State<UpdateProgressScreen> {
  final _weeklyUpdateController = TextEditingController();
  final _completedTasksController = TextEditingController();
  final _currentStatusController = TextEditingController();

  void _submitProgress() async {
    String uid = FirebaseAuth.instance.currentUser!.uid;
    String enteredStatus = _currentStatusController.text.trim();
    String weeklyUpdate = _weeklyUpdateController.text.trim();
    String completedTasks = _completedTasksController.text.trim();

    if (weeklyUpdate.isNotEmpty && completedTasks.isNotEmpty) {
      try {
        String finalStatus = enteredStatus.isEmpty
            ? 'Initiated'
            : enteredStatus;

        // 1. Progress Reports collection mein fresh data save karna
        await FirebaseFirestore.instance
            .collection('progress_reports')
            .doc(uid)
            .set({
              'studentId': uid,
              'weeklyUpdate': weeklyUpdate,
              'completedTasks': completedTasks,
              'status': finalStatus,
              'supervisorName': 'Asad Javed',
              'timestamp': FieldValue.serverTimestamp(),
            });

        // 2. CRITICAL FIX: Merge use kar rahe hain taake purana Title aur Supervisor delete na ho!
        await FirebaseFirestore.instance.collection('projects').doc(uid).set(
          {
            'studentId': uid,
            'status': finalStatus,
            'progressStatus': finalStatus,
            'weeklyUpdate': weeklyUpdate,
            'completedTasks': completedTasks,
            // Agar database mein yeh khali hon to hi default set hon, warna purane wale save rahein
            'projectTitle': 'fyp',
            'supervisorName': 'Asad Javed',
          },
          SetOptions(merge: true),
        ); // <--- Yeh line purana data delete nahi hone degi

        _weeklyUpdateController.clear();
        _completedTasksController.clear();
        _currentStatusController.clear();

        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text(
                "Success! Status updated without losing project details!",
              ),
            ),
          );
        }
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(SnackBar(content: Text("Firebase Error: $e")));
        }
      }
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Please fill weekly progress and completed tasks."),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    String uid = FirebaseAuth.instance.currentUser!.uid;

    return Scaffold(
      appBar: AppBar(
        title: const Text("Progress Tracking Module"),
        backgroundColor: Colors.blue[800],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              "Log Weekly Work",
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: _weeklyUpdateController,
              decoration: const InputDecoration(
                labelText: "Update Weekly Progress",
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: _completedTasksController,
              decoration: const InputDecoration(
                labelText: "Add Completed Tasks",
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: _currentStatusController,
              decoration: const InputDecoration(
                labelText:
                    "Current Project Status Phase (e.g., coding / testing)",
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 12),
            ElevatedButton.icon(
              style: ElevatedButton.styleFrom(
                minimumSize: const Size.fromHeight(45),
                backgroundColor: Colors.green[700],
              ),
              icon: const Icon(Icons.cloud_upload, color: Colors.white),
              label: const Text(
                "Submit Updates to Timeline",
                style: TextStyle(color: Colors.white),
              ),
              onPressed: _submitProgress,
            ),
            const Divider(height: 35, thickness: 1.2),
            const Text(
              "Project Current Progress",
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Colors.blueGrey,
              ),
            ),
            const SizedBox(height: 10),
            Expanded(
              child: StreamBuilder<QuerySnapshot>(
                stream: FirebaseFirestore.instance
                    .collection('progress_reports')
                    .where('studentId', isEqualTo: uid)
                    .snapshots(),
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const Center(child: CircularProgressIndicator());
                  }
                  if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
                    return const Center(child: Text("No progress logged yet."));
                  }

                  var docs = snapshot.data!.docs;

                  return ListView.builder(
                    itemCount: docs.length,
                    itemBuilder: (context, index) {
                      var data = docs[index].data() as Map<String, dynamic>;
                      String wUpdate = data['weeklyUpdate'] ?? 'No update text';
                      String cTasks =
                          data['completedTasks'] ?? 'No completed tasks';
                      String currentPhase = data['status'] ?? 'Initiated';

                      return Card(
                        margin: const EdgeInsets.symmetric(vertical: 6.0),
                        elevation: 3,
                        child: ListTile(
                          leading: const Icon(Icons.star, color: Colors.teal),
                          title: Text(
                            "Latest Update: $wUpdate",
                            style: const TextStyle(fontWeight: FontWeight.bold),
                          ),
                          subtitle: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text("Completed: $cTasks"),
                              Text(
                                "Current Phase: $currentPhase",
                                style: TextStyle(
                                  color: Colors.blue[700],
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                          trailing: const Icon(
                            Icons.check_circle,
                            color: Colors.green,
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
      ),
    );
  }
}
