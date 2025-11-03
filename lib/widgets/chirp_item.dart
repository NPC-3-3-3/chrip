// lib/widgets/chirp_item.dart
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:share_plus/share_plus.dart';
import 'package:timeago/timeago.dart' as timeago;
import '../screens/profile_screen.dart';
import '../screens/chirp_detail_screen.dart';

class ChirpItem extends StatelessWidget {
  final Map<String, dynamic> data;
  final String chirpId;
  const ChirpItem({super.key, required this.data, required this.chirpId});

  // --- Your top-level functions are correct. No changes needed here. ---
  Future<void> _toggleLike(String chirpId, List<dynamic> currentLikes) async {
    final currentUser = FirebaseAuth.instance.currentUser;
    if (currentUser == null) return;
    final String likerId = currentUser.uid;
    final chirpRef = FirebaseFirestore.instance.collection('chirps').doc(chirpId);
    final String authorId = data['uid'];

    if (currentLikes.contains(likerId)) {
      await chirpRef.update({'likes': FieldValue.arrayRemove([likerId])});
    } else {
      await chirpRef.update({'likes': FieldValue.arrayUnion([likerId])});
      if (likerId != authorId) {
        final userDoc = await FirebaseFirestore.instance.collection('users').doc(likerId).get();
        final likerUsername = userDoc.data()?['displayName'] ?? 'Someone';
        await FirebaseFirestore.instance.collection('users').doc(authorId).collection('notifications').add({
          'type': 'like', 'fromUserId': likerId, 'fromUsername': likerUsername, 'chirpId': chirpId,
          'chirpText': data['text'], 'createdAt': Timestamp.now(), 'isRead': false,
        });
      }
    }
  }

  void _shareChirp(BuildContext context, String chirpText) {
    final String shareContent = '"$chirpText" - from Chirp App';
    Share.share(shareContent);
  }

