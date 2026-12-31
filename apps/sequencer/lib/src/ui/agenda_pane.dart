import 'package:material_ui/material_ui.dart';
import 'package:sequencer_core/sequencer_core.dart';

import '../controller.dart';
import 'day_items.dart';
import 'format.dart';
import 'theme.dart';

DateTime _plain(LocalDate d) => DateTime(d.year, d.month, d.day);

/// The days that have something in them, one after another, across weeks.
class AgendaPane extends StatefulWidget {
  const AgendaPane({super.key});

  @override
  State<AgendaPane> createState() => _AgendaPaneState();
}

class _AgendaPaneState extends State<AgendaPane> {
  final Map<LocalDate, GlobalKey> _keys = {};
  final ScrollController _scroll = ScrollController();
  int _handled = -1;
  bool _asked = false;

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  void _scrollTo(AppController c) {
    final a = c.agenda;
    final want = c.agendaFocus;
    if (a == null || want == null) return;
    final days = a.days;
    if (days.isEmpty) return;
    final target = days.firstWhere(
      (d) => d.compareTo(want) >= 0,
      orElse: () => days.last,
    );
    final ctx = _keys[target]?.currentContext;
    if (ctx != null) {
      Scrollable.ensureVisible(
        ctx,
        alignment: 0,
        duration: const Duration(milliseconds: 200),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = AppScope.of(context);
    final dark = Theme.of(context).brightness == Brightness.dark;
    final s = Theme.of(context).colorScheme;
    final a = c.agenda;
    if (a == null) {
      if (!_asked) {
        _asked = true;
        WidgetsBinding.instance.addPostFrameCallback((_) => c.focusAgenda());
      }
      return const Center(child: CircularProgressIndicator());
    }
    if (_handled != c.agendaFocusTick) {
      _handled = c.agendaFocusTick;
      WidgetsBinding.instance.addPostFrameCallback((_) => _scrollTo(c));
    }
    final today = _plain(c.today);
    final days = a.days;
    _keys.removeWhere((k, _) => !days.contains(k));
    final divider = dark ? const Color(0xFF1E2926) : const Color(0xFFE8E5DC);
    return LayoutBuilder(
      builder: (context, box) => SingleChildScrollView(
        controller: _scroll,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Align(
              alignment: Alignment.centerLeft,
              child: TextButton(
                onPressed: () => c.extendAgenda(later: false),
                child: Text('Show earlier than ${dayLabel(_plain(a.from))}'),
              ),
            ),
            if (days.isEmpty)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 32),
                child: Center(
                  child: Text(
                    'Nothing planned yet. Add a task and press Schedule.',
                    style: TextStyle(color: s.onSurfaceVariant),
                  ),
                ),
              ),
            for (final d in days)
              Padding(
                key: _keys.putIfAbsent(d, GlobalKey.new),
                padding: const EdgeInsets.only(top: 8),
                child: Builder(
                  builder: (context) {
                    final date = _plain(d);
                    final isToday = date == today;
                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Row(
                          children: [
                            Flexible(
                              child: Text(
                                '${dayLabel(date)}${isToday ? ' · today' : ''}',
                                overflow: TextOverflow.ellipsis,
                                style:
                                    displayFont(
                                      size: 12,
                                      weight: FontWeight.w700,
                                    ).copyWith(
                                      color: isToday
                                          ? (dark
                                                ? const Color(0xFF72C7B0)
                                                : const Color(0xFF095548))
                                          : (dark
                                                ? const Color(0xFF94A3B8)
                                                : const Color(0xFF475569)),
                                    ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Container(height: 1, color: divider),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        for (final b in a.on(d)) DayItemTile(b),
                      ],
                    );
                  },
                ),
              ),
            Align(
              alignment: Alignment.centerLeft,
              child: TextButton(
                onPressed: () => c.extendAgenda(later: true),
                child: Text(
                  'Show later than ${dayLabel(_plain(a.to.addDays(-1)))}',
                ),
              ),
            ),
            SizedBox(height: box.maxHeight > 200 ? box.maxHeight - 120 : 72),
          ],
        ),
      ),
    );
  }
}
