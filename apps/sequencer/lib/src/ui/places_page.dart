import 'package:material_ui/material_ui.dart';
import 'package:sequencer_core/sequencer_core.dart';

import '../controller.dart';
import 'theme.dart';

String _providerName(TravelProvider p) => switch (p) {
  TravelProvider.google => 'Google Maps',
  TravelProvider.osm => 'OpenStreetMap',
  TravelProvider.off => 'Off',
};

String placesSummary(Settings s) =>
    '${s.places.length} ${s.places.length == 1 ? 'place' : 'places'} · travel times: ${_providerName(s.travelProvider)}';

class PlacesPage extends StatelessWidget {
  const PlacesPage({super.key, this.embedded = false});

  final bool embedded;

  @override
  Widget build(BuildContext context) {
    final c = AppScope.of(context);
    final s = c.settings;
    final dark = Theme.of(context).brightness == Brightness.dark;
    final scheme = Theme.of(context).colorScheme;

    Future<void> save(List<PlaceSetting> places) =>
        c.saveSettings(s.copyWith(places: places));

    Future<void> edit(int? index) async {
      final result = await showPlaceEditor(
        context,
        initial: index == null ? null : s.places[index],
        takenNames: {
          for (var i = 0; i < s.places.length; i++)
            if (i != index) s.places[i].name.toLowerCase(),
        },
      );
      if (result == null) return;
      final next = [...s.places];
      if (index == null) {
        next.add(result);
      } else {
        next[index] = result;
      }
      await save(next);
    }

    final content = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Places & Travel',
                    style: displayFont(size: 16, weight: FontWeight.w700)
                        .copyWith(color: scheme.onSurface),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    'Locations bound to contexts and travel routing.',
                    style: TextStyle(
                      color: scheme.onSurfaceVariant,
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            FilledButton.icon(
              onPressed: () => edit(null),
              icon: const Icon(Icons.add, size: 15),
              label: const Text('Add place'),
              style: FilledButton.styleFrom(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 8,
                ),
                minimumSize: const Size(0, 32),
                textStyle: const TextStyle(
                  fontFamily: 'Inter',
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        Text(
          'Name the places you go to. A task can say where it happens with loc:gym. A context can also send its tasks to a place, so every @work task goes to the office. The first place is the default, used when a task names none.',
          style: TextStyle(
            color: scheme.onSurfaceVariant,
            fontSize: 12,
            height: 1.4,
          ),
        ),
        const SizedBox(height: 14),
        for (var i = 0; i < s.places.length; i++)
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: Material(
              color: dark ? obsidian900 : Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
                side: BorderSide(color: dark ? obsidian800 : paper200),
              ),
              clipBehavior: Clip.antiAlias,
              child: InkWell(
                onTap: () => edit(i),
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(14, 12, 4, 12),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              i == 0
                                  ? '${s.places[i].name} · default'
                                  : s.places[i].name,
                              style: TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w600,
                                color: scheme.onSurface,
                              ),
                            ),
                            const SizedBox(height: 3),
                            Text(
                              [
                                s.places[i].address.isEmpty
                                    ? 'No address yet'
                                    : s.places[i].address,
                                if (s.places[i].address.isNotEmpty &&
                                    s.travelProvider != TravelProvider.off)
                                  c.placeLocated[s.places[i].name] == true
                                      ? 'found on the map'
                                      : 'not found on the map yet',
                                if (s.places[i].contexts.isNotEmpty)
                                  'for ${s.places[i].contexts.map((x) => '@$x').join(' ')}',
                              ].join(' · '),
                              style: TextStyle(
                                fontSize: 11.5,
                                color: scheme.onSurfaceVariant,
                                height: 1.3,
                              ),
                            ),
                            if (s.places[i].contexts.isNotEmpty) ...[
                              const SizedBox(height: 4),
                              Text(
                                s.places[i].contexts
                                    .map((x) => '@$x')
                                    .join(' '),
                                style: mono(context, size: 10.5).copyWith(
                                  color: dark ? indigo300 : indigo700,
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                      PopupMenuButton<String>(
                        tooltip: 'More for ${s.places[i].name}',
                        icon: Icon(
                          Icons.more_vert,
                          size: 18,
                          color: slate400,
                        ),
                        onSelected: (v) {
                          if (v == 'default') {
                            final next = [...s.places];
                            next.insert(0, next.removeAt(i));
                            save(next);
                          } else if (v == 'delete') {
                            save([...s.places]..removeAt(i));
                          }
                        },
                        itemBuilder: (_) => [
                          if (i != 0)
                            const PopupMenuItem(
                              value: 'default',
                              child: Text('Make default'),
                            ),
                          PopupMenuItem(
                            value: 'delete',
                            enabled: s.places.length > 1,
                            child: const Text('Delete'),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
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
                'Travel Routing Provider',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: scheme.onSurface,
                ),
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  for (final p in TravelProvider.values) ...[
                    if (p != TravelProvider.values.first)
                      const SizedBox(width: 6),
                    Expanded(
                      child: _ProviderButton(
                        label: _providerName(p),
                        selected: s.travelProvider == p,
                        onTap: () =>
                            c.saveSettings(s.copyWith(travelProvider: p)),
                      ),
                    ),
                  ],
                ],
              ),
              const SizedBox(height: 12),
              Text(
                switch (s.travelProvider) {
                  TravelProvider.osm =>
                    'Addresses are looked up and trips timed with OpenStreetMap. Only the addresses of your places are sent, never your tasks or calendar. It covers driving, walking and cycling. Public transport trips stay estimates.',
                  TravelProvider.google =>
                    'Addresses are looked up and trips timed with Google Maps, including public transport, using your own key. Only the addresses of your places are sent, never your tasks or calendar. Google may charge for use under your own plan.',
                  TravelProvider.off =>
                    'With travel times off, trips between places use rough estimates.',
                },
                style: TextStyle(
                  color: scheme.onSurfaceVariant,
                  fontSize: 11.5,
                  height: 1.4,
                ),
              ),
              const SizedBox(height: 12),
              InputDecorator(
                decoration: const InputDecoration(
                  labelText: 'How I usually travel',
                  border: OutlineInputBorder(),
                  isDense: true,
                ),
                child: DropdownButtonHideUnderline(
                  child: DropdownButton<int>(
                    isExpanded: true,
                    isDense: true,
                    value: s.defaultTravelMode,
                    items: [
                      for (var i = 0; i < travelModes.length; i++)
                        DropdownMenuItem(
                          value: i,
                          child: Text(
                            travelModes[i][0].toUpperCase() +
                                travelModes[i].substring(1),
                          ),
                        ),
                    ],
                    onChanged: (v) => v == null
                        ? null
                        : c.saveSettings(s.copyWith(defaultTravelMode: v)),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              _NumberField(
                key: ValueKey('ask${s.askOverMin}'),
                label: 'Ask me before planning a trip longer than (minutes)',
                value: s.askOverMin,
                min: 15,
                max: 600,
                onValid: (v) =>
                    c.saveSettings(s.copyWith(askOverMin: v)),
              ),
              if (s.travelProvider == TravelProvider.google) ...[
                const SizedBox(height: 12),
                const _GoogleKeyField(),
              ],
              if (s.travelProvider != TravelProvider.off) ...[
                const SizedBox(height: 12),
                Align(
                  alignment: Alignment.centerLeft,
                  child: FilledButton(
                    onPressed: c.travelRefreshing
                        ? null
                        : () => c.refreshTravel(force: true),
                    child: Text(
                      c.travelRefreshing
                          ? 'Updating…'
                          : 'Update travel times now',
                    ),
                  ),
                ),
                if (c.travelMessage != null)
                  Padding(
                    padding: const EdgeInsets.only(top: 8),
                    child: Text(
                      c.travelMessage!,
                      style: TextStyle(
                        color: scheme.onSurfaceVariant,
                        fontSize: 11.5,
                      ),
                    ),
                  ),
              ],
              if (s.travelProvider == TravelProvider.osm) ...[
                const SizedBox(height: 12),
                _UrlField(
                  key: ValueKey('r${s.osmRoutingUrl}'),
                  label: 'Routing server (OSRM or Valhalla)',
                  value: s.osmRoutingUrl,
                  onValid: (v) =>
                      c.saveSettings(s.copyWith(osmRoutingUrl: v)),
                ),
                const SizedBox(height: 12),
                _UrlField(
                  key: ValueKey('g${s.osmGeocodingUrl}'),
                  label: 'Address search server (Nominatim)',
                  value: s.osmGeocodingUrl,
                  onValid: (v) =>
                      c.saveSettings(s.copyWith(osmGeocodingUrl: v)),
                ),
              ],
            ],
          ),
        ),
      ],
    );

    final list = ListView(
      padding: EdgeInsets.fromLTRB(
        embedded ? 24 : 16,
        embedded ? 24 : 12,
        embedded ? 24 : 16,
        embedded ? 32 : 96,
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

    if (embedded) return list;

    return Scaffold(
      appBar: AppBar(title: const Text('Places and travel')),
      body: list,
    );
  }
}

class _ProviderButton extends StatelessWidget {
  const _ProviderButton({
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
    return Material(
      color: selected
          ? spruce600
          : (dark ? obsidian850 : paper50),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(
          color: selected
              ? spruce600
              : (dark ? obsidian700 : paper200),
        ),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 9),
          child: Center(
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                label,
                maxLines: 1,
                style: TextStyle(
                  fontSize: 11.5,
                  fontWeight: FontWeight.w600,
                  color: selected ? Colors.white : scheme.onSurfaceVariant,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// A whole number that is saved when it is valid and the field is submitted.
class _NumberField extends StatefulWidget {
  const _NumberField({
    super.key,
    required this.label,
    required this.value,
    required this.min,
    required this.max,
    required this.onValid,
  });

  final String label;
  final int value;
  final int min;
  final int max;
  final void Function(int) onValid;

  @override
  State<_NumberField> createState() => _NumberFieldState();
}

class _NumberFieldState extends State<_NumberField> {
  late final TextEditingController _c = TextEditingController(
    text: '${widget.value}',
  );
  String? _error;

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  void _check(String v, {bool save = false}) {
    final n = int.tryParse(v.trim());
    final ok = n != null && n >= widget.min && n <= widget.max;
    setState(
      () => _error = ok
          ? null
          : 'Enter a whole number from ${widget.min} to ${widget.max}.',
    );
    if (ok && save && n != widget.value) widget.onValid(n);
  }

  @override
  Widget build(BuildContext context) => TextField(
    controller: _c,
    keyboardType: TextInputType.number,
    onChanged: _check,
    onSubmitted: (v) => _check(v, save: true),
    onTapOutside: (_) => _check(_c.text, save: true),
    decoration: InputDecoration(
      labelText: widget.label,
      errorText: _error,
      border: const OutlineInputBorder(),
      isDense: true,
    ),
  );
}

class _UrlField extends StatefulWidget {
  const _UrlField({
    super.key,
    required this.label,
    required this.value,
    required this.onValid,
  });

  final String label;
  final String value;
  final void Function(String) onValid;

  @override
  State<_UrlField> createState() => _UrlFieldState();
}

class _UrlFieldState extends State<_UrlField> {
  late final TextEditingController _c = TextEditingController(
    text: widget.value,
  );
  String? _error;

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  void _check(String v, {bool save = false}) {
    final t = v.trim();
    final u = Uri.tryParse(t);
    final ok =
        t.isEmpty ||
        (u != null &&
            (u.scheme == 'http' || u.scheme == 'https') &&
            u.host.isNotEmpty);
    setState(() => _error = ok ? null : 'Start with http:// or https://');
    if (ok && save && t != widget.value) widget.onValid(t);
  }

  @override
  Widget build(BuildContext context) => TextField(
    controller: _c,
    keyboardType: TextInputType.url,
    onChanged: _check,
    onSubmitted: (v) => _check(v, save: true),
    onTapOutside: (_) => _check(_c.text, save: true),
    decoration: InputDecoration(
      labelText: widget.label,
      hintText: 'Leave empty for the public server',
      errorText: _error,
      border: const OutlineInputBorder(),
      isDense: true,
    ),
  );
}

/// A form for one place. Returns it, or null when cancelled.
Future<PlaceSetting?> showPlaceEditor(
  BuildContext context, {
  PlaceSetting? initial,
  required Set<String> takenNames,
}) => showModalBottomSheet<PlaceSetting>(
  context: context,
  isScrollControlled: true,
  showDragHandle: true,
  builder: (_) => _PlaceEditor(initial: initial, takenNames: takenNames),
);

class _PlaceEditor extends StatefulWidget {
  const _PlaceEditor({this.initial, required this.takenNames});

  final PlaceSetting? initial;
  final Set<String> takenNames;

  @override
  State<_PlaceEditor> createState() => _PlaceEditorState();
}

class _PlaceEditorState extends State<_PlaceEditor> {
  late final TextEditingController _name = TextEditingController(
    text: widget.initial?.name ?? '',
  );
  late final TextEditingController _address = TextEditingController(
    text: widget.initial?.address ?? '',
  );
  late final TextEditingController _contexts = TextEditingController(
    text: widget.initial?.contexts.map((c) => '@$c').join(' ') ?? '',
  );

  @override
  void dispose() {
    _name.dispose();
    _address.dispose();
    _contexts.dispose();
    super.dispose();
  }

  List<String> get _contextList => [
    for (final w in _contexts.text.split(RegExp(r'[\s,]+')))
      if (w.replaceFirst('@', '').trim().isNotEmpty)
        w.replaceFirst('@', '').trim().toLowerCase(),
  ];

  String? get _problem {
    final n = _name.text.trim();
    if (n.isEmpty) return 'Give the place a name.';
    if (widget.takenNames.contains(n.toLowerCase())) {
      return 'You already have a place called $n.';
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final problem = _problem;
    return Padding(
      padding: EdgeInsets.fromLTRB(
        16,
        0,
        16,
        16 + MediaQuery.viewInsetsOf(context).bottom,
      ),
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              widget.initial == null ? 'New place' : 'Edit place',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _name,
              onChanged: (_) => setState(() {}),
              decoration: const InputDecoration(
                labelText: 'Name',
                hintText: 'Gym',
                border: OutlineInputBorder(),
                isDense: true,
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _address,
              decoration: const InputDecoration(
                labelText: 'Address',
                helperText: 'Needed to work out travel times',
                border: OutlineInputBorder(),
                isDense: true,
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _contexts,
              onChanged: (_) => setState(() {}),
              decoration: const InputDecoration(
                labelText: 'Tasks with these contexts go here',
                hintText: '@work @admin',
                border: OutlineInputBorder(),
                isDense: true,
              ),
            ),
            if (problem != null && _name.text.isNotEmpty)
              Padding(
                padding: const EdgeInsets.only(top: 12),
                child: Text(problem, style: TextStyle(color: scheme.error)),
              ),
            const SizedBox(height: 16),
            Wrap(
              alignment: WrapAlignment.end,
              spacing: 8,
              children: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('Cancel'),
                ),
                FilledButton(
                  onPressed: problem == null
                      ? () => Navigator.pop(
                          context,
                          PlaceSetting(
                            name: _name.text.trim(),
                            address: _address.text.trim(),
                            contexts: _contextList,
                            extra: widget.initial?.extra ?? const {},
                          ),
                        )
                      : null,
                  child: const Text('Save place'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// Where the user's own Google Maps key is entered. The key goes straight to
/// the platform's secret storage and is never shown again.
class _GoogleKeyField extends StatefulWidget {
  const _GoogleKeyField();

  @override
  State<_GoogleKeyField> createState() => _GoogleKeyFieldState();
}

class _GoogleKeyFieldState extends State<_GoogleKeyField> {
  final _text = TextEditingController();

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  Future<void> _save(AppController c) async {
    await c.saveGoogleKey(_text.text);
    _text.clear();
  }

  @override
  Widget build(BuildContext context) {
    final c = AppScope.of(context);
    final scheme = Theme.of(context).colorScheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        TextField(
          controller: _text,
          obscureText: true,
          enableSuggestions: false,
          autocorrect: false,
          decoration: InputDecoration(
            labelText: c.googleKeySaved
                ? 'Google Maps key (a key is saved; enter a new one to replace it)'
                : 'Google Maps key',
            helperText: 'Kept in this device\'s secure storage, never in the settings or the database. Turn on the Geocoding API and the Routes API for it.',
            helperMaxLines: 3,
            border: const OutlineInputBorder(),
          ),
          onSubmitted: (_) => _save(c),
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 4,
          children: [
            FilledButton.tonal(
              onPressed: () => _save(c),
              child: const Text('Save key'),
            ),
            if (c.googleKeySaved)
              OutlinedButton(
                onPressed: c.removeGoogleKey,
                child: const Text('Remove key'),
              ),
          ],
        ),
        if (!c.googleKeySaved)
          Padding(
            padding: const EdgeInsets.only(top: 8),
            child: Text(
              'No key yet, so trips use estimates.',
              style: TextStyle(color: scheme.onSurfaceVariant),
            ),
          ),
      ],
    );
  }
}
