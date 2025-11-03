// lib/screens/profile_screen.dart
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../widgets/chirp_item.dart';
import './edit_profile_screen.dart';
import './user_list_screen.dart'; // 1. IMPORT THE NEW SCREEN

class FollowService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final String currentUserId;
  FollowService(this.currentUserId);

  Future<bool> isFollowing(String profileUserId) async {
    DocumentSnapshot userDoc = await _firestore.collection('users').doc(currentUserId).get();
    if (!userDoc.exists) return false;
    List<dynamic> following = (userDoc.data() as Map<String, dynamic>)['following'] ?? [];
    return following.contains(profileUserId);
  }

  Future<void> followUser(String profileUserId) async {
    await _firestore.collection('users').doc(currentUserId).update({
      'following': FieldValue.arrayUnion([profileUserId])
    });
    await _firestore.collection('users').doc(profileUserId).update({
      'followers': FieldValue.arrayUnion([currentUserId])
    });
  }

  Future<void> unfollowUser(String profileUserId) async {
    await _firestore.collection('users').doc(currentUserId).update({
      'following': FieldValue.arrayRemove([profileUserId])
    });
    await _firestore.collection('users').doc(profileUserId).update({
      'followers': FieldValue.arrayRemove([currentUserId])
    });
  }
}


class ProfileScreen extends StatefulWidget {
  final String userId;
  const ProfileScreen({super.key, required this.userId});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  late final FollowService _followService;
  bool _isFollowing = false;
  bool _isLoadingFollowStatus = true;
  final String _currentUserId = FirebaseAuth.instance.currentUser!.uid;

  @override
  void initState() {
    super.initState();
    _followService = FollowService(_currentUserId);
    if (_currentUserId != widget.userId) {
      _checkIfFollowing();
    } else {
      setState(() {
        _isLoadingFollowStatus = false;
      });
    }
  }

  Future<void> _checkIfFollowing() async {
    bool following = await _followService.isFollowing(widget.userId);
    if (mounted) {
      setState(() {
        _isFollowing = following;
        _isLoadingFollowStatus = false;
      });
    }
  }

