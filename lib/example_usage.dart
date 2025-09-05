import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'drag_select.dart';

/// Example demonstrating how to use DragSelectWidget with different data types
class ExampleUsage extends StatefulWidget {
  const ExampleUsage({super.key});

  @override
  State<ExampleUsage> createState() => _ExampleUsageState();
}

class _ExampleUsageState extends State<ExampleUsage> {
  // Example with custom File model
  final List<FileModel> files = [
    FileModel(name: 'Document.txt', type: FileType.document, size: 1024),
    FileModel(name: 'Image.png', type: FileType.image, size: 2048),
    FileModel(name: 'Video.mp4', type: FileType.video, size: 10240),
    FileModel(name: 'Code.dart', type: FileType.code, size: 512),
  ];

  final ValueNotifier<bool> isCtrlPressed = ValueNotifier<bool>(false);
  final ValueNotifier<bool> isShiftPressed = ValueNotifier<bool>(false);
  final FocusNode _focusNode = FocusNode();

  bool _handleKeyEvents(KeyEvent event) {
    isCtrlPressed.value = HardwareKeyboard.instance.isControlPressed;
    isShiftPressed.value = HardwareKeyboard.instance.isShiftPressed;
    return false;
  }

  @override
  void initState() {
    super.initState();
    HardwareKeyboard.instance.addHandler(_handleKeyEvents);
  }

  @override
  void dispose() {
    HardwareKeyboard.instance.removeHandler(_handleKeyEvents);
    _focusNode.dispose();
    isCtrlPressed.dispose();
    isShiftPressed.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Custom File Model Example')),
      body: Focus(
        focusNode: _focusNode,
        child: DragSelectWidget<FileModel>(
          items: files,
          isCtrlPressed: isCtrlPressed,
          isShiftPressed: isShiftPressed,
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 3,
            crossAxisSpacing: 10,
            mainAxisSpacing: 10,
          ),
          padding: const EdgeInsets.all(16),
          itemBuilder: (context, file, index, isSelected) {
            return CustomFileItem(file: file, isSelected: isSelected);
          },
          onItemTap: (file, index) {
            print('Tapped: ${file.name}');
          },
          onItemDoubleTap: (file, index) {
            print('Opening file: ${file.name}');
            _openFile(file);
          },
          onSelectionChanged: (selectedFiles) {
            final names = selectedFiles.map((f) => f.name).join(', ');
            print('Selected: $names');
          },
          // Custom selection colors
          selectionColor: Colors.green.withOpacity(0.2),
          selectionBorderColor: Colors.green,
        ),
      ),
    );
  }

  void _openFile(FileModel file) {
    // Clear selection and perform file action
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Opening ${file.name}'),
        content: Text('File type: ${file.type.name}\nSize: ${file.size} bytes'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }
}

// Example custom data model
class FileModel {
  final String name;
  final FileType type;
  final int size;

  FileModel({
    required this.name,
    required this.type,
    required this.size,
  });

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is FileModel &&
        other.name == name &&
        other.type == type &&
        other.size == size;
  }

  @override
  int get hashCode => name.hashCode ^ type.hashCode ^ size.hashCode;
}

enum FileType { document, image, video, code }

class CustomFileItem extends StatelessWidget {
  final FileModel file;
  final bool isSelected;

  const CustomFileItem({
    super.key,
    required this.file,
    required this.isSelected,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: isSelected ? Colors.green.withOpacity(0.3) : Colors.grey[100],
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: isSelected ? Colors.green : Colors.grey[300]!,
          width: 2,
        ),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            _getIconForFileType(file.type),
            size: 48,
            color: isSelected ? Colors.green[700] : Colors.grey[600],
          ),
          const SizedBox(height: 8),
          Text(
            file.name,
            style: TextStyle(
              fontWeight: FontWeight.bold,
              color: isSelected ? Colors.green[700] : Colors.black87,
            ),
            textAlign: TextAlign.center,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          Text(
            '${file.size} bytes',
            style: TextStyle(
              fontSize: 12,
              color: isSelected ? Colors.green[600] : Colors.grey[600],
            ),
          ),
        ],
      ),
    );
  }

  IconData _getIconForFileType(FileType type) {
    switch (type) {
      case FileType.document:
        return Icons.description;
      case FileType.image:
        return Icons.image;
      case FileType.video:
        return Icons.video_file;
      case FileType.code:
        return Icons.code;
    }
  }
}
