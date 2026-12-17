import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../controllers/chat_controller.dart';
import '../controllers/app_navigator.dart';
import '../app_shell.dart';
import '../models/chat_session.dart';
import '../models/chat_message.dart';

class SearchDialog extends StatefulWidget {
  const SearchDialog({super.key});

  @override
  State<SearchDialog> createState() => _SearchDialogState();
}

class _SearchDialogState extends State<SearchDialog> {
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';
  List<SearchResult> _results = [];

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _performSearch(String query) {
    setState(() {
      _searchQuery = query.trim().toLowerCase();
      _results = [];
    });

    if (_searchQuery.isEmpty) return;

    final chatController = context.read<ChatController>();
    final history = chatController.history;

    for (final session in history) {
      for (final message in session.messages) {
        if (message.content.toLowerCase().contains(_searchQuery)) {
          setState(() {
            _results.add(SearchResult(
              session: session,
              message: message,
            ));
          });
        }
      }
    }
  }

  void _navigateToChat(ChatSession session) {
    context.read<ChatController>().loadChat(session);
    context.read<AppNavigator>().navigateTo(WorkspacePage.chat);
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: Colors.transparent,
      child: Container(
        constraints: const BoxConstraints(maxWidth: 600, maxHeight: 500),
        decoration: BoxDecoration(
          color: const Color(0xFF18181B),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: const Color(0xFF27272A)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // هدر با فیلد جستجو
            Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                children: [
                  Row(
                    children: [
                      const Icon(Icons.search, color: Color(0xFF9CA3AF), size: 20),
                      const SizedBox(width: 12),
                      Expanded(
                        child: TextField(
                          controller: _searchController,
                          autofocus: true,
                          style: const TextStyle(
                            color: Color(0xFFFAFAFA),
                            fontFamily: 'Vazirmatn',
                            fontSize: 15,
                          ),
                          decoration: const InputDecoration(
                            hintText: 'جستجو در گفتگوها...',
                            hintStyle: TextStyle(
                              color: Color(0xFF52525B),
                              fontFamily: 'Vazirmatn',
                            ),
                            border: InputBorder.none,
                          ),
                          onChanged: _performSearch,
                        ),
                      ),
                      IconButton(
                        icon: const Icon(Icons.close, color: Color(0xFF71717A)),
                        onPressed: () => Navigator.pop(context),
                      ),
                    ],
                  ),
                  if (_searchQuery.isNotEmpty)
                    Padding(
                      padding: const EdgeInsets.only(top: 12),
                      child: Text(
                        '${_results.length} نتیجه یافت شد',
                        style: const TextStyle(
                          color: Color(0xFF71717A),
                          fontSize: 12,
                          fontFamily: 'Vazirmatn',
                        ),
                      ),
                    ),
                ],
              ),
            ),
            const Divider(color: Color(0xFF27272A), height: 1),
            
            // نتایج جستجو
            Flexible(
              child: _results.isEmpty
                  ? Padding(
                      padding: const EdgeInsets.all(40),
                      child: Column(
                        children: [
                          Icon(
                            _searchQuery.isEmpty ? Icons.search : Icons.search_off,
                            size: 48,
                            color: const Color(0xFF52525B),
                          ),
                          const SizedBox(height: 16),
                          Text(
                            _searchQuery.isEmpty
                                ? 'کلمه‌ای برای جستجو وارد کنید'
                                : 'نتیجه‌ای یافت نشد',
                            style: const TextStyle(
                              color: Color(0xFF71717A),
                              fontSize: 14,
                              fontFamily: 'Vazirmatn',
                            ),
                          ),
                        ],
                      ),
                    )
                  : ListView.builder(
                      padding: const EdgeInsets.all(16),
                      itemCount: _results.length,
                      itemBuilder: (context, index) {
                        final result = _results[index];
                        return _SearchResultItem(
                          result: result,
                          searchQuery: _searchQuery,
                          onTap: () => _navigateToChat(result.session),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }
}

class SearchResult {
  final ChatSession session;
  final ChatMessage message;

  SearchResult({
    required this.session,
    required this.message,
  });
}

class _SearchResultItem extends StatelessWidget {
  final SearchResult result;
  final String searchQuery;
  final VoidCallback onTap;

  const _SearchResultItem({
    required this.result,
    required this.searchQuery,
    required this.onTap,
  });

  String _getHighlightedText() {
    final content = result.message.content;
    final lowerContent = content.toLowerCase();
    final index = lowerContent.indexOf(searchQuery);
    
    if (index == -1) return content;

    // نمایش 50 کاراکتر قبل و بعد از کلمه جستجو
    final start = (index - 50).clamp(0, content.length);
    final end = (index + searchQuery.length + 50).clamp(0, content.length);
    
    String snippet = content.substring(start, end);
    if (start > 0) snippet = '...$snippet';
    if (end < content.length) snippet = '$snippet...';
    
    return snippet;
  }

  @override
  Widget build(BuildContext context) {
    final highlightedText = _getHighlightedText();
    final isUser = result.message.role == 'user';

    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFF0F0F10),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFF27272A)),
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(12),
          onTap: onTap,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // عنوان چت
              Row(
                children: [
                  Icon(
                    isUser ? Icons.person : Icons.auto_awesome,
                    size: 14,
                    color: isUser ? const Color(0xFF3B82F6) : const Color(0xFF10B981),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      result.session.title,
                      style: const TextStyle(
                        color: Color(0xFFFAFAFA),
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        fontFamily: 'Vazirmatn',
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  const Icon(Icons.arrow_forward, size: 14, color: Color(0xFF71717A)),
                ],
              ),
              const SizedBox(height: 8),
              // متن پیام با highlight
              Text(
                highlightedText,
                style: const TextStyle(
                  color: Color(0xFF9CA3AF),
                  fontSize: 12,
                  fontFamily: 'Vazirmatn',
                  height: 1.5,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}