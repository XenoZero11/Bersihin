import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import '../../../../core/auth/auth_repository.dart';
import '../../../../core/theme/app_theme.dart';
import '../../widgets/app_bottom_nav_bar.dart';
import '../../../../domain/models/index.dart';
import '../../../../domain/providers/user_provider.dart';
import '../../widgets/empty_state.dart';

class MessagesScreen extends ConsumerStatefulWidget {
  final String bookingId;

  const MessagesScreen({super.key, required this.bookingId});

  @override
  ConsumerState<MessagesScreen> createState() => _MessagesScreenState();
}

class _MessagesScreenState extends ConsumerState<MessagesScreen> {
  final TextEditingController _messageController = TextEditingController();
  final ScrollController _scrollController = ScrollController();

  // Mock messages
  final List<ChatMessage> _messages = [
    ChatMessage(
      id: 'msg_1',
      senderId: 'cleaner_1',
      senderName: 'Nadia A.',
      text: 'Hi! I\'m on my way to your place. ETA 18 minutes.',
      timestamp: DateTime(2024, 5, 18, 9, 42),
      isFromMe: false,
    ),
    ChatMessage(
      id: 'msg_2',
      senderId: 'user_1',
      senderName: 'Ilham',
      text: 'Great, see you soon! The gate code is 1234.',
      timestamp: DateTime(2024, 5, 18, 9, 43),
      isFromMe: true,
    ),
    ChatMessage(
      id: 'msg_3',
      senderId: 'cleaner_1',
      senderName: 'Nadia A.',
      text: 'Got it, thanks! I\'ll be there shortly.',
      timestamp: DateTime(2024, 5, 18, 9, 44),
      isFromMe: false,
    ),
  ];

  @override
  void dispose() {
    _messageController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _sendMessage() {
    if (_messageController.text.trim().isEmpty) return;
    final senderName = ref.read(currentUserProvider).name;
    setState(() {
      _messages.add(ChatMessage(
        id: 'msg_${DateTime.now().millisecondsSinceEpoch}',
        senderId: 'user_1',
        senderName: senderName.trim().isEmpty ? 'Kamu' : senderName.trim(),
        text: _messageController.text.trim(),
        timestamp: DateTime.now(),
        isFromMe: true,
      ));
      _messageController.clear();
    });
    _scrollToBottom();
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final authState = ref.watch(authStateProvider);
    final isLoggedIn = authState.value?.id.isNotEmpty ?? false;

    if (!isLoggedIn) {
      return Scaffold(
        backgroundColor: AppTheme.backgroundOf(context),
        appBar: AppBar(
          backgroundColor: AppTheme.backgroundOf(context),
          leading: IconButton(
            icon: const Icon(Icons.arrow_back_ios_new, size: 20),
            onPressed: () => context.canPop() ? context.pop() : context.go('/'),
          ),
          title: Text('Chat', style: theme.textTheme.titleLarge),
        ),
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.chat_bubble_outline,
                  size: 56,
                  color: AppTheme.primaryGreen,
                ),
                const SizedBox(height: 16),
                Text(
                  'Belum masuk',
                  style: theme.textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Masuk untuk melihat percakapan dengan cleaner Anda.',
                  textAlign: TextAlign.center,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: AppTheme.textSecondaryOf(context),
                  ),
                ),
                const SizedBox(height: 24),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    OutlinedButton(
                      onPressed: () => context.push('/login'),
                      child: const Text('Masuk'),
                    ),
                    const SizedBox(width: 12),
                    FilledButton(
                      onPressed: () => context.push('/register'),
                      child: const Text('Daftar'),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
        bottomNavigationBar: const AppBottomNavBar(currentIndex: 2),
      );
    }

    return Scaffold(
      backgroundColor: AppTheme.backgroundOf(context),
      appBar: AppBar(
        backgroundColor: AppTheme.backgroundOf(context),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new, size: 20),
          onPressed: () => context.canPop() ? context.pop() : context.go('/'),
        ),
        title: Row(
          children: [
            CircleAvatar(
              radius: 18,
              backgroundImage: const NetworkImage('https://i.pravatar.cc/150?u=cleaner_1'),
              backgroundColor: AppTheme.dividerOf(context),
            ),
            const SizedBox(width: 12),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Nadia A.',
                  style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600),
                ),
                Text(
                  'Your cleaner',
                  style: theme.textTheme.bodySmall?.copyWith(color: AppTheme.textSecondaryOf(context)),
                ),
              ],
            ),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.call_outlined, size: 24),
            onPressed: () => ScaffoldMessenger.of(context)
              ..hideCurrentSnackBar()
              ..showSnackBar(
                const SnackBar(
                  content: Text('Panggilan cleaner belum tersedia.'),
                  behavior: SnackBarBehavior.floating,
                ),
              ),
            tooltip: 'Call',
          ),
          IconButton(
            icon: const Icon(Icons.more_vert, size: 24),
            onPressed: () => ScaffoldMessenger.of(context)
              ..hideCurrentSnackBar()
              ..showSnackBar(
                const SnackBar(
                  content: Text('Opsi chat belum tersedia.'),
                  behavior: SnackBarBehavior.floating,
                ),
              ),
            tooltip: 'More',
          ),
        ],
      ),
      body: Column(
        children: [
          // Messages list
          Expanded(
            child: _messages.isEmpty
                ? const EmptyState(
                    icon: Icons.forum_outlined,
                    title: 'Belum ada percakapan',
                    message:
                        'Chat dengan cleaner akan muncul di sini saat pesananmu berjalan.',
                  )
                : ListView.builder(
                    controller: _scrollController,
                    padding: const EdgeInsets.all(16),
                    itemCount: _messages.length,
                    itemBuilder: (context, index) {
                      final msg = _messages[index];
                      return _MessageBubble(message: msg);
                    },
                  ),
          ),

          // Input area
          Container(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
            decoration: BoxDecoration(
              color: AppTheme.cardOf(context),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.05),
                  blurRadius: 10,
                  offset: const Offset(0, -2),
                ),
              ],
            ),
            child: SafeArea(
              top: false,
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _messageController,
                      decoration: InputDecoration(
                        hintText: 'Type a message...',
                        hintStyle: theme.textTheme.bodyMedium?.copyWith(color: AppTheme.textSecondaryOf(context)),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(24),
                          borderSide: BorderSide.none,
                        ),
                        filled: true,
                        fillColor: AppTheme.backgroundOf(context),
                        contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                      ),
                      onSubmitted: (_) => _sendMessage(),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Container(
                    decoration: BoxDecoration(
                      color: AppTheme.primaryGreen,
                      shape: BoxShape.circle,
                    ),
                    child: IconButton(
                      icon: const Icon(Icons.send, color: Colors.white, size: 22),
                      onPressed: _sendMessage,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
      bottomNavigationBar: AppBottomNavBar(currentIndex: 2),
    );
  }
}

