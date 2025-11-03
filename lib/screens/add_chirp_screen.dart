// lib/screens/add_chirp_screen.dart
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class AddChirpScreen extends StatefulWidget {
  const AddChirpScreen({super.key});

  @override
  State<AddChirpScreen> createState() => _AddChirpScreenState();
}

class _AddChirpScreenState extends State<AddChirpScreen> {
  final _textController = TextEditingController();
  bool _isLoading = false;
  double _charCount = 0; // This will now be used

  @override
  void initState() {
    super.initState();
    _textController.addListener(() {
      setState(() {
        _charCount = _textController.text.length.toDouble();
      });
    });
  }

  @override
  void dispose() {
    _textController.dispose();
    super.dispose();
  }

  Future<void> _postChirp() async {
    final user = FirebaseAuth.instance.currentUser;
    final text = _textController.text.trim();

    if (user == null || text.isEmpty) {
      return;
    }

    setState(() {
      _isLoading = true;
    });

    try {
      final userDoc = await FirebaseFirestore.instance.collection('users').doc(user.uid).get();
      final userData = userDoc.data();

      await FirebaseFirestore.instance.collection('chirps').add({
        'text': text,
        'createdAt': Timestamp.now(),
        'uid': user.uid,
        'username': userData?['displayName'] ?? 'Anonymous',
        'userImage': userData?['photoURL'] ?? '',
        'likes': [],
        'reposts': [],
        'commentCount': 0,
      });

      if (mounted) {
        Navigator.of(context).pop();
      }
    } catch (e) {
      setState(() {
        _isLoading = false;
      });
      if(mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to post chirp: $e')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    // Determine the color of the character count indicator
    final double progress = _charCount / 280.0;
    Color progressColor = Colors.blue;
    if (progress > 1.0) {
      progressColor = Colors.red;
    } else if (progress > 0.9) {
      progressColor = Colors.orange;
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('New Post'),
        actions: [
          // *** FIX FOR THE UNUSED_FIELD WARNING ***
          // Display the character count indicator
          if (_textController.text.isNotEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8.0),
              child: Center(
                child: SizedBox(
                  width: 24,
                  height: 24,
                  child: CircularProgressIndicator(
                    value: progress,
                    strokeWidth: 3,
                    color: progressColor,
                    backgroundColor: Colors.grey.shade700,
                  ),
                ),
              ),
            ),
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: FilledButton(
              // Disable button if loading, empty, or over the character limit
              onPressed: (_isLoading || _textController.text.trim().isEmpty || _charCount > 280) ? null : _postChirp,
              child: _isLoading ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2)) : const Text('Post'),
            ),
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            if (_isLoading) const LinearProgressIndicator(),
            const SizedBox(height: 10),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // In a real app, you'd fetch and show the user's avatar
                CircleAvatar(
                  backgroundImage: FirebaseAuth.instance.currentUser?.photoURL != null
                      ? NetworkImage(FirebaseAuth.instance.currentUser!.photoURL!)
                      : null,
                  child: FirebaseAuth.instance.currentUser?.photoURL == null
                      ? const Icon(Icons.person)
                      : null,
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: TextField(
                    controller: _textController,
                    autofocus: true,
                    maxLength: 280,
                    maxLines: null, // Allows the text field to grow
                    decoration: const InputDecoration(
                      hintText: "What's happening?",
                      border: InputBorder.none,
                      counterText: '', // Hide the default counter
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
