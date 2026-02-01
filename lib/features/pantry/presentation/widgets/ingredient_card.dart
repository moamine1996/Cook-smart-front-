// widgets/ingredient_card.dart
import 'package:flutter/material.dart';
import '../../domain/entities/user_ingredient.dart';
import '../utils/ingredient_utils.dart';

class IngredientCard extends StatelessWidget {
  final UserIngredient ingredient;
  final VoidCallback onTap;
  final VoidCallback onEdit;
  final VoidCallback onDelete;
  final VoidCallback onConsume;

  const IngredientCard({
    Key? key,
    required this.ingredient,
    required this.onTap,
    required this.onEdit,
    required this.onDelete,
    required this.onConsume,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    Color? cardColor;
    Widget? expiryBadge;

    if (ingredient.isExpired) {
      cardColor = Colors.red.shade50;
      expiryBadge = Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
        decoration: BoxDecoration(
          color: Colors.red.shade100,
          borderRadius: BorderRadius.circular(10),
        ),
        child: const Text(
          'EXPIRED',
          style: TextStyle(
            color: Colors.red,
            fontSize: 10,
            fontWeight: FontWeight.bold,
          ),
        ),
      );
    } else if (ingredient.isExpiringSoon) {
      cardColor = Colors.orange.shade50;
      expiryBadge = Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
        decoration: BoxDecoration(
          color: Colors.orange.shade100,
          borderRadius: BorderRadius.circular(10),
        ),
        child: const Text(
          'SOON',
          style: TextStyle(
            color: Colors.orange,
            fontSize: 10,
            fontWeight: FontWeight.bold,
          ),
        ),
      );
    }

    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      elevation: 2,
      color: cardColor,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(15),
      ),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: IngredientUtils.getCategoryColor(ingredient.location),
          child: Text(
            ingredient.name[0].toUpperCase(),
            style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
        title: Row(
          children: [
            Expanded(
              child: Text(
                ingredient.name,
                style: const TextStyle(
                  fontWeight: FontWeight.w600,
                  fontSize: 16,
                  color: Color.fromRGBO(21, 16, 65, 1)
                ),
              ),
            ),
            if (expiryBadge != null) expiryBadge,
          ],
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (ingredient.quantity != null)
              Text(
                '${ingredient.quantity} ${ingredient.unit ?? ''}',
                style: TextStyle(
                  color: Colors.grey.shade600,
                  fontSize: 14,
                ),
              ),
            const SizedBox(height: 4),
            Row(
              children: [
                Icon(Icons.location_on, size: 14, color: Colors.grey.shade500),
                const SizedBox(width: 4),
                Text(
                  ingredient.location ?? 'Uncategorized',
                  style: TextStyle(
                    color: Colors.grey.shade600,
                    fontSize: 12,
                  ),
                ),
                const Spacer(),
                Icon(Icons.calendar_today, size: 14, color: Colors.grey.shade500),
                const SizedBox(width: 4),
                Text(
                  IngredientUtils.formatExpiry(ingredient.expiryDate),
                  style: TextStyle(
                    color: ingredient.isExpired
                        ? Colors.red
                        : ingredient.isExpiringSoon
                            ? Colors.orange
                            : Colors.green,
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ],
        ),
        trailing: PopupMenuButton(
          icon: const Icon(Icons.more_vert_rounded),
          itemBuilder: (context) => [
            const PopupMenuItem(
              value: 'edit',
              child: ListTile(
                leading: Icon(Icons.edit, color: Color.fromRGBO(21, 16, 65, 1)),
                title: Text('Edit'),
              ),
            ),
            const PopupMenuItem(
              value: 'consume',
              child: ListTile(
                leading: Icon(Icons.check, color: Color.fromRGBO(21, 16, 65, 1)),
                title: Text('Mark as used'),
              ),
            ),
            const PopupMenuItem(
              value: 'delete',
              child: ListTile(
                leading: Icon(Icons.delete, color: Color.fromRGBO(21, 16, 65, 1)),
                title: Text('Delete'),
              ),
            ),
          ],
          onSelected: (value) {
            switch (value) {
              case 'edit':
                onEdit();
                break;
              case 'consume':
                onConsume();
                break;
              case 'delete':
                onDelete();
                break;
            }
          },
        ),
        onTap: onTap,
      ),
    );
  }
}