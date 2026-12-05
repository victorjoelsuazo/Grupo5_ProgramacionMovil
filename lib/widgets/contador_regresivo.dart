import 'package:flutter/material.dart';

class ContadorRegresivo extends StatelessWidget {
  final Duration resto;

  const ContadorRegresivo({
    super.key,
    required this.resto,
  });

  String get _texto {
    if (resto <= Duration.zero) {
      return '¡Esta historia llegó a su cierre!';
    }

    final h = (resto.inHours % 24).toString().padLeft(2, '0');
    final m = (resto.inMinutes % 60).toString().padLeft(2, '0');
    final s = (resto.inSeconds % 60).toString().padLeft(2, '0');

    return resto.inDays > 0 ? '${resto.inDays} d $h:$m:$s' : '$h:$m:$s';
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final finalizada = resto <= Duration.zero;

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(
          finalizada ? Icons.favorite : Icons.schedule,
          size: 18,
          color: finalizada ? theme.colorScheme.primary : null,
        ),
        const SizedBox(width: 6),
        Flexible(
          child: AnimatedSwitcher(
            duration: const Duration(milliseconds: 350),
            transitionBuilder: (child, animation) {
              return FadeTransition(
                opacity: animation,
                child: SlideTransition(
                  position: Tween<Offset>(
                    begin: const Offset(0, 0.25),
                    end: Offset.zero,
                  ).animate(animation),
                  child: child,
                ),
              );
            },
            child: Text(
              _texto,
              key: ValueKey(_texto),
              style: theme.textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.bold,
                color: finalizada ? theme.colorScheme.primary : null,
              ),
            ),
          ),
        ),
      ],
    );
  }
}
