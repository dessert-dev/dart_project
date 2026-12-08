import 'package:flutter/material.dart';

/// Small round button that floats over photos and list rows.
class MiniIconButton extends StatelessWidget {
  final IconData icon;
  final String tooltip;
  final VoidCallback onPressed;
  final Color? color;

  const MiniIconButton({
    super.key,
    required this.icon,
    required this.tooltip,
    required this.onPressed,
    this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip,
      child: Material(
        color: const Color(0xF2FFFFFF),
        elevation: 1,
        shape: const CircleBorder(),
        child: InkWell(
          customBorder: const CircleBorder(),
          onTap: onPressed,
          child: SizedBox(
            width: 34,
            height: 34,
            // The circle is always light (it sits on a photo), so the default
            // icon color is dark, also in dark mode.
            child: Icon(icon, size: 18, color: color ?? Colors.black87),
          ),
        ),
      ),
    );
  }
}
