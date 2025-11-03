// lib/services/chirp_service.dart
import 'package:cloud_firestore/cloud_firestore.dart';

class ChirpService {
  // Reference to the 'chirps' collection in Firestore
  final CollectionReference _chirpsCollection =
  FirebaseFirestore.instance.collection('chirps');

  // Method to add a new chirp, including the username
  Future<void> addChirp(String text, String userId, String username) {
    return _chirpsCollection.add({
      'text': text,
      'userId': userId,
      'username': username, // Save the username
      'timestamp': FieldValue.serverTimestamp(), // Use server timestamp for consistency
    });
  }

  // Method to get a stream of all chirps, ordered by newest first
  Stream<QuerySnapshot> getChirps() {
    return _chirpsCollection.orderBy('timestamp', descending: true).snapshots();
  }
}
