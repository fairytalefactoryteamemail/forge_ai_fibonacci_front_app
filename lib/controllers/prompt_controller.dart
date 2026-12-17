import 'package:hive/hive.dart';
import 'package:flutter/material.dart';
import '../models/system_prompt.dart';

class PromptController extends ChangeNotifier {
  final Box<SystemPrompt> _promptBox = Hive.box<SystemPrompt>('system_prompts');
  
  List<SystemPrompt> get prompts => _promptBox.values.toList();

  // دریافت پرامپت فعال برای یک مدل خاص
  SystemPrompt? getActivePrompt(String modelId) {
    final prompts = _promptBox.values.where((p) => p.isActive).toList();
    
    // اول پرامپت مخصوص این مدل
    final modelSpecific = prompts.where((p) => p.modelId == modelId);
    if (modelSpecific.isNotEmpty) return modelSpecific.first;
    
    // بعد پرامپت عمومی (بدون modelId)
    final general = prompts.where((p) => p.modelId == null);
    if (general.isNotEmpty) return general.first;
    
    return null;
  }

  void addPrompt(SystemPrompt prompt) {
    _promptBox.add(prompt);
    notifyListeners();
  }

  void updatePrompt(String id, SystemPrompt newPrompt) {
    final key = _promptBox.values.toList().indexWhere((p) => p.id == id);
    if (key != -1) {
      _promptBox.putAt(key, newPrompt);
      notifyListeners();
    }
  }

  void deletePrompt(String id) {
    final key = _promptBox.values.toList().indexWhere((p) => p.id == id);
    if (key != -1) {
      _promptBox.deleteAt(key);
      notifyListeners();
    }
  }

  void toggleActive(String id) {
    final key = _promptBox.values.toList().indexWhere((p) => p.id == id);
    if (key != -1) {
      final prompt = _promptBox.getAt(key)!;
      _promptBox.putAt(key, prompt.copyWith(isActive: !prompt.isActive));
      notifyListeners();
    }
  }

  void setActiveOnly(String id) {
    final prompts = _promptBox.values.toList();
    for (int i = 0; i < prompts.length; i++) {
      final p = prompts[i];
      _promptBox.putAt(i, p.copyWith(isActive: p.id == id));
    }
    notifyListeners();
  }
}