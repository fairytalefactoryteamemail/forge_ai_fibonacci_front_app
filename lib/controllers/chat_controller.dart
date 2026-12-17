import 'package:flutter/material.dart' show ChangeNotifier;
import 'package:forge_ai/tools/folder_analyzer.dart' show FolderAnalyzer;
import 'package:hive/hive.dart';
import '../models/chat_message.dart';
import '../models/chat_session.dart';
import '../services/fibonacci_api_service.dart';
import 'prompt_controller.dart';

class ChatController extends ChangeNotifier {
  final FibonacciApiService _apiService = FibonacciApiService();
  final Box<ChatSession> _historyBox = Hive.box<ChatSession>('chat_history');
  final PromptController _promptController;
  
  final List<ChatMessage> _messages = [];
  List<ChatMessage> get messages => _messages;

  ChatSession? _currentSession;
  ChatSession? get currentSession => _currentSession;

  String _selectedModel = 'fibonacci-2-coder';
  String get selectedModel => _selectedModel;

  bool _isProcessing = false;
  bool get isProcessing => _isProcessing;

  // ✅ فیلدهای جدید برای تنظیمات API
  String? apiKey;
  String? baseUrl;
  String? modelName;

  // ✅ متد ذخیره تنظیمات
  void updateSettings({String? apiKey, String? baseUrl, String? modelName}) {
    if (apiKey != null) this.apiKey = apiKey;
    if (baseUrl != null) this.baseUrl = baseUrl;
    if (modelName != null) this.modelName = modelName;
    notifyListeners();
  }

  ChatController({required PromptController promptController})
      : _promptController = promptController;

  List<ChatSession> get history {
    final sessions = _historyBox.values.toList();
    sessions.sort((a, b) {
      if (a.isPinned && !b.isPinned) return -1;
      if (!a.isPinned && b.isPinned) return 1;
      return b.timestamp.compareTo(a.timestamp);
    });
    return sessions;
  }

  void setModel(String model) {
    _selectedModel = model;
    notifyListeners();
  }

  void startNewChat() {
    _currentSession = null;
    _messages.clear();
    notifyListeners();
  }

  void loadChat(ChatSession session) {
    _currentSession = session;
    _messages.clear();
    _messages.addAll(session.messages);
    notifyListeners();
  }

  void deleteChat(String id) {
    final session = _historyBox.values.firstWhere((s) => s.id == id);
    session.delete();
    if (_currentSession?.id == id) {
      startNewChat();
    } else {
      notifyListeners();
    }
  }

  void togglePinChat(String id) {
    final session = _historyBox.values.firstWhere((s) => s.id == id);
    session.isPinned = !session.isPinned;
    session.save();
    notifyListeners();
  }

