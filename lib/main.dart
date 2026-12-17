import 'dart:io';

import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:provider/provider.dart';
import 'package:window_manager/legacy.dart' show windowManager;
import 'package:window_manager/window_manager.dart' show TitleBarStyle;
import 'models/chat_session.dart';
import 'models/chat_message.dart';
import 'models/system_prompt.dart';
import 'controllers/chat_controller.dart';
import 'controllers/prompt_controller.dart';
import 'controllers/app_navigator.dart';
import 'controllers/language_controller.dart';
import 'app_shell.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Hive.initFlutter();
  Hive.registerAdapter(ChatSessionAdapter());
  Hive.registerAdapter(ChatMessageAdapter());
  Hive.registerAdapter(SystemPromptAdapter());
  await Hive.openBox<ChatSession>('chat_history');
  await Hive.openBox<SystemPrompt>('system_prompts');

  // ✅ فقط برای دسکتاپ
  if (Platform.isWindows || Platform.isMacOS || Platform.isLinux) {
    await windowManager.ensureInitialized();
    await windowManager.setTitleBarStyle(TitleBarStyle.hidden);
    await windowManager.setMinimumSize(const Size(800, 600));
    await windowManager.setSize(const Size(1200, 800));
    await windowManager.center();
    await windowManager.show();  // ← حالا پنجره نمایش داده می‌شود
    await windowManager.focus();
  }

  runApp(const ForgeApp());
}

class ForgeApp extends StatelessWidget {
  const ForgeApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AppNavigator()),
        ChangeNotifierProvider(create: (_) => LanguageController()),
        ChangeNotifierProvider(create: (_) => PromptController()),
        ChangeNotifierProvider(
          create: (context) => ChatController(
            promptController: context.read<PromptController>(),
          ),
        ),
      ],
      child: const MaterialApp(
        debugShowCheckedModeBanner: false,
        home: AppShell(),
      ),
    );
  }
}