import 'dart:math';

import 'package:flutter/material.dart';

class DialogShell extends StatelessWidget {
  final String title;
  final Widget content;
  final List<Widget> actions;
  final double widthFactor;
  final bool showClose;

  const DialogShell({
    super.key,
    required this.title,
    required this.content,
    this.actions = const [],
    this.widthFactor = 0.75,
    this.showClose = false,
  });

  @override
  Widget build(BuildContext context) {
    final width = min<double>(
      MediaQuery.sizeOf(context).width * widthFactor,
      480,
    );

    return AlertDialog(
      insetPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
      titlePadding: EdgeInsets.fromLTRB(24, 20, showClose ? 12 : 24, 16),
      contentPadding: const EdgeInsets.fromLTRB(24, 0, 24, 16),
      actionsPadding: const EdgeInsets.fromLTRB(24, 0, 16, 16),
      title: Row(
        children: [
          Expanded(child: Text(title)),
          if (showClose) const CloseButton(),
        ],
      ),
      content: SizedBox(width: width, child: content),
      actions: actions.isEmpty ? null : actions,
    );
  }
}

class DialogSectionLabel extends StatelessWidget {
  final String text;
  final Color? color;
  const DialogSectionLabel(this.text, {super.key, this.color});

  @override
  Widget build(BuildContext context) => Text(
    text,
    style: Theme.of(context).textTheme.labelLarge!.copyWith(
      color: color ?? Theme.of(context).colorScheme.onSurfaceVariant,
    ),
  );
}
