import 'package:flutter/material.dart';

class MessagePalette {
  static const Color bgPrimary = Color(0xFF0F1115);
  static const Color bgSurface = Color(0xFF16181D);
  static const Color bgUserBubble = Color(0xFF1E3A5F);
  static const Color bgUserBubbleBorder = Color(0xFF2A4A7F);
  static const Color textPrimary = Color(0xFFE4E4E7);
  static const Color textSecondary = Color(0xFFA1A1AA);
  static const Color textMuted = Color(0xFF71717A);
  static const Color userAvatar = Color(0xFF3B82F6);
  static const Color aiAvatar = Color(0xFF10B981);
  static const Color accent = Color(0xFF10B981);
  static const Color error = Color(0xFFEF4444);
  static const Color iconMuted = Color(0xFF71717A);
  static const Color divider = Color(0xFF1E1E20);
}

class MessageDims {
  static const double maxWidth = 750;
  static const double avatarSize = 28;
  static const double horizontalPadding = 24;
  static const double verticalPadding = 8;
  static const double avatarGap = 12;
  static const double bubbleRadius = 16;
  static const double aiSurfaceRadius = 12;
  static const double gapSameSender = 8;
  static const double gapDifferentSender = 20;
}

class MessageShell extends StatelessWidget {
  final bool isUser;
  final Widget content;
  final Widget? trailing;
  final VoidCallback? onHoverIn;
  final VoidCallback? onHoverOut;
  final bool isHovered;

  const MessageShell({
    super.key,
    required this.isUser,
    required this.content,
    this.trailing,
    this.onHoverIn,
    this.onHoverOut,
    this.isHovered = false,
  });

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onEnter: (_) => onHoverIn?.call(),
      onExit: (_) => onHoverOut?.call(),
      child: Center(
        child: Container(
          constraints: const BoxConstraints(maxWidth: MessageDims.maxWidth),
          padding: const EdgeInsets.symmetric(
            horizontal: MessageDims.horizontalPadding,
            vertical: MessageDims.verticalPadding,
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // ✅ محتوا اول (سمت چپ در LTR)
              Expanded(
                child: Directionality(
                  textDirection: TextDirection.rtl,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      content,
                      if (trailing != null) trailing!,
                    ],
                  ),
                ),
              ),
              const SizedBox(width: MessageDims.avatarGap),
              // ✅ آواتار دوم (سمت راست در LTR)
              Container(
                width: MessageDims.avatarSize,
                height: MessageDims.avatarSize,
                decoration: BoxDecoration(
                  color: isUser
                      ? MessagePalette.userAvatar
                      : MessagePalette.aiAvatar,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(
                  isUser ? Icons.person : Icons.auto_awesome,
                  size: 14,
                  color: Colors.white,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class MessageMetaRow extends StatelessWidget {
  final DateTime timestamp;
  final bool isHovered;
  final bool copied;
  final VoidCallback onCopy;
  final List<Widget> extraActions;

  const MessageMetaRow({
    super.key,
    required this.timestamp,
    required this.isHovered,
    required this.copied,
    required this.onCopy,
    this.extraActions = const [],
  });

  String _formatTime(DateTime time) {
    final hour = time.hour.toString().padLeft(2, '0');
    final minute = time.minute.toString().padLeft(2, '0');
    return '$hour:$minute';
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.start,
        children: [
          Text(
            _formatTime(timestamp),
            style: const TextStyle(
              color: MessagePalette.textMuted,
              fontSize: 11,
              fontFamily: 'Vazirmatn',
            ),
          ),
          const SizedBox(width: 8),
          AnimatedOpacity(
            opacity: isHovered ? 1.0 : 0.0,
            duration: const Duration(milliseconds: 150),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                _MetaIconButton(
                  icon: copied ? Icons.check : Icons.copy_rounded,
                  color: copied ? MessagePalette.accent : MessagePalette.iconMuted,
                  tooltip: copied ? 'کپی شد' : 'کپی',
                  onPressed: onCopy,
                ),
                ...extraActions,
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _MetaIconButton extends StatelessWidget {
  final IconData icon;
  final Color color;
  final String tooltip;
  final VoidCallback onPressed;

  const _MetaIconButton({
    required this.icon,
    required this.color,
    required this.tooltip,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip,
      child: InkWell(
        onTap: onPressed,
        borderRadius: BorderRadius.circular(4),
        child: Padding(
          padding: const EdgeInsets.all(4),
          child: Icon(icon, size: 14, color: color),
        ),
      ),
    );
  }
}

Widget metaIconButton({
  required IconData icon,
  required Color color,
  required String tooltip,
  required VoidCallback onPressed,
}) {
  return _MetaIconButton(
    icon: icon,
    color: color,
    tooltip: tooltip,
    onPressed: onPressed,
  );
}