  Future<void> _toggleRepost(String originalChirpId, Map<String, dynamic> originalChirpData) async {
    final currentUser = FirebaseAuth.instance.currentUser;
    if (currentUser == null) return;
    final String userId = currentUser.uid;
    final chirpRef = FirebaseFirestore.instance.collection('chirps').doc(originalChirpId);
    final reposts = List<dynamic>.from(originalChirpData['reposts'] ?? []);
    if (reposts.contains(userId)) {
      await chirpRef.update({'reposts': FieldValue.arrayRemove([userId])});
      final repostQuery = await FirebaseFirestore.instance.collection('chirps').where('repostedBy', isEqualTo: userId).where('originalChirpId', isEqualTo: originalChirpId).limit(1).get();
      if (repostQuery.docs.isNotEmpty) {
        await repostQuery.docs.first.reference.delete();
      }
    } else {
      await chirpRef.update({'reposts': FieldValue.arrayUnion([userId])});
      final userDoc = await FirebaseFirestore.instance.collection('users').doc(userId).get();
      final reposterUsername = userDoc.data()?['displayName'] ?? 'Someone';
      await FirebaseFirestore.instance.collection('chirps').add({
        'repostedBy': userId, 'repostedByUsername': reposterUsername, 'originalChirpId': originalChirpId,
        'createdAt': Timestamp.now(), 'uid': originalChirpData['uid'], 'text': originalChirpData['text'],
        'username': originalChirpData['username'], 'userImage': originalChirpData['userImage'],
      });
    }
  }
  // --- End of top-level functions ---

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 0,
      margin: EdgeInsets.zero,
      color: Colors.transparent, // Makes the card invisible
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.zero), // Removes rounded corners
      child: InkWell( // This is the "other activity" that was missing. Handles tap on the whole item.
        onTap: () {
          // Navigate to the detail screen when the main body is tapped.
          Navigator.of(context).push(
            MaterialPageRoute(builder: (context) => ChirpDetailScreen(chirpId: chirpId)),
          );
        },
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Your existing UI structure is placed inside the Card and InkWell
            _buildRepostHeader(context),
            _buildMainChirp(context),
            // Add the bottom border here, outside the main content
            Divider(height: 1, color: Colors.grey.shade800, thickness: 0.5),
          ],
        ),
      ),
    );
  }

  Widget _buildRepostHeader(BuildContext context) {
    final bool isRepost = data['repostedBy'] != null;
    if (!isRepost) return const SizedBox.shrink(); // Return an empty widget if not a repost

    final String? reposterUsername = data['repostedByUsername'];
    return Padding(
      padding: const EdgeInsets.only(left: 48.0, top: 8, bottom: 4),
      child: Row(
        children: [
          const Icon(Icons.repeat, size: 16, color: Colors.grey),
          const SizedBox(width: 8),
          Text('${reposterUsername ?? 'Someone'} reposted', style: const TextStyle(color: Colors.grey, fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }

  Widget _buildMainChirp(BuildContext context) {
    final currentUser = FirebaseAuth.instance.currentUser;
    final timestamp = data['createdAt'] as Timestamp?;
    final formattedTime = timestamp != null ? timeago.format(timestamp.toDate()) : 'just now';

    final username = data['username'] ?? 'Anonymous';
    final userImage = data['userImage'] ?? '';
    final chirpText = data['text'] ?? '';
    final authorId = data['uid'] ?? '';

    final List<dynamic> likes = data['likes'] ?? [];
    final bool isLikedByCurrentUser = currentUser != null ? likes.contains(currentUser.uid) : false;

    final List<dynamic> reposts = data['reposts'] ?? [];
    final bool isRepostedByCurrentUser = currentUser != null ? reposts.contains(currentUser.uid) : false;

    final int commentCount = data['commentCount'] ?? 0;
    // final bool isRepost = data['repostedBy'] != null; // <--- THIS IS THE LINE I REMOVED

    return Container(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
      // The bottom border is now handled by the Divider in the build method
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          GestureDetector(
            onTap: () {
              if (authorId.isNotEmpty) {
                Navigator.of(context).push(MaterialPageRoute(builder: (ctx) => ProfileScreen(userId: authorId)));
              }
            },
            child: CircleAvatar(
              radius: 24,
              backgroundImage: userImage.isNotEmpty ? NetworkImage(userImage) : null,
              child: userImage.isEmpty ? const Icon(Icons.person, size: 24) : null,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(username, style: const TextStyle(fontWeight: FontWeight.bold)),
                    const SizedBox(width: 8),
                    Text('· $formattedTime', style: const TextStyle(color: Colors.grey)),
                  ],
                ),
                const SizedBox(height: 4),
                Text(chirpText, style: const TextStyle(fontSize: 16, height: 1.4)),
                const SizedBox(height: 12),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    _buildActionButton(Icons.chat_bubble_outline, commentCount.toString(), () { /* No action needed here as parent InkWell handles it */ }),
                    _buildActionButton(Icons.repeat, reposts.length.toString(), () => _toggleRepost(chirpId, data), color: isRepostedByCurrentUser ? Colors.green : Colors.grey),
                    _buildActionButton(isLikedByCurrentUser ? Icons.favorite : Icons.favorite_border, likes.length.toString(), () => _toggleLike(chirpId, likes), color: isLikedByCurrentUser ? Colors.pink : Colors.grey),
                    _buildActionButton(Icons.ios_share, null, () => _shareChirp(context, chirpText)),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // --- Using InkWell is now SAFE because the parent is a Card ---
  Widget _buildActionButton(IconData icon, String? text, VoidCallback onPressed, {Color color = Colors.grey}) {
    // We use a Material to contain the InkWell, this is a robust pattern.
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onPressed,
        borderRadius: BorderRadius.circular(20), // makes the splash circular
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8.0, vertical: 4.0),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: 18, color: color),
              if (text != null && text.isNotEmpty && text != "0") ...[
                const SizedBox(width: 6),
                Text(text, style: TextStyle(color: color, fontSize: 14)),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
