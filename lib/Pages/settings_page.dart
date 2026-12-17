import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:provider/provider.dart';
import '../controllers/prompt_controller.dart';
import '../models/system_prompt.dart';
import '../widgets/message_shell.dart';

class SettingsPage extends StatefulWidget {
  const SettingsPage({super.key});

  @override
  State<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends State<SettingsPage> {
  late TextEditingController _apiKeyController;
  bool _showApiKey = false;
  bool _saved = false;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _apiKeyController = TextEditingController();
    _loadApiKey();
  }

  @override
  void dispose() {
    _apiKeyController.dispose();
    super.dispose();
  }

  Future<void> _loadApiKey() async {
    final prefs = await SharedPreferences.getInstance();
    final key = prefs.getString('api_key') ?? '';
    setState(() {
      _apiKeyController.text = key;
      _loading = false;
    });
  }

  Future<void> _saveApiKey() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('api_key', _apiKeyController.text.trim());
    setState(() => _saved = true);
    Future.delayed(const Duration(seconds: 2), () {
      if (mounted) setState(() => _saved = false);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      color: MessagePalette.bgPrimary,
      child: Column(
        children: [
          // ═══ هدر ═══
          Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              border: Border(bottom: BorderSide(color: MessagePalette.divider)),
            ),
            child: const Row(
              children: [
                Icon(Icons.settings, color: MessagePalette.accent, size: 24),
                SizedBox(width: 12),
                Text(
                  'تنظیمات',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: MessagePalette.textPrimary,
                    fontFamily: 'Vazirmatn',
                  ),
                ),
              ],
            ),
          ),

          // ═══ محتوای اسکرول‌شونده ═══
          Expanded(
            child: _loading
                ? const Center(
                    child: CircularProgressIndicator(
                      color: MessagePalette.accent,
                    ),
                  )
                : ListView(
                    padding: const EdgeInsets.all(16),
                    children: [
                      // ─── بخش ۱: API Key ───
                      _SectionHeader(title: 'تنظیمات API', icon: Icons.key),
                      const SizedBox(height: 12),
                      _ApiKeyCard(
                        controller: _apiKeyController,
                        showApiKey: _showApiKey,
                        saved: _saved,
                        onToggleVisibility: () =>
                            setState(() => _showApiKey = !_showApiKey),
                        onSave: _saveApiKey,
                      ),
                      const SizedBox(height: 24),

                      // ─── بخش ۲: پرامپت‌های سیستمی ───
                      _SectionHeader(
                        title: 'پرامپت‌های سیستمی',
                        icon: Icons.notes,
                        action: ElevatedButton.icon(
                          onPressed: () => _showAddPromptDialog(context),
                          icon: const Icon(Icons.add, size: 16),
                          label: const Text('پرامپت جدید',
                              style: TextStyle(fontSize: 12)),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: MessagePalette.accent,
                            foregroundColor: const Color(0xFF09090B),
                            padding: const EdgeInsets.symmetric(
                                horizontal: 12, vertical: 8),
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),
                      const _PromptsList(),
                    ],
                  ),
          ),
        ],
      ),
    );
  }

  void _showAddPromptDialog(BuildContext context) {
    final nameController = TextEditingController();
    final contentController = TextEditingController();

    showDialog(
      context: context,
      builder: (context) => Dialog(
        backgroundColor: MessagePalette.bgSurface,
        child: Container(
          constraints: const BoxConstraints(maxWidth: 600),
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text(
                'پرامپت جدید',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: MessagePalette.textPrimary,
                  fontFamily: 'Vazirmatn',
                ),
              ),
              const SizedBox(height: 20),
              TextField(
                controller: nameController,
                  style: const TextStyle(color: Color(0xFFFAFAFA), fontFamily: 'Vazirmatn', fontSize: 14),

                decoration: const InputDecoration(
                  labelText: 'نام پرامپت',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: contentController,
                maxLines: 8,
                  style: const TextStyle(color: Color(0xFFFAFAFA), fontFamily: 'Vazirmatn', fontSize: 14),

                decoration: const InputDecoration(
                  labelText: 'محتوای پرامپت',
                  border: OutlineInputBorder(),
                  alignLabelWithHint: true,
                ),
              ),
              const SizedBox(height: 20),
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  TextButton(
                    onPressed: () => Navigator.pop(context),
                    child: const Text('لغو'),
                  ),
                  const SizedBox(width: 8),
                  ElevatedButton(
                    onPressed: () {
                      if (nameController.text.isNotEmpty &&
                          contentController.text.isNotEmpty) {
                        context.read<PromptController>().addPrompt(
                              SystemPrompt(
                                id: DateTime.now()
                                    .millisecondsSinceEpoch
                                    .toString(),
                                name: nameController.text,
                                content: contentController.text,
                                createdAt: DateTime.now(),
                              ),
                            );
                        Navigator.pop(context);
                      }
                    },
                    child: const Text('ذخیره'),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showEditPromptDialog(BuildContext context, SystemPrompt prompt) {
    final nameController = TextEditingController(text: prompt.name);
    final contentController = TextEditingController(text: prompt.content);

    showDialog(
      context: context,
      builder: (context) => Dialog(
        backgroundColor: MessagePalette.bgSurface,
        child: Container(
          constraints: const BoxConstraints(maxWidth: 600),
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text(
                'ویرایش پرامپت',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: MessagePalette.textPrimary,
                  fontFamily: 'Vazirmatn',
                ),
              ),
              const SizedBox(height: 20),
              TextField(
                controller: nameController,
                  style: const TextStyle(color: Color(0xFFFAFAFA), fontFamily: 'Vazirmatn', fontSize: 14),

                decoration: const InputDecoration(
                  labelText: 'نام پرامپت',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 16),
             TextField(
  controller: contentController,
  maxLines: 8,
  style: const TextStyle(color: Color(0xFFFAFAFA), fontFamily: 'Vazirmatn', fontSize: 14),
  decoration: const InputDecoration(
    labelText: 'محتوای پرامپت',
    labelStyle: TextStyle(color: Color(0xFF71717A)),
    border: OutlineInputBorder(),
    alignLabelWithHint: true,
  ),
),
              const SizedBox(height: 20),
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  TextButton(
                    onPressed: () => Navigator.pop(context),
                    child: const Text('لغو'),
                  ),
                  const SizedBox(width: 8),
                  ElevatedButton(
                    onPressed: () {
                      if (nameController.text.isNotEmpty &&
                          contentController.text.isNotEmpty) {
                        context.read<PromptController>().updatePrompt(
                              prompt.id,
                              prompt.copyWith(
                                name: nameController.text,
                                content: contentController.text,
                              ),
                            );
                        Navigator.pop(context);
                      }
                    },
                    child: const Text('ذخیره'),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ═══════════════════════════════════════════════════════════
// 🏷️ Section Header
// ═══════════════════════════════════════════════════════════
class _SectionHeader extends StatelessWidget {
  final String title;
  final IconData icon;
  final Widget? action;

  const _SectionHeader({
    required this.title,
    required this.icon,
    this.action,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, size: 18, color: MessagePalette.accent),
        const SizedBox(width: 8),
        Text(
          title,
          style: const TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.w600,
            color: MessagePalette.textPrimary,
            fontFamily: 'Vazirmatn',
          ),
        ),
        if (action != null) ...[
          const Spacer(),
          action!,
        ],
      ],
    );
  }
}

// ═══════════════════════════════════════════════════════════
// 🔑 API Key Card
// ═══════════════════════════════════════════════════════════
class _ApiKeyCard extends StatelessWidget {
  final TextEditingController controller;
  final bool showApiKey;
  final bool saved;
  final VoidCallback onToggleVisibility;
  final VoidCallback onSave;

  const _ApiKeyCard({
    required this.controller,
    required this.showApiKey,
    required this.saved,
    required this.onToggleVisibility,
    required this.onSave,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: MessagePalette.bgSurface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: MessagePalette.divider),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'کلید API (Fibonacci)',
            style: TextStyle(
              color: MessagePalette.textSecondary,
              fontSize: 12,
              fontFamily: 'Vazirmatn',
            ),
          ),
          const SizedBox(height: 6),
          TextField(
            controller: controller,
            obscureText: !showApiKey,
            decoration: InputDecoration(
              hintText: 'sk-...',
              hintStyle:
                  const TextStyle(color: MessagePalette.textMuted, fontSize: 13),
              border:
                  OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
              filled: true,
              fillColor: MessagePalette.bgPrimary,
              suffixIcon: IconButton(
                icon: Icon(
                  showApiKey ? Icons.visibility_off : Icons.visibility,
                  size: 18,
                  color: MessagePalette.iconMuted,
                ),
                onPressed: onToggleVisibility,
              ),
            ),
            style: const TextStyle(
                fontFamily: 'JetBrains Mono', fontSize: 13),
          ),
          const SizedBox(height: 12),

          // اطلاعات سرور
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: MessagePalette.bgPrimary,
              borderRadius: BorderRadius.circular(6),
              border: Border.all(color: MessagePalette.divider),
            ),
            child: Row(
              children: [
                const Icon(Icons.link,
                    size: 14, color: MessagePalette.textMuted),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'https://my.fibonacci.monster/api/v1',
                    style: TextStyle(
                      color: MessagePalette.textMuted,
                      fontSize: 11,
                      fontFamily: 'JetBrains Mono',
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),

          // دکمه ذخیره
          Align(
            alignment: Alignment.centerLeft,
            child: ElevatedButton.icon(
              onPressed: onSave,
              icon: Icon(saved ? Icons.check : Icons.save, size: 16),
              label: Text(saved ? 'ذخیره شد ✓' : 'ذخیره کلید API'),
              style: ElevatedButton.styleFrom(
                backgroundColor:
                    saved ? MessagePalette.accent : MessagePalette.bgPrimary,
                foregroundColor:
                    saved ? const Color(0xFF09090B) : MessagePalette.textPrimary,
                side: BorderSide(
                  color: saved ? MessagePalette.accent : MessagePalette.divider,
                ),
                padding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ═══════════════════════════════════════════════════════════
// 📝 لیست پرامپت‌ها
// ═══════════════════════════════════════════════════════════
class _PromptsList extends StatelessWidget {
  const _PromptsList();

  @override
  Widget build(BuildContext context) {
    return Consumer<PromptController>(
      builder: (context, controller, _) {
        final prompts = controller.prompts;
        if (prompts.isEmpty) {
          return Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: MessagePalette.bgSurface,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: MessagePalette.divider),
            ),
            child: Column(
              children: [
                Icon(Icons.notes, size: 32, color: MessagePalette.textMuted),
                const SizedBox(height: 8),
                Text(
                  'هیچ پرامپتی وجود ندارد',
                  style: TextStyle(
                    color: MessagePalette.textMuted,
                    fontFamily: 'Vazirmatn',
                    fontSize: 13,
                  ),
                ),
              ],
            ),
          );
        }

        return Column(
          children: prompts
              .map((p) => _PromptCard(
                    prompt: p,
                    onToggle: () => controller.toggleActive(p.id),
                    onEdit: () => _showEditDialog(context, controller, p),
                    onDelete: () => controller.deletePrompt(p.id),
                  ))
              .toList(),
        );
      },
    );
  }

  void _showEditDialog(
      BuildContext context, PromptController controller, SystemPrompt prompt) {
    final nameController = TextEditingController(text: prompt.name);
    final contentController = TextEditingController(text: prompt.content);

    showDialog(
      context: context,
      builder: (context) => Dialog(
        backgroundColor: MessagePalette.bgSurface,
        child: Container(
          constraints: const BoxConstraints(maxWidth: 600),
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text(
                'ویرایش پرامپت',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: MessagePalette.textPrimary,
                  fontFamily: 'Vazirmatn',
                ),
              ),
              const SizedBox(height: 20),
              TextField(
                controller: nameController,
                decoration: const InputDecoration(
                  labelText: 'نام پرامپت',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: contentController,
                maxLines: 8,
                decoration: const InputDecoration(
                  labelText: 'محتوای پرامپت',
                  border: OutlineInputBorder(),
                  alignLabelWithHint: true,
                ),
              ),
              const SizedBox(height: 20),
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  TextButton(
                    onPressed: () => Navigator.pop(context),
                    child: const Text('لغو'),
                  ),
                  const SizedBox(width: 8),
                  ElevatedButton(
                    onPressed: () {
                      if (nameController.text.isNotEmpty &&
                          contentController.text.isNotEmpty) {
                        controller.updatePrompt(
                          prompt.id,
                          prompt.copyWith(
                            name: nameController.text,
                            content: contentController.text,
                          ),
                        );
                        Navigator.pop(context);
                      }
                    },
                    child: const Text('ذخیره'),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ═══════════════════════════════════════════════════════════
// 🃏 کارت پرامپت
// ═══════════════════════════════════════════════════════════
class _PromptCard extends StatelessWidget {
  final SystemPrompt prompt;
  final VoidCallback onToggle;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  const _PromptCard({
    required this.prompt,
    required this.onToggle,
    required this.onEdit,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: MessagePalette.bgSurface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color:
              prompt.isActive ? MessagePalette.accent : MessagePalette.divider,
          width: prompt.isActive ? 2 : 1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  prompt.name,
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                    color: MessagePalette.textPrimary,
                    fontFamily: 'Vazirmatn',
                  ),
                ),
              ),
              Switch(
                value: prompt.isActive,
                onChanged: (_) => onToggle(),
                activeColor: MessagePalette.accent,
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            prompt.content,
            style: TextStyle(
              color: MessagePalette.textSecondary,
              fontFamily: 'Vazirmatn',
              fontSize: 13,
            ),
            maxLines: 3,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              IconButton(
                icon: const Icon(Icons.edit, size: 18),
                color: MessagePalette.iconMuted,
                onPressed: onEdit,
              ),
              IconButton(
                icon: const Icon(Icons.delete, size: 18),
                color: MessagePalette.error,
                onPressed: onDelete,
              ),
            ],
          ),
        ],
      ),
    );
  }
}