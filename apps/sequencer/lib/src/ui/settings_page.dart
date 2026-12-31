import 'package:flutter/foundation.dart' show kIsWeb, defaultTargetPlatform;
import 'package:material_ui/material_ui.dart';
import 'package:sequencer_core/sequencer_core.dart';

import '../controller.dart';
import 'format.dart';
import 'kinds_page.dart';
import 'places_page.dart';
import 'slots_page.dart';
import 'theme.dart';

class SettingsPage extends StatefulWidget {
  const SettingsPage({super.key});

  @override
  State<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends State<SettingsPage> {
  int _section = 0;

  static const _desktopSections = [
    ('Time Slots', 'Week Rules'),
    ('Places & Travel', 'Week Rules'),
    ('Kinds of Work', 'Week Rules'),
    ('Scheduler Engine', 'Intelligence'),
    ('Google Calendar', 'Account'),
    ('config.toml', 'Advanced'),
  ];

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) =>
        box.maxWidth >= 840 ? _desktop(context) : _phone(context),
  );

  Widget _desktop(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    final scheme = Theme.of(context).colorScheme;
    final detail = switch (_section) {
      0 => const SlotsPage(embedded: true),
      1 => const PlacesPage(embedded: true),
      2 => const KindsPage(embedded: true),
      3 => _DesktopDetail(
        title: 'Scheduler Engine',
        child: _SchedulerPanel(desktop: true),
      ),
      4 => _DesktopDetail(
        title: 'Google Calendar Sync',
        child: _GoogleSection(desktop: true),
      ),
      _ => const ConfigPage(embedded: true),
    };
    return Row(
      children: [
        Container(
          width: 224,
          decoration: BoxDecoration(
            color: dark
                ? obsidian900.withValues(alpha: 0.6)
                : Colors.white.withValues(alpha: 0.7),
            border: Border(
              right: BorderSide(color: dark ? obsidian800 : paper200),
            ),
          ),
          child: ListView(
            padding: const EdgeInsets.all(12),
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(10, 6, 10, 8),
                child: Text(
                  'PREFERENCES',
                  style: mono(context, size: 10, weight: FontWeight.w500)
                      .copyWith(
                        letterSpacing: 0.8,
                        color: dark ? slate400 : slate400,
                      ),
                ),
              ),
              for (var i = 0; i < _desktopSections.length; i++)
                Padding(
                  padding: const EdgeInsets.only(bottom: 2),
                  child: Material(
                    color: i == _section
                        ? (dark ? spruce900.withValues(alpha: 0.6) : spruce100)
                        : Colors.transparent,
                    borderRadius: BorderRadius.circular(12),
                    child: InkWell(
                      borderRadius: BorderRadius.circular(12),
                      onTap: () => setState(() => _section = i),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 8,
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              _desktopSections[i].$1,
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: i == _section
                                    ? FontWeight.w600
                                    : FontWeight.w400,
                                color: i == _section
                                    ? (dark ? spruce200 : spruce800)
                                    : scheme.onSurfaceVariant,
                              ),
                            ),
                            const SizedBox(height: 1),
                            Text(
                              _desktopSections[i].$2,
                              style: mono(context, size: 10).copyWith(
                                color:
                                    (i == _section
                                            ? (dark ? spruce200 : spruce800)
                                            : scheme.onSurfaceVariant)
                                        .withValues(alpha: 0.65),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
        Expanded(child: detail),
      ],
    );
  }

  Widget _phone(BuildContext context) {
    final c = AppScope.of(context);
    final scheme = Theme.of(context).colorScheme;
    final s = c.settings;
    return Align(
      alignment: Alignment.topCenter,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 760),
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 140),
          children: [
            const SectionLabel('Your week'),
            _SettingsGroup(
              children: [
                _SettingsRow(
                  title: 'Time slots',
                  subtitle:
                      '${s.slots.length} ${s.slots.length == 1 ? 'slot' : 'slots'}: ${s.slots.map((x) => x.name).take(3).join(', ')}',
                  extra: Padding(
                    padding: const EdgeInsets.only(top: 8),
                    child: _MiniWeekBars(slots: s.slots),
                  ),
                  onTap: () => _open(context, const SlotsPage()),
                ),
                _SettingsRow(
                  title: 'Places and travel',
                  subtitle: placesSummary(s),
                  onTap: () => _open(context, const PlacesPage()),
                ),
                _SettingsRow(
                  title: 'Kinds of work',
                  subtitle: kindsSummary(s),
                  onTap: () => _open(context, const KindsPage()),
                ),
              ],
            ),
            const SizedBox(height: 20),
            const SectionLabel('Scheduler'),
            _SettingsGroup(
              padding: const EdgeInsets.all(14),
              children: [_SchedulerPanel(desktop: false)],
            ),
            const SizedBox(height: 20),
            Text(
              'Google Calendar',
              style: mono(
                context,
                size: 10.5,
              ).copyWith(letterSpacing: 0.8, color: slate400),
            ),
            const SizedBox(height: 8),
            _SettingsGroup(
              padding: const EdgeInsets.all(14),
              children: const [_GoogleSection()],
            ),
            const SizedBox(height: 20),
            const SectionLabel('Advanced'),
            _SettingsGroup(
              children: [
                _SettingsRow(
                  title: 'All settings (TOML)',
                  subtitle: 'Edit the raw local configuration',
                  monoTitle: true,
                  onTap: () => _open(context, const ConfigPage()),
                ),
              ],
            ),
            if (c.settingsWarnings.isNotEmpty) ...[
              const SizedBox(height: 12),
              for (final w in c.settingsWarnings)
                Padding(
                  padding: const EdgeInsets.only(bottom: 4),
                  child: Text(
                    w.toString(),
                    style: TextStyle(color: scheme.error, fontSize: 11),
                  ),
                ),
            ],
          ],
        ),
      ),
    );
  }

  void _open(BuildContext context, Widget page) {
    Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => page));
  }
}

