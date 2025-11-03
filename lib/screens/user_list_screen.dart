// lib/screens/user_list_screen.dart
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'profile_screen.dart'; // To navigate to other profiles from the list

class UserListScreen extends StatelessWidget {
  final String title;
  final List<String> userIds;

  const UserListScreen({
    super.key,
    required this.title,
    required this.userIds,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(title),
      ),
      body: userIds.isEmpty
          ? Center(
        child: Text('No users to display.'),
      )
          : ListView.builder(
        itemCount: userIds.length,
        itemBuilder: (context, index) {
          // For each user ID, fetch the user document
          return FutureBuilder<DocumentSnapshot>(
            future: FirebaseFirestore.instance.collection('users').doc(userIds[index]).get(),
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                // Show a placeholder while loading
                return const ListTile(
                  leading: CircleAvatar(),
                  title: Text('Loading...'),
                );
              }
              if (!snapshot.hasData || !snapshot.data!.exists) {
                return const SizedBox.shrink(); // Don't show if user not found
              }

              final userData = snapshot.data!.data() as Map<String, dynamic>;
              final displayName = userData['displayName'] ?? 'No Name';
              final photoURL = userData['photoURL'] ?? '';

              return ListTile(
                leading: CircleAvatar(
                  backgroundImage: photoURL.isNotEmpty ? NetworkImage(photoURL) : null,
                  child: photoURL.isEmpty ? const Icon(Icons.person) : null,
                ),
                title: Text(displayName),
                onTap: () {
                  // Allow tapping on a user in the list to go to their profile
                  Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (context) => ProfileScreen(userId: userIds[index]),
                    ),
                  );
                },
              );
            },
          );
        },
      ),
    );
  }
}
