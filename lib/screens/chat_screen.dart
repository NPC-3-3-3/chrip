// lib/screens/chat_screen.dart
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:emoji_picker_flutter/emoji_picker_flutter.dart';
import '../widgets/chat_bubble.dart'; // This import is now working correctly

class ChatScreen extends StatefulWidget {
  final String recipientId;
  final String recipientName;

  const ChatScreen({
    super.key,
    required this.recipientId,
    required this.recipientName,
  });

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  final _messageController = TextEditingController();
  final String _currentUserId = FirebaseAuth.instance.currentUser!.uid;
  bool _emojiShowing = false;
  final FocusNode _focusNode = FocusNode();

  @override
  void initState() {
    super.initState();
    _focusNode.addListener(() {
      if (_focusNode.hasFocus) {
        setState(() {
          _emojiShowing = false;
        });
      }
    });
  }

  @override
  void dispose() {
    _messageController.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  void _sendMessage() async {
    if (_messageController.text.trim().isEmpty) return;

    List<String> ids = [_currentUserId, widget.recipientId];
    ids.sort();
    String chatRoomId = ids.join('_');
    final chatDocRef = FirebaseFirestore.instance.collection('chats').doc(chatRoomId);

    final chatDoc = await chatDocRef.get();
    if (!chatDoc.exists) {
      await chatDocRef.set({'participants': ids});
    }

    await chatDocRef.collection('messages').add({
      'text': _messageController.text.trim(),
      'createdAt': Timestamp.now(),
      'senderId': _currentUserId,
    });
    _messageController.clear();
  }

  void _toggleEmojiKeyboard() {
    if (!_emojiShowing) {
      FocusScope.of(context).unfocus();
    }
    setState(() {
      _emojiShowing = !_emojiShowing;
    });
  }

  @override
  Widget build(BuildContext context) {
    List<String> ids = [_currentUserId, widget.recipientId];
    ids.sort();
    String chatRoomId = ids.join('_');

    return Scaffold(
      appBar: AppBar(title: Text(widget.recipientName)),
      body: Column(
        children: [
          Expanded(
            child: StreamBuilder<QuerySnapshot>(
              stream: FirebaseFirestore.instance
                  .collection('chats')
                  .doc(chatRoomId)
                  .collection('messages')
                  .orderBy('createdAt', descending: true)
                  .snapshots(),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }
                if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
                  return const Center(child: Text('Say hi!'));
                }
                final messages = snapshot.data!.docs;
                return ListView.builder(
                  reverse: true,
                  itemCount: messages.length,
                  itemBuilder: (context, index) {
                    final messageData = messages[index].data() as Map<String, dynamic>;
                    return ChatBubble( // This now works perfectly
                      message: messageData['text'],
                      isMe: messageData['senderId'] == _currentUserId,
                    );
                  },
                );
              },
            ),
          ),
          _buildMessageInput(),
          Offstage(
            offstage: !_emojiShowing,
            child: SizedBox(
              height: 250,
              child: EmojiPicker(
                textEditingController: _messageController,
                config: const Config(
                  checkPlatformCompatibility: true,
                  swapCategoryAndBottomBar: false,
                  skinToneConfig: SkinToneConfig(),
                  categoryViewConfig: CategoryViewConfig(),
                  bottomActionBarConfig: BottomActionBarConfig(
                    enabled: true,
                    showBackspaceButton: true,
                  ),
                  searchViewConfig: SearchViewConfig(),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMessageInput() {
    return Padding(
      padding: const EdgeInsets.all(8.0),
      child: Row(
        children: [
          IconButton(
            icon: Icon(
              _emojiShowing ? Icons.keyboard_alt_outlined : Icons.emoji_emotions_outlined,
              color: Colors.grey,
            ),
            onPressed: _toggleEmojiKeyboard,
          ),
          Expanded(
            child: TextField(
              focusNode: _focusNode,
              controller: _messageController,
              decoration: InputDecoration(
                hintText: 'Type a message...',
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(20)),
                contentPadding: const EdgeInsets.symmetric(horizontal: 16),
              ),
              textCapitalization: TextCapitalization.sentences,
            ),
          ),
          IconButton(
            icon: const Icon(Icons.send),
            onPressed: _sendMessage,
            color: Theme.of(context).colorScheme.primary,
          ),
        ],
      ),
    );
  }
}
