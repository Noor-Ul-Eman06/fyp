import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class AddProjectScreen extends StatefulWidget {
  const AddProjectScreen({super.key});

  @override
  State<AddProjectScreen> createState() => _AddProjectScreenState();
}

class _AddProjectScreenState extends State<AddProjectScreen> {
  final _titleController = TextEditingController();
  final _descController = TextEditingController();
  final _techController = TextEditingController();
  final _supervisorController = TextEditingController();

  bool _isLoading = false;
  final _firestore = FirebaseFirestore.instance;
  final _auth = FirebaseAuth.instance;

  void _submitProject() async {
    // 1. Pehle hi messenger nikaal liya taake async gap ka rola hi khatam ho jaye
    final messenger = ScaffoldMessenger.of(context);
    final navigator = Navigator.of(context);

    if (_titleController.text.isEmpty ||
        _descController.text.isEmpty ||
        _techController.text.isEmpty ||
        _supervisorController.text.isEmpty) {
      messenger.showSnackBar(
        const SnackBar(content: Text('Please fill all fields')),
      );
      return;
    }

    setState(() {
      _isLoading = true;
    });

    try {
      String uid = _auth.currentUser!.uid;

      // Firestore mein project create karna
      await _firestore.collection('projects').doc(uid).set({
        'studentId': uid,
        'projectTitle': _titleController.text.trim(),
        'description': _descController.text.trim(),
        'technologies': _techController.text.trim(),
        'supervisorName': _supervisorController.text.trim(),
        'progressStatus': 'Initiated',
        'createdAt': DateTime.now(),
      });

      // Pre-saved navigator aur messenger use kiye, context ka jhanjhat khatam!
      messenger.showSnackBar(
        const SnackBar(
          content: Text('Project Information Submitted Successfully!'),
        ),
      );
      navigator.pop();
    } catch (e) {
      messenger.showSnackBar(SnackBar(content: Text('Error: ${e.toString()}')));
    } finally {
      // Check lagaya taake agar widget tree se hat jaye toh crash na ho
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Add Final Year Project'),
        backgroundColor: Colors.blue.shade800,
        foregroundColor: Colors.white,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Enter Project Details',
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  color: Colors.blue,
                ),
              ),
              const SizedBox(height: 20),
              TextField(
                controller: _titleController,
                decoration: const InputDecoration(
                  labelText: 'Project Title',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 15),
              TextField(
                controller: _descController,
                maxLines: 3,
                decoration: const InputDecoration(
                  labelText: 'Project Description',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 15),
              TextField(
                controller: _techController,
                decoration: const InputDecoration(
                  labelText: 'Technologies Used (e.g. Flutter, Firebase)',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 15),
              TextField(
                controller: _supervisorController,
                decoration: const InputDecoration(
                  labelText: 'Supervisor Name',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 25),
              _isLoading
                  ? const Center(child: CircularProgressIndicator())
                  : ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        minimumSize: const Size(double.infinity, 50),
                        backgroundColor: Colors.blue.shade800,
                      ),
                      onPressed: _submitProject,
                      child: const Text(
                        'Submit Project',
                        style: TextStyle(fontSize: 18, color: Colors.white),
                      ),
                    ),
            ],
          ),
        ),
      ),
    );
  }
}
