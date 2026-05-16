import 'package:flutter/material.dart';

class BrandLogo extends StatelessWidget {
  const BrandLogo({super.key, this.size = 72});
  final double size;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        gradient: LinearGradient(colors: [scheme.primary, scheme.secondary, scheme.tertiary]),
        borderRadius: BorderRadius.circular(size * .28),
        boxShadow: [BoxShadow(color: scheme.primary.withValues(alpha: .28), blurRadius: 28, offset: const Offset(0, 14))],
      ),
      child: Icon(Icons.directions_bike_rounded, color: scheme.onPrimary, size: size * .52),
    );
  }
}
