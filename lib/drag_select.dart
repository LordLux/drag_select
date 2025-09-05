import 'package:flutter/material.dart';

/// A highly customizable drag-to-select grid widget that allows users to select items
/// by dragging and provides support for keyboard modifiers.
class DragSelectWidget<T> extends StatefulWidget {
  /// The list of items to display in the grid
  final List<T> items;

  /// Builder function to create widgets for each item
  final Widget Function(BuildContext context, T item, int index, bool isSelected) itemBuilder;

  /// Grid delegate to control the grid layout
  final SliverGridDelegate gridDelegate;

  /// Callback for when an item is single-tapped
  final void Function(T item, int index)? onItemTap;

  /// Callback for when an item is double-tapped
  final void Function(T item, int index)? onItemDoubleTap;

  /// Callback for when the selection changes
  final void Function(Set<T> selectedItems)? onSelectionChanged;

  /// ValueNotifier for Ctrl key press state (externally managed)
  final ValueNotifier<bool> isCtrlPressed;

  /// ValueNotifier for Shift key press state (externally managed)
  final ValueNotifier<bool> isShiftPressed;

  /// Physics for the grid view scrolling
  final ScrollPhysics? physics;

  /// Padding around the grid
  final EdgeInsetsGeometry? padding;

  /// Custom painter for the selection rectangle
  final CustomPainter Function(Rect selectionRect)? selectionPainter;

  /// Color for the default selection rectangle (if no custom painter provided)
  final Color? selectionColor;

  /// Border color for the default selection rectangle
  final Color? selectionBorderColor;

  /// Initial selected items
  final Set<T> initialSelection;

  const DragSelectWidget({
    super.key,
    required this.items,
    required this.itemBuilder,
    required this.gridDelegate,
    required this.isCtrlPressed,
    required this.isShiftPressed,
    this.onItemTap,
    this.onItemDoubleTap,
    this.onSelectionChanged,
    this.physics,
    this.padding,
    this.selectionPainter,
    this.selectionColor,
    this.selectionBorderColor,
    this.initialSelection = const {},
  });

  @override
  State<DragSelectWidget<T>> createState() => _DragSelectWidgetState<T>();
}

class _DragSelectWidgetState<T> extends State<DragSelectWidget<T>> {
  Set<T> selectedItems = {};
  int? _lastSelectedIndex;

  Rect? selectionRect;
  Offset? dragStart;

  Set<T> _initialSelectionOnDragStart = {};

  late List<GlobalKey> itemKeys;

  @override
  void initState() {
    super.initState();
    selectedItems = Set.from(widget.initialSelection);
    itemKeys = List.generate(widget.items.length, (_) => GlobalKey());

    // Listen to external keyboard state changes
    widget.isCtrlPressed.addListener(_onKeyStateChanged);
    widget.isShiftPressed.addListener(_onKeyStateChanged);
  }

  @override
  void didUpdateWidget(DragSelectWidget<T> oldWidget) {
    super.didUpdateWidget(oldWidget);

    // Update keys if items length changed
    if (widget.items.length != oldWidget.items.length) {
      itemKeys = List.generate(widget.items.length, (_) => GlobalKey());
    }

    // Update listeners if notifiers changed
    if (oldWidget.isCtrlPressed != widget.isCtrlPressed) {
      oldWidget.isCtrlPressed.removeListener(_onKeyStateChanged);
      widget.isCtrlPressed.addListener(_onKeyStateChanged);
    }

    if (oldWidget.isShiftPressed != widget.isShiftPressed) {
      oldWidget.isShiftPressed.removeListener(_onKeyStateChanged);
      widget.isShiftPressed.addListener(_onKeyStateChanged);
    }
  }

  @override
  void dispose() {
    widget.isCtrlPressed.removeListener(_onKeyStateChanged);
    widget.isShiftPressed.removeListener(_onKeyStateChanged);
    super.dispose();
  }

  void _onKeyStateChanged() {
    // Force rebuild when key states change
    if (mounted) {
      setState(() {});
    }
  }

  void _updateSelection() {
    if (selectionRect == null) return;

    final itemsInRect = <T>{};
    final renderBox = context.findRenderObject() as RenderBox?;
    if (renderBox == null) return;

    final globalSelectionRect = Rect.fromPoints(
      renderBox.localToGlobal(selectionRect!.topLeft),
      renderBox.localToGlobal(selectionRect!.bottomRight),
    );

    for (int i = 0; i < itemKeys.length; i++) {
      final key = itemKeys[i];
      final itemRenderBox = key.currentContext?.findRenderObject() as RenderBox?;
      if (itemRenderBox != null) {
        final position = itemRenderBox.localToGlobal(Offset.zero);
        final size = itemRenderBox.size;
        final itemRect = Rect.fromLTWH(position.dx, position.dy, size.width, size.height);

        if (globalSelectionRect.overlaps(itemRect)) {
          itemsInRect.add(widget.items[i]);
        }
      }
    }

    setState(() {
      if (widget.isShiftPressed.value) {
        // SHIFT BEHAVIOR: Additive selection.
        selectedItems = _initialSelectionOnDragStart.union(itemsInRect);
      } else if (widget.isCtrlPressed.value) {
        // CTRL BEHAVIOR: Toggling (XOR) selection.
        selectedItems = _initialSelectionOnDragStart.symmetricDifference(itemsInRect);
      } else {
        // DEFAULT BEHAVIOR: New selection.
        selectedItems = itemsInRect;
      }
    });

    widget.onSelectionChanged?.call(Set.from(selectedItems));
  }

