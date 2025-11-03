// lib/screens/notifications_screen.dart
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:timeago/timeago.dart' as timeago;

class NotificationsScreen extends StatelessWidget {
  const NotificationsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final currentUser = FirebaseAuth.instance.currentUser;

    if (currentUser == null) {
      return const Center(child: Text('Please log in to see your notifications.'));
    }

    return Scaffold(
      // We are using the AppBar from MainScreen, so no AppBar here.
      body: StreamBuilder<QuerySnapshot>(
        // Listen to the notifications subcollection for the currently logged-in user
        stream: FirebaseFirestore.instance
            .collection('users')
            .doc(currentUser.uid)
            .collection('notifications')
            .orderBy('createdAt', descending: true)
            .snapshots(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
            return const Center(
              child: Text(
                'You have no notifications yet.',
                style: TextStyle(color: Colors.grey),
              ),
            );
          }

          final notifications = snapshot.data!.docs;

          return ListView.builder(
            itemCount: notifications.length,
            itemBuilder: (context, index) {
              final notificationData = notifications[index].data() as Map<String, dynamic>;
              return _buildNotificationItem(context, notificationData);
            },
          );
        },
      ),
    );
  }

  // Helper widget to build a single notification list item
  Widget _buildNotificationItem(BuildContext context, Map<String, dynamic> data) {
    final String type = data['type'] ?? '';
    final String fromUsername = data['fromUsername'] ?? 'Someone';
    final String chirpText = data['chirpText'] ?? '';
    final Timestamp timestamp = data['createdAt'] ?? Timestamp.now();

    IconData iconData;
    Color iconColor;
    String message;

    switch (type) {
      case 'like':
        iconData = Icons.favorite;
        iconColor = Colors.pink;
        message = ' liked your post';
        break;
    // You can add cases for 'repost', 'follow', etc. here later
      default:
        iconData = Icons.notifications;
        iconColor = Colors.grey;
        message = ' sent you a notification.';
    }

    return ListTile(
      leading: Icon(iconData, color: iconColor),
      title: RichText(
        text: TextSpan(
          style: DefaultTextStyle.of(context).style,
          children: <TextSpan>[
            TextSpan(text: fromUsername, style: const TextStyle(fontWeight: FontWeight.bold)),
            TextSpan(text: message),
          ],
        ),
      ),
      subtitle: Text(
        '"$chirpText"',
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: const TextStyle(color: Colors.grey),
      ),
      trailing: Text(
        timeago.format(timestamp.toDate()),
        style: const TextStyle(color: Colors.grey, fontSize: 12),
      ),
      onTap: () {
        // TODO: Navigate to the specific chirp when tapped
      },
    );
  }
}
