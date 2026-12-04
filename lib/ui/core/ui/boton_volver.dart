import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class BotonVolver extends StatelessWidget {
  const BotonVolver({super.key, this.onPressed});

  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    return IconButton(
      onPressed: onPressed ?? () => context.pop(),
      tooltip: 'Volver',
      icon: const Icon(Icons.arrow_back),
    );
  }
}
