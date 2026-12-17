import 'package:flutter/material.dart';
import '../app_shell.dart';

class AppNavigator extends ChangeNotifier {
  WorkspacePage _currentPage = WorkspacePage.chat;
  WorkspacePage get currentPage => _currentPage;

  void navigateTo(WorkspacePage page) {
    _currentPage = page;
    notifyListeners();
  }
}