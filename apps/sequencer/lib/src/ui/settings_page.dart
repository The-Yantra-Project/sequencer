import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:material_ui/material_ui.dart';
import 'package:sequencer_core/sequencer_core.dart';

import '../controller.dart';
import 'format.dart';
import 'kinds_page.dart';
import 'places_page.dart';
import 'slots_page.dart';
import 'theme.dart';

class SettingsPage extends StatelessWidget {
  const SettingsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final c = AppScope.of(context);
    final scheme = Theme.of(context).colorScheme;
    final s = c.settings;
    final gate = c.gate;
    Widget group(List<Widget> rows) => Card(
      clipBehavior: Clip.antiAlias,
      child: Column(
        children: [
          for (var i = 0; i < rows.length; i++) ...[
            if (i > 0) const Divider(height: 1),
            rows[i],
          ],
        ],
      ),
    );
    return Align(
      alignment: Alignment.topCenter,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 760),
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            const SectionLabel('Your week'),
            group([
              Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _NavTile(
                    icon: Icons.schedule,
                    title: 'Time slots',
                    subtitle:
                        '${s.slots.length} ${s.slots.length == 1 ? 'slot' : 'slots'}: ${s.slots.map((x) => x.name).take(3).join(', ')}',
                    page: const SlotsPage(),
                  ),
                  if (s.slots.isNotEmpty)
                    Padding(
                      padding: const EdgeInsets.fromLTRB(14, 0, 14, 12),
                      child: Container(
                        padding: const EdgeInsets.all(6),
                        decoration: BoxDecoration(
                          color: scheme.surface,
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(
                            color: scheme.outlineVariant
                                .withValues(alpha: 0.7),
                          ),
                        ),
                        child: SizedBox(
                          height: 44,
                          width: double.infinity,
                          child: FittedBox(
                            fit: BoxFit.fill,
                            child: SizedBox(
                              width: 320,
                              child: SlotsPreview(slots: s.slots),
                            ),
                          ),
                        ),
                      ),
                    ),
                ],
              ),
              _NavTile(
                icon: Icons.place_outlined,
                title: 'Places and travel',
                subtitle: placesSummary(s),
                page: const PlacesPage(),
              ),
              _NavTile(
                icon: Icons.category_outlined,
                title: 'Kinds of work',
                subtitle: kindsSummary(s),
                page: const KindsPage(),
              ),
            ]),
            const SizedBox(height: 24),
            const SectionLabel('Scheduler'),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SegmentedButton<SchedulerMode>(
                      segments: const [
                        ButtonSegment(
                          value: SchedulerMode.algorithm,
                          label: Text('Algorithm'),
                        ),
                        ButtonSegment(
                          value: SchedulerMode.decisionModel,
                          label: Text('Decision model'),
                        ),
                      ],
                      selected: {s.mode},
                      onSelectionChanged: (v) =>
                          c.saveSettings(s.copyWith(mode: v.first)),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      s.mode == SchedulerMode.algorithm
                          ? 'Tasks go in the earliest slot that breaks none of your rules, most important first.'
                          : 'A small model on this device picks among the slots that break none of your rules, and learns from what you accept and choose.',
                      style: TextStyle(color: scheme.onSurfaceVariant),
                    ),
                    if (gate != null && gate.switchedOff)
                      Container(
                        width: double.infinity,
                        margin: const EdgeInsets.only(top: 12),
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: scheme.tertiaryContainer,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Switched to the algorithm for now',
                              style: Theme.of(context).textTheme.titleSmall,
                            ),
                            Text(
                              'You rejected ${gate.rejected} of your last ${gate.total} proposals from the model.'
                              '${gate.retryAt == null ? '' : ' It is tried again on ${dayLabel(c.wall(gate.retryAt!))}, or whenever you choose.'}'
                              ' It then gets ${s.rejectionWindow} new proposals before it can be switched off again.',
                            ),
                            const SizedBox(height: 8),
                            FilledButton(
                              onPressed: c.tryModelAgain,
                              child: const Text('Try the model again'),
                            ),
                          ],
                        ),
                      ),
                    SwitchListTile(
                      contentPadding: EdgeInsets.zero,
                      title: const Text('Learn from my choices'),
                      subtitle: const Text(
                        'Adjusts the model on this device. Nothing leaves it.',
                      ),
                      value: s.learn,
                      onChanged: (v) => c.saveSettings(s.copyWith(learn: v)),
                    ),
                    SwitchListTile(
                      contentPadding: EdgeInsets.zero,
                      title: const Text(
                        'Switch back to the algorithm when I reject most proposals',
                      ),
                      value: s.switchBackOnRejection,
                      onChanged: (v) =>
                          c.saveSettings(s.copyWith(switchBackOnRejection: v)),
                    ),
                    SwitchListTile(
                      contentPadding: EdgeInsets.zero,
                      title: const Text(
                        'Sometimes ask which time I would have preferred',
                      ),
                      subtitle: Text(
                        'After a rejection, at most ${s.maxQuestionsPerWeek} a week. You can always skip it.',
                      ),
                      value: s.askFeedback,
                      onChanged: (v) =>
                          c.saveSettings(s.copyWith(askFeedback: v)),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),
            const SectionLabel('Account'),
            const Card(
              child: Padding(
                padding: EdgeInsets.all(14),
                child: _GoogleSection(),
              ),
            ),
            const SizedBox(height: 24),
            const SectionLabel('Advanced'),
            group([
              const _NavTile(
                icon: Icons.code,
                title: 'All settings (TOML)',
                subtitle: 'Edit the raw local configuration',
                page: ConfigPage(),
              ),
            ]),
            const SizedBox(height: 72),
          ],
        ),
      ),
    );
  }
}

