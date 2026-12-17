import 'package:flutter/material.dart';
import 'package:forge_ai/widgets/side_panel.dart';
import 'package:forge_ai/widgets/window_bar.dart';
import 'package:provider/provider.dart';
import 'Pages/chat_page.dart';
import 'Pages/settings_page.dart';
import 'controllers/app_navigator.dart';
import 'widgets/message_shell.dart';

enum WorkspacePage { chat, settings }

class AppShell extends StatelessWidget {
  const AppShell({super.key});

  @override
  Widget build(BuildContext context) {
    final currentPage = context.watch<AppNavigator>().currentPage;

    return Scaffold(
      // ✅ [COLOR:bg_primary] - پس‌زمینه اصلی هماهنگ با ChatPage
      backgroundColor: MessagePalette.bgPrimary,
      body: Column(
        children: [
          const WindowBar(),
          Expanded(
            child: Row(
              children: [
                // ── سایدبار (تیره‌تر از صفحه چت) ──
                Container(
                  width: 250,
                  decoration: BoxDecoration(
                    color: const Color(0xFF0A0C10), // ✅ تیره‌تر از bg_primary
                    border: Border(
                      right: BorderSide(
                        color: MessagePalette.divider,
                        width: 1,
                      ),
                    ),
                  ),
                  child: Sidebar(
                    currentPage: currentPage,
                    onNavigate: (page) => 
                        context.read<AppNavigator>().navigateTo(page),
                  ),
                ),
                
                // ── محتوای اصلی ──
                Expanded(
                  child: IndexedStack(
                    index: currentPage.index,
                    children: const [ChatPage(), SettingsPage()],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}