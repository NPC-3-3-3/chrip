// lib/screens/search_screen.dart
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'profile_screen.dart';    // To navigate to user profiles
import 'trending_screen.dart';  // We will embed this screen directly

class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

// ======================= THE FIX =======================
// We need to use a TickerProvider to manage the TabBar animation.
class _SearchScreenState extends State<SearchScreen> with SingleTickerProviderStateMixin {
// =======================================================
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';
  late TabController _tabController; // Controller for the tabs

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this); // Initialize with 2 tabs
    _searchController.addListener(() {
      if (mounted) {
        setState(() {
          _searchQuery = _searchController.text.trim();
        });
      }
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // We wrap the Scaffold in a DefaultTabController
    return Scaffold(
      appBar: AppBar(
        // The search bar is now the title
        title: TextField(
          controller: _searchController,
          autofocus: false, // Set to false to not open keyboard immediately
          decoration: InputDecoration(
            hintText: 'Search...',
            border: InputBorder.none,
            hintStyle: TextStyle(color: Colors.grey.shade400),
          ),
          style: const TextStyle(fontSize: 18),
          onTap: () {
            // When user taps search, switch to the "Users" tab
            _tabController.animateTo(0);
          },
        ),
        // The TabBar is placed at the bottom of the AppBar
        bottom: TabBar(
          controller: _tabController,
          tabs: const [
            Tab(text: 'Users'),
            Tab(text: 'Trending'),
          ],
        ),
      ),
      // The body is now a TabBarView to show the content for the selected tab
      body: TabBarView(
        controller: _tabController,
        children: [
          // Content for the "Users" tab
          _searchQuery.isEmpty
              ? _buildInitialState()
              : _buildSearchResults(),

          // Content for the "Trending" tab
          // We can just embed our existing TrendingScreen widget here!
          const TrendingScreen(),
        ],
      ),
    );
  }

  // Helper widget to show before a search is performed
  Widget _buildInitialState() {
    return const Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.person_search_outlined, size: 80, color: Colors.grey),
          SizedBox(height: 16),
          Text(
            'Search for People',
            style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
          ),
          SizedBox(height: 8),
          Text(
            'Find other users by their username.',
            style: TextStyle(fontSize: 16, color: Colors.grey),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  // Helper widget to show the user search results
  Widget _buildSearchResults() {
    return StreamBuilder<QuerySnapshot>(
      stream: FirebaseFirestore.instance
          .collection('users')
          .where('username', isGreaterThanOrEqualTo: _searchQuery)
          .where('username', isLessThanOrEqualTo: '$_searchQuery\uf8ff')
          .limit(15)
          .snapshots(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }
        if (snapshot.hasError) {
          return const Center(child: Text('An error occurred.'));
        }
        if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
          return Center(
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Text(
                'No users found for "$_searchQuery"',
                style: const TextStyle(color: Colors.grey, fontSize: 16),
                textAlign: TextAlign.center,
              ),
            ),
          );
        }

        final users = snapshot.data!.docs;

        return ListView.builder(
          itemCount: users.length,
          itemBuilder: (context, index) {
            final userData = users[index].data() as Map<String, dynamic>;
            final userId = users[index].id;
            final username = userData['username'] ?? 'No Username';
            final userImage = userData['userImage'] ?? '';

            return ListTile(
              leading: CircleAvatar(
                radius: 24,
                backgroundImage: userImage.isNotEmpty ? NetworkImage(userImage) : null,
                child: userImage.isEmpty ? const Icon(Icons.person) : null,
              ),
              title: Text(username, style: const TextStyle(fontWeight: FontWeight.bold)),
              onTap: () {
                // Hide the keyboard before navigating
                FocusScope.of(context).unfocus();
                Navigator.of(context).push(MaterialPageRoute(
                  builder: (ctx) => ProfileScreen(userId: userId),
                ));
              },
            );
          },
        );
      },
    );
  }
}

