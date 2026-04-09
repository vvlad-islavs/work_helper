import 'package:flutter/material.dart';

final class AdaptivePadding extends StatelessWidget {
  const AdaptivePadding({super.key, required this.child});

  final Widget child;

  static EdgeInsets of(BuildContext context) {
    final w = MediaQuery.sizeOf(context).width;
    final h = MediaQuery.sizeOf(context).height;
    final base = w >= 900 ? 24.0 : (w >= 600 ? 20.0 : 16.0);
    final v = h >= 900 ? 20.0 : 16.0;
    return EdgeInsets.symmetric(horizontal: base, vertical: v);
  }

  @override
  Widget build(BuildContext context) {
    return Padding(padding: of(context), child: child);
  }
}

