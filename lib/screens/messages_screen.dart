// lib/screens/messages_screen.dart
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'new_message_screen.dart';
import 'chat_screen.dart';

class MessagesScreen extends StatefulWidget {
  const MessagesScreen({super.key});

  @override
  State<MessagesScreen> createState() => _MessagesScreenState();
}

class _MessagesScreenState extends State<MessagesScreen> {
  final String _currentUserId = FirebaseAuth.instance.currentUser!.uid;

  // Helper function to get the other user's data from a chat room document
  Future<Map<String, dynamic>?> _getOtherUserData(DocumentSnapshot chatDoc) async {
    // The participant IDs are stored in an array
    List<dynamic> participants = chatDoc.get('participants');
    // Find the ID that is NOT the current user's
    String otherUserId = participants.firstWhere((id) => id != _currentUserId, orElse: () => '');

    if (otherUserId.isEmpty) return null;

    // Fetch the other user's document from the 'users' collection
    final userDoc = await FirebaseFirestore.instance.collection('users').doc(otherUserId).get();
    if (userDoc.exists) {
      // Return the user data along with their UID for navigation
      return {...userDoc.data()!, 'uid': userDoc.id};
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Messages'),
        actions: [
          IconButton(
            icon: const Icon(Icons.add_comment_outlined),
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute(builder: (ctx) => const NewMessageScreen()),
              );
            },
            tooltip: 'New Message',
          ),
        ],
      ),
      body: StreamBuilder<QuerySnapshot>(
        // Query the 'chats' collection for documents where the 'participants' array contains the current user's ID
        stream: FirebaseFirestore.instance
            .collection('chats')
            .where('participants', arrayContains: _currentUserId)
            .snapshots(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            // If there's an error (like a missing index), show it.
            return Center(child: Text('Error: ${snapshot.error}'));
          }
          if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
            return _buildEmptyState(context); // Show the "Inbox is Empty" UI
          }

          final chatDocs = snapshot.data!.docs;

          return ListView.builder(
            itemCount: chatDocs.length,
            itemBuilder: (context, index) {
              final chatDoc = chatDocs[index];
              return FutureBuilder<Map<String, dynamic>?>(
                future: _getOtherUserData(chatDoc),
                builder: (context, userSnapshot) {
                  if (userSnapshot.connectionState == ConnectionState.waiting) {
                    return const ListTile(
                      leading: CircleAvatar(),
                      title: Text('Loading...'),
                      subtitle: Text(''),
                    );
                  }
                  if (!userSnapshot.hasData || userSnapshot.data == null) {
                    return const ListTile(
                      leading: CircleAvatar(child: Icon(Icons.error)),
                      title: Text('User not found'),
                    );
                  }

                  final userData = userSnapshot.data!;
                  final recipientName = userData['displayName'] ?? 'No Name';
                  final recipientPhotoUrl = userData['photoURL'] ?? '';
                  final recipientId = userData['uid'];

                  return ListTile(
                    leading: CircleAvatar(
                      backgroundImage: recipientPhotoUrl.isNotEmpty ? NetworkImage(recipientPhotoUrl) : null,
                      child: recipientPhotoUrl.isEmpty ? const Icon(Icons.person) : null,
                    ),
                    title: Text(recipientName, style: const TextStyle(fontWeight: FontWeight.bold)),
                    subtitle: const Text("Tap to view conversation"),
                    onTap: () {
                      Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (ctx) => ChatScreen(
                            recipientId: recipientId,
                            recipientName: recipientName,
                          ),
                        ),
                      );
                    },
                  );
                },
              );
            },
          );
        },
      ),
    );
  }

  Widget _buildEmptyState(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.mail_outline_rounded, size: 80, color: Colors.grey.shade600),
            const SizedBox(height: 24),
            Text('Your Inbox is Empty', style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold)),
            const SizedBox(height: 12),
            Text("Conversations you start will appear here.", style: Theme.of(context).textTheme.bodyLarge?.copyWith(color: Colors.grey.shade500), textAlign: TextAlign.center),
          ],
        ),
      ),
    );
  }
}
