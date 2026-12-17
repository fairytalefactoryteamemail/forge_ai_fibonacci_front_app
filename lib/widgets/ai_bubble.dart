import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_markdown/flutter_markdown.dart';
import 'package:provider/provider.dart';
import '../models/chat_message.dart';
import '../controllers/chat_controller.dart';
import '../app_shell.dart';
import '../controllers/app_navigator.dart';
import 'code_block.dart';
import 'message_shell.dart';
import 'typing_cursor.dart';

class AiBubble extends StatefulWidget {
  final ChatMessage message;
  const AiBubble({super.key, required this.message});

  @override
  State<AiBubble> createState() => _AiBubbleState();
}

class _AiBubbleState extends State<AiBubble> {
  bool _hovered = false;
  bool _copied = false;
  bool? _feedback;

  void _copy() async {
    await Clipboard.setData(ClipboardData(text: widget.message.content));
    setState(() => _copied = true);
    Future.delayed(const Duration(seconds: 2), () {
      if (mounted) setState(() => _copied = false);
    });
  }

  void _regenerate() {}
  void _giveFeedback(bool positive) {
    setState(() => _feedback = positive);
  }

  // ═══════════════════════════════════════════════════════════
  // 🔪 جداکننده هوشمند: متن → [Markdown] + [CodeBlock] + [List]
  // ═══════════════════════════════════════════════════════════
  List<Widget> _buildContentWidgets() {
    final content = widget.message.content.trimRight();
    final List<Widget> widgets = [];

    // regex برای ```lang\n...\n```
    final codeBlockRegex = RegExp(r'```(\w*)\n([\s\S]*?)```');
    final matches = codeBlockRegex.allMatches(content);

    if (matches.isEmpty) {
      // هیچ code block نیست → کل متن را MarkdownBody بده
      widgets.add(_buildMarkdownBody(content));
      return widgets;
    }

    int lastEnd = 0;
    for (final match in matches) {
      // متن قبل از code block
      if (match.start > lastEnd) {
        final textBefore = content.substring(lastEnd, match.start).trim();
        if (textBefore.isNotEmpty) {
          widgets.add(_buildMarkdownBody(textBefore));
        }
      }

      // خود code block
      final language = match.group(1) ?? '';
      final code = match.group(2) ?? '';
      widgets.add(CodeBlockWidget(code: code, language: language));

      lastEnd = match.end;
    }

    // متن بعد از آخرین code block
    if (lastEnd < content.length) {
      final textAfter = content.substring(lastEnd).trim();
      if (textAfter.isNotEmpty) {
        widgets.add(_buildMarkdownBody(textAfter));
      }
    }

    return widgets;
  }

  // ═══════════════════════════════════════════════════════════
  // 📝 MarkdownBody با استایل کامل
  // ═══════════════════════════════════════════════════════════