  void _handleItemTap(int index) {
    final item = widget.items[index];

    widget.onItemTap?.call(item, index);

    setState(() {
      if (widget.isShiftPressed.value) {
        if (_lastSelectedIndex != null) {
          final start = _lastSelectedIndex! < index ? _lastSelectedIndex! : index;
          final end = _lastSelectedIndex! > index ? _lastSelectedIndex! : index;
          if (!widget.isCtrlPressed.value) {
            selectedItems.clear();
          }
          for (int i = start; i <= end; i++) {
            selectedItems.add(widget.items[i]);
          }
        } else {
          selectedItems.add(item);
        }
      } else if (widget.isCtrlPressed.value) {
        if (selectedItems.contains(item)) {
          selectedItems.remove(item);
        } else {
          selectedItems.add(item);
        }
        _lastSelectedIndex = index;
      } else {
        selectedItems.clear();
        selectedItems.add(item);
        _lastSelectedIndex = index;
      }
    });

    widget.onSelectionChanged?.call(Set.from(selectedItems));
  }

  void _handleItemDoubleTap(int index) {
    final item = widget.items[index];

    // First, clear all selections
    setState(() {
      selectedItems.clear();
      _lastSelectedIndex = null;
    });

    // Call selection changed callback for clearing
    widget.onSelectionChanged?.call(Set.from(selectedItems));

    // Then immediately select the double-clicked item for visual feedback
    // This happens regardless of keyboard modifiers
    setState(() {
      selectedItems.add(item);
      _lastSelectedIndex = index;
    });

    // Call selection changed callback for immediate visual feedback
    widget.onSelectionChanged?.call(Set.from(selectedItems));
  }

  void _clearSelection() {
    setState(() {
      selectedItems.clear();
      _lastSelectedIndex = null;
    });
    widget.onSelectionChanged?.call(Set.from(selectedItems));
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: _clearSelection,
      onPanStart: (details) {
        _initialSelectionOnDragStart = Set.from(selectedItems);
        _lastSelectedIndex = null;

        // If no modifier is pressed, clear the selection for a "new" selection feel.
        if (!widget.isCtrlPressed.value && !widget.isShiftPressed.value) {
          selectedItems.clear();
        }

        setState(() {
          dragStart = details.localPosition;
          selectionRect = Rect.fromPoints(dragStart!, dragStart!);
        });
      },
      onPanUpdate: (details) {
        setState(() {
          selectionRect = Rect.fromPoints(dragStart!, details.localPosition);
        });
        _updateSelection();
      },
      onPanEnd: (details) {
        _updateSelection();
        setState(() {
          selectionRect = null;
          dragStart = null;
          _initialSelectionOnDragStart.clear();
        });
      },
      child: Stack(
        children: [
          GridView.builder(
            gridDelegate: widget.gridDelegate,
            physics: widget.physics,
            padding: widget.padding,
            itemCount: widget.items.length,
            itemBuilder: (context, index) {
              final item = widget.items[index];
              final isSelected = selectedItems.contains(item);

              return GestureDetector(
                key: itemKeys[index],
                onTap: () => _handleItemTap(index),
                onDoubleTap: () => _handleItemDoubleTap(index),
                child: widget.itemBuilder(context, item, index, isSelected),
              );
            },
          ),
          if (selectionRect != null)
            Positioned.fill(
              child: CustomPaint(
                painter: widget.selectionPainter?.call(selectionRect!) ??
                    DefaultSelectionPainter(
                      selectionRect!,
                      color: widget.selectionColor ?? Colors.blue.withOpacity(0.3),
                      borderColor: widget.selectionBorderColor ?? Colors.blue,
                    ),
              ),
            ),
        ],
      ),
    );
  }
}

/// Extension to add symmetric difference functionality to Set
extension SetExtension<T> on Set<T> {
  /// Returns a new set that is the symmetric difference (XOR) of this set and [other].
  Set<T> symmetricDifference(Set<T> other) {
    final result = Set<T>.from(this);
    for (var item in other) {
      if (result.contains(item)) {
        result.remove(item);
      } else {
        result.add(item);
      }
    }
    return result;
  }
}

/// Default painter for the selection rectangle
class DefaultSelectionPainter extends CustomPainter {
  final Rect selectionRect;
  final Color color;
  final Color borderColor;

  DefaultSelectionPainter(
    this.selectionRect, {
    required this.color,
    required this.borderColor,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.fill;
    canvas.drawRect(selectionRect, paint);

    final borderPaint = Paint()
      ..color = borderColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1;
    canvas.drawRect(selectionRect, borderPaint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}