  void renameChat(String id, String newTitle) {
    final session = _historyBox.values.firstWhere((s) => s.id == id);
    session.title = newTitle;
    session.save();
    if (_currentSession?.id == id) {
      _currentSession = session;
    }
    notifyListeners();
  }


void addMessage(String text, {String? folderPath}) async {
  if (text.trim().isEmpty) return;

  // ═══════════════════════════════════════════════════════════
  // 🔪 پردازش دستور /read قبل از ارسال
  // ═══════════════════════════════════════════════════════════
  if (text.startsWith('/read ') || text.startsWith('/read_all')) {
    if (folderPath == null) {
      // اگر پوشه انتخاب نشده، به کاربر بگو
      final errorMsg = ChatMessage(
        id: 'msg_err_${DateTime.now().millisecondsSinceEpoch}',
        role: 'assistant',
        content: '⚠️ ابتدا باید یک پوشه انتخاب کنی. از دستور `/scan` استفاده کن.',
        timestamp: DateTime.now(),
      );
      _messages.add(errorMsg);
      notifyListeners();
      return;
    }

    String content = '';

    if (text.startsWith('/read_all')) {
      // خواندن همه فایل‌های .py
      content = await FolderAnalyzer.readAllCodeFiles(folderPath);
    } else {
      // خواندن فایل‌های مشخص: /read test1.py test2.py
      final fileNames = text.replaceFirst('/read ', '').trim().split(' ');
      content = await FolderAnalyzer.readFiles(folderPath, fileNames);
    }

    // جایگزینی متن با محتوای خوانده‌شده
    text = content;
  }

  // ═══════════════════════════════════════════════════════════
  // ساخت session جدید اگر نداریم
  // ═══════════════════════════════════════════════════════════
  if (_currentSession == null) {
    final shortTitle = text.length > 35 ? '${text.substring(0, 35)}...' : text;
    _currentSession = ChatSession(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      title: shortTitle,
      messages: [],
      timestamp: DateTime.now(),
    );
    _historyBox.add(_currentSession!);
  }

  // ✅ همیشه id تولید کن
  final userMsg = ChatMessage(
    id: 'msg_${DateTime.now().millisecondsSinceEpoch}',
    role: 'user',
    content: text,
    timestamp: DateTime.now(),
    folderPath: folderPath,
  );
  _messages.add(userMsg);
  _currentSession!.messages.add(userMsg);
  _currentSession!.timestamp = DateTime.now();
  _currentSession!.save();
  notifyListeners();

  await _sendToApi();
}


// در chat_controller.dart، یک متد تست اضافه کن:
void addSystemMessage(String content) {
  final systemMsg = ChatMessage(
    id: 'sys_${DateTime.now().millisecondsSinceEpoch}',
    role: 'system',
    content: content,
    timestamp: DateTime.now(),
  );
  _messages.add(systemMsg);
  if (_currentSession != null) {
    _currentSession!.messages.add(systemMsg);
    _currentSession!.save();
  }
  notifyListeners();
}

void editMessage(String messageId, String newContent) async {
  print('📝 editMessage START: id=$messageId');
  
  // ✅ پیدا کردن پیام با effectiveId
  final index = _messages.indexWhere((m) => m.effectiveId == messageId);
  print('   found index: $index');
  
  if (index == -1) {
    print('❌ Message not found!');
    return;
  }
  if (_messages[index].role != 'user') {
    print('❌ Not a user message!');
    return;
  }

  // حذف پیام‌های بعدی
  if (index + 1 < _messages.length) {
    _messages.removeRange(index + 1, _messages.length);
  }
  if (_currentSession != null && index + 1 < _currentSession!.messages.length) {
    _currentSession!.messages.removeRange(
      index + 1,
      _currentSession!.messages.length,
    );
  }

  // ساخت پیام جدید با id ثابت
  final oldMsg = _messages[index];
  final updatedMsg = ChatMessage(
    id: oldMsg.effectiveId, // ✅ استفاده از effectiveId به عنوان id جدید
    role: oldMsg.role,
    content: newContent,
    timestamp: DateTime.now(),
    isStreaming: false,
    folderPath: oldMsg.folderPath,
  );

  _messages[index] = updatedMsg;
  if (_currentSession != null) {
    _currentSession!.messages[index] = updatedMsg;
    _currentSession!.timestamp = DateTime.now();
    _currentSession!.save();
  }

  print('✅ Message updated: "${_messages[index].content}"');
  notifyListeners();

  await _sendToApi();
}



  Future<void> _sendToApi() async {
    final assistantMsgId = DateTime.now().millisecondsSinceEpoch.toString();
    final assistantMsg = ChatMessage(
      id: assistantMsgId,
      role: 'assistant',
      content: '',
      timestamp: DateTime.now(),
      isStreaming: true,
    );
    _messages.add(assistantMsg);
    _currentSession!.messages.add(assistantMsg);
    _isProcessing = true;
    notifyListeners();

    // ✅ ساخت پیام‌های API با system prompt
    final apiMessages = <Map<String, String>>[];

    // اضافه کردن system prompt اگر وجود دارد
    final activePrompt = _promptController.getActivePrompt(_selectedModel);
    if (activePrompt != null) {
      apiMessages.add({
        'role': 'system',
        'content': activePrompt.content,
      });
    }

    // اضافه کردن پیام‌های کاربر و دستیار
    apiMessages.addAll(
      _messages
          .where((m) => m.role != 'system' && m.content.isNotEmpty)
          .map((m) => {'role': m.role, 'content': m.content})
          .toList(),
    );

    try {
      await _apiService.sendChatStream(
        apiMessages,
        model: _selectedModel,
        onChunk: (chunk) {
          final index = _messages.indexWhere((m) => m.id == assistantMsgId);
          if (index != -1) {
            _messages[index] = _messages[index].copyWith(
              content: _messages[index].content + chunk,
            );
            _currentSession!.messages[index] = _messages[index];
            _currentSession!.save();
            notifyListeners();
          }
        },
      );

      final index = _messages.indexWhere((m) => m.id == assistantMsgId);
      if (index != -1) {
        _messages[index] = _messages[index].copyWith(isStreaming: false);
        _currentSession!.messages[index] = _messages[index];
        _currentSession!.save();
      }
    } catch (e) {
      final index = _messages.indexWhere((m) => m.id == assistantMsgId);
      if (index != -1) {
        _messages[index] = _messages[index].copyWith(
          content: '⚠️ ${e.toString()}\u200F',
          isStreaming: false,
        );
        _currentSession!.messages[index] = _messages[index];
        _currentSession!.save();
      }
    } finally {
      _isProcessing = false;
      notifyListeners();
    }
  }
}