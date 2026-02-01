// widgets/stats_overview.dart
import 'package:flutter/material.dart';

class StatsOverview extends StatelessWidget {
  final int totalCount;
  final int expiringSoonCount;
  final int expiredCount;

  const StatsOverview({
    Key? key,
    required this.totalCount,
    required this.expiringSoonCount,
    required this.expiredCount,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.all(16),
      child: Row(
        children: [
          _buildStatCard(
            title: 'Total',
            value: totalCount,
            icon: Icons.kitchen,
            color: Color.fromRGBO(21, 16, 65, 1),
          ),
          const SizedBox(width: 12),
          _buildStatCard(
            title: 'Expiring',
            value: expiringSoonCount,
            icon: Icons.warning_amber,
            color: Color.fromRGBO(21, 16, 65, 1),
          ),
          const SizedBox(width: 12),
          _buildStatCard(
            title: 'Expired',
            value: expiredCount,
            icon: Icons.error_outline,
            color: Color.fromRGBO(21, 16, 65, 1),
          ),
        ],
      ),
    );
  }

  Widget _buildStatCard({
    required String title,
    required int value,
    required IconData icon,
    required Color color,
  }) {
    return Expanded(
      child: Card(
        elevation: 3,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            children: [
              CircleAvatar(
                backgroundColor: color.withOpacity(0.1),
                radius: 20,
                child: Icon(icon, color: color, size: 20),
              ),
              const SizedBox(height: 8),
              Text(
                value.toString(),
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  color: color,
                ),
              ),
              Text(
                title,
                style: const TextStyle(
                  fontSize: 12,
                  color: Colors.grey,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}