import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../core/format.dart';
import '../../core/theme.dart';
import '../../core/widgets.dart';
import '../settings/settings_cubit.dart';

/// Shows the celebration once per day when the calorie goal is reached.
Future<void> maybeCelebrate(BuildContext context) async {
  final first = await context.read<SettingsCubit>().markCelebrated(dayKey(DateTime.now()));
  if (!first || !context.mounted) return;
  await showDialog<void>(context: context, builder: (_) => const CelebrationDialog());
}

class CelebrationDialog extends StatefulWidget {
  const CelebrationDialog({super.key});

  @override
  State<CelebrationDialog> createState() => _CelebrationDialogState();
}

class _CelebrationDialogState extends State<CelebrationDialog>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1100),
  )..forward();

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final pop = CurvedAnimation(parent: _c, curve: Curves.elasticOut);
    return Dialog(
      backgroundColor: context.colors.surface,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(24, 28, 24, 20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ScaleTransition(
              scale: pop,
              child: const Text('🎉🍑', style: TextStyle(fontSize: 64)),
            ),
            const SizedBox(height: 12),
            const Text(
              'Goal reached!',
              style: TextStyle(fontSize: 26, fontWeight: FontWeight.w900, color: Peach.accent),
            ),
            const SizedBox(height: 8),
            Text(
              'You hit your calories today.\nAnything more is a bonus 💛',
              textAlign: TextAlign.center,
              style: TextStyle(color: context.muted, fontWeight: FontWeight.w700, height: 1.4),
            ),
            const SizedBox(height: 20),
            FilledButton(
              onPressed: () => Navigator.of(context).pop(),
              style: peachButton(),
              child: const Text('Yay!'),
            ),
          ],
        ),
      ),
    );
  }
}
