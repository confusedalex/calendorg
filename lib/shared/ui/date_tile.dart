import 'package:flutter/material.dart';

class DateTile extends StatelessWidget {
  final String label;
  final String title;
  final VoidCallback onTap;

  const DateTile({
    super.key,
    required this.label,
    required this.title,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return InkWell(
      onTap: onTap,
      borderRadius: const BorderRadius.all(Radius.circular(8)),
      child: InputDecorator(
        decoration: InputDecoration(
          labelText: label,
          suffixIcon: const Icon(Icons.edit_calendar_outlined, size: 20),
        ),
        child: Text(title, style: theme.textTheme.bodyLarge),
      ),
    );
  }
}
