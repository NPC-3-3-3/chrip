// lib/screens/chirp_detail_screen.dart
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:timeago/timeago.dart' as timeago;
import '../widgets/chirp_item.dart'; // We'll reuse the ChirpItem to display the main post

class ChirpDetailScreen extends StatefulWidget {
  final String chirpId;

  const ChirpDetailScreen({super.key, required this.chirpId});

  @override
  State<ChirpDetailScreen> createState() => _ChirpDetailScreenState();
}

class _ChirpDetailScreenState extends State<ChirpDetailScreen> {
  final _commentController = TextEditingController();
  final _currentUser = FirebaseAuth.instance.currentUser;

  @override
  void dispose() {
    _commentController.dispose();
    super.dispose();
  }

  Future<void> _addComment() async {
    if (_commentController.text.trim().isEmpty || _currentUser == null) {
      return;
    }

    // Since we will use context after an await, store a reference to it first.
    final currentContext = context;

    final userDoc = await FirebaseFirestore.instance.collection('users').doc(_currentUser!.uid).get();
    final userData = userDoc.data();

    // Add the comment to the 'comments' subcollection
    await FirebaseFirestore.instance
        .collection('chirps')
        .doc(widget.chirpId)
        .collection('comments')
        .add({
      'text': _commentController.text.trim(),
      'createdAt': Timestamp.now(),
      'uid': _currentUser!.uid,
      'username': userData?['displayName'] ?? 'Anonymous',
      'userImage': userData?['photoURL'] ?? '',
    });

    // Increment the comment count on the main chirp document
    await FirebaseFirestore.instance.collection('chirps').doc(widget.chirpId).update({
      'commentCount': FieldValue.increment(1),
    });

    // *** THIS IS THE FIX ***
    // Before using 'context' after an 'await', check if the widget is still mounted.
    if (!mounted) return;

    _commentController.clear();
    // Now it's safe to use the context.
    FocusScope.of(currentContext).unfocus();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Post'),
      ),
      body: Column(
        children: [
          Expanded(
            child: CustomScrollView(
              slivers: [
                // 1. Show the original chirp at the top
                SliverToBoxAdapter(
                  child: FutureBuilder<DocumentSnapshot>(
                    future: FirebaseFirestore.instance.collection('chirps').doc(widget.chirpId).get(),
                    builder: (context, snapshot) {
                      if (!snapshot.hasData) {
                        return const Center(child: CircularProgressIndicator());
                      }
                      final chirpData = snapshot.data!.data() as Map<String, dynamic>;
                      // We can reuse ChirpItem to display the main post in a consistent style
                      return ChirpItem(data: chirpData, chirpId: widget.chirpId);
                    },
                  ),
                ),
                // 2. Show a header for the comments section
                const SliverToBoxAdapter(
                  child: Padding(
                    padding: EdgeInsets.all(16.0),
                    child: Text('Comments', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
                  ),
                ),
                // 3. Display the list of comments
                StreamBuilder<QuerySnapshot>(
                  stream: FirebaseFirestore.instance
                      .collection('chirps')
                      .doc(widget.chirpId)
                      .collection('comments')
                      .orderBy('createdAt', descending: true)
                      .snapshots(),
                  builder: (context, snapshot) {
                    if (snapshot.connectionState == ConnectionState.waiting) {
                      return const SliverToBoxAdapter(child: Center(child: CircularProgressIndicator()));
                    }
                    if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
                      return const SliverToBoxAdapter(
                        child: Center(child: Padding(padding: EdgeInsets.all(20), child: Text('No comments yet.'))),
                      );
                    }

                    final comments = snapshot.data!.docs;

                    return SliverList(
                      delegate: SliverChildBuilderDelegate(
                            (context, index) {
                          final commentData = comments[index].data() as Map<String, dynamic>;
                          return _buildCommentItem(commentData);
                        },
                        childCount: comments.length,
                      ),
                    );
                  },
                ),
              ],
            ),
          ),
          // 4. Input field for adding a new comment
          _buildCommentInputField(),
        ],
      ),
    );
  }

  // Helper widget to display a single comment
  Widget _buildCommentItem(Map<String, dynamic> commentData) {
    final timestamp = commentData['createdAt'] as Timestamp?;
    final formattedTime = timestamp != null ? timeago.format(timestamp.toDate()) : 'just now';

    return ListTile(
      leading: CircleAvatar(
        backgroundImage: (commentData['userImage'] != null && commentData['userImage'].isNotEmpty)
            ? NetworkImage(commentData['userImage'])
            : null,
        child: (commentData['userImage'] == null || commentData['userImage'].isEmpty)
            ? const Icon(Icons.person)
            : null,
      ),
      title: Text(commentData['username'] ?? 'Anonymous', style: const TextStyle(fontWeight: FontWeight.bold)),
      subtitle: Text(commentData['text'] ?? ''),
      trailing: Text(formattedTime, style: const TextStyle(color: Colors.grey, fontSize: 12)),
    );
  }

  // Helper widget for the text input field at the bottom
  Widget _buildCommentInputField() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12.0, vertical: 8.0),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        border: Border(top: BorderSide(color: Colors.grey.shade800, width: 0.5)),
      ),
      child: Row(
        children: [
          Expanded(
            child: TextField(
              controller: _commentController,
              decoration: const InputDecoration(
                hintText: 'Post your reply...',
                border: InputBorder.none,
              ),
              textCapitalization: TextCapitalization.sentences,
            ),
          ),
          IconButton(
            icon: const Icon(Icons.send),
            onPressed: _addComment,
          ),
        ],
      ),
    );
  }
}
