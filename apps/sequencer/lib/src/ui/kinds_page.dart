import 'package:material_ui/material_ui.dart';
import 'package:sequencer_core/sequencer_core.dart';

import '../controller.dart';
import 'theme.dart';

const _kindText = {
  'deep': (
    'Deep work',
    'Needs long, quiet stretches. Best placed in your best hours.',
  ),
  'admin': ('Admin', 'Short routine tasks that fit between other things.'),
  'health': (
    'Health',
    'Exercise and appointments. Often at a fixed time of day.',
  ),
  'errand': ('Errands', 'Things done away from your desk.'),
};

String kindsSummary(Settings s) =>
    '${s.contextKinds.length} ${s.contextKinds.length == 1 ? 'context' : 'contexts'} matched to a kind of work';

class KindsPage extends StatefulWidget {
  const KindsPage({super.key, this.embedded = false});

  final bool embedded;

  @override
  State<KindsPage> createState() => _KindsPageState();
}

class _KindsPageState extends State<KindsPage> {
  final _new = TextEditingController();
  String _kind = kinds.first;

  @override
  void dispose() {
    _new.dispose();
    super.dispose();
  }

  String get _name => _new.text.trim().replaceFirst('@', '').toLowerCase();

  @override
  Widget build(BuildContext context) {
    final c = AppScope.of(context);
    final s = c.settings;
    final dark = Theme.of(context).brightness == Brightness.dark;
    final scheme = Theme.of(context).colorScheme;
    final entries = s.contextKinds.entries.toList()
      ..sort((a, b) => a.key.compareTo(b.key));
    final exists = s.contextKinds.containsKey(_name);

    Future<void> save(Map<String, String> m) =>
        c.saveSettings(s.copyWith(contextKinds: m));

    final content = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          'Kinds of Work',
          style: displayFont(
            size: 16,
            weight: FontWeight.w700,
          ).copyWith(color: scheme.onSurface),
        ),
        const SizedBox(height: 2),
        Text(
          'Match @contexts to focus profiles for smarter splitting.',
          style: TextStyle(color: scheme.onSurfaceVariant, fontSize: 12),
        ),
        const SizedBox(height: 14),
        Text(
          'A context on a task, such as @deep, tells the scheduler what sort of work it is, and so when it fits best. Match each context you use to a kind.',
          style: TextStyle(
            color: scheme.onSurfaceVariant,
            fontSize: 12,
            height: 1.4,
          ),
        ),
        const SizedBox(height: 12),
        Container(
          padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
          decoration: BoxDecoration(
            color: dark ? obsidian900 : Colors.white,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: dark ? obsidian800 : paper200),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              for (var i = 0; i < kinds.length; i++) ...[
                if (i > 0) const SizedBox(height: 6),
                Text(
                  '${_kindText[kinds[i]]!.$1}: ${_kindText[kinds[i]]!.$2}',
                  style: TextStyle(
                    fontSize: 11.5,
                    color: scheme.onSurfaceVariant,
                  ),
                ),
              ],
            ],
          ),
        ),
        const SizedBox(height: 14),
        for (final e in entries)
          Card(
            margin: const EdgeInsets.only(bottom: 8),
            child: ListTile(
              title: Text(
                '@${e.key}',
                style: mono(
                  context,
                  size: 12,
                  weight: FontWeight.w700,
                ).copyWith(color: dark ? indigo300 : indigo700),
              ),
              subtitle: Wrap(
                crossAxisAlignment: WrapCrossAlignment.center,
                spacing: 8,
                children: [
                  const Text('is'),
                  DropdownButton<String>(
                    isDense: true,
                    value: e.value,
                    items: [
                      for (final k in kinds)
                        DropdownMenuItem(
                          value: k,
                          child: Text(_kindText[k]!.$1),
                        ),
                    ],
                    onChanged: (v) =>
                        v == null ? null : save({...s.contextKinds, e.key: v}),
                  ),
                ],
              ),
              trailing: IconButton(
                tooltip: 'Remove @${e.key}',
                icon: const Icon(Icons.close, size: 18),
                color: slate400,
                onPressed: () => save({...s.contextKinds}..remove(e.key)),
              ),
            ),
          ),
        const SizedBox(height: 8),
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: dark ? obsidian900 : Colors.white,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: dark ? obsidian800 : paper200),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                'Add a context',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: scheme.onSurface,
                ),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: _new,
                onChanged: (_) => setState(() {}),
                decoration: InputDecoration(
                  labelText: 'Context',
                  hintText: '@writing',
                  errorText: exists ? '@$_name is already listed.' : null,
                  border: const OutlineInputBorder(),
                  isDense: true,
                ),
              ),
              const SizedBox(height: 10),
              InputDecorator(
                decoration: const InputDecoration(
                  labelText: 'Kind of work',
                  border: OutlineInputBorder(),
                  isDense: true,
                ),
                child: DropdownButtonHideUnderline(
                  child: DropdownButton<String>(
                    isExpanded: true,
                    isDense: true,
                    value: _kind,
                    items: [
                      for (final k in kinds)
                        DropdownMenuItem(
                          value: k,
                          child: Text(_kindText[k]!.$1),
                        ),
                    ],
                    onChanged: (v) => setState(() => _kind = v ?? _kind),
                  ),
                ),
              ),
              const SizedBox(height: 10),
              Align(
                alignment: Alignment.centerLeft,
                child: FilledButton(
                  onPressed: _name.isEmpty || exists
                      ? null
                      : () async {
                          await save({...s.contextKinds, _name: _kind});
                          if (mounted) setState(_new.clear);
                        },
                  child: const Text('Add'),
                ),
              ),
            ],
          ),
        ),
      ],
    );

    final list = ListView(
      padding: EdgeInsets.fromLTRB(
        widget.embedded ? 24 : 16,
        widget.embedded ? 24 : 12,
        widget.embedded ? 24 : 16,
        widget.embedded ? 32 : 96,
      ),
      children: [
        Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 672),
            child: content,
          ),
        ),
      ],
    );

    if (widget.embedded) return list;

    return Scaffold(
      appBar: AppBar(title: const Text('Kinds of work')),
      body: list,
    );
  }
}
