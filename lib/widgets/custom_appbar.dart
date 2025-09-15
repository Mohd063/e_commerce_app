import 'package:flutter/material.dart';

class CustomAppBar extends StatelessWidget implements PreferredSizeWidget {
  final String title;
  final List<Widget>? actions;

  const CustomAppBar({super.key, required this.title, this.actions});

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    final width = size.width;
    final height = size.height;

    // Responsive values
    final fontSize = width * 0.05; // ~20 on 400px width
    final iconSize = width * 0.06; // ~24 on 400px width
    final appBarHeight = height * 0.08; // ~56 on 700px height

    return AppBar(
      title: Text(
        title,
        style: TextStyle(
          fontSize: fontSize,
          fontWeight: FontWeight.bold,
        ),
      ),
      actions: actions?.map((widget) {
        // Scale action icons if they are IconButton
        if (widget is IconButton) {
          return IconButton(
            icon: Icon(
              (widget.icon as Icon).icon,
              size: iconSize,
              color: (widget.icon as Icon).color,
            ),
            onPressed: widget.onPressed,
          );
        }
        return widget;
      }).toList(),
    );
  }

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);
}