class _DesktopDetail extends StatelessWidget {
  const _DesktopDetail({required this.title, required this.child});

  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return ListView(
      padding: const EdgeInsets.all(24),
      children: [
        ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 600),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                title,
                style: displayFont(
                  size: 18,
                  weight: FontWeight.w700,
                ).copyWith(color: scheme.onSurface),
              ),
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Theme.of(context).cardTheme.color,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: Theme.of(context).brightness == Brightness.dark
                        ? obsidian800
                        : paper200,
                  ),
                ),
                child: child,
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _SettingsGroup extends StatelessWidget {
  const _SettingsGroup({
    required this.children,
    this.padding = EdgeInsets.zero,
  });

  final List<Widget> children;
  final EdgeInsets padding;

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    final border = dark ? obsidian800 : paper200;
    return Container(
      decoration: BoxDecoration(
        color: dark ? obsidian900 : Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: border),
      ),
      clipBehavior: Clip.antiAlias,
      child: Material(
        color: Colors.transparent,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (var i = 0; i < children.length; i++) ...[
              if (i > 0) Divider(height: 1, color: border),
              Padding(
                padding: children.length == 1 ? padding : EdgeInsets.zero,
                child: children[i],
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _SettingsRow extends StatelessWidget {
  const _SettingsRow({
    required this.title,
    required this.subtitle,
    required this.onTap,
    this.extra,
    this.monoTitle = false,
  });

  final String title;
  final String subtitle;
  final VoidCallback onTap;
  final Widget? extra;
  final bool monoTitle;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: monoTitle
                        ? mono(
                            context,
                            size: 12,
                            weight: FontWeight.w600,
                          ).copyWith(color: scheme.onSurface)
                        : TextStyle(
                            fontSize: 12.5,
                            fontWeight: FontWeight.w600,
                            color: scheme.onSurface,
                          ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    style: TextStyle(
                      fontSize: 11,
                      color: scheme.onSurfaceVariant,
                      height: 1.3,
                    ),
                  ),
                  ?extra,
                ],
              ),
            ),
            const SizedBox(width: 12),
            Text(
              '›',
              style: TextStyle(fontSize: 18, color: slate400, height: 1),
            ),
          ],
        ),
      ),
    );
  }
}

class _MiniWeekBars extends StatelessWidget {
  const _MiniWeekBars({required this.slots});

