import 'package:flutter/material.dart';

import '../../constants/app_colors.dart';
import '../../services/likes_service.dart';
import '../../services/message_service.dart';

class ChatScreen extends StatefulWidget {
  const ChatScreen({super.key});

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  late final Future<void> _loadFuture;

  @override
  void initState() {
    super.initState();
    _loadFuture = Future.wait([
      LikesService.loadLikes(),
      MessageService.loadMessages(),
    ]);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text(
          'Chats',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        backgroundColor: AppColors.background,
        elevation: 0,
      ),
      body: FutureBuilder<void>(
        future: _loadFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(color: AppColors.primary),
            );
          }

          return ValueListenableBuilder<List<Map<String, dynamic>>>(
            valueListenable: LikesService.likedProfiles,
            builder: (context, profiles, child) {
              if (profiles.isEmpty) return _emptyState();

              return ListView.separated(
                padding: const EdgeInsets.all(16),
                itemCount: profiles.length,
                separatorBuilder: (_, index) => const SizedBox(height: 10),
                itemBuilder: (context, index) =>
                    _conversationTile(context, profiles[index]),
              );
            },
          );
        },
      ),
    );
  }

  Widget _conversationTile(BuildContext context, Map<String, dynamic> profile) {
    final name = profile['name']?.toString() ?? 'Pengguna';
    final emoji = profile['emoji']?.toString() ?? '🙂';
    final color = Color((profile['color'] as num?)?.toInt() ?? 0xFFFFD6C9);

    return ValueListenableBuilder<Map<String, List<Map<String, dynamic>>>>(
          valueListenable: MessageService.conversations,
          builder: (context, chats, child) {
            final messages = chats[name] ?? [];
            final preview = messages.isEmpty
                ? 'Mulai percakapan baru'
                : messages.last['text'].toString();

            return Card(
              margin: EdgeInsets.zero,
              elevation: 1,
              color: Colors.white,
              child: ListTile(
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 8,
                ),
                leading: CircleAvatar(
                  radius: 28,
                  backgroundColor: color,
                  child: Text(emoji, style: const TextStyle(fontSize: 25)),
                ),
                title: Text(
                  name,
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
                subtitle: Text(
                  preview,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => ChatDetailScreen(
                      contact: name,
                      emoji: emoji,
                      color: color,
                    ),
                  ),
                ),
              ),
            );
          },
        );
  }

  Widget _emptyState() {
    return const Center(
      child: Padding(
        padding: EdgeInsets.all(25),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.chat_bubble_outline, size: 70, color: AppColors.primary),
            SizedBox(height: 15),
            Text(
              'Belum Ada Percakapan',
              style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
            ),
            SizedBox(height: 8),
            Text(
              'Like profil di Discovery untuk mulai mengobrol.',
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}

class ChatDetailScreen extends StatefulWidget {
  final String contact;
  final String emoji;
  final Color color;

  const ChatDetailScreen({
    super.key,
    required this.contact,
    required this.emoji,
    required this.color,
  });

  @override
  State<ChatDetailScreen> createState() => _ChatDetailScreenState();
}

class _ChatDetailScreenState extends State<ChatDetailScreen> {
  final _controller = TextEditingController();
  final _scrollController = ScrollController();
  late final Future<void> _loadFuture;

  @override
  void initState() {
    super.initState();
    _loadFuture = MessageService.loadMessages();
  }

  @override
  void dispose() {
    _controller.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  Future<void> _sendMessage() async {
    final text = _controller.text;
    if (text.trim().isEmpty) return;

    _controller.clear();
    await MessageService.sendMessage(widget.contact, text);

    if (!mounted) return;
    setState(() {});
    _scrollToBottom();
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 250),
          curve: Curves.easeOut,
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        title: Row(
          children: [
            CircleAvatar(
              backgroundColor: widget.color,
              child: Text(widget.emoji),
            ),
            const SizedBox(width: 10),
            Text(
              widget.contact,
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
          ],
        ),
      ),
      body: FutureBuilder<void>(
        future: _loadFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(color: AppColors.primary),
            );
          }

          return Column(
            children: [
              Expanded(child: _messagesList()),
              _inputBar(),
            ],
          );
        },
      ),
    );
  }

  Widget _messagesList() {
    return ValueListenableBuilder<Map<String, List<Map<String, dynamic>>>>(
      valueListenable: MessageService.conversations,
      builder: (context, chats, child) {
        final messages = chats[widget.contact] ?? [];

        if (messages.isEmpty) {
          return const Center(child: Text('Sapa dan mulai percakapan!'));
        }

        return ListView.builder(
          controller: _scrollController,
          padding: const EdgeInsets.all(16),
          itemCount: messages.length,
          itemBuilder: (context, index) {
            final message = messages[index];
            final fromMe = message['fromMe'] == true;

            return Align(
              alignment: fromMe ? Alignment.centerRight : Alignment.centerLeft,
              child: Container(
                constraints: const BoxConstraints(maxWidth: 290),
                margin: const EdgeInsets.only(bottom: 8),
                padding: const EdgeInsets.symmetric(
                  horizontal: 15,
                  vertical: 11,
                ),
                decoration: BoxDecoration(
                  color: fromMe ? AppColors.primary : Colors.white,
                  borderRadius: BorderRadius.circular(18),
                ),
                child: Text(
                  message['text'].toString(),
                  style: const TextStyle(fontSize: 15),
                ),
              ),
            );
          },
        );
      },
    );
  }

  Widget _inputBar() {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(12, 8, 12, 10),
        child: Row(
          children: [
            Expanded(
              child: TextField(
                controller: _controller,
                textInputAction: TextInputAction.send,
                onSubmitted: (_) => _sendMessage(),
                decoration: InputDecoration(
                  hintText: 'Tulis pesan...',
                  filled: true,
                  fillColor: Colors.white,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(25),
                    borderSide: BorderSide.none,
                  ),
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 18,
                    vertical: 12,
                  ),
                ),
              ),
            ),
            const SizedBox(width: 8),
            IconButton(
              onPressed: _sendMessage,
              style: IconButton.styleFrom(backgroundColor: AppColors.primary),
              icon: const Icon(Icons.send),
            ),
          ],
        ),
      ),
    );
  }
}
