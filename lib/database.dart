import 'dart:io';
import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:file_picker/file_picker.dart';
import 'package:path_provider/path_provider.dart';

/// for Handling file-based storage of chemistry reactions.
/// saves files as .chem 
class ChemStorage {
  String? workspacePath;
  VoidCallback? onRecentChanged;
  final List<String> _recentPaths = [];

  List<String> get recentPaths => List.unmodifiable(_recentPaths);

  Future<bool> selectWorkspace() async {
    final path = await FilePicker.platform.getDirectoryPath();
    if (path != null) {
      workspacePath = path;
      await _loadRecentList();
      await _scanExistingFiles();
      return true;
    }
    return false;
  }

  Future<void> saveReaction(Map<String, dynamic> reactionData) async {
    if (workspacePath == null) {
      throw Exception('No workspace selected');
    }

    final timestamp = DateTime.now().millisecondsSinceEpoch;
    final fileName = 'reaction_$timestamp.chem';
    final filePath = '$workspacePath/$fileName';

    final file = File(filePath);
    await file.writeAsString(jsonEncode(reactionData));

    await _addToRecent(filePath);
  }

  Future<void> _addToRecent(String path) async {
    _recentPaths.remove(path);
    _recentPaths.insert(0, path);
    if (_recentPaths.length > 5) {
      _recentPaths.removeLast();
    }
    await _saveRecentList();
    onRecentChanged?.call();
  }

  Future<void> _saveRecentList() async {
    if (workspacePath == null) return;
    final file = File('$workspacePath/.recent');
    await file.writeAsString(jsonEncode(_recentPaths));
  }

  Future<void> _loadRecentList() async {
    if (workspacePath == null) return;
    final file = File('$workspacePath/.recent');
    if (await file.exists()) {
      try {
        final contents = await file.readAsString();
        final List<dynamic> list = jsonDecode(contents);
        _recentPaths.clear();
        for (final path in list) {
          if (await File(path).exists()) {
            _recentPaths.add(path as String);
          }
        }
        if (_recentPaths.length > 5) {
          _recentPaths.removeRange(5, _recentPaths.length);
        }
      } catch (e) {
        print('Error loading recent list: $e');
      }
    }
    onRecentChanged?.call();
  }

  Future<void> _scanExistingFiles() async {
    if (workspacePath == null) return;
    final dir = Directory(workspacePath!);
    if (!await dir.exists()) return;

    final files = await dir.list().where((entity) {
      return entity is File && entity.path.endsWith('.chem');
    }).map((entity) => entity as File).toList();

    files.sort((a, b) {
      final aStat = a.statSync();
      final bStat = b.statSync();
      return bStat.modified.compareTo(aStat.modified);
    });

    _recentPaths.clear();
    for (var i = 0; i < files.length && i < 5; i++) {
      _recentPaths.add(files[i].path);
    }

    await _saveRecentList();
    onRecentChanged?.call();
  }

  Future<Map<String, dynamic>?> openChemFile() async {
    final path = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['chem'],
    );
    if (path == null) return null;
    final filePath = path.files.single.path!;
    return loadReaction(filePath);
  }

  Future<Map<String, dynamic>?> loadReaction(String filePath) async {
    try {
      final file = File(filePath);
      if (!await file.exists()) return null;
      final content = await file.readAsString();
      final data = jsonDecode(content);

      await _addToRecent(filePath);

      return data;
    } catch (e) {
      print('Error loading reaction: $e');
      return null;
    }
  }

  Future<List<Map<String, dynamic>>> getRecentReactionsInfo() async {
    final List<Map<String, dynamic>> result = [];
    for (final path in _recentPaths) {
      try {
        final file = File(path);
        if (!await file.exists()) continue;
        final content = await file.readAsString();
        final data = jsonDecode(content);

        result.add({
          'path': path,
          'fileName': path.split(Platform.pathSeparator).last,
          'equation': data['equation'] ?? '',
          'inputFormulas': data['input_formulas'] ?? [],
          'timestamp': data['timestamp'],
        });
      } catch (e) {
        print('Error reading recent file $path: $e');
      }
    }
    return result;
  }
}