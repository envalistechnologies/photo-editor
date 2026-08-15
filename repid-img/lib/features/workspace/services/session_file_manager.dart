import 'dart:io';

class SessionFileManager {
  static final SessionFileManager instance = SessionFileManager._internal();
  SessionFileManager._internal();

  final Set<String> _trackedTempFiles = {};

  /// Registers a temporary file created during an editing operation.
  void trackFile(String path) {
    if (path.isNotEmpty) {
      _trackedTempFiles.add(path);
    }
  }

  /// Safely deletes a specific temporary file if tracked.
  Future<void> deleteFile(String path) async {
    if (path.isEmpty) return;
    _trackedTempFiles.remove(path);
    try {
      final file = File(path);
      if (await file.exists()) {
        await file.delete();
      }
    } catch (_) {
      // Ignore deletion errors for temp files
    }
  }

  /// Cleans all tracked temporary files for the current session.
  Future<void> cleanAllSessionFiles() async {
    final paths = List<String>.from(_trackedTempFiles);
    _trackedTempFiles.clear();

    for (final path in paths) {
      try {
        final file = File(path);
        if (await file.exists()) {
          await file.delete();
        }
      } catch (_) {
        // Ignore deletion errors
      }
    }
  }
}
