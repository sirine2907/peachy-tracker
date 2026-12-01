import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../core/format.dart';
import '../../core/theme.dart';
import '../../core/widgets.dart';
import 'food_cubit.dart';
import 'food_entry.dart';
import 'paste_parser.dart';

Future<void> showFoodSheet(BuildContext context, {FoodEntry? existing}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: context.colors.surface,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
    ),
    builder: (_) => FoodSheet(existing: existing),
  );
}

/// Add food by typing it, or by pasting Claude's reply.
/// Also used to edit / delete an existing entry.
class FoodSheet extends StatefulWidget {
  const FoodSheet({super.key, this.existing});

  final FoodEntry? existing;

  @override
  State<FoodSheet> createState() => _FoodSheetState();
}

class _FoodSheetState extends State<FoodSheet> {
  final _name = TextEditingController();
  final _grams = TextEditingController();
  final _kcal = TextEditingController();
  final _protein = TextEditingController();
  final _carbs = TextEditingController();
  final _fat = TextEditingController();
  final _paste = TextEditingController();

  late DateTime _time;
  bool _pasteMode = false;
  bool _copied = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    final e = widget.existing;
    _time = e?.time ?? DateTime.now();
    if (e != null) {
      _name.text = e.name;
      _grams.text = _fmt(e.grams);
      _kcal.text = _fmt(e.kcal);
      _protein.text = _fmt(e.protein);
      _carbs.text = _fmt(e.carbs);
      _fat.text = _fmt(e.fat);
    }
  }

  @override
  void dispose() {
    for (final c in [_name, _grams, _kcal, _protein, _carbs, _fat, _paste]) {
      c.dispose();
    }
    super.dispose();
  }

  String _fmt(double v) {
    if (v == 0) return '';
    return v == v.roundToDouble() ? v.toInt().toString() : v.toString();
  }

  double _v(TextEditingController c) =>
      double.tryParse(c.text.trim().replaceAll(',', '.')) ?? 0;

  Future<void> _pickTime() async {
    final t = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(_time),
    );
    if (t == null) return;
    setState(() {
      _time = DateTime(_time.year, _time.month, _time.day, t.hour, t.minute);
    });
  }

  Future<void> _saveManual() async {
    if (_name.text.trim().isEmpty || _kcal.text.trim().isEmpty) {
      setState(() => _error = 'Add at least a name and the calories');
      return;
    }
    final entry = FoodEntry(
      id: widget.existing?.id ?? newId(),
      time: _time,
      name: _name.text.trim(),
      grams: _v(_grams),
      kcal: _v(_kcal),
      protein: _v(_protein),
      carbs: _v(_carbs),
      fat: _v(_fat),
    );
    await context.read<FoodCubit>().save(entry);
    if (mounted) Navigator.of(context).pop();
  }

  Future<void> _delete() async {
    final e = widget.existing;
    if (e == null) return;
    await context.read<FoodCubit>().remove(e.id);
    if (mounted) Navigator.of(context).pop();
  }

  Future<void> _addPasted() async {
    final items = parseClaude(_paste.text, time: DateTime.now());
    if (items.isEmpty) return;
    await context.read<FoodCubit>().addAll(items);
    if (mounted) Navigator.of(context).pop();
  }

  Future<void> _copyPrompt() async {
    await Clipboard.setData(const ClipboardData(text: claudePrompt));
    if (mounted) setState(() => _copied = true);
  }

  Future<void> _pasteFromClipboard() async {
    final data = await Clipboard.getData(Clipboard.kTextPlain);
    final text = data?.text;
    if (text == null || !mounted) return;
    setState(() => _paste.text = text);
  }

  @override
  Widget build(BuildContext context) {
    final editing = widget.existing != null;
    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Center(
              child: Container(
                width: 44,
                height: 5,
                decoration: BoxDecoration(
                  color: context.track,
                  borderRadius: BorderRadius.circular(99),
                ),
              ),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Text(
                  editing ? 'Edit food' : 'Add food',
                  style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w900),
                ),
                const Spacer(),
                if (!editing)
                  PillToggle<bool>(
                    options: const {false: 'Type', true: 'Paste'},
                    value: _pasteMode,
                    onChanged: (v) => setState(() => _pasteMode = v),
                  ),
              ],
            ),
            const SizedBox(height: 18),
            if (_pasteMode) ..._pasteBody(context) else ..._manualBody(context, editing),
          ],
        ),
      ),
    );
  }

  Widget _numField(TextEditingController c, String label, String suffix) {
    return TextField(
      controller: c,
      keyboardType: const TextInputType.numberWithOptions(decimal: true),
      decoration: peachInput(context, label: label, suffix: suffix),
    );
  }

  List<Widget> _manualBody(BuildContext context, bool editing) {
    return [
      TextField(
        controller: _name,
        textCapitalization: TextCapitalization.sentences,
        decoration: peachInput(context, label: 'What did you eat?'),
      ),
      const SizedBox(height: 12),
      Row(
        children: [
          Expanded(child: _numField(_grams, 'Weight', 'g')),
          const SizedBox(width: 12),
          Expanded(
            child: SizedBox(
              height: 52,
              child: OutlinedButton.icon(
                onPressed: _pickTime,
                icon: const Icon(Icons.schedule_rounded),
                label: Text(hhmm(_time)),
                style: OutlinedButton.styleFrom(shape: const StadiumBorder()),
              ),
            ),
          ),
        ],
      ),
      const SizedBox(height: 12),
      Row(
        children: [
          Expanded(child: _numField(_kcal, 'Calories', 'kcal')),
          const SizedBox(width: 12),
          Expanded(child: _numField(_protein, 'Protein', 'g')),
        ],
      ),
      const SizedBox(height: 12),
      Row(
        children: [
          Expanded(child: _numField(_carbs, 'Carbs', 'g')),
          const SizedBox(width: 12),
          Expanded(child: _numField(_fat, 'Fat', 'g')),
        ],
      ),
      if (_error != null) ...[
        const SizedBox(height: 10),
        Text(_error!, style: TextStyle(color: context.colors.error, fontWeight: FontWeight.w700)),
      ],
      const SizedBox(height: 20),
      FilledButton(
        onPressed: _saveManual,
        style: peachButton(),
        child: Text(editing ? 'Save changes' : 'Add to today'),
      ),
      if (editing) ...[
        const SizedBox(height: 8),
        TextButton(
          onPressed: _delete,
          child: Text('Delete', style: TextStyle(color: context.colors.error, fontWeight: FontWeight.w800)),
        ),
      ],
    ];
  }

  List<Widget> _pasteBody(BuildContext context) {
    final items = parseClaude(_paste.text);
    final total = Macros.sum(items);
    return [
      PeachCard(
        color: context.isDark ? context.track : Peach.soft,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              '1. Copy the prompt\n2. Send it to Claude with your plate photo\n3. Copy Claude\'s reply and paste it here',
              style: TextStyle(fontWeight: FontWeight.w700, height: 1.5),
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                OutlinedButton.icon(
                  onPressed: _copyPrompt,
                  icon: Icon(_copied ? Icons.check_rounded : Icons.copy_rounded, size: 18),
                  label: Text(_copied ? 'Copied!' : 'Copy prompt'),
                  style: OutlinedButton.styleFrom(shape: const StadiumBorder()),
                ),
                OutlinedButton.icon(
                  onPressed: _pasteFromClipboard,
                  icon: const Icon(Icons.content_paste_rounded, size: 18),
                  label: const Text('Paste reply'),
                  style: OutlinedButton.styleFrom(shape: const StadiumBorder()),
                ),
              ],
            ),
          ],
        ),
      ),
      const SizedBox(height: 14),
      TextField(
        controller: _paste,
        minLines: 4,
        maxLines: 8,
        onChanged: (_) => setState(() {}),
        decoration: peachInput(
          context,
          label: 'Claude\'s reply',
          hint: 'Couscous poulet | 320 | 520 | 28 | 70 | 14',
        ),
      ),
      const SizedBox(height: 14),
      if (items.isNotEmpty) ...[
        PeachCard(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          child: Column(
            children: [
              for (final e in items)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(e.name, style: const TextStyle(fontWeight: FontWeight.w800)),
                            Text(macroLine(e), style: TextStyle(fontSize: 12, color: context.muted)),
                          ],
                        ),
                      ),
                      Text('${n0(e.kcal)} kcal',
                          style: const TextStyle(fontWeight: FontWeight.w900, color: Peach.accent)),
                    ],
                  ),
                ),
              Divider(color: context.track),
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 6),
                child: Row(
                  children: [
                    const Text('Total', style: TextStyle(fontWeight: FontWeight.w900)),
                    const Spacer(),
                    Text(
                      '${n0(total.kcal)} kcal · P ${n0(total.protein)} · C ${n0(total.carbs)} · F ${n0(total.fat)}',
                      style: const TextStyle(fontWeight: FontWeight.w800),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
      ],
      FilledButton(
        onPressed: items.isEmpty ? null : _addPasted,
        style: peachButton(),
        child: Text(items.isEmpty
            ? 'Paste Claude\'s reply first'
            : 'Add ${items.length} item${items.length == 1 ? '' : 's'}'),
      ),
    ];
  }
}

String macroLine(FoodEntry e) {
  final parts = <String>[
    if (e.grams > 0) '${n0(e.grams)} g',
    'P ${n0(e.protein)}',
    'C ${n0(e.carbs)}',
    'F ${n0(e.fat)}',
  ];
  return parts.join(' · ');
}
