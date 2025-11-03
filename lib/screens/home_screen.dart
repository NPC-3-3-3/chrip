// lib/screens/home_screen.dart
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../widgets/chirp_item.dart';
import 'profile_screen.dart';
import 'settings_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  void _navigateToProfile(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;
    if (user != null) {
      Navigator.of(context).push(MaterialPageRoute(
        builder: (context) => ProfileScreen(userId: user.uid),
      ));
    }
  }

  @override
  Widget build(BuildContext context) {
    final currentUser = FirebaseAuth.instance.currentUser;

    // This Scaffold provides the AppBar for the HomeScreen ONLY.
    return Scaffold(
      appBar: AppBar(
        elevation: 0.5,
        shape: Border(bottom: BorderSide(color: Colors.grey.withOpacity(0.2), width: 1)),
        backgroundColor: Theme.of(context).scaffoldBackgroundColor,
        leading: Builder(
          builder: (context) => GestureDetector(
            onTap: () => _navigateToProfile(context),
            child: Padding(
              padding: const EdgeInsets.all(8.0),
              child: CircleAvatar(
                backgroundImage: (currentUser?.photoURL != null && currentUser!.photoURL!.isNotEmpty)
                    ? NetworkImage(currentUser.photoURL!)
                    : null,
                child: (currentUser?.photoURL == null || currentUser!.photoURL!.isEmpty)
                    ? const Icon(Icons.person, size: 20)
                    : null,
              ),
            ),
          ),
        ),
        title: const Text('Home', style: TextStyle(fontWeight: FontWeight.bold)),
        centerTitle: true,
        actions: [
          // --- *** THE FIX IS HERE *** ---
          // We explicitly set the color of the settings icon.
          IconButton(
            // Use a theme-aware color for the icon
            icon: Icon(
              Icons.settings_outlined,
              color: Theme.of(context).brightness == Brightness.dark
                  ? Colors.grey.shade400  // Lighter gray for dark mode
                  : Colors.grey.shade600, // Darker gray for light mode
            ),
            tooltip: 'Settings',
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute(builder: (context) => const SettingsScreen()),
              );
            },
          ),
          // --- *** END OF FIX *** ---
        ],
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance
            .collection('chirps')
            .orderBy('createdAt', descending: true)
            .snapshots(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
            return const Center(child: Text('No posts yet. Be the first to post!'));
          }
          final chirps = snapshot.data!.docs;
          return ListView.builder(
            itemCount: chirps.length,
            itemBuilder: (context, index) {
              final chirpData = chirps[index].data() as Map<String, dynamic>;
              return ChirpItem(
                data: chirpData,
                chirpId: chirps[index].id,
              );
            },
          );
        },
      ),
    );
  }
}