  Widget _buildMarkdownBody(String text) {
  return Directionality(
    textDirection: TextDirection.rtl,
    child: MarkdownBody(
      data: text,
    
      styleSheet: MarkdownStyleSheet(
        p: const TextStyle(
          color: MessagePalette.textPrimary,
          fontFamily: 'Vazirmatn',
          fontSize: 15,
          height: 1.8,
        ),
        h1: const TextStyle(
          color: Color(0xFFFAFAFA),
          fontFamily: 'Vazirmatn',
          fontSize: 22,
          fontWeight: FontWeight.w700,
          height: 1.4,
        ),
        h2: const TextStyle(
          color: Color(0xFFF4F4F5),
          fontFamily: 'Vazirmatn',
          fontSize: 18,
          fontWeight: FontWeight.w700,
          height: 1.4,
        ),
        h3: const TextStyle(
          color: Color(0xFFE4E4E7),
          fontFamily: 'Vazirmatn',
          fontSize: 16,
          fontWeight: FontWeight.w600,
          height: 1.4,
        ),
        h4: const TextStyle(
          color: Color(0xFFE4E4E7),
          fontFamily: 'Vazirmatn',
          fontSize: 15,
          fontWeight: FontWeight.w600,
          height: 1.4,
        ),
        h5: const TextStyle(
          color: Color(0xFFD4D4D8),
          fontFamily: 'Vazirmatn',
          fontSize: 14,
          fontWeight: FontWeight.w600,
          height: 1.4,
        ),
        h6: const TextStyle(
          color: Color(0xFFA1A1AA),
          fontFamily: 'Vazirmatn',
          fontSize: 13,
          fontWeight: FontWeight.w600,
          height: 1.4,
        ),
        strong: const TextStyle(
          color: Color(0xFFFAFAFA),
          fontWeight: FontWeight.w700,
          fontFamily: 'Vazirmatn',
        ),
        em: const TextStyle(
          fontStyle: FontStyle.italic,
          color: MessagePalette.textPrimary,
          fontFamily: 'Vazirmatn',
        ),
      
      
        code: const TextStyle(
          fontFamily: 'JetBrains Mono',
          fontFamilyFallback: ['Vazirmatn'],
          backgroundColor: Color(0xFF1E1E20),
          color: Color.fromARGB(255, 136, 209, 235),
          fontSize: 16,
        ),
        
        
        listBullet: const TextStyle(
          color: Color(0xFF10B981),
          fontFamily: 'Vazirmatn',
          fontSize: 15,
          fontWeight: FontWeight.w600,
        ),
        listIndent: 24,
        blockquote: const TextStyle(
          color: MessagePalette.textSecondary,
          fontFamily: 'Vazirmatn',
          fontStyle: FontStyle.italic,
        ),
        blockquoteDecoration: BoxDecoration(
          border: Border(
            right: BorderSide(color: MessagePalette.accent, width: 3),
          ),
          color: const Color(0xFF1A1D23),
        ),
        blockquotePadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        blockSpacing: 14,
        horizontalRuleDecoration: BoxDecoration(
          border: Border(
            top: BorderSide(color: MessagePalette.divider, width: 1),
          ),
        ),
      ),
    ),
  );
}

    @override
  Widget build(BuildContext context) {
    return MessageShell(
      isUser: false,
      isHovered: _hovered,
      onHoverIn: () => setState(() => _hovered = true),
      onHoverOut: () => setState(() => _hovered = false),
      content: _buildContent(),
      trailing: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (widget.message.isStreaming && widget.message.content.isNotEmpty)
            const SizedBox(
              width: double.infinity,
              child: Align(
                alignment: Alignment.centerLeft,
                child: TypingCursor(),
              ),
            ),

          if (widget.message.isStreaming && widget.message.content.isEmpty)
            const Padding(
              padding: EdgeInsets.only(top: 8),
              child: SizedBox(
                width: 14,
                height: 14,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  color: MessagePalette.accent,
                ),
              ),
            ),

          if (!widget.message.isStreaming && widget.message.content.isNotEmpty)
            MessageMetaRow(
              timestamp: widget.message.timestamp,
              isHovered: _hovered,
              copied: _copied,
              onCopy: _copy,
              extraActions: [
                const SizedBox(width: 4),
            
              ],
            ),

          if (widget.message.content.startsWith('⚠️') && !widget.message.isStreaming)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: InkWell(
                onTap: () {
                  context.read<AppNavigator>().navigateTo(WorkspacePage.settings);
                },
                borderRadius: BorderRadius.circular(6),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                  decoration: BoxDecoration(
                    color: MessagePalette.bgSurface,
                    borderRadius: BorderRadius.circular(6),
                    border: Border.all(color: MessagePalette.error),
                  ),
                  child: const Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.settings, size: 12, color: Color(0xFFEF4444)),
                      SizedBox(width: 6),
                      Text(
                        'تنظیمات',
                        style: TextStyle(
                          color: Color(0xFFEF4444),
                          fontSize: 11,
                          fontFamily: 'Vazirmatn',
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  // ═══════════════════════════════════════════════════════════
  // 🎨 محتوای اصلی: Container با پس‌زمینه ظریف
  // ═══════════════════════════════════════════════════════════
  Widget _buildContent() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: MessagePalette.bgSurface,
        borderRadius: BorderRadius.circular(MessageDims.aiSurfaceRadius),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: _buildContentWidgets(),
      ),
    );
  }
}