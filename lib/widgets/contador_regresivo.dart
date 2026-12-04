import 'package:flutter/material.dart';

class ContadorRegresivo extends StatelessWidget {
  final Duration resto;

  const ContadorRegresivo({super.key, required this.resto});

  String get _texto {
    if (resto == Duration.zero) return 'Finalizada';
    final h = (resto.inHours % 24).toString().padLeft(2, '0');
    final m = (resto.inMinutes % 60).toString().padLeft(2, '0');
    final s = (resto.inSeconds % 60).toString().padLeft(2, '0');
    return resto.inDays > 0 ? '${resto.inDays} d $h:$m:$s' : '$h:$m:$s';
  }

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        const Icon(Icons.schedule, size: 18),
        const SizedBox(width: 6),
        Text(
          _texto,
          style: Theme.of(context)
              .textTheme
              .titleSmall
              ?.copyWith(fontWeight: FontWeight.bold),
        ),
      ],
    );
  }
}