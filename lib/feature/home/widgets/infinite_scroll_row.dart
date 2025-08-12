import 'dart:async';
import 'package:flutter/material.dart';

class InfiniteScrollRow extends StatefulWidget {
  final List<Widget> children;
  final bool scrollLeft;
  final double speed;
  final VoidCallback onHover;
  final VoidCallback onExit;

  const InfiniteScrollRow({
    Key? key,
    required this.children,
    this.scrollLeft = false,
    this.speed = 1.0,
    required this.onHover,
    required this.onExit,
  }) : super(key: key);

  @override
  State<InfiniteScrollRow> createState() => _InfiniteScrollRowState();
}

class _InfiniteScrollRowState extends State<InfiniteScrollRow> {
  late ScrollController _scrollController;
  Timer? _timer;
  bool _isHovered = false;
  double _contentWidth = 0;
  final GlobalKey _rowKey = GlobalKey();

  @override
  void initState() {
    super.initState();
    _scrollController = ScrollController();
    
    // Start the animation with a short delay to ensure rendering is complete
    Future.delayed(const Duration(milliseconds: 100), () {
      _startScrolling();
      
      // Calculate content width after first frame
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _calculateContentWidth();
      });
    });
  }
  
  void _calculateContentWidth() {
    if (_rowKey.currentContext != null) {
      final RenderBox box = _rowKey.currentContext!.findRenderObject() as RenderBox;
      if (box.hasSize) {
        // Get the width of one set of items
        _contentWidth = box.size.width / 3; // We have 3 copies of each item
        
        // Start from middle section to avoid initial jump
        if (_scrollController.hasClients) {
          _scrollController.jumpTo(_contentWidth);
        }
      }
    }
  }

  void _startScrolling() {
    // Cancel any existing timer
    _timer?.cancel();
    
    // Create a new timer that scrolls the content
    _timer = Timer.periodic(const Duration(milliseconds: 20), (timer) {
      if (_isHovered || !_scrollController.hasClients) return;
      
      final currentOffset = _scrollController.offset;
      final maxOffset = _scrollController.position.maxScrollExtent;
      
      // Calculate the next position
      double nextOffset;
      if (widget.scrollLeft) {
        nextOffset = currentOffset - widget.speed;
        
        // If we've scrolled past the first set of items, jump to the equivalent position in the second set
        if (nextOffset < 0 && _contentWidth > 0) {
          nextOffset = _contentWidth;
          _scrollController.jumpTo(nextOffset);
        } else {
          _scrollController.jumpTo(nextOffset);
        }
      } else {
        nextOffset = currentOffset + widget.speed;
        
        // If we've scrolled past the second set of items, jump to the equivalent position in the first set
        if (nextOffset > maxOffset && _contentWidth > 0) {
          nextOffset = _contentWidth;
          _scrollController.jumpTo(nextOffset);
        } else {
          _scrollController.jumpTo(nextOffset);
        }
      }
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Create three identical sets of items for seamless scrolling
    final allChildren = [...widget.children, ...widget.children, ...widget.children];
    
    return MouseRegion(
      onEnter: (_) {
        setState(() {
          _isHovered = true;
          widget.onHover();
        });
      },
      onExit: (_) {
        setState(() {
          _isHovered = false;
          widget.onExit();
        });
      },
      child: ListView.builder(
        key: _rowKey,
        controller: _scrollController,
        scrollDirection: Axis.horizontal,
        physics: const NeverScrollableScrollPhysics(),
        itemCount: allChildren.length,
        itemBuilder: (context, index) {
          return allChildren[index];
        },
      ),
    );
  }
} 