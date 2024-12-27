import 'package:flutter/material.dart';

/// A reusable widget that applies symmetric horizontal padding of 16.0
class SymmetricPadding extends StatelessWidget {
  final Widget child;
  final double horizontal;
  final double vertical;

  const SymmetricPadding({
    super.key,
    required this.child,
    this.horizontal = 16.0,
    this.vertical = 0.0,
  });

  /// Creates a padding with only horizontal padding of 16.0
  const SymmetricPadding.horizontal({
    super.key,
    required this.child,
  })  : horizontal = 16.0,
        vertical = 0.0;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(
        horizontal: horizontal,
        vertical: vertical,
      ),
      child: child,
    );
  }
} 