class _MessageBubble extends StatelessWidget {
  final ChatMessage message;

  const _MessageBubble({required this.message});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        mainAxisAlignment: message.isFromMe ? MainAxisAlignment.end : MainAxisAlignment.start,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          if (!message.isFromMe) ...[
            CircleAvatar(
              radius: 14,
              backgroundImage: const NetworkImage('https://i.pravatar.cc/150?u=cleaner_1'),
              backgroundColor: AppTheme.dividerOf(context),
            ),
            const SizedBox(width: 8),
          ],
          Flexible(
            child: Container(
              constraints: BoxConstraints(
                maxWidth: MediaQuery.of(context).size.width * 0.7,
              ),
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              decoration: BoxDecoration(
                color: message.isFromMe ? AppTheme.primaryGreen : AppTheme.cardOf(context),
                borderRadius: BorderRadius.only(
                  topLeft: const Radius.circular(16),
                  topRight: const Radius.circular(16),
                  bottomLeft: Radius.circular(message.isFromMe ? 16 : 4),
                  bottomRight: Radius.circular(message.isFromMe ? 4 : 16),
                ),
                border: message.isFromMe ? null : Border.all(color: AppTheme.dividerOf(context)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (!message.isFromMe)
                    Text(
                      message.senderName,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.labelSmall?.copyWith(
                        fontWeight: FontWeight.w600,
                        color: AppTheme.primaryGreen,
                      ),
                    ),
                  Text(
                    message.text,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: message.isFromMe ? Colors.white : null,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    DateFormat('HH:mm').format(message.timestamp),
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: message.isFromMe
                          ? Colors.white.withValues(alpha: 0.7)
                          : AppTheme.textSecondaryOf(context),
                    ),
                  ),
                ],
              ),
            ),
          ),
          if (message.isFromMe) ...[
            const SizedBox(width: 8),
            CircleAvatar(
              radius: 14,
              backgroundImage: const NetworkImage('https://i.pravatar.cc/150?u=user_1'),
              backgroundColor: AppTheme.dividerOf(context),
            ),
          ],
        ],
      ),
    );
  }
}
