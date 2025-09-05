import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'drag_select.dart';

void main() {
  runApp(
    MaterialApp(
      home: const FileExplorer(),
      debugShowCheckedModeBanner: false,
      theme: ThemeData.dark(useMaterial3: true).copyWith(
        colorScheme: ColorScheme.dark(primary: Colors.deepPurple),
      ),
    ),
  );
}

class FileExplorer extends StatefulWidget {
  const FileExplorer({super.key});

  @override
  FileExplorerState createState() => FileExplorerState();
}

class FileExplorerState extends State<FileExplorer> {
  // Sample data - you can replace this with any type T
  List<String> files = List.generate(20, (index) => 'File $index');
  
  // External keyboard state management
  final ValueNotifier<bool> isCtrlPressed = ValueNotifier<bool>(false);
  final ValueNotifier<bool> isShiftPressed = ValueNotifier<bool>(false);
  
  final FocusNode _focusNode = FocusNode();

  bool _handleKeyEvents(KeyEvent event) {
    isCtrlPressed.value = HardwareKeyboard.instance.isControlPressed;
    isShiftPressed.value = HardwareKeyboard.instance.isShiftPressed;
    return false; // Let other handlers process the event
  }

  @override
  void initState() {
    super.initState();
    // Listen to keyboard events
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
    _focusNode.requestFocus();
    return Scaffold(
      appBar: AppBar(
        title: const Text('Drag Select Widget Demo'),
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
      ),
      body: Focus(
        focusNode: _focusNode,
        child: DragSelectWidget<String>(
          items: files,
          isCtrlPressed: isCtrlPressed,
          isShiftPressed: isShiftPressed,
          // Customize the grid layout
          gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
            maxCrossAxisExtent: 150,
            crossAxisSpacing: 10,
            mainAxisSpacing: 10,
          ),
          // Add padding around the grid
          padding: const EdgeInsets.all(16),
          // Custom physics (optional)
          physics: const BouncingScrollPhysics(),
          // Custom item builder
          itemBuilder: (context, fileName, index, isSelected) {
            return FileItem(
              fileName: fileName,
              isSelected: isSelected,
            );
          },
          // Handle single tap
          onItemTap: (fileName, index) {
            print('Single tapped: $fileName at index $index');
          },
          // Handle double tap - clears selection and performs action
          onItemDoubleTap: (fileName, index) {
            print('Double tapped: $fileName at index $index - Opening file...');
            // Here you would typically open the file or perform the desired action
          },
          // Handle selection changes
          onSelectionChanged: (selectedItems) {
            print('Selection changed: ${selectedItems.length} items selected');
            if (selectedItems.isNotEmpty) {
              print('Selected items: ${selectedItems.join(', ')}');
            }
          },
          // Customize selection appearance (optional)
          selectionColor: Colors.deepPurple.withOpacity(0.3),
          selectionBorderColor: Colors.deepPurple,
          // You can also provide a custom selection painter:
          // selectionPainter: (rect) => CustomSelectionPainter(rect),
        ),
      ),
    );
  }
}

class FileItem extends StatelessWidget {
  final String fileName;
  final bool isSelected;

  const FileItem({
    super.key,
    required this.fileName,
    required this.isSelected,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: isSelected ? Colors.blue.withOpacity(0.5) : Colors.transparent,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: isSelected ? Colors.blue : Colors.grey.withOpacity(0.5),
          width: 1,
        ),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.insert_drive_file,
            size: 48,
            color: isSelected ? Colors.white : Colors.grey[700],
          ),
          const SizedBox(height: 8),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4.0),
            child: Text(
              fileName,
              textAlign: TextAlign.center,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: isSelected ? Colors.white : Colors.black,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
