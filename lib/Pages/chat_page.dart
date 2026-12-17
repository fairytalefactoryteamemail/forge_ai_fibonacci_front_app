import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../controllers/chat_controller.dart';
import '../widgets/message_row.dart';
import '../widgets/chat_input.dart';
import '../widgets/message_shell.dart';

class ChatPage extends StatefulWidget {
  const ChatPage({super.key});

  @override
  State<ChatPage> createState() => _ChatPageState();
}

class _ChatPageState extends State<ChatPage> {
  late final ScrollController _scrollController;
  int _previousMessageCount = 0;

  @override
  void initState() {
    super.initState();
    _scrollController = ScrollController();
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  @override
  void didUpdateWidget(covariant ChatPage oldWidget) {
    super.didUpdateWidget(oldWidget);
    
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!_scrollController.hasClients) return;
      
      final currentCount = context.read<ChatController>().messages.length;
      if (currentCount > _previousMessageCount) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
      _previousMessageCount = currentCount;
    });
  }

  @override
  Widget build(BuildContext context) {
    final messages = context.watch<ChatController>().messages;

    return Container(
      color: MessagePalette.bgPrimary,
      child: Column(
        children: [
          Expanded(
            child: messages.isEmpty
                ? const _EmptyState()
                : ListView.builder(
                    controller: _scrollController,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    itemCount: messages.length,
                    itemBuilder: (context, index) {
                      final message = messages[index];
                      final prev = index > 0 ? messages[index - 1] : null;
                      
                      final isSameSender = prev?.role == message.role;
                      final topGap = isSameSender
                          ? MessageDims.gapSameSender
                          : MessageDims.gapDifferentSender;
                      
                      return Padding(
                        padding: EdgeInsets.only(top: topGap),
                        child: _AnimatedMessageRow(
                          message: message,
                          isNew: index == messages.length - 1 && 
                                 messages.length > _previousMessageCount,
                        ),
                      );
                    },
                  ),
          ),
          const ChatInput(),
        ],
      ),
    );
  }
}

class _AnimatedMessageRow extends StatefulWidget {
  final dynamic message;
  final bool isNew;

  const _AnimatedMessageRow({
    required this.message,
    required this.isNew,
  });

  @override
  State<_AnimatedMessageRow> createState() => _AnimatedMessageRowState();
}

class _AnimatedMessageRowState extends State<_AnimatedMessageRow> 
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _fadeAnimation;
  late final Animation<Offset> _slideAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(milliseconds: 400),
      vsync: this,
    );
    
    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeOut),
    );
    
    _slideAnimation = Tween<Offset>(
      begin: const Offset(0, 0.1),
      end: Offset.zero,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeOut));

    if (widget.isNew) {
      _controller.forward();
    } else {
      _controller.value = 1.0;
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FadeTransition(
      opacity: _fadeAnimation,
      child: SlideTransition(
        position: _slideAnimation,
        child: MessageRow(message: widget.message),
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: MessagePalette.bgSurface,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: MessagePalette.divider),
                boxShadow: [
                  BoxShadow(
                    color: MessagePalette.accent.withOpacity(0.1),
                    blurRadius: 20,
                    offset: const Offset(0, 0),
                  ),
                ],
              ),
              child: const Icon(
                Icons.auto_awesome,
                size: 40,
                color: Color(0xFF10B981),
              ),
            ),
            const SizedBox(height: 24),
            const Text(
              'به Forge AI خوش آمدید',
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.w700,
                color: Color(0xFFFAFAFA),
                fontFamily: 'Vazirmatn',
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'پیامی بنویسید یا از / برای ابزارها استفاده کنید',
              style: TextStyle(
                color: Color(0xFF71717A),
                fontSize: 14,
                fontFamily: 'Vazirmatn',
              ),
            ),
            const SizedBox(height: 32),
            Wrap(
              spacing: 12,
              runSpacing: 12,
              alignment: WrapAlignment.center,
              children: [
                _SuggestionChip(icon: Icons.code, label: 'کد بنویس', onTap: () {}),
                _SuggestionChip(icon: Icons.translate, label: 'ترجمه کن', onTap: () {}),
                _SuggestionChip(icon: Icons.lightbulb, label: 'ایده بده', onTap: () {}),
                _SuggestionChip(icon: Icons.help, label: 'سوال بپرس', onTap: () {}),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _SuggestionChip extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  const _SuggestionChip({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          decoration: BoxDecoration(
            color: MessagePalette.bgSurface,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: MessagePalette.divider),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: 16, color: MessagePalette.textSecondary),
              const SizedBox(width: 8),
              Text(
                label,
                style: const TextStyle(
                  color: Color(0xFFD4D4D8),
                  fontSize: 13,
                  fontFamily: 'Vazirmatn',
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}