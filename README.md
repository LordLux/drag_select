# DragSelectWidget

A highly customizable Flutter widget that provides drag-to-select functionality for grid layouts, similar to file explorers and desktop interfaces.

## Features

- ✨ **Drag-to-select**: Create selection rectangles by dragging
- ⌨️ **Keyboard modifiers**: Support for Ctrl and Shift selection modes
- 🎨 **Fully customizable**: Control every aspect of the grid and selection appearance
- 📱 **Generic type support**: Works with any data type `<T>`
- 🖱️ **Double-tap handling**: Automatic selection clearing and custom actions
- 🎛️ **External keyboard management**: Developers control keyboard state externally
- 🔧 **Flexible grid layout**: Use any `SliverGridDelegate`
- 🎨 **Custom painters**: Customize selection rectangle appearance

## Quick Start

```dart
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'drag_select_widget.dart';

class MyWidget extends StatefulWidget {
  @override
  _MyWidgetState createState() => _MyWidgetState();
}

class _MyWidgetState extends State<MyWidget> {
  final List<String> items = ['Item 1', 'Item 2', 'Item 3'];
  final ValueNotifier<bool> isCtrlPressed = ValueNotifier<bool>(false);
  final ValueNotifier<bool> isShiftPressed = ValueNotifier<bool>(false);
  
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
    isCtrlPressed.dispose();
    isShiftPressed.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return DragSelectWidget<String>(
      items: items,
      isCtrlPressed: isCtrlPressed,
      isShiftPressed: isShiftPressed,
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
      ),
      itemBuilder: (context, item, index, isSelected) {
        return Container(
          color: isSelected ? Colors.blue : Colors.grey[200],
          child: Center(child: Text(item)),
        );
      },
      onItemDoubleTap: (item, index) {
        print('Double tapped: $item');
        // Your custom action here
      },
    );
  }
}
```

## API Reference

### Required Parameters

- `items`: `List<T>` - The list of items to display
- `itemBuilder`: `Widget Function(BuildContext, T, int, bool)` - Builder for each item
- `gridDelegate`: `SliverGridDelegate` - Controls grid layout
- `isCtrlPressed`: `ValueNotifier<bool>` - External Ctrl key state
- `isShiftPressed`: `ValueNotifier<bool>` - External Shift key state

### Optional Parameters

- `onItemTap`: `Function(T, int)?` - Single tap callback
- `onItemDoubleTap`: `Function(T, int)?` - Double tap callback (clears selection)
- `onSelectionChanged`: `Function(Set<T>)?` - Selection change callback
- `physics`: `ScrollPhysics?` - Grid scroll physics
- `padding`: `EdgeInsetsGeometry?` - Grid padding
- `selectionPainter`: `CustomPainter Function(Rect)?` - Custom selection painter
- `selectionColor`: `Color?` - Default selection fill color
- `selectionBorderColor`: `Color?` - Default selection border color
- `initialSelection`: `Set<T>` - Initial selected items

## Selection Behavior

### Single Click
- **Default**: Clears selection and selects clicked item
- **Ctrl + Click**: Toggles selection of clicked item
- **Shift + Click**: Extends selection from last selected to clicked item

### Double Click
- Always clears selection regardless of current state
- Executes the `onItemDoubleTap` callback
- Perfect for "open file" or similar actions

### Drag Selection
- **Default drag**: Creates new selection
- **Ctrl + drag**: Toggles items in selection rectangle
- **Shift + drag**: Adds items in rectangle to existing selection

## Custom Data Types

The widget works with any type `T`. Just ensure your type implements proper equality:

```dart
class FileModel {
  final String name;
  final int size;

  FileModel({required this.name, required this.size});

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is FileModel && other.name == name && other.size == size;
  }

  @override
  int get hashCode => name.hashCode ^ size.hashCode;
}

// Usage
DragSelectWidget<FileModel>(
  items: myFiles,
  itemBuilder: (context, file, index, isSelected) {
    return MyCustomFileWidget(file: file, isSelected: isSelected);
  },
  // ... other parameters
)
```

## Customization Examples

### Custom Grid Layout
```dart
// Fixed columns
gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
  crossAxisCount: 3,
  childAspectRatio: 1.5,
  crossAxisSpacing: 10,
  mainAxisSpacing: 10,
)

// Max extent
gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
  maxCrossAxisExtent: 200,
  crossAxisSpacing: 15,
  mainAxisSpacing: 15,
)
```

### Custom Selection Appearance
```dart
DragSelectWidget(
  // ... other parameters
  selectionColor: Colors.green.withOpacity(0.2),
  selectionBorderColor: Colors.green,
  // OR use a custom painter
  selectionPainter: (rect) => MyCustomSelectionPainter(rect),
)
```

### Custom Physics and Padding
```dart
DragSelectWidget(
  // ... other parameters
  physics: const BouncingScrollPhysics(),
  padding: const EdgeInsets.all(20),
)
```

## Architecture

The widget uses external `ValueNotifier<bool>` for keyboard state management, allowing developers to:
- Implement custom keyboard handling logic
- Share keyboard state across multiple widgets
- Have full control over when and how modifiers are detected

## Examples

See `lib/main.dart` for a basic string-based example and `lib/example_usage.dart` for a more complex custom data type example.

## License

This project is open source and available under the MIT License.
