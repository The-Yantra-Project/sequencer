import 'package:material_ui/material_ui.dart';
import 'package:sequencer_core/sequencer_core.dart';

import '../controller.dart';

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
  const KindsPage({super.key});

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
    final scheme = Theme.of(context).colorScheme;
    final entries = s.contextKinds.entries.toList()
      ..sort((a, b) => a.key.compareTo(b.key));
    final exists = s.contextKinds.containsKey(_name);

    Future<void> save(Map<String, String> m) =>
        c.saveSettings(s.copyWith(contextKinds: m));

    return Scaffold(
      appBar: AppBar(title: const Text('Kinds of work')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text(
            'A context on a task, such as @deep, tells the scheduler what sort of work it is, and so when it fits best. Match each context you use to a kind.',
            style: TextStyle(color: scheme.onSurfaceVariant),
          ),
          const SizedBox(height: 12),
          for (final k in kinds)
            Padding(
              padding: const EdgeInsets.only(bottom: 4),
              child: Text(
                '${_kindText[k]!.$1}: ${_kindText[k]!.$2}',
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ),
          const SizedBox(height: 12),
          for (final e in entries)
            Card(
              margin: const EdgeInsets.only(bottom: 8),
              child: ListTile(
                title: Text('@${e.key}'),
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
                      onChanged: (v) => v == null
                          ? null
                          : save({...s.contextKinds, e.key: v}),
                    ),
                  ],
                ),
                trailing: IconButton(
                  tooltip: 'Remove @${e.key}',
                  icon: const Icon(Icons.delete_outline),
                  onPressed: () => save({...s.contextKinds}..remove(e.key)),
                ),
              ),
            ),
          const SizedBox(height: 8),
          Text('Add a context', style: Theme.of(context).textTheme.titleSmall),
          const SizedBox(height: 8),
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
          const SizedBox(height: 8),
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
                    DropdownMenuItem(value: k, child: Text(_kindText[k]!.$1)),
                ],
                onChanged: (v) => setState(() => _kind = v ?? _kind),
              ),
            ),
          ),
          const SizedBox(height: 8),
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
    );
  }
}