/// The whole settings document as TOML, for editing by hand.
class ConfigPage extends StatefulWidget {
  const ConfigPage({super.key});

  @override
  State<ConfigPage> createState() => _ConfigPageState();
}

class _ConfigPageState extends State<ConfigPage> {
  TextEditingController? _toml;
  String? _loaded;
  String? _tomlError;
  List<SettingsWarning> _tomlWarnings = const [];

  @override
  void dispose() {
    _toml?.dispose();
    super.dispose();
  }

  Future<void> _saveToml(AppController c) async {
    final r = await c.importToml(_toml!.text);
    if (!mounted) return;
    setState(() {
      _tomlError = r.error == null
          ? null
          : 'This is not valid TOML, so nothing was changed. ${r.error}';
      _tomlWarnings = r.warnings;
      if (r.error == null) _loaded = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    final c = AppScope.of(context);
    final scheme = Theme.of(context).colorScheme;
    final text = settingsToToml(c.settings);
    if (_loaded != text) {
      _loaded = text;
      _toml ??= TextEditingController();
      _toml!.text = text;
    }
    return Scaffold(
      appBar: AppBar(title: const Text('All settings')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text(
            'Time slots, places, travel and calendars live in one TOML document. Edit it here, then save. A mistake never replaces your settings.',
            style: TextStyle(color: scheme.onSurfaceVariant),
          ),
          const SizedBox(height: 8),
          TextField(
            controller: _toml,
            maxLines: 18,
            minLines: 8,
            style: const TextStyle(fontFamily: 'monospace', fontSize: 13),
            decoration: const InputDecoration(
              border: OutlineInputBorder(),
              labelText: 'Settings (TOML)',
            ),
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              FilledButton(
                onPressed: () => _saveToml(c),
                child: const Text('Save settings'),
              ),
              const SizedBox(width: 8),
              OutlinedButton(
                onPressed: () => c
                    .saveSettings(Settings.defaults())
                    .then(
                      (_) => setState(() {
                        _tomlError = null;
                        _tomlWarnings = const [];
                      }),
                    ),
                child: const Text('Reset to defaults'),
              ),
            ],
          ),
          if (_tomlError != null)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Text(_tomlError!, style: TextStyle(color: scheme.error)),
            ),
          for (final w in _tomlWarnings)
            Padding(
              padding: const EdgeInsets.only(top: 4),
              child: Text(
                w.toString(),
                style: TextStyle(color: scheme.onSurfaceVariant),
              ),
            ),
          if (_tomlWarnings.isEmpty)
            for (final w in c.settingsWarnings)
              Padding(
                padding: const EdgeInsets.only(top: 4),
                child: Text(
                  w.toString(),
                  style: TextStyle(color: scheme.onSurfaceVariant),
                ),
              ),
        ],
      ),
    );
  }
}

