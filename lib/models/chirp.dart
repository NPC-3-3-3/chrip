// lib/models/chirp.dart

import 'package:cloud_firestore/cloud_firestore.dart';

class Chirp {
  final String id;
  final String content;
  final String? imageUrl;
  final String userId;
  final Timestamp timestamp;
  final int likes;
  final int retweets;
  final int replies;

  Chirp({
    required this.id,
    required this.content,
    this.imageUrl,
    required this.userId,
    required this.timestamp,
    required this.likes,
    required this.retweets,
    required this.replies,
  });

  factory Chirp.fromMap(Map<String, dynamic> map, String id) {
    return Chirp(
      id: id,
      content: map['content'] ?? '',
      imageUrl: map['imageUrl'],
      userId: map['userId'] ?? '', // Added null check for safety
      timestamp: map['timestamp'] ?? Timestamp.now(),
      likes: map['likes'] ?? 0,
      retweets: map['retweets'] ?? 0,
      replies: map['replies'] ?? 0,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'content': content,
      'imageUrl': imageUrl,
      'userId': userId,
      'timestamp': timestamp,
      'likes': likes,
      'retweets': retweets,
      'replies': replies,
    };
  }
}
