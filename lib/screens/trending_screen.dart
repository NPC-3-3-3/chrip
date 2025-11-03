// lib/screens/trending_screen.dart
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import './hashtag_screen.dart'; // 1. IMPORT THE NEW SCREEN

class TrendingScreen extends StatelessWidget {
  const TrendingScreen({super.key});

  @override
  Widget build(BuildContext context) {
    // This widget is designed to be embedded, so it correctly has no Scaffold.
    return StreamBuilder<QuerySnapshot>(
      stream: FirebaseFirestore.instance
          .collection('hashtags')
          .orderBy('count', descending: true)
          .limit(20)
          .snapshots(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }
        if (snapshot.hasError) {
          return const Center(child: Text("Something went wrong."));
        }
        if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
          return const Center(
            child: Padding(
              padding: EdgeInsets.all(16.0),
              child: Text(
                "No trending topics yet. Post with a #hashtag to start one!",
                style: TextStyle(color: Colors.grey, fontSize: 16),
                textAlign: TextAlign.center,
              ),
            ),
          );
        }

        final tags = snapshot.data!.docs;

        return ListView.separated(
          itemCount: tags.length,
          separatorBuilder: (context, index) => Divider(height: 1, color: Colors.grey.shade800),
          itemBuilder: (context, index) {
            final tagData = tags[index].data() as Map<String, dynamic>;
            final tagName = tags[index].id; // This is the hashtag name, e.g., "#flutter"
            final postCount = tagData['count'] ?? 0;

            return ListTile(
              contentPadding: const EdgeInsets.symmetric(vertical: 8.0, horizontal: 16.0),
              title: Text(
                tagName,
                style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
              ),
              subtitle: Text(
                '$postCount posts',
                style: const TextStyle(color: Colors.grey),
              ),
              trailing: const Icon(Icons.chevron_right), // Changed for better UX
              // *** THIS IS THE FIX ***
              onTap: () {
                // 2. Navigate to the HashtagScreen, passing the tapped hashtag name
                Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (context) => HashtagScreen(hashtag: tagName),
                  ),
                );
              },
            );
          },
        );
      },
    );
  }
}
