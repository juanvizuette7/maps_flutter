import 'package:flutter/material.dart';

class MyLocationButton extends StatelessWidget {
  const MyLocationButton({super.key, required this.onPressed, this.loading = false});

  final VoidCallback onPressed;
  final bool loading;

  @override
  Widget build(BuildContext context) {
    return FloatingActionButton.extended(
      onPressed: loading ? null : onPressed,
      icon: loading
          ? const SizedBox(height: 18, width: 18, child: CircularProgressIndicator(strokeWidth: 2))
          : const Icon(Icons.my_location),
      label: const Text('Mi ubicación'),
    );
  }
}

