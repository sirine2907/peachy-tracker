import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../core/theme.dart';
import '../../core/widgets.dart';
import '../food/food_entry.dart';
import '../food/paste_parser.dart';
import 'settings_cubit.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  final _kcal = TextEditingController();
  final _protein = TextEditingController();
  final _carbs = TextEditingController();
  final _fat = TextEditingController();

  @override
  void initState() {
    super.initState();
    final t = context.read<SettingsCubit>().state.targets;
    _kcal.text = t.kcal.round().toString();
    _protein.text = t.protein.round().toString();
    _carbs.text = t.carbs.round().toString();
    _fat.text = t.fat.round().toString();
  }

  @override
  void dispose() {
    for (final c in [_kcal, _protein, _carbs, _fat]) {
      c.dispose();
    }
    super.dispose();
  }

  double _v(TextEditingController c, double fallback) =>
      double.tryParse(c.text.trim().replaceAll(',', '.')) ?? fallback;

  Future<void> _save() async {
    final cubit = context.read<SettingsCubit>();
    final old = cubit.state.targets;
    await cubit.setTargets(Macros(
      kcal: _v(_kcal, old.kcal),
      protein: _v(_protein, old.protein),
      carbs: _v(_carbs, old.carbs),
      fat: _v(_fat, old.fat),
    ));
    if (!mounted) return;
    FocusScope.of(context).unfocus();
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Targets saved ✓')),
    );
  }

  Widget _field(TextEditingController c, String label, String suffix) => TextField(
        controller: c,
        keyboardType: const TextInputType.numberWithOptions(decimal: true),
        decoration: peachInput(context, label: label, suffix: suffix),
      );

  @override
  Widget build(BuildContext context) {
    final dark = context.watch<SettingsCubit>().state.dark;
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        title: const Text('Settings', style: TextStyle(fontWeight: FontWeight.w900)),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 40),
        children: [
          const SectionTitle('Daily targets'),
          const SizedBox(height: 10),
          PeachCard(
            child: Column(
              children: [
                Row(
                  children: [
                    Expanded(child: _field(_kcal, 'Calories', 'kcal')),
                    const SizedBox(width: 12),
                    Expanded(child: _field(_protein, 'Protein', 'g')),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(child: _field(_carbs, 'Carbs', 'g')),
                    const SizedBox(width: 12),
                    Expanded(child: _field(_fat, 'Fat', 'g')),
                  ],
                ),
                const SizedBox(height: 16),
                FilledButton(onPressed: _save, style: peachButton(), child: const Text('Save targets')),
              ],
            ),
          ),
          const SizedBox(height: 20),
          PeachCard(
            child: Row(
              children: [
                const IconBadge(icon: Icons.dark_mode_rounded, color: Peach.fat),
                const SizedBox(width: 12),
                const Expanded(
                  child: Text('Dark mode', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 16)),
                ),
                Switch(
                  value: dark,
                  onChanged: (v) => context.read<SettingsCubit>().setDark(v),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          PeachCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Prompt for Claude', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 16)),
                const SizedBox(height: 8),
                Text(claudePrompt, style: TextStyle(color: context.muted, height: 1.4)),
                const SizedBox(height: 12),
                OutlinedButton.icon(
                  onPressed: () async {
                    await Clipboard.setData(const ClipboardData(text: claudePrompt));
                    if (!context.mounted) return;
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Prompt copied ✓')),
                    );
                  },
                  icon: const Icon(Icons.copy_rounded, size: 18),
                  label: const Text('Copy prompt'),
                  style: OutlinedButton.styleFrom(shape: const StadiumBorder()),
                ),
              ],
            ),
          ),
          const SizedBox(height: 28),
          Center(
            child: Text('Peachy 🍑 v0.1', style: TextStyle(color: context.muted, fontWeight: FontWeight.w700)),
          ),
        ],
      ),
    );
  }
}
