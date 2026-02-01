// widgets/empty_state.dart
import 'package:flutter/material.dart';

class EmptyState extends StatelessWidget {
  final VoidCallback onAddPressed;
  final VoidCallback onScanPressed;

  const EmptyState({
    Key? key,
    required this.onAddPressed,
    required this.onScanPressed,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      child: Padding(
        padding: const EdgeInsets.all(40),
        child: Column(
          children: [
            Icon(
              Icons.kitchen,
              size: 150,
              color: Colors.grey.shade300,
            ),
            const SizedBox(height: 24),
            Text(
              'Your pantry is empty!',
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.w600,
                    color: Colors.grey.shade700,
                  ),
            ),
            const SizedBox(height: 12),
            Text(
              'Start by adding ingredients using the + button below',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: Colors.grey.shade600,
                fontSize: 16,
              ),
            ),
            // const SizedBox(height: 32),
            // ElevatedButton.icon(
            //   onPressed: onAddPressed,
            //   icon: const Icon(Icons.add),
            //   label: const Text('Add First Ingredient'),
            //   style: ElevatedButton.styleFrom(
            //     backgroundColor: Color.fromRGBO(21, 16, 65, 1),
            //     foregroundColor: Colors.white,
            //     padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
            //     shape: RoundedRectangleBorder(
            //       borderRadius: BorderRadius.circular(12),
            //     ),
            //   ),
            // ),
            // const SizedBox(height: 16),
            // OutlinedButton.icon(
            //   onPressed: onScanPressed,
            //   icon: const Icon(Icons.qr_code_scanner),
            //   label: const Text('Scan Barcode'),
            //   style: OutlinedButton.styleFrom(
            //     padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
            //     shape: RoundedRectangleBorder(
            //       borderRadius: BorderRadius.circular(12),
            //     ),
            //   ),
            // ),
          ],
        ),
      ),
    );
  }
}