// lib/screens/chat_list_screen.dart

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../services/chat_service.dart';
import '../models/chat_model.dart';

class ChatListScreen extends ConsumerStatefulWidget {
  const ChatListScreen({Key? key}) : super(key: key);

  @override
  ConsumerState<ChatListScreen> createState() => _ChatListScreenState();
}

class _ChatListScreenState extends ConsumerState<ChatListScreen> {
  late TextEditingController _searchController;
  final ChatService _chatService = ChatService();

  @override
  void initState() {
    super.initState();
    _searchController = TextEditingController();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Messages'),
        elevation: 0,
        actions: [
          Stack(
            children: [
              IconButton(
                icon: const Icon(Icons.favorite_border),
                onPressed: () {
                  // Navigate to surprise messages
                },
              ),
            ],
          ),
          IconButton(
            icon: const Icon(Icons.settings),
            onPressed: () => context.go('/account-settings'),
          ),
        ],
      ),
      body: Column(
        children: [
          // Search bar
          Padding(
            padding: const EdgeInsets.all(16),
            child: TextField(
              controller: _searchController,
              onChanged: (_) => setState(() {}),
              decoration: InputDecoration(
                hintText: 'Search contacts...',
                prefixIcon: const Icon(Icons.search),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
          ),
          // Chat list
          Expanded(
            child: StreamBuilder<List<ChatModel>>(
              stream: FirebaseAuth.instance.currentUser == null
                  ? null
                  : _chatService.getChatsForUser(FirebaseAuth.instance.currentUser!.uid),
              builder: (context, snapshot) {
                if (FirebaseAuth.instance.currentUser == null) {
                  return const Center(child: Text('Sign in to view your messages.'));
                }
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }

                if (snapshot.hasError) {
                  return const Center(child: Text('Your conversations could not be loaded.'));
                }

                final chats = snapshot.data ?? [];
                if (chats.isEmpty) {
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.chat_bubble_outline,
                          size: 64,
                          color: Colors.grey[400],
                        ),
                        const SizedBox(height: 16),
                        Text(
                          'No chats yet',
                          style: TextStyle(
                            fontSize: 16,
                            color: Colors.grey[600],
                          ),
                        ),
                      ],
                    ),
                  );
                }

                final query = _searchController.text.trim().toLowerCase();
                final visibleChats = chats.where((chat) =>
                    query.isEmpty || chat.lastMessage.toLowerCase().contains(query) ||
                    chat.participants.any((id) => id.toLowerCase().contains(query))).toList();
                return ListView.builder(
                  padding: const EdgeInsets.symmetric(horizontal: 8),
                  itemCount: visibleChats.length,
                  itemBuilder: (context, index) {
                    final chat = visibleChats[index];
                    final currentUserId = FirebaseAuth.instance.currentUser!.uid;
                    final otherUserId = chat.participants.firstWhere(
                      (id) => id != currentUserId,
                      orElse: () => '',
                    );
                    return StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(
                      stream: otherUserId.isEmpty
                          ? null
                          : FirebaseFirestore.instance.collection('users').doc(otherUserId).snapshots(),
                      builder: (context, userSnapshot) {
                        final otherUser = userSnapshot.data?.data();
                        final displayName = otherUser?['name'] as String? ?? 'Conversation';
                        return ListTile(
                      onTap: () {
                        if (otherUserId.isEmpty) return;
                        context.go(
                          '/chat/${chat.chatId}',
                          extra: otherUserId,
                        );
                      },
                      leading: CircleAvatar(
                        backgroundColor: Colors.red[400],
                        child: const Icon(Icons.person, color: Colors.white),
                      ),
                      title: Text(displayName),
                      subtitle: Text(
                        chat.lastMessage.isEmpty ? 'No messages' : chat.lastMessage,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      trailing: Text(
                        chat.lastMessageTime.millisecondsSinceEpoch == 0
                            ? ''
                            : TimeOfDay.fromDateTime(chat.lastMessageTime.toLocal()).format(context),
                        style: TextStyle(fontSize: 12, color: Colors.grey[600]),
                      ),
                    );
                      },
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          // Navigate to add contact screen
        },
        child: const Icon(Icons.add),
      ),
    );
  }
}
