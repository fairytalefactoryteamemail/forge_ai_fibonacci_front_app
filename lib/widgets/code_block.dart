import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_highlight/flutter_highlight.dart';
import 'package:flutter_highlight/themes/atom-one-dark.dart';

// ═══════════════════════════════════════════════════════════
// 🎨 پالت رنگی
// ═══════════════════════════════════════════════════════════
class CodeBlockPalette {
  static const Color background = Color(0xFF0D1117);
  static const Color headerBg = Color(0xFF161B22);
  static const Color border = Color(0xFF30363D);
  static const Color muted = Color(0xFF8B949E);
  static const Color accent = Color(0xFF10B981);
  static const Color lineNumber = Color(0xFF484F58);
  static const Color lineNumberBg = Color(0xFF010409);
  static const Color codeTextDefault = Color(0xFFE6EDF3);
}

class CodeBlockDims {
  static const double radius = 8.0;
  static const double lineHeight = 22.0;
  static const double fontSize = 13.0;
  static const double maxHeight = 480.0;
  static const String fontFamily = 'JetBrains Mono';
  static const EdgeInsets headerPadding = EdgeInsets.symmetric(horizontal: 14, vertical: 8);
static const EdgeInsets bodyPadding = EdgeInsets.fromLTRB(16, 12, 16, 1);
static const EdgeInsets lineNumberPadding = EdgeInsets.fromLTRB(12, 12, 12, 22);}

const Map<String, String> _languageAliases = {
  'py': 'python', 'js': 'javascript', 'ts': 'typescript',
  'sh': 'bash', 'shell': 'bash', 'yml': 'yaml', 'md': 'markdown',
  'rs': 'rust', 'kt': 'kotlin',
};

final Map<String, TextStyle> _codeTheme = _buildUniformTheme();

Map<String, TextStyle> _buildUniformTheme() {
  final base = Map<String, TextStyle>.from(atomOneDarkTheme);
  base['root'] = const TextStyle(
    backgroundColor: Colors.transparent,
    color: CodeBlockPalette.codeTextDefault,
    fontSize: CodeBlockDims.fontSize,
    fontFamily: CodeBlockDims.fontFamily,
    height: CodeBlockDims.lineHeight / CodeBlockDims.fontSize,
  );
  base.updateAll((key, style) {
    return style.copyWith(
      fontSize: CodeBlockDims.fontSize,
      fontFamily: CodeBlockDims.fontFamily,
      height: CodeBlockDims.lineHeight / CodeBlockDims.fontSize,
      backgroundColor: Colors.transparent,
    );
  });
  return base;
}

// ═══════════════════════════════════════════════════════════
// 💻 CodeBlockWidget
// ═══════════════════════════════════════════════════════════
class CodeBlockWidget extends StatefulWidget {
  final String code;
  final String language;

  const CodeBlockWidget({super.key, required this.code, required this.language});

  @override
  State<CodeBlockWidget> createState() => _CodeBlockWidgetState();
}

class _CodeBlockWidgetState extends State<CodeBlockWidget> {
  bool _hovered = false;
  bool _copied = false;

  String get _langLabel {
    final l = widget.language.toLowerCase().trim();
    return l.isEmpty ? 'text' : l;
  }

  String get _normalizedLang {
    final l = widget.language.toLowerCase().trim();
    if (l.isEmpty) return 'plaintext';
    return _languageAliases[l] ?? l;
  }

  void _copy() async {
    await Clipboard.setData(ClipboardData(text: widget.code));
    setState(() => _copied = true);
    Future.delayed(const Duration(milliseconds: 1500), () {
      if (mounted) setState(() => _copied = false);
    });
  }

  @override
  Widget build(BuildContext context) {
final trimmedCode = widget.code.trimRight();
final lines = trimmedCode.split('\n');
final count = lines.length;

    return Directionality(
      textDirection: TextDirection.ltr,
      child: MouseRegion(
        onEnter: (_) => setState(() => _hovered = true),
        onExit: (_) => setState(() => _hovered = false),
        child: Container(
          margin: const EdgeInsets.symmetric(vertical: 12),
          decoration: BoxDecoration(
            color: CodeBlockPalette.background,
            borderRadius: BorderRadius.circular(CodeBlockDims.radius),
            border: Border.all(color: CodeBlockPalette.border),
          ),
          clipBehavior: Clip.antiAlias,
          child: Column(
            // ✅ فیکس ۱: Column فقط به اندازه محتوا
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Header
              Container(
                padding: CodeBlockDims.headerPadding,
                decoration: const BoxDecoration(
                  color: CodeBlockPalette.headerBg,
                  border: Border(bottom: BorderSide(color: CodeBlockPalette.border)),
                ),
                child: Row(
                  children: [
                    Text(
                      _langLabel,
                      style: const TextStyle(
                        color: CodeBlockPalette.muted,
                        fontSize: 12,
                        fontFamily: CodeBlockDims.fontFamily,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    const Spacer(),
                    AnimatedOpacity(
                      opacity: _hovered || _copied ? 1.0 : 0.5,
                      duration: const Duration(milliseconds: 150),
                      child: Tooltip(
                        message: _copied ? 'Copied' : 'Copy',
                        child: InkWell(
                          onTap: _copy,
                          borderRadius: BorderRadius.circular(4),
                          child: Padding(
                            padding: const EdgeInsets.all(4),
                            child: Icon(
                              _copied ? Icons.check : Icons.copy_rounded,
                              size: 14,
                              color: _copied ? CodeBlockPalette.accent : CodeBlockPalette.muted,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              // ✅ فیکس ۲: SingleChildScrollView عمودی برای اسکرول عمودی
              ConstrainedBox(
                constraints: const BoxConstraints(maxHeight: CodeBlockDims.maxHeight),
                child: SingleChildScrollView(
                  // اسکرول عمودی
                  child: SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: IntrinsicWidth(
                      child: Row(
                        // ✅ فیکس ۳: start به جای stretch
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // ستون شماره خط
                          Container(
                            padding: CodeBlockDims.lineNumberPadding,
                            color: CodeBlockPalette.lineNumberBg,
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              crossAxisAlignment: CrossAxisAlignment.end,
                              children: List.generate(count, (i) {
                                return SizedBox(
                                  height: CodeBlockDims.lineHeight,
                                  child: Text(
                                    '${i + 1}',
                                    style: const TextStyle(
                                      color: CodeBlockPalette.lineNumber,
                                      fontSize: CodeBlockDims.fontSize,
                                      fontFamily: CodeBlockDims.fontFamily,
                                      height: CodeBlockDims.lineHeight / CodeBlockDims.fontSize,
                                    ),
                                    textAlign: TextAlign.right,
                                  ),
                                );
                              }),
                            ),
                          ),

                          // محتوای کد
                        Padding(
  padding: CodeBlockDims.bodyPadding,
  child: HighlightView(
    widget.code,
    language: _normalizedLang,
    theme: _codeTheme,
    padding: EdgeInsets.zero,
    textStyle: const TextStyle(
      fontSize: CodeBlockDims.fontSize,
      fontFamily: CodeBlockDims.fontFamily,
      height: CodeBlockDims.lineHeight / CodeBlockDims.fontSize,
    ),
  ),
),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}