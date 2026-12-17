import 'dart:io';

class FolderAnalyzer {
  /// مرحله ۱: فقط ساختار را اسکن می‌کند (سریع)
  static Future<String> scanStructure(String folderPath) async {
    final dir = Directory(folderPath);
    if (!await dir.exists()) {
      return '❌ پوشه یافت نشد: $folderPath';
    }

    final buffer = StringBuffer();
    buffer.writeln('📁 **تحلیل پوشه:** ${dir.path.split('\\').last}');
    buffer.writeln('📂 **مسیر:** ${dir.path}');
    buffer.writeln('');
    buffer.writeln('--- ساختار فایل‌ها ---');

    await _scanDir(dir, dir.path, buffer, 0);

    buffer.writeln('');
    buffer.writeln('---');
    buffer.writeln('📌 **مرحله بعد:** بگو کدام فایل‌ها را بخوانم و تحلیل کنم.');
    buffer.writeln('مثال: "فایل‌های تمرین ۱ و ۲ را بخوان" یا "همه فایل‌های .py را تحلیل کن"');

    return buffer.toString();
  }

  /// مرحله ۲: فایل‌های انتخابی را می‌خواند
  static Future<String> readFiles(String folderPath, List<String> fileNames) async {
    final dir = Directory(folderPath);
    if (!await dir.exists()) {
      return '❌ پوشه یافت نشد: $folderPath';
    }

    final buffer = StringBuffer();
    buffer.writeln('📄 **محتوای فایل‌های انتخابی:**');
    buffer.writeln('');

    // پیدا کردن فایل‌ها در کل پوشه (شامل زیرپوشه‌ها)
    final allFiles = await _getAllFiles(dir);
    int found = 0;

    for (final fileName in fileNames) {
      final matched = allFiles.where((f) {
        final name = f.path.split(Platform.pathSeparator).last;
        return name.toLowerCase().contains(fileName.toLowerCase()) ||
               f.path.toLowerCase().contains(fileName.toLowerCase());
      }).toList();

      if (matched.isEmpty) {
        buffer.writeln('⚠️ فایل "$fileName" یافت نشد.');
      } else {
        for (final file in matched) {
          found++;
          buffer.writeln('### 📄 ${file.path.split(Platform.pathSeparator).last}');
          buffer.writeln('**مسیر:** ${file.path}');
          buffer.writeln('');
          buffer.writeln('```');
          try {
            final content = await file.readAsString(encoding: SystemEncoding());
            buffer.writeln(content);
          } catch (e) {
            buffer.writeln('⚠️ خطا در خواندن: $e');
          }
          buffer.writeln('```');
          buffer.writeln('');
        }
      }
    }

    if (found == 0) {
      buffer.writeln('❌ هیچ فایلی یافت نشد. نام فایل‌ها را دقیق‌تر بگو.');
    }

    return buffer.toString();
  }

  /// مرحله ۳: همه فایل‌های .py را می‌خواند
  static Future<String> readAllCodeFiles(String folderPath, {String extension = '.py'}) async {
    final dir = Directory(folderPath);
    if (!await dir.exists()) {
      return '❌ پوشه یافت نشد: $folderPath';
    }

    final buffer = StringBuffer();
    final allFiles = await _getAllFiles(dir);
    final codeFiles = allFiles.where((f) => f.path.endsWith(extension)).toList();

    if (codeFiles.isEmpty) {
      return '⚠️ هیچ فایل $extension در پوشه یافت نشد.';
    }

    buffer.writeln('📄 **تحلیل ${codeFiles.length} فایل $extension:**');
    buffer.writeln('');

    for (final file in codeFiles) {
      buffer.writeln('### 📄 ${file.path.split(Platform.pathSeparator).last}');
      buffer.writeln('**مسیر:** ${file.path}');
      buffer.writeln('');
      buffer.writeln('```$extension');
      try {
        final content = await file.readAsString(encoding: SystemEncoding());
        buffer.writeln(content);
      } catch (e) {
        buffer.writeln('⚠️ خطا در خواندن: $e');
      }
      buffer.writeln('```');
      buffer.writeln('');
    }

    return buffer.toString();
  }

  // ── کمکی: اسکن ساختار ──
  static Future<void> _scanDir(Directory dir, String basePath, StringBuffer buffer, int depth) async {
    final entities = await dir.list().toList();
    entities.sort((a, b) => a.path.compareTo(b.path));

    for (final entity in entities) {
      final relativePath = entity.path.replaceFirst(basePath, '').trimLeft();
      final separator = Platform.pathSeparator;
      final parts = relativePath.split(separator).where((p) => p.isNotEmpty).toList();
      final indent = '  ' * depth;

      if (entity is Directory) {
        // نادیده گرفتن پوشه‌های سیستمی
        if (parts.last.startsWith('.') || parts.last == '__pycache__' || parts.last == 'node_modules') {
          continue;
        }
        buffer.writeln('$indent📁 ${parts.last}/');
        await _scanDir(entity, basePath, buffer, depth + 1);
      } else if (entity is File) {
        final ext = entity.path.split('.').last;
        final icon = _getFileIcon(ext);
        buffer.writeln('$indent$icon ${parts.last}');
      }
    }
  }

  // ── کمکی: گرفتن همه فایل‌ها ──
  static Future<List<File>> _getAllFiles(Directory dir) async {
    final files = <File>[];
    await for (final entity in dir.list(recursive: true)) {
      if (entity is File) {
        // نادیده گرفتن فایل‌های سیستمی
        if (!entity.path.contains(Platform.pathSeparator + '.') &&
            !entity.path.contains('__pycache__') &&
            !entity.path.contains('node_modules')) {
          files.add(entity);
        }
      }
    }
    return files;
  }

  // ── کمکی: آیکون بر اساس پسوند ──
  static String _getFileIcon(String ext) {
    switch (ext) {
      case 'py': return '🐍';
      case 'js': return '📜';
      case 'ts': return '📘';
      case 'dart': return '🎯';
      case 'java': return '☕';
      case 'cpp':
      case 'c': return '⚙️';
      case 'rs': return '🦀';
      case 'go': return '🔵';
      case 'html': return '🌐';
      case 'css': return '🎨';
      case 'json': return '📋';
      case 'yaml':
      case 'yml': return '⚙️';
      case 'md': return '📝';
      case 'txt': return '📄';
      case 'zip':
      case 'rar': return '📦';
      default: return '📄';
    }
  }
}