/// Connecting to a Google account, and what the last sync did.
class _GoogleSection extends StatefulWidget {
  const _GoogleSection();

  @override
  State<_GoogleSection> createState() => _GoogleSectionState();
}

class _GoogleSectionState extends State<_GoogleSection> {
  final _id = TextEditingController();
  final _secret = TextEditingController();

  @override
  void dispose() {
    _id.dispose();
    _secret.dispose();
    super.dispose();
  }

  Future<void> _saveAndSignIn(AppController c) async {
    if (_id.text.trim().isNotEmpty) await c.saveClient(_id.text, _secret.text);
    await c.signIn();
  }

  String _writeValue(AppController c) {
    final w = c.settings.calendarWrite;
    if (w != 'primary') return w;
    return c.calendars.where((x) => x.primary).map((x) => x.id).firstOrNull ??
        w;
  }

  @override
  Widget build(BuildContext context) {
    final c = AppScope.of(context);
    final scheme = Theme.of(context).colorScheme;
    final theme = Theme.of(context);
    final state = c.connection;
    final children = <Widget>[
      Text('Google Calendar', style: theme.textTheme.titleMedium),
      const SizedBox(height: 8),
    ];

    if (c.signingIn) {
      children.addAll([
        const Row(
          children: [
            SizedBox(
              width: 20,
              height: 20,
              child: CircularProgressIndicator(strokeWidth: 2),
            ),
            SizedBox(width: 12),
            Expanded(child: Text('Waiting for you in your browser…')),
          ],
        ),
        const SizedBox(height: 8),
        OutlinedButton(onPressed: c.cancelSignIn, child: const Text('Cancel')),
      ]);
    } else if (state.signedIn) {
      final writeValue = _writeValue(c);
      children.addAll([
        Row(
          children: [
            Icon(Icons.check_circle, color: scheme.primary),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                'Signed in as ${state.email ?? 'your Google account'}',
              ),
            ),
          ],
        ),
        if (c.lastSyncSummary != null)
          Padding(
            padding: const EdgeInsets.only(top: 4),
            child: Text(
              'Last sync: ${c.lastSyncSummary}.',
              style: TextStyle(color: scheme.onSurfaceVariant),
            ),
          ),
        const SizedBox(height: 12),
        if (c.calendars.isEmpty)
          OutlinedButton(
            onPressed: c.loadCalendars,
            child: const Text('Choose which calendar to write to'),
          )
        else
          InputDecorator(
            decoration: const InputDecoration(
              labelText: 'New events are written to',
              border: OutlineInputBorder(),
              isDense: true,
            ),
            child: DropdownButtonHideUnderline(
              child: DropdownButton<String>(
                isExpanded: true,
                isDense: true,
                value: c.calendars.any((x) => x.id == writeValue)
                    ? writeValue
                    : null,
                items: [
                  for (final cal in c.calendars)
                    DropdownMenuItem(
                      value: cal.id,
                      child: Text(
                        cal.summary.isEmpty ? cal.id : cal.summary,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                ],
                onChanged: (v) => v == null ? null : c.setWriteCalendar(v),
              ),
            ),
          ),
        const SizedBox(height: 12),
        Text(
          'Sync while the app is open',
          style: Theme.of(context).textTheme.labelLarge,
        ),
        const SizedBox(height: 4),
        Wrap(
          spacing: 8,
          children: [
            for (final (label, minutes) in const [
              ('Only when I ask', 0),
              ('5 min', 5),
              ('15 min', 15),
              ('30 min', 30),
              ('1 hour', 60),
            ])
              ChoiceChip(
                label: Text(label),
                selected: c.settings.syncIntervalMin == minutes,
                onSelected: (_) => c.saveSettings(
                  c.settings.copyWith(syncIntervalMin: minutes),
                ),
              ),
          ],
        ),
        Padding(
          padding: const EdgeInsets.only(top: 4),
          child: Text(
            'It also syncs when you come back to the app. A closed app does not sync.',
            style: TextStyle(color: scheme.onSurfaceVariant),
          ),
        ),
        const SizedBox(height: 12),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            FilledButton(
              onPressed: c.syncing ? null : c.syncNow,
              child: const Text('Sync now'),
            ),
            OutlinedButton(
              onPressed: c.syncing ? null : c.signOut,
              child: const Text('Sign out'),
            ),
          ],
        ),
      ]);
    } else {
      children.addAll([
        Text(
          'Connect your calendar so tasks are read around your events and written back. The app asks to see and edit events and to list your calendars, and nothing else.',
          style: TextStyle(color: scheme.onSurfaceVariant),
        ),
        const SizedBox(height: 8),
        if (!state.hasClient) ...[
          const Text(
            'You need your own Google client, once. It takes a few minutes:',
          ),
          const SizedBox(height: 4),
          const Text(
            '1. In Google Cloud Console, create a project and turn on the Google Calendar API.',
          ),
          Text(
            kIsWeb
                ? '2. Under APIs and services, Credentials, create an OAuth client ID of the type Web application.'
                : '2. Under APIs and services, Credentials, create an OAuth client ID of the type Desktop app.',
          ),
          if (kIsWeb) ...[
            Text(
              '3. Add this address as an authorised JavaScript origin: ${Uri.base.origin}',
            ),
            const Text(
              '4. Paste its client ID here. There is no secret to paste. In a browser, signing in lasts about an hour, and then you sign in again. Your data stays.',
            ),
          ] else
            const Text(
              '3. Paste its client ID and secret here. They stay on this device.',
            ),
          const SizedBox(height: 12),
          TextField(
            controller: _id,
            decoration: const InputDecoration(
              labelText: 'Client ID',
              border: OutlineInputBorder(),
              isDense: true,
            ),
          ),
          if (!kIsWeb) ...[
            const SizedBox(height: 8),
            TextField(
              controller: _secret,
              obscureText: true,
              decoration: const InputDecoration(
                labelText: 'Client secret',
                border: OutlineInputBorder(),
                isDense: true,
              ),
            ),
          ],
          const SizedBox(height: 12),
          FilledButton(
            onPressed: () => _saveAndSignIn(c),
            child: const Text('Save and sign in'),
          ),
        ] else
          FilledButton(
            onPressed: () => _saveAndSignIn(c),
            child: const Text('Sign in with Google'),
          ),
      ]);
    }
    if (c.syncError != null) {
      children.add(
        Padding(
          padding: const EdgeInsets.only(top: 8),
          child: Text(c.syncError!, style: TextStyle(color: scheme.error)),
        ),
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: children,
    );
  }
}

class _NavTile extends StatelessWidget {
  const _NavTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.page,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final Widget page;

  @override
  Widget build(BuildContext context) => ListTile(
    contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 2),
    leading: Icon(icon),
    title: Text(title, style: const TextStyle(fontWeight: FontWeight.w600)),
    subtitle: Text(subtitle),
    trailing: const Icon(Icons.chevron_right),
    onTap: () => Navigator.of(context)
        .push(MaterialPageRoute<void>(builder: (_) => page)),
  );
}
