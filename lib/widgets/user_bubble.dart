import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../models/chat_message.dart';
import '../controllers/chat_controller.dart';
import 'message_shell.dart';

class UserBubble extends StatefulWidget {
  final ChatMessage message;
  const UserBubble({
    super.key,
    required this.message,
  });

  @override
  State<UserBubble> createState() => _UserBubbleState();
}

class _UserBubbleState extends State<UserBubble> {
  bool _hovered = false;
  bool _copied = false;
  bool _isEditing = false;
  late TextEditingController _editController;

  @override
  void initState() {
    super.initState();
    _editController = TextEditingController(text: widget.message.content);
  }

  @override
  void dispose() {
    _editController.dispose();
    super.dispose();
  }

  // ✅ وقتی widget.message تغییر کرد (بعد از ویرایش)، controller را آپدیت کن
  @override
  void didUpdateWidget(covariant UserBubble oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.message.content != widget.message.content) {
      _editController.text = widget.message.content;
    }
  }

  void _copy() async {
    await Clipboard.setData(ClipboardData(text: widget.message.content));
    setState(() => _copied = true);
    Future.delayed(const Duration(seconds: 2), () {
      if (mounted) setState(() => _copied = false);
    });
  }

  void _startEdit() {
    setState(() => _isEditing = true);
    // ✅ مطمئن شو controller مقدار فعلی را دارد
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _editController.text = widget.message.content;
      _editController.selection = TextSelection.fromPosition(
        TextPosition(offset: _editController.text.length),
      );
    });
  }

void _confirmEdit() {
  final newContent = _editController.text.trim();
  
  print('🔍 _confirmEdit called');
  print('   newContent: "$newContent"');
  print('   oldContent: "${widget.message.content}"');
  print('   messageId: ${widget.message.effectiveId}'); // ✅ تغییر از id به effectiveId
  
  if (newContent.isEmpty) {
    print('⚠️ newContent is empty, canceling');
    setState(() => _isEditing = false);
    return;
  }

  if (newContent == widget.message.content) {
    print('⚠️ Content unchanged, canceling');
    setState(() => _isEditing = false);
    return;
  }

  // ✅ استفاده از effectiveId به جای id
  final messageId = widget.message.effectiveId;

  print('✅ Calling editMessage...');
  setState(() => _isEditing = false);
  
  context.read<ChatController>().editMessage(messageId, newContent);
}

  void _cancelEdit() {
    setState(() => _isEditing = false);
    _editController.text = widget.message.content;
  }

  @override
  Widget build(BuildContext context) {
    return MessageShell(
      isUser: true,
      isHovered: _hovered,
      onHoverIn: () => setState(() => _hovered = true),
      onHoverOut: () => setState(() => _hovered = false),
      content: _isEditing ? _buildEditField() : _buildBubble(),
      trailing: _isEditing ? _buildEditActions() : _buildMetaRow(),
    );
  }

  Widget _buildBubble() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: MessagePalette.bgUserBubble,
        borderRadius: BorderRadius.circular(MessageDims.bubbleRadius),
        border: Border.all(color: MessagePalette.bgUserBubbleBorder),
      ),
      child: Text(
        widget.message.content,
        style: const TextStyle(
          color: MessagePalette.textPrimary,
          fontFamily: 'Vazirmatn',
          fontSize: 15,
          height: 1.8,
        ),
        textAlign: TextAlign.start,
      ),
    );
  }

  Widget _buildEditField() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: MessagePalette.bgUserBubble,
        borderRadius: BorderRadius.circular(MessageDims.bubbleRadius),
        border: Border.all(color: MessagePalette.accent, width: 2),
      ),
      child: TextField(
        controller: _editController,
        maxLines: 5,
        minLines: 1,
        autofocus: true,
        style: const TextStyle(
          color: MessagePalette.textPrimary,
          fontFamily: 'Vazirmatn',
          fontSize: 15,
          height: 1.8,
        ),
        decoration: const InputDecoration(
          border: InputBorder.none,
          isDense: true,
          contentPadding: EdgeInsets.zero,
        ),
        onSubmitted: (_) => _confirmEdit(),
      ),
    );
  }

  Widget _buildMetaRow() {
    return MessageMetaRow(
      timestamp: widget.message.timestamp,
      isHovered: _hovered,
      copied: _copied,
      onCopy: _copy,
      extraActions: [
        const SizedBox(width: 4),
        metaIconButton(
          icon: Icons.edit_outlined,
          color: MessagePalette.iconMuted,
          tooltip: 'ویرایش',
          onPressed: _startEdit,
        ),
      ],
    );
  }

  Widget _buildEditActions() {
    return Padding(
      padding: const EdgeInsets.only(top: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.start,
        children: [
          InkWell(
            onTap: _confirmEdit,
            borderRadius: BorderRadius.circular(6),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: MessagePalette.accent,
                borderRadius: BorderRadius.circular(6),
              ),
              child: const Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.check, size: 14, color: Color(0xFF09090B)),
                  SizedBox(width: 6),
                  Text(
                    'تایید',
                    style: TextStyle(
                      color: Color(0xFF09090B),
                      fontSize: 12,
                      fontFamily: 'Vazirmatn',
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(width: 8),
          InkWell(
            onTap: _cancelEdit,
            borderRadius: BorderRadius.circular(6),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: MessagePalette.bgSurface,
                borderRadius: BorderRadius.circular(6),
                border: Border.all(color: MessagePalette.divider),
              ),
              child: const Text(
                'لغو',
                style: TextStyle(
                  color: MessagePalette.textSecondary,
                  fontSize: 12,
                  fontFamily: 'Vazirmatn',
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}