  Future<void> _toggleFollow() async {
    setState(() {
      _isLoadingFollowStatus = true;
    });
    if (_isFollowing) {
      await _followService.unfollowUser(widget.userId);
    } else {
      await _followService.followUser(widget.userId);
    }
    if (mounted) {
      setState(() {
        _isFollowing = !_isFollowing;
        _isLoadingFollowStatus = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    bool isMyProfile = _currentUserId == widget.userId;
    return Scaffold(
      body: StreamBuilder<DocumentSnapshot>(
        stream: FirebaseFirestore.instance.collection('users').doc(widget.userId).snapshots(),
        builder: (context, userSnapshot) {
          if (userSnapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (!userSnapshot.hasData || !userSnapshot.data!.exists) {
            return const Center(child: Text('User not found.'));
          }

          final userData = userSnapshot.data!.data() as Map<String, dynamic>;
          final displayName = userData['displayName'] ?? 'No Name';
          final photoURL = userData['photoURL'] ?? '';
          final bio = userData['bio'] ?? 'No bio available.';
          final List<String> followingList = List<String>.from(userData['following'] ?? []);
          final List<String> followersList = List<String>.from(userData['followers'] ?? []);

          return CustomScrollView(
            slivers: [
              SliverAppBar(
                title: Text(displayName),
                pinned: true,
                floating: true,
                actions: [
                  Padding(
                    padding: const EdgeInsets.only(right: 12.0),
                    child: isMyProfile ? _buildEditProfileButton() : _buildFollowButton(),
                  )
                ],
              ),
              SliverToBoxAdapter(
                child: _buildProfileHeader(
                  context: context, // Pass context
                  displayName: displayName,
                  photoURL: photoURL,
                  bio: bio,
                  followingList: followingList,
                  followersList: followersList,
                ),
              ),
              const SliverToBoxAdapter(
                child: Padding(
                  padding: EdgeInsets.fromLTRB(16, 8, 16, 8),
                  child: Text("Posts", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
                ),
              ),
              StreamBuilder<QuerySnapshot>(
                stream: FirebaseFirestore.instance
                    .collection('chirps')
                    .where('uid', isEqualTo: widget.userId)
                    .orderBy('createdAt', descending: true)
                    .snapshots(),
                builder: (context, chirpsSnapshot) {
                  if (chirpsSnapshot.connectionState == ConnectionState.waiting) {
                    return const SliverToBoxAdapter(child: Center(child: Padding(
                      padding: EdgeInsets.all(32.0),
                      child: CircularProgressIndicator(),
                    )));
                  }
                  if (!chirpsSnapshot.hasData || chirpsSnapshot.data!.docs.isEmpty) {
                    return const SliverToBoxAdapter(
                      child: Center(
                        child: Padding(
                          padding: EdgeInsets.all(32),
                          child: Text('No posts yet.'),
                        ),
                      ),
                    );
                  }
                  final chirps = chirpsSnapshot.data!.docs;
                  return SliverList(
                    delegate: SliverChildBuilderDelegate(
                          (context, index) {
                        final chirpData = chirps[index].data() as Map<String, dynamic>;
                        return ChirpItem(
                          data: chirpData,
                          chirpId: chirps[index].id,
                        );
                      },
                      childCount: chirps.length,
                    ),
                  );
                },
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildEditProfileButton() {
    return ActionChip(
      label: const Text('Edit Profile'),
      onPressed: () {
        Navigator.of(context).push(
          MaterialPageRoute(builder: (context) => const EditProfileScreen()),
        );
      },
    );
  }

  Widget _buildFollowButton() {
    if (_isLoadingFollowStatus) {
      return const SizedBox(width: 24, height: 24, child: CircularProgressIndicator(strokeWidth: 2));
    }
    return ActionChip(
      label: Text(_isFollowing ? 'Unfollow' : 'Follow'),
      backgroundColor: _isFollowing ? Colors.transparent : Theme.of(context).colorScheme.primary,
      side: _isFollowing ? BorderSide(color: Colors.grey.shade600) : BorderSide.none,
      onPressed: _toggleFollow,
    );
  }

  // *** THIS WIDGET IS NOW FIXED ***
  Widget _buildProfileHeader({
    required BuildContext context, // Receive context
    required String displayName,
    required String photoURL,
    required String bio,
    required List<String> followingList,
    required List<String> followersList,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 16),
          CircleAvatar(
            radius: 40,
            backgroundColor: Colors.grey.shade300,
            backgroundImage: photoURL.isNotEmpty ? NetworkImage(photoURL) : null,
            child: photoURL.isEmpty ? const Icon(Icons.person, size: 40) : null,
          ),
          const SizedBox(height: 16),
          Text(displayName, style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          Text(bio, style: const TextStyle(fontSize: 16, color: Colors.grey)),
          const SizedBox(height: 16),
          Row(
            children: [
              InkWell(
                onTap: () {
                  // 2. NAVIGATE TO THE USER LIST SCREEN
                  Navigator.of(context).push(MaterialPageRoute(
                    builder: (context) => UserListScreen(
                      title: 'Following',
                      userIds: followingList,
                    ),
                  ));
                },
                child: Row(
                  children: [
                    Text('${followingList.length}', style: const TextStyle(fontWeight: FontWeight.bold)),
                    const SizedBox(width: 4),
                    const Text('Following', style: TextStyle(color: Colors.grey)),
                  ],
                ),
              ),
              const SizedBox(width: 16),
              InkWell(
                onTap: () {
                  // 3. NAVIGATE TO THE USER LIST SCREEN
                  Navigator.of(context).push(MaterialPageRoute(
                    builder: (context) => UserListScreen(
                      title: 'Followers',
                      userIds: followersList,
                    ),
                  ));
                },
                child: Row(
                  children: [
                    Text('${followersList.length}', style: const TextStyle(fontWeight: FontWeight.bold)),
                    const SizedBox(width: 4),
                    const Text('Followers', style: TextStyle(color: Colors.grey)),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),
          const Divider(),
        ],
      ),
    );
  }
}