  final List<TimeSlot> slots;

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    final colors = <Color>[
      for (var d = 1; d <= 7; d++)
        if (slots.any((s) => s.days.contains(d)))
          dark
              ? (d >= 6 ? amber500 : spruce400)
              : (d >= 6 ? amber500 : spruce600)
        else
          dark ? obsidian700 : paper300,
    ];
    return SizedBox(
      width: 144,
      height: 6,
      child: Row(
        children: [
          for (var i = 0; i < 7; i++) ...[
            if (i > 0) const SizedBox(width: 2),
            Expanded(
              child: Container(
                decoration: BoxDecoration(
                  color: colors[i],
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _SchedulerPanel extends StatelessWidget {
  const _SchedulerPanel({required this.desktop});

  final bool desktop;

  @override
  Widget build(BuildContext context) {
    final c = AppScope.of(context);
    final dark = Theme.of(context).brightness == Brightness.dark;
    final scheme = Theme.of(context).colorScheme;
    final s = c.settings;
    final gate = c.gate;
    Widget toggle({
      required String title,
      required String subtitle,
      required bool value,
      required ValueChanged<bool> onChanged,
    }) => Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: scheme.onSurface,
                  ),
                ),
                const SizedBox(height: 1),
                Text(
                  subtitle,
                  style: TextStyle(
                    fontSize: 10.5,
                    color: scheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Transform.scale(
            scale: 0.82,
            child: Switch(value: value, onChanged: onChanged),
          ),
        ],
      ),
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Container(
          padding: const EdgeInsets.all(4),
          decoration: BoxDecoration(
            color: dark ? obsidian800 : paper200.withValues(alpha: 0.8),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Row(
            children: [
              Expanded(
                child: _SegmentButton(
                  label: desktop ? 'Plain Algorithm' : 'Algorithm',
                  selected: s.mode == SchedulerMode.algorithm,
                  onTap: () =>
                      c.saveSettings(s.copyWith(mode: SchedulerMode.algorithm)),
                ),
              ),
              Expanded(
                child: _SegmentButton(
                  label: desktop
                      ? '✦ On-Device Decision Model'
                      : '✦ Decision model',
                  selected: s.mode == SchedulerMode.decisionModel,
                  onTap: () => c.saveSettings(
                    s.copyWith(mode: SchedulerMode.decisionModel),
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 8),
        Text(
          s.mode == SchedulerMode.algorithm
              ? 'Tasks go in the earliest slot that breaks none of your rules, most important first.'
              : 'A small model on this device picks among the slots that break none of your rules, and learns from what you accept and choose.',
          style: TextStyle(
            fontSize: 11,
            height: 1.35,
            color: scheme.onSurfaceVariant,
          ),
        ),
        if (gate != null && gate.switchedOff)
          Container(
            width: double.infinity,
            margin: const EdgeInsets.only(top: 12),
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: dark ? amber950.withValues(alpha: 0.5) : amber50,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: dark ? amber800 : amber200),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Switched to the algorithm for now',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: dark ? amber100 : const Color(0xFF451A03),
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  'You rejected ${gate.rejected} of your last ${gate.total} proposals from the model.'
                  '${gate.retryAt == null ? '' : ' It is tried again on ${dayLabel(c.wall(gate.retryAt!))}, or whenever you choose.'}'
                  ' It then gets ${s.rejectionWindow} new proposals before it can be switched off again.',
                  style: TextStyle(
                    fontSize: 11,
                    height: 1.35,
                    color: dark ? amber300 : amber800,
                  ),
                ),
                const SizedBox(height: 8),
                FilledButton(
                  onPressed: c.tryModelAgain,
                  style: FilledButton.styleFrom(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 7,
                    ),
                    minimumSize: const Size(0, 32),
                  ),
                  child: const Text('Try the model again'),
                ),
              ],
            ),
          ),
        const SizedBox(height: 6),
        toggle(
          title: 'Learn from my choices',
          subtitle: desktop
              ? 'Trained locally in SQLite, never uploaded'
              : 'On-device SQLite model',
          value: s.learn,
          onChanged: (v) => c.saveSettings(s.copyWith(learn: v)),
        ),
        toggle(
          title: desktop ? 'Auto-fallback to algorithm' : 'Auto-fallback',
          subtitle: desktop
              ? 'Switch back if I reject most proposals'
              : 'Switch to algorithm on rejections',
          value: s.switchBackOnRejection,
          onChanged: (v) =>
              c.saveSettings(s.copyWith(switchBackOnRejection: v)),
        ),
        toggle(
          title: desktop ? 'Ask preferred times' : 'Ask preferred times',
          subtitle: desktop
              ? 'Prompt lightly when I untick a proposal'
              : 'Prompt lightly when unticking',
          value: s.askFeedback,
          onChanged: (v) => c.saveSettings(s.copyWith(askFeedback: v)),
        ),
        Padding(
          padding: const EdgeInsets.only(top: 2),
          child: Text(
            'After a rejection, at most ${s.maxQuestionsPerWeek} a week. You can always skip it.',
            style: TextStyle(fontSize: 10.5, color: scheme.onSurfaceVariant),
          ),
        ),
      ],
    );
  }
}

class _SegmentButton extends StatelessWidget {
  const _SegmentButton({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    final scheme = Theme.of(context).colorScheme;
    return Semantics(
      button: true,
      selected: selected,
      child: Material(
        color: selected
            ? (dark ? obsidian700 : Colors.white)
            : Colors.transparent,
        borderRadius: BorderRadius.circular(8),
        elevation: selected ? 1 : 0,
        shadowColor: Colors.black.withValues(alpha: 0.12),
        child: InkWell(
          borderRadius: BorderRadius.circular(8),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 7),
            child: Center(
              child: Text(
                label,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                  height: 1.15,
                  color: selected
                      ? (dark ? spruce200 : spruce700)
                      : scheme.onSurfaceVariant,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// The whole settings document as TOML, for editing by hand.
class ConfigPage extends StatefulWidget {
  const ConfigPage({super.key, this.embedded = false});

  final bool embedded;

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
    final body = ListView(
      padding: EdgeInsets.fromLTRB(
        widget.embedded ? 24 : 16,
        widget.embedded ? 24 : 12,
        widget.embedded ? 24 : 16,
        widget.embedded ? 32 : 96,
      ),
      children: [
        if (widget.embedded) ...[
          Text(
            'Advanced · config.toml',
            style: displayFont(
              size: 16,
              weight: FontWeight.w700,
            ).copyWith(color: scheme.onSurface),
          ),
          const SizedBox(height: 2),
          Text(
            'Direct local configuration file stored alongside SQLite.',
            style: TextStyle(color: scheme.onSurfaceVariant, fontSize: 12),
          ),
          const SizedBox(height: 12),
        ],
        Text(
          'Time slots, places, travel and calendars live in one TOML document. Edit it here, then save. A mistake never replaces your settings.',
          style: TextStyle(
            color: scheme.onSurfaceVariant,
            fontSize: 12,
            height: 1.35,
          ),
        ),
        const SizedBox(height: 12),
        TextField(
          controller: _toml,
          maxLines: 14,
          minLines: 10,
          style: const TextStyle(
            fontFamily: 'JetBrains Mono',
            fontSize: 11,
            height: 1.45,
            color: spruce200,
          ),
          decoration: InputDecoration(
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(16),
              borderSide: const BorderSide(color: obsidian700),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(16),
              borderSide: const BorderSide(color: obsidian700),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(16),
              borderSide: const BorderSide(color: spruce400, width: 1.5),
            ),
            labelText: 'Settings (TOML)',
            labelStyle: mono(context, size: 11).copyWith(color: slate400),
            floatingLabelStyle: mono(
              context,
              size: 11,
            ).copyWith(color: spruce300),
            filled: true,
            fillColor: obsidian900,
            contentPadding: const EdgeInsets.all(14),
          ),
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: FilledButton(
                onPressed: () => _saveToml(c),
                child: const Text('Save settings'),
              ),
            ),
            const SizedBox(width: 8),
            TextButton(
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
            child: Text(
              _tomlError!,
              style: TextStyle(color: scheme.error, fontSize: 11),
            ),
          ),
        for (final w in _tomlWarnings)
          Padding(
            padding: const EdgeInsets.only(top: 4),
            child: Text(
              w.toString(),
              style: TextStyle(color: scheme.onSurfaceVariant, fontSize: 11),
            ),
          ),
        if (_tomlWarnings.isEmpty)
          for (final w in c.settingsWarnings)
            Padding(
              padding: const EdgeInsets.only(top: 4),
              child: Text(
                w.toString(),
                style: TextStyle(color: scheme.onSurfaceVariant, fontSize: 11),
              ),
            ),
      ],
    );
    if (widget.embedded) return body;
    return Scaffold(
      appBar: AppBar(title: const Text('Settings (TOML)')),
      body: body,
    );
  }
}

/// Connecting to a Google account, and what the last sync did.
class _GoogleSection extends StatefulWidget {
  const _GoogleSection({this.desktop = false});

  final bool desktop;

  @override
  State<_GoogleSection> createState() => _GoogleSectionState();
}

class _GoogleSectionState extends State<_GoogleSection> {
  final _id = TextEditingController();
  final _secret = TextEditingController();

  static bool get _android =>
      !kIsWeb && defaultTargetPlatform == TargetPlatform.android;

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
    final dark = Theme.of(context).brightness == Brightness.dark;
    final scheme = Theme.of(context).colorScheme;
    final state = c.connection;
    final children = <Widget>[];

    if (c.signingIn) {
      children.addAll([
        const Row(
          children: [
            SizedBox(
              width: 18,
              height: 18,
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
      final email = state.email ?? 'your Google account';
      final initials = email.length >= 2
          ? email.substring(0, 2).toUpperCase()
          : 'G';
      children.addAll([
        Row(
          children: [
            Container(
              width: widget.desktop ? 40 : 32,
              height: widget.desktop ? 40 : 32,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: dark ? spruce900.withValues(alpha: 0.6) : spruce100,
              ),
              child: Text(
                initials,
                style: TextStyle(
                  fontSize: widget.desktop ? 13 : 11,
                  fontWeight: FontWeight.w700,
                  color: dark ? spruce200 : spruce700,
                ),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Signed in as $email',
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 1),
                  Text(
                    'Connected',
                    style: mono(
                      context,
                      size: 10.5,
                    ).copyWith(color: emerald600),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            FilledButton(
              onPressed: c.syncing ? null : c.syncNow,
              style: FilledButton.styleFrom(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 6,
                ),
                minimumSize: const Size(0, 30),
              ),
              child: const Text('Sync now'),
            ),
          ],
        ),
        if (c.lastSyncSummary != null)
          Padding(
            padding: const EdgeInsets.only(top: 8),
            child: Text(
              'Last sync: ${c.lastSyncSummary}.',
              style: TextStyle(fontSize: 11, color: scheme.onSurfaceVariant),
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
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w600,
            color: scheme.onSurface,
          ),
        ),
        const SizedBox(height: 6),
        Wrap(
          spacing: 6,
          runSpacing: 6,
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
            style: TextStyle(fontSize: 10.5, color: scheme.onSurfaceVariant),
          ),
        ),
        const SizedBox(height: 12),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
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
          style: TextStyle(
            color: scheme.onSurfaceVariant,
            fontSize: 11.5,
            height: 1.4,
          ),
        ),
        const SizedBox(height: 8),
        if (!state.hasClient) ...[
          const Text(
            'You need your own Google client, once. It takes a few minutes:',
            style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 4),
          const Text(
            '1. In Google Cloud Console, create a project and turn on the Google Calendar API.',
            style: TextStyle(fontSize: 11, height: 1.35),
          ),
          Text(
            kIsWeb
                ? '2. Under APIs and services, Credentials, create an OAuth client ID of the type Web application.'
                : _android
                ? '2. Under APIs and services, Credentials, create an OAuth client ID of the type Android. Use the package name io.github.the_yantra_project.sequencer and your signing key\'s SHA-1, then turn on Enable custom URI scheme under Advanced settings.'
                : '2. Under APIs and services, Credentials, create an OAuth client ID of the type Desktop app.',
            style: const TextStyle(fontSize: 11, height: 1.35),
          ),
          if (kIsWeb) ...[
            Text(
              '3. Add this address as an authorised JavaScript origin: ${Uri.base.origin}',
              style: const TextStyle(fontSize: 11, height: 1.35),
            ),
            const Text(
              '4. Paste its client ID here. There is no secret to paste. In a browser, signing in lasts about an hour, and then you sign in again. Your data stays.',
              style: TextStyle(fontSize: 11, height: 1.35),
            ),
          ] else if (_android)
            const Text(
              '3. Paste its client ID here. Android clients have no secret.',
              style: TextStyle(fontSize: 11, height: 1.35),
            )
          else
            const Text(
              '3. Paste its client ID and secret here. They stay on this device.',
              style: TextStyle(fontSize: 11, height: 1.35),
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
          if (!kIsWeb && !_android) ...[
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
          child: Text(
            c.syncError!,
            style: TextStyle(color: scheme.error, fontSize: 11),
          ),
        ),
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: children,
    );
  }
}
