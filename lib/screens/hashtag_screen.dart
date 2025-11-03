// lib/screens/hashtag_screen.dart
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:intl/intl.dart'; // Used for formatting dates
import '../widgets/chirp_item.dart';

class HashtagScreen extends StatefulWidget {
  final String hashtag;

  const HashtagScreen({super.key, required this.hashtag});

  @override
  State<HashtagScreen> createState() => _HashtagScreenState();
}

class _HashtagScreenState extends State<HashtagScreen> {
  // State variables to hold the metadata about the hashtag
  int _postCount = 0;
  DateTime? _lastUsed;
  bool _isLoadingMetadata = true;

  @override
  void initState() {
    super.initState();
    _fetchHashtagMetadata();
  }

  // 1. NEW METHOD: Fetches data about the hashtag from the 'hashtags' collection.
  Future<void> _fetchHashtagMetadata() async {
    try {
      final doc = await FirebaseFirestore.instance
          .collection('hashtags')
          .doc(widget.hashtag)
          .get();

      if (doc.exists && doc.data() != null) {
        final data = doc.data()!;
        setState(() {
          _postCount = data['count'] ?? 0;
          // Safely get the timestamp and convert it to a DateTime object
          if (data['lastUsed'] is Timestamp) {
            _lastUsed = (data['lastUsed'] as Timestamp).toDate();
          }
        });
      }
    } catch (e) {
      // Handle potential errors, e.g., permissions
      print("Error fetching hashtag metadata: $e");
    } finally {
      setState(() {
        _isLoadingMetadata = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.hashtag),
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance
            .collection('chirps')
            .where('hashtags', arrayContains: widget.hashtag)
            .orderBy('createdAt', descending: true)
            .snapshots(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return const Center(child: Text("Something went wrong."));
          }
          if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
            return Center(
              child: Text(
                'No posts found for ${widget.hashtag} yet.',
                style: const TextStyle(color: Colors.grey, fontSize: 16),
              ),
            );
          }

          final chirps = snapshot.data!.docs;

          // 2. ENHANCED UI: Use ListView to combine the header and the posts.
          return ListView.builder(
            // Add 1 to the item count for our custom header
            itemCount: chirps.length + 1,
            itemBuilder: (context, index) {
              // The first item (index 0) is our new header.
              if (index == 0) {
                return _buildHeader();
              }

              // Adjust the index to get the correct chirp document.
              final chirpIndex = index - 1;
              final chirpData =
              chirps[chirpIndex].data() as Map<String, dynamic>;
              final chirpId = chirps[chirpIndex].id;
              return ChirpItem(
                data: chirpData,
                chirpId: chirpId,
              );
            },
          );
        },
      ),
    );
  }

  // 3. NEW WIDGET: Builds the content-rich header.
  Widget _buildHeader() {
    if (_isLoadingMetadata) {
      // Show a placeholder while fetching metadata
      return const SizedBox(height: 100, child: Center(child: CircularProgressIndicator()));
    }

    return Container(
      padding: const EdgeInsets.all(16.0),
      decoration: BoxDecoration(
        border: Border(
          bottom: BorderSide(color: Colors.grey.shade800, width: 1.0),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            widget.hashtag,
            style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              const Icon(Icons.bar_chart, color: Colors.grey, size: 20),
              const SizedBox(width: 8),
              Text(
                // Use NumberFormat for nice formatting, e.g., "1,234 posts"
                '${NumberFormat.compact().format(_postCount)} posts',
                style: const TextStyle(fontSize: 16, color: Colors.grey),
              ),
            ],
          ),
          if (_lastUsed != null) ...[
            const SizedBox(height: 8),
            Row(
              children: [
                const Icon(Icons.access_time, color: Colors.grey, size: 20),
                const SizedBox(width: 8),
                Text(
                  // Format the date nicely, e.g., "Last used on Oct 30, 2025"
                  'Last used on ${DateFormat.yMMMd().format(_lastUsed!)}',
                  style: const TextStyle(fontSize: 16, color: Colors.grey),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}
