// lib/screens/post_chirp_screen.dart
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class PostChirpScreen extends StatefulWidget {
  const PostChirpScreen({super.key});

  @override
  State<PostChirpScreen> createState() => _PostChirpScreenState();
}

class _PostChirpScreenState extends State<PostChirpScreen> {
  final _textController = TextEditingController();
  var _isLoading = false;
  static const int _maxChirpLength = 280;

  @override
  void initState() {
    super.initState();
    _textController.addListener(() => setState(() {}));
  }

  // ======================= NEW FEATURE: HASHTAG PARSING =======================
  List<String> _extractHashtags(String text) {
    // This regex finds words starting with #
    RegExp hashtagRegex = RegExp(r"#\w+");
    // Find all matches and convert them to a list of lowercase strings
    return hashtagRegex
        .allMatches(text)
        .map((match) => match.group(0)!.toLowerCase())
        .toList();
  }
  // ==========================================================================

  Future<void> _postChirp() async {
    final chirpText = _textController.text.trim();
    final user = FirebaseAuth.instance.currentUser;

    if (chirpText.isEmpty || user == null) {
      // Basic validation
      return;
    }

    setState(() => _isLoading = true);

    try {
      final userData = await FirebaseFirestore.instance.collection('users').doc(user.uid).get();
      final username = userData.data()?['username'] ?? 'Anonymous';
      final userImage = userData.data()?['userImage'] ?? '';

      // --- NEW: Extract and process hashtags ---
      final hashtags = _extractHashtags(chirpText);

      // Create a batch write to perform multiple operations atomically
      WriteBatch batch = FirebaseFirestore.instance.batch();

      // 1. Add the new chirp to the 'chirps' collection
      DocumentReference chirpRef = FirebaseFirestore.instance.collection('chirps').doc();
      batch.set(chirpRef, {
        'text': chirpText,
        'createdAt': Timestamp.now(),
        'userId': user.uid,
        'username': username,
        'userImage': userImage,
        'likes': [],
        'hashtags': hashtags, // Store the hashtags in the chirp document
      });

      // 2. Update the count for each hashtag in the 'hashtags' collection
      for (String tag in hashtags) {
        DocumentReference tagRef = FirebaseFirestore.instance.collection('hashtags').doc(tag);
        batch.set(tagRef, {'count': FieldValue.increment(1)}, SetOptions(merge: true));
      }

      // Commit all operations in the batch
      await batch.commit();
      // --- END OF NEW LOGIC ---

      if (!mounted) return;
      Navigator.of(context).pop();

    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('Could not post chirp. Please try again.'),
          backgroundColor: Theme.of(context).colorScheme.error,
        ),
      );
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  void dispose() {
    _textController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final currentLength = _textController.text.length;
    final isPostButtonEnabled = currentLength > 0 && currentLength <= _maxChirpLength && !_isLoading;
    final remainingChars = _maxChirpLength - currentLength;

    return Scaffold(
      appBar: AppBar(
        title: const Text('New Chirp'),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 8.0),
            child: TextButton(
              onPressed: isPostButtonEnabled ? _postChirp : null,
              child: _isLoading
                  ? const SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(strokeWidth: 2.0),
              )
                  : const Text('Post', style: TextStyle(fontSize: 16)),
            ),
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            Expanded(
              child: TextField(
                controller: _textController,
                decoration: const InputDecoration(
                  hintText: "What's happening?",
                  border: InputBorder.none,
                ),
                maxLines: null,
                autofocus: true,
                textCapitalization: TextCapitalization.sentences,
              ),
            ),
            const Divider(),
            const SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                Text(
                  '$remainingChars',
                  style: TextStyle(
                    fontSize: 14,
                    color: remainingChars < 0 ? Colors.red : Colors.grey,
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
