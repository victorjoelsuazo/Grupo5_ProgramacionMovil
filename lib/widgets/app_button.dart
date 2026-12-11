import 'package:flutter/material.dart';

class AppButton extends StatelessWidget {
  final String texto;
  final IconData icono;
  final VoidCallback? onPressed;

  const AppButton({
    super.key,
    required this.texto,
    required this.icono,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);

    return SizedBox(
      width: double.infinity,
      child: ElevatedButton.icon(
        onPressed: onPressed,
        icon: Icon(icono),
        label: Text(
          texto,
          textAlign: TextAlign.center,
          style: const TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 15,
          ),
        ),
        style: ElevatedButton.styleFrom(
          backgroundColor: tema.colorScheme.primary,
          foregroundColor: tema.colorScheme.onPrimary,
          disabledBackgroundColor: tema.colorScheme.surfaceContainerHighest,
          disabledForegroundColor: tema.colorScheme.onSurfaceVariant,
          padding: const EdgeInsets.symmetric(
            vertical: 16,
            horizontal: 20,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
          elevation: 2,
        ),
      ),
    );
  }
}
