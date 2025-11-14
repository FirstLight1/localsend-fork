import 'package:file_selector/file_selector.dart' as file_selector;

/// Opens a file picker dialog and returns the selected file path.
/// Returns null if no file was selected.
Future<String?> pickFilePath({
  String? initialDirectory,
  List<String>? allowedExtensions,
}) async {
  final typeGroup = allowedExtensions != null && allowedExtensions.isNotEmpty
      ? file_selector.XTypeGroup(
          label: 'Scripts',
          extensions: allowedExtensions,
        )
      : null;

  final file = await file_selector.openFile(
    acceptedTypeGroups: typeGroup != null ? [typeGroup] : [],
    initialDirectory: initialDirectory,
  );

  return file?.path;
}
