// lib/screens/discover_screen.dart
import 'package:flutter/material.dart';

class DiscoverScreen extends StatelessWidget {
  const DiscoverScreen({super.key});  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        // NEW: A more engaging AppBar with a built-in search field look.
        title: Container(
          width: double.infinity,
          height: 40,
          decoration: BoxDecoration(
            color: Colors.grey[200],
            borderRadius: BorderRadius.circular(20),
          ),
          child: Center(
            child: TextField(
              decoration: InputDecoration(
                prefixIcon: const Icon(Icons.search, color: Colors.grey),
                hintText: 'Search Chirp',
                border: InputBorder.none,
                hintStyle: TextStyle(color: Colors.grey[600]),
              ),
            ),
          ),
        ),
        backgroundColor: Colors.white,
        elevation: 1.0, // Subtle shadow for depth
      ),
      body: ListView(
        children: [
          // NEW: A section for trending topics.
          _buildSectionHeader(context, "Trends for you"),
          _buildTrendItem(context, "1 · Trending", "#FlutterDev", "35.1K Chirps"),
          _buildTrendItem(context, "2 · Trending", "Dart 3.0", "12.7K Chirps"),
          _buildTrendItem(context, "3 · Music", "#NewAlbum", "5,832 Chirps"),
          _buildTrendItem(context, "4 · Trending", "GoogleIO", "2,105 Chirps"),
          const Divider(height: 16, thickness: 1),

          // NEW: A section to suggest users to follow.
          _buildSectionHeader(context, "Who to follow"),
          _buildUserToFollow(
            context,
            'https://randomuser.me/api/portraits/women/44.jpg',
            'Maria Garcia',
            '@m_garcia',
          ),
          _buildUserToFollow(
            context,
            'https://randomuser.me/api/portraits/men/46.jpg',
            'David Smith',
            '@davidsmith_dev',
          ),
          _buildUserToFollow(
            context,
            'https://randomuser.me/api/portraits/women/79.jpg',
            'Aisha Khan',
            '@aishacodes',
          ),
          const Divider(height: 16, thickness: 1),
        ],
      ),
    );
  }

  // Helper widget for section titles like "Trends for you"
  Widget _buildSectionHeader(BuildContext context, String title) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 12.0),
      child: Text(
        title,
        style: const TextStyle(
          fontSize: 20,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }

  // Helper widget for a single trending item.
  Widget _buildTrendItem(BuildContext context, String category, String title, String chirpCount) {
    return ListTile(
      title: Text(category, style: const TextStyle(color: Colors.grey, fontSize: 14)),
      subtitle: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
          const SizedBox(height: 2),
          Text(chirpCount, style: const TextStyle(color: Colors.grey)),
        ],
      ),
      trailing: const Icon(Icons.more_horiz),
      onTap: () {
        // Placeholder for navigation
      },
    );
  }

  // Helper widget for a single user suggestion.
  Widget _buildUserToFollow(BuildContext context, String imageUrl, String name, String handle) {
    return ListTile(
      leading: CircleAvatar(
        radius: 25,
        backgroundImage: NetworkImage(imageUrl),
      ),
      title: Text(name, style: const TextStyle(fontWeight: FontWeight.bold)),
      subtitle: Text(handle, style: const TextStyle(color: Colors.grey)),
      trailing: ActionChip(
        label: const Text('Follow'),
        onPressed: () {
          // Placeholder for follow functionality
        },
        backgroundColor: Colors.black,
        labelStyle: const TextStyle(color: Colors.white),
      ),
      onTap: () {
        // Placeholder for navigating to user profile
      },
    );
  }
}
