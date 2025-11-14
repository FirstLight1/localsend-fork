import 'dart:io';

import 'package:logging/logging.dart';

final _logger = Logger('ScriptExecutor');

/// Executes a shell script with the provided file paths as arguments.
/// 
/// The script will receive the file paths as command-line arguments.
/// On success, returns true. On failure, logs the error and returns false.
Future<bool> executeReceiveCompleteScript({
  required String scriptPath,
  required List<String> filePaths,
}) async {
  try {
    if (scriptPath.isEmpty) {
      _logger.warning('Script path is empty');
      return false;
    }

    final scriptFile = File(scriptPath);
    if (!await scriptFile.exists()) {
      _logger.warning('Script file does not exist: $scriptPath');
      return false;
    }

    // Determine the shell and script execution method based on the platform
    String executable;
    List<String> arguments;

    if (Platform.isWindows) {
      // On Windows, try to execute with cmd.exe or PowerShell based on extension
      if (scriptPath.endsWith('.ps1')) {
        executable = 'powershell.exe';
        arguments = ['-ExecutionPolicy', 'Bypass', '-File', scriptPath, ...filePaths];
      } else if (scriptPath.endsWith('.bat') || scriptPath.endsWith('.cmd')) {
        executable = 'cmd.exe';
        arguments = ['/c', scriptPath, ...filePaths];
      } else {
        // Try to execute directly
        executable = scriptPath;
        arguments = filePaths;
      }
    } else {
      // On Unix-like systems (Linux, macOS), use bash or sh
      // Check if script is executable
      final stat = await scriptFile.stat();
      final isExecutable = (stat.mode & 0x49) != 0; // Check if any execute bit is set

      if (isExecutable) {
        executable = scriptPath;
        arguments = filePaths;
      } else {
        // Not executable, try to run with bash
        executable = '/bin/bash';
        arguments = [scriptPath, ...filePaths];
      }
    }

    _logger.info('Executing script: $executable with ${arguments.length} arguments');

    final process = await Process.start(
      executable,
      arguments,
      runInShell: false,
    );

    // Capture output for logging
    final stdoutFuture = process.stdout.toList();
    final stderrFuture = process.stderr.toList();

    final exitCode = await process.exitCode;

    if (exitCode == 0) {
      _logger.info('Script executed successfully');
      final stdout = await stdoutFuture;
      if (stdout.isNotEmpty) {
        _logger.info('Script output: ${String.fromCharCodes(stdout.expand((x) => x))}');
      }
      return true;
    } else {
      final stderr = await stderrFuture;
      final stderrString = String.fromCharCodes(stderr.expand((x) => x));
      _logger.warning('Script execution failed with exit code $exitCode: $stderrString');
      return false;
    }
  } catch (e, stackTrace) {
    _logger.severe('Error executing script: $scriptPath', e, stackTrace);
    return false;
  }
}
