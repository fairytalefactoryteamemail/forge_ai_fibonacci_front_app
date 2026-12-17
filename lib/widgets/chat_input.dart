import 'package:file_selector/file_selector.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:forge_ai/tools/folder_analyzer.dart' show FolderAnalyzer;
import 'package:provider/provider.dart';
import '../controllers/chat_controller.dart';
import 'message_shell.dart'; // ✅ import پالت جدید

class ModelOption {
  final String id;
  final String shortName;
  final String fullName;
  final String description;
  final IconData icon;
  final String tag;
  final Color tagColor;

  const ModelOption({
    required this.id,
    required this.shortName,
    required this.fullName,
    required this.description,
    required this.icon,
    this.tag = '',
    this.tagColor = const Color(0xFF71717A),
  });
}

class ChatInput extends StatefulWidget {
  const ChatInput({super.key});

  @override
  State<ChatInput> createState() => _ChatInputState();
}

class _ChatInputState extends State<ChatInput> {
  final _controller = TextEditingController();
  final _focus = FocusNode();
  
  bool _showSlashMenu = false;
  int _selectedIndex = 0;
  String? _pendingFolderPath;

  final List<ModelOption> _models = const [
    ModelOption(id: 'fibonacci-2-coder', shortName: 'Coder', fullName: 'Fibonacci 2 Coder', description: 'تولید کد و دستیار برنامه‌نویسی', icon: Icons.code, tag: 'پیشنهادی', tagColor: Color(0xFF3B82F6)),
    ModelOption(id: 'fibonacci-1-pro-max', shortName: 'Pro Max', fullName: 'Fibonacci 1 Pro Max', description: 'استدلال قوی و کارایی بالا', icon: Icons.psychology, tag: 'پیشرفته', tagColor: Color(0xFF8B5CF6)),
    ModelOption(id: 'fibonacci-1-agentic', shortName: 'Agentic', fullName: 'Fibonacci 1 Agentic', description: 'استدلال چندمرحله‌ای و ابزارها', icon: Icons.auto_awesome, tag: 'حرفه‌ای', tagColor: Color(0xFFF59E0B)),
  ];

final List<Map<String, dynamic>> _slashCommands = [
  {'icon': Icons.folder_open, 'title': 'اسکن پوشه', 'command': '/scan', 'desc': 'ساختار پوشه را نمایش بده'},
  {'icon': Icons.description, 'title': 'خواندن فایل', 'command': '/read', 'desc': 'فایل مشخصی را بخوان (مثال: /read test1.py)'},
  {'icon': Icons.code, 'title': 'خواندن همه کدها', 'command': '/read_all', 'desc': 'همه فایل‌های .py را بخوان'},
  {'icon': Icons.security, 'title': 'بررسی امنیتی', 'command': '/security_audit', 'desc': 'اسکن کدهای انتخاب شده'},
  {'icon': Icons.cleaning_services, 'title': 'رفکتور کد', 'command': '/refactor', 'desc': 'بهینه‌سازی و تمیز کردن کد'},
];

  void _onTextChanged(String value) {
    final trimmed = value.trim();
    if (trimmed == '/' || trimmed == '\\') {
      setState(() {
        _showSlashMenu = true;
        _selectedIndex = 0;
      });
    } else if (!trimmed.startsWith('/') && !trimmed.startsWith('\\') && _showSlashMenu) {
      setState(() => _showSlashMenu = false);
    }
  }


void _handleCommandSelection(Map<String, dynamic> command) async {
  setState(() => _showSlashMenu = false);

  final cmd = command['command'] as String;

  // ═══ دستوراتی که فولدر پیکر باز می‌کنند ═══
  if (cmd == '/scan' || cmd == '/read_folder' || cmd == '/read_all') {
    final path = await getDirectoryPath();
    if (path != null) {
      _pendingFolderPath = path;

      if (cmd == '/scan' || cmd == '/read_folder') {
        _controller.text = '⏳ در حال اسکن ساختار پوشه: $path ...\n\n';
      } else if (cmd == '/read_all') {
        _controller.text = '⏳ در حال خواندن همه فایل‌های کد از: $path ...\n\n';
      }

      _controller.selection = TextSelection.fromPosition(
        TextPosition(offset: _controller.text.length),
      );

      try {
        String result;
        if (cmd == '/read_all') {
          result = await FolderAnalyzer.readAllCodeFiles(path);
        } else {
          result = await FolderAnalyzer.scanStructure(path);
        }

        setState(() {
          _controller.text = result;
          _controller.selection = TextSelection.fromPosition(
            TextPosition(offset: _controller.text.length),
          );
        });
      } catch (e) {
        setState(() {
          _controller.text = '❌ خطا در تحلیل پوشه: $e';
        });
      }
    }
    _focus.requestFocus();
    return;
  }

  // ═══ دستور /read (نیاز به نام فایل دارد) ═══
  if (cmd == '/read') {
    _controller.text = '/read ';
    _controller.selection = TextSelection.fromPosition(
      TextPosition(offset: _controller.text.length),
    );
    _focus.requestFocus();
    return;
  }

  // ═══ سایر دستورات ═══
  _controller.text = '$cmd ';
  _controller.selection = TextSelection.fromPosition(
    TextPosition(offset: _controller.text.length),
  );
  _focus.requestFocus();
}

