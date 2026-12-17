import 'package:flutter/material.dart';
import 'package:forge_ai/widgets/search_dialog.dart' show SearchDialog;
import 'package:provider/provider.dart';
import '../app_shell.dart';
import '../controllers/language_controller.dart';
import '../controllers/app_navigator.dart';
import '../controllers/chat_controller.dart';
import '../models/chat_session.dart';

class Sidebar extends StatelessWidget {
  final WorkspacePage currentPage;
  final void Function(WorkspacePage) onNavigate;

  const Sidebar({
    super.key,
    required this.currentPage,
    required this.onNavigate,
  });

  @override
  Widget build(BuildContext context) {
    final langCode = context.watch<LanguageController>().languageCode;
    final isFa = langCode == 'fa';
    final history = context.watch<ChatController>().history;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 16),
      child: Column(
        children: [
          _SectionHeader(label: isFa ? 'دستورات' : 'Commands'),
          const SizedBox(height: 8),
          _CommandItem(
            icon: Icons.add,
            label: isFa ? 'گفتگوی جدید' : 'New Chat',
            onTap: () {
              context.read<ChatController>().startNewChat();
              context.read<AppNavigator>().navigateTo(WorkspacePage.chat);
            },
          ),
          _CommandItem(
            icon: Icons.search,
            label: isFa ? 'جستجوی گفتگوها' : 'Search Chats',
          onTap: () {
    showDialog(
      context: context,
      builder: (context) => const SearchDialog(),
    );
  },
          ),
          _CommandItem(
            icon: Icons.group,
            label: isFa ? 'انجمن' : 'Community',
            onTap: () {},
          ),
          _CommandItem(
            icon: Icons.code,
            label: isFa ? 'کدنویس' : 'Coder',
            onTap: () {},
          ),
          _CommandItem(
            icon: Icons.auto_awesome,
            label: isFa ? 'ایجاد' : 'Create',
            onTap: () {},
          ),
          const SizedBox(height: 8),
          _CommandItem(
            icon: Icons.settings_outlined,
            label: isFa ? 'تنظیمات' : 'Settings',
            onTap: () => context.read<AppNavigator>().navigateTo(WorkspacePage.settings),
          ),
          const SizedBox(height: 24),
          _SectionHeader(label: isFa ? 'همه گفتگوها' : 'All Chats'),
          const SizedBox(height: 8),
          Expanded(
            child: history.isEmpty
                ? Center(
                    child: Text(
                      isFa ? 'هنوز گفتگویی ندارید' : 'No chats yet',
                      style: const TextStyle(
                        color: Color(0xFF52525B),
                        fontSize: 12,
                        fontFamily: 'Vazirmatn',
                      ),
                    ),
                  )
                : ListView.builder(
                    itemCount: history.length,
                    itemBuilder: (context, index) {
                      final session = history[index];
                        final currentSessionId = context.watch<ChatController>().currentSession?.id;
                      return _ChatItem(
                        session: session,
                        isSelected: session.id == currentSessionId, // ✅ بررسی انتخاب
                        onTap: () {
                          context.read<ChatController>().loadChat(session);
                          context.read<AppNavigator>().navigateTo(WorkspacePage.chat);
                        }, 
                      );
                    },
                  ),
          ),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: const Color(0xFF18181B),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Row(
              children: [
                CircleAvatar(
                  radius: 14,
                  backgroundColor: const Color(0xFF10B981),
                  child: const Text(
                    'F',
                    style: TextStyle(
                      color: Color(0xFF09090B),
                      fontSize: 11,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                const Text(
                  'Forge AI',
                  style: TextStyle(
                    color: Color(0xFFFAFAFA),
                    fontSize: 12,
                    fontFamily: 'Vazirmatn',
                  ),
                ),
                const Spacer(),
                IconButton(
                  icon: const Icon(Icons.language, size: 16, color: Color(0xFF71717A)),
                  onPressed: () {
                    context.read<LanguageController>().toggleLanguage();
                  },
                  tooltip: isFa ? 'English' : 'فارسی',
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ==========================================================
// ویجت‌های کمکی (این بخش قبلاً جا افتاده بود و باعث خطا می‌شد)
// ==========================================================

class _SectionHeader extends StatelessWidget {
  final String label;
  const _SectionHeader({required this.label});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12),
      child: Directionality(
        textDirection: TextDirection.rtl,
        child: Text(
          label,
          style: const TextStyle(
            color: Color(0xFF71717A),
            fontSize: 11,
            fontWeight: FontWeight.w600,
            fontFamily: 'Vazirmatn',
            letterSpacing: 0.5,
          ),
        ),
      ),
    );
  }
}

class _CommandItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  const _CommandItem({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 2),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(8),
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(8),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
            child: Row(
              children: [
                Icon(icon, size: 16, color: const Color(0xFFD4D4D8)),
                const SizedBox(width: 12),
                Directionality(
                  textDirection: TextDirection.rtl,
                  child: Text(
                    label,
                    style: const TextStyle(
                      color: Color(0xFFFAFAFA),
                      fontSize: 13,
                      fontFamily: 'Vazirmatn',
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}




class _ChatItem extends StatefulWidget {
  final ChatSession session;
  final bool isSelected; // ✅ پارامتر جدید
  final VoidCallback onTap;

  const _ChatItem({
    required this.session,
    required this.isSelected,
    required this.onTap,
  });

  @override
  State<_ChatItem> createState() => _ChatItemState();
}

class _ChatItemState extends State<_ChatItem> {
  bool _isHovered = false;

  void _showRenameDialog() {
    final controller = TextEditingController(text: widget.session.title);
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: const Color(0xFF18181B),
        title: const Text('تغییر نام گفتگو', style: TextStyle(color: Color(0xFFFAFAFA), fontFamily: 'Vazirmatn')),
        content: TextField(
          controller: controller,
          style: const TextStyle(color: Color(0xFFFAFAFA), fontFamily: 'Vazirmatn'),
          decoration: const InputDecoration(
            hintText: 'عنوان جدید...',
            hintStyle: TextStyle(color: Color(0xFF52525B)),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('انصراف', style: TextStyle(color: Color(0xFF71717A))),
          ),
          ElevatedButton(
            onPressed: () {
              context.read<ChatController>().renameChat(widget.session.id, controller.text.trim());
              Navigator.pop(context);
            },
            child: const Text('ذخیره', style: TextStyle(color: Color(0xFF09090B))),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onEnter: (_) => setState(() => _isHovered = true),
      onExit: (_) => setState(() => _isHovered = false),
      child: Container(
        margin: const EdgeInsets.only(bottom: 2),
        decoration: BoxDecoration(
          // ✅ تغییر رنگ پس‌زمینه برای آیتم انتخاب‌شده
          color: widget.isSelected
              ? const Color(0xFF27272A)
              : _isHovered
                  ? const Color(0xFF1E1E20)
                  : Colors.transparent,
          borderRadius: BorderRadius.circular(8),
        ),
        child: InkWell(
          borderRadius: BorderRadius.circular(8),
          onTap: widget.onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            child: Row(
              children: [
                // ✅ نشانگر انتخاب (خط عمودی سبز در سمت چپ)
                if (widget.isSelected)
                  Container(
                    width: 3,
                    height: 20,
                    margin: const EdgeInsets.only(right: 8),
                    decoration: BoxDecoration(
                      color: const Color(0xFF10B981),
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                if (widget.session.isPinned)
                  const Padding(
                    padding: EdgeInsets.only(left: 4),
                    child: Icon(Icons.push_pin, size: 12, color: Color(0xFF10B981)),
                  ),
                Expanded(
                  child: Directionality(
                    textDirection: TextDirection.rtl,
                    child: Text(
                      widget.session.title,
                      style: TextStyle(
                        color: widget.isSelected
                            ? const Color(0xFFFAFAFA)
                            : const Color(0xFFD4D4D8),
                        fontSize: 13,
                        fontFamily: 'Vazirmatn',
                        fontWeight: widget.isSelected ? FontWeight.w600 : FontWeight.w400,
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ),
                if (_isHovered)
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(
                        icon: Icon(
                          widget.session.isPinned ? Icons.push_pin : Icons.push_pin_outlined,
                          size: 14,
                          color: widget.session.isPinned ? const Color(0xFF10B981) : const Color(0xFF71717A),
                        ),
                        padding: EdgeInsets.zero,
                        constraints: const BoxConstraints(),
                        onPressed: () => context.read<ChatController>().togglePinChat(widget.session.id),
                        tooltip: 'پین کردن',
                      ),
                      const SizedBox(width: 8),
                      IconButton(
                        icon: const Icon(Icons.edit_outlined, size: 14, color: Color(0xFF71717A)),
                        padding: EdgeInsets.zero,
                        constraints: const BoxConstraints(),
                        onPressed: _showRenameDialog,
                        tooltip: 'تغییر نام',
                      ),
                      const SizedBox(width: 8),
                      IconButton(
                        icon: const Icon(Icons.delete_outline, size: 14, color: Color(0xFFEF4444)),
                        padding: EdgeInsets.zero,
                        constraints: const BoxConstraints(),
                        onPressed: () => context.read<ChatController>().deleteChat(widget.session.id),
                        tooltip: 'حذف',
                      ),
                    ],
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}