  void _send() {
    if (_controller.text.trim().isEmpty) return;
    context.read<ChatController>().addMessage(_controller.text, folderPath: _pendingFolderPath);
    setState(() {
      _controller.clear();
      _pendingFolderPath = null;
      _showSlashMenu = false;
    });
  }

  void _showModelSelector() {
    final selectedId = context.read<ChatController>().selectedModel;
    showDialog(
      context: context,
      builder: (context) => Dialog(
        backgroundColor: Colors.transparent,
        child: Container(
          constraints: const BoxConstraints(maxWidth: 600),
          decoration: BoxDecoration(
            color: MessagePalette.bgSurface, // ✅ هماهنگ با پالت
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: MessagePalette.divider), // ✅
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Padding(
                padding: const EdgeInsets.all(20),
                child: Row(children: [
                  const Text('انتخاب مدل', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Color(0xFFFAFAFA), fontFamily: 'Vazirmatn')),
                  const Spacer(),
                  IconButton(icon: const Icon(Icons.close, color: Color(0xFF71717A)), onPressed: () => Navigator.pop(context)),
                ]),
              ),
              Divider(color: MessagePalette.divider, height: 1), // ✅
              Flexible(
                child: ListView.builder(
                  padding: const EdgeInsets.all(16),
                  shrinkWrap: true,
                  itemCount: _models.length,
                  itemBuilder: (context, index) {
                    final model = _models[index];
                    final isSelected = model.id == selectedId;
                    return Container(
                      margin: const EdgeInsets.only(bottom: 8),
                      decoration: BoxDecoration(
                        color: isSelected ? const Color(0xFF27272A) : MessagePalette.bgSurface,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: isSelected ? const Color(0xFF3F3F46) : MessagePalette.divider, width: 1),
                      ),
                      child: Material(
                        color: Colors.transparent,
                        child: InkWell(
                          borderRadius: BorderRadius.circular(12),
                          onTap: () { context.read<ChatController>().setModel(model.id); Navigator.pop(context); },
                          child: Padding(
                            padding: const EdgeInsets.all(16),
                            child: Row(
                              children: [
                                Container(padding: const EdgeInsets.all(10), decoration: BoxDecoration(color: const Color(0xFF0F0F10), borderRadius: BorderRadius.circular(8)),
                                  child: Icon(model.icon, size: 24, color: isSelected ? const Color(0xFFFAFAFA) : const Color(0xFF9CA3AF)),
                                ),
                                const SizedBox(width: 16),
                                Expanded(
                                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                                    Row(children: [
                                      Text(model.fullName, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: Color(0xFFFAFAFA), fontFamily: 'Vazirmatn')),
                                      if (model.tag.isNotEmpty) ...[
                                        const SizedBox(width: 8),
                                        Container(padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2), decoration: BoxDecoration(color: model.tagColor.withOpacity(0.15), borderRadius: BorderRadius.circular(6)),
                                          child: Text(model.tag, style: TextStyle(fontSize: 11, color: model.tagColor, fontFamily: 'Vazirmatn', fontWeight: FontWeight.w600)),
                                        ),
                                      ],
                                    ]),
                                    const SizedBox(height: 4),
                                    Text(model.description, style: const TextStyle(fontSize: 12, color: Color(0xFF9CA3AF), fontFamily: 'Vazirmatn')),
                                  ]),
                                ),
                                if (isSelected) const Icon(Icons.check_circle, color: Color(0xFF10B981), size: 24),
                              ],
                            ),
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final selectedModelId = context.watch<ChatController>().selectedModel;
    final currentModel = _models.firstWhere((m) => m.id == selectedModelId, orElse: () => _models.first);

    return Stack(
      clipBehavior: Clip.none,
      children: [
        Center(
          child: Container(
            constraints: const BoxConstraints(maxWidth: 800),
            margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
            decoration: BoxDecoration(
              color: MessagePalette.bgSurface, // ✅ هماهنگ با پالت
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: MessagePalette.divider), // ✅
            ),
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Expanded(
                  child: KeyboardListener(
                    focusNode: FocusNode(),
                    onKeyEvent: (KeyEvent event) {
                      if (!_showSlashMenu) return;
                      
                      if (event is KeyDownEvent) {
                        if (event.logicalKey == LogicalKeyboardKey.arrowDown) {
                          setState(() {
                            _selectedIndex = (_selectedIndex + 1) % _slashCommands.length;
                          });
                        } else if (event.logicalKey == LogicalKeyboardKey.arrowUp) {
                          setState(() {
                            _selectedIndex = (_selectedIndex - 1 + _slashCommands.length) % _slashCommands.length;
                          });
                        } else if (event.logicalKey == LogicalKeyboardKey.enter || event.logicalKey == LogicalKeyboardKey.tab) {
                          _handleCommandSelection(_slashCommands[_selectedIndex]);
                        } else if (event.logicalKey == LogicalKeyboardKey.escape) {
                          setState(() => _showSlashMenu = false);
                        }
                      }
                    },
                    child: TextField(
  controller: _controller,
  focusNode: _focus,
  maxLines: 5,      // ✅ تا 5 خط بزرگ می‌شود
  minLines: 1,      // ✅ حداقل 1 خط
  textInputAction: TextInputAction.newline,
  keyboardType: TextInputType.multiline,  // ✅ مهم: کیبورد چندخطی
  style: const TextStyle(color: Color(0xFFFAFAFA), fontFamily: 'Vazirmatn', fontSize: 14, height: 1.4),
  decoration: const InputDecoration(
    hintText: 'پیام یا / یا \\ برای ابزارها...',
    hintStyle: TextStyle(color: Color(0xFF52525B), fontFamily: 'Vazirmatn', fontSize: 13),
    border: InputBorder.none,
    isDense: true,
    contentPadding: EdgeInsets.symmetric(vertical: 6),
  ),
  onChanged: _onTextChanged,
  onSubmitted: (_) => _send(),
),
                  ),
                ),
                const SizedBox(width: 8),
                
                Material(
                  color: Colors.transparent,
                  child: InkWell(
                    borderRadius: BorderRadius.circular(8),
                    onTap: _showModelSelector,
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                      decoration: BoxDecoration(
                        color: const Color(0xFF27272A),
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: const Color(0xFF3F3F46)),
                      ),
                      child: Row(mainAxisSize: MainAxisSize.min, children: [
                        Text(currentModel.shortName, style: const TextStyle(color: Color(0xFFFAFAFA), fontSize: 13, fontWeight: FontWeight.w600, fontFamily: 'Vazirmatn')),
                        const SizedBox(width: 8),
                        const Icon(Icons.arrow_drop_down, color: Color(0xFF6B7280), size: 18),
                      ]),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                
                Container(
                  decoration: BoxDecoration(
                    color: MessagePalette.accent, // ✅
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: SizedBox(
                    width: 36, height: 36,
                    child: IconButton(icon: const Icon(Icons.arrow_upward, size: 18, color: Color(0xFF09090B)), onPressed: _send, padding: EdgeInsets.zero),
                  ),
                ),
              ],
            ),
          ),
        ),
        
        if (_showSlashMenu)
          Positioned(
            bottom: 100,
            left: 0, right: 0,
            child: Center(
              child: Material(
                color: Colors.transparent,
                elevation: 8,
                borderRadius: BorderRadius.circular(12),
                child: Container(
                  constraints: const BoxConstraints(maxWidth: 768, maxHeight: 250),
                  decoration: BoxDecoration(
                    color: MessagePalette.bgSurface, // ✅
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: MessagePalette.divider), // ✅
                  ),
                  child: ListView.builder(
                    shrinkWrap: true,
                    padding: EdgeInsets.zero,
                    itemCount: _slashCommands.length,
                    itemBuilder: (context, index) {
                      final cmd = _slashCommands[index];
                      final isSelected = index == _selectedIndex;
                      
                      return Material(
                        color: Colors.transparent,
                        child: InkWell(
                          onTap: () => _handleCommandSelection(cmd),
                          borderRadius: BorderRadius.circular(12),
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                            decoration: BoxDecoration(
                              color: isSelected ? const Color(0xFF21262D) : Colors.transparent,
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Row(
                              children: [
                                Icon(cmd['icon'], color: const Color(0xFF58A6FF), size: 18),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(cmd['title'], style: const TextStyle(color: Color(0xFFC9D1D9), fontSize: 13, fontFamily: 'Vazirmatn', fontWeight: FontWeight.w600)),
                                      Text(cmd['desc'], style: const TextStyle(color: Color(0xFF8B949E), fontSize: 11, fontFamily: 'Vazirmatn')),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}