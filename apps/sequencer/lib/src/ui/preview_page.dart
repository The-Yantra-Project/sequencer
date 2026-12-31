import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:sequencer_app/sequencer_app.dart';
import 'package:sequencer_core/sequencer_core.dart';

import '../controller.dart';
import 'format.dart';
import 'theme.dart';

/// Asks which time the user would have preferred, and records the answer.
Future<void> showFeedbackQuestion(
  BuildContext context,
  AppController c,
  FeedbackPrompt prompt,
) async {
  final picked = await showDialog<FeedbackOption?>(
    context: context,
    builder: (context) {
      final dark = Theme.of(context).brightness == Brightness.dark;
      final scheme = Theme.of(context).colorScheme;
      return Dialog(
        insetPadding: const EdgeInsets.all(20),
        backgroundColor: dark ? obsidian900 : Colors.white,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(24),
          side: BorderSide(color: dark ? obsidian700 : paper200),
        ),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 448),
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  '✦ ON-DEVICE LEARNING',
                  style: mono(context, size: 10.5, weight: FontWeight.w700)
                      .copyWith(
                        letterSpacing: 0.6,
                        color: dark ? spruce300 : spruce700,
                      ),
                ),
                const SizedBox(height: 12),
                Text(
                  'Which time would you have preferred for "${prompt.taskText}"?',
                  style: displayFont(
                    size: 14,
                    weight: FontWeight.w700,
                  ).copyWith(color: scheme.onSurface),
                ),
                const SizedBox(height: 12),
                Text(
                  '"${prompt.taskText}" was planned for ${chunkLabel(c, prompt.rejected)}, and you turned it down.',
                  style: TextStyle(
                    fontSize: 11,
                    color: scheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 12),
                for (final o in prompt.options)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: Material(
                      color: dark ? obsidian800 : paper100,
                      borderRadius: BorderRadius.circular(12),
                      child: InkWell(
                        borderRadius: BorderRadius.circular(12),
                        onTap: () => Navigator.pop(context, o),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 10,
                          ),
                          child: Text(
                            chunkLabel(c, o.chunk),
                            style: mono(
                              context,
                              size: 12,
                            ).copyWith(color: scheme.onSurface),
                          ),
                        ),
                      ),
                    ),
                  ),
                const SizedBox(height: 4),
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('None of these'),
                ),
              ],
            ),
          ),
        ),
      );
    },
  );
  await c.env.feedback.answer(prompt, picked, now: c.env.now());
}

/// What the plan would change, with a tick for each change.
class PreviewPage extends StatefulWidget {
  const PreviewPage({super.key, required this.session});

  final PreviewSession session;

  @override
  State<PreviewPage> createState() => _PreviewPageState();
}

class _PreviewPageState extends State<PreviewPage> {
  bool _busy = false;
  String? _error;

  PreviewSession get s => widget.session;

  Future<void> _run(Future<void> Function() body) async {
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await body();
    } on Object catch (e) {
      if (mounted) setState(() => _error = '$e');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _toggle(String id, bool ticked) => _run(() async {
    s.setTicked(id, ticked);
    await s.revise();
  });

  Future<void> _apply() async {
    final c = AppScope.of(context);
    final nav = Navigator.of(context);
    final messenger = ScaffoldMessenger.of(context);
    FeedbackPrompt? prompt;
    var count = 0;
    await _run(() async {
      final r = await s.apply();
      prompt = r.prompt;
      count =
          r.applied.placed +
          r.applied.split +
          r.applied.moved +
          r.applied.pushed;
    });
    if (_error != null || !mounted) return;
    await c.load();
    unawaited(c.syncNow());
    nav.pop();
    messenger.showSnackBar(
      SnackBar(
        content: Text(
          count == 1 ? 'Applied 1 change' : 'Applied $count changes',
        ),
      ),
    );
    final p = prompt;
    final navContext = nav.context;
    if (p != null && navContext.mounted) {
      await showFeedbackQuestion(navContext, c, p);
    }
  }

  Future<void> _discard() async {
    final c = AppScope.of(context);
    final nav = Navigator.of(context);
    FeedbackPrompt? prompt;
    await _run(() async {
      prompt = (await s.discard()).prompt;
    });
    if (_error != null || !mounted) return;
    await c.load();
    nav.pop();
    final p = prompt;
    final navContext = nav.context;
    if (p != null && navContext.mounted) {
      await showFeedbackQuestion(navContext, c, p);
    }
  }

  Future<void> _answerTrip(TravelKey key, TravelPolicy policy) async {
    var minutes = 60;
    if (policy == TravelPolicy.fixed) {
      final entered = await showDialog<int>(
        context: context,
        builder: (context) {
          final text = TextEditingController(text: '60');
          return AlertDialog(
            title: const Text('How many minutes should be reserved?'),
            content: TextField(
              controller: text,
              keyboardType: TextInputType.number,
              autofocus: true,
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('Cancel'),
              ),
              FilledButton(
                onPressed: () =>
                    Navigator.pop(context, int.tryParse(text.text)),
                child: const Text('Reserve'),
              ),
            ],
          );
        },
      );
      if (entered == null || entered <= 0) return;
      minutes = entered;
    }
    await _run(() async {
      await s.answerTravel(key, policy, fixedMinutes: minutes);
    });
  }

  @override
  Widget build(BuildContext context) {
    final c = AppScope.of(context);
    final scheme = Theme.of(context).colorScheme;
    final plan = s.plan;
    final changes = s.changes;
    final ticked = changes.where((x) => s.isTicked(x.taskId)).length;
    final places = c.settings.places;
    String place(int i) =>
        i >= 0 && i < places.length ? places[i].name : 'place ${i + 1}';

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop && !_busy) _discard();
      },
      child: LayoutBuilder(
        builder: (context, box) {
          final wide = box.maxWidth >= 840;
          final dark = Theme.of(context).brightness == Brightness.dark;
          final border = dark ? obsidian800 : paper200;

          final tripCards = [
            for (final key in plan.pendingTravel)
              _TripQuestionCard(
                title:
                    '${place(key.from)} → ${place(key.to)} by ${travelModes[key.mode]} takes longer than your limit of ${c.settings.askOverMin} minutes.',
                compact: !wide,
                busy: _busy,
                onFull: () => _answerTrip(key, TravelPolicy.full),
                onFixed: () => _answerTrip(key, TravelPolicy.fixed),
                onNone: () => _answerTrip(key, TravelPolicy.none),
              ),
          ];

          final diffCards = [
            for (final ch in changes) _diffCard(context, c, ch, wide),
          ];

          final notes = <Widget>[
            if (plan.chooser == ChooserUsed.algorithmAfterRejections)
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Text(
                  'This plan used the algorithm, because the model was switched off after you rejected most of its proposals.',
                  style: TextStyle(
                    fontSize: 11,
                    color: scheme.onSurfaceVariant,
                  ),
                ),
              ),
            if (_error != null)
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Text(
                  _error!,
                  style: TextStyle(color: scheme.error, fontSize: 11),
                ),
              ),
            if (plan.travelChanges.added.isNotEmpty ||
                plan.travelChanges.removed.isNotEmpty ||
                plan.warnings.isNotEmpty ||
                plan.problems.any((p) => p.blocking))
              _NotesCard(
                compact: !wide,
                children: [
                  if (plan.travelChanges.added.isNotEmpty ||
                      plan.travelChanges.removed.isNotEmpty) ...[
                    Text(
                      'Travel & Notes',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: scheme.onSurface,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'Travel: ${plan.travelChanges.added.length} added, ${plan.travelChanges.removed.length} removed.',
                      style: TextStyle(
                        fontSize: wide ? 12 : 11,
                        fontWeight: FontWeight.w600,
                        color: scheme.onSurface,
                      ),
                    ),
                    for (final t in plan.travelChanges.added)
                      Padding(
                        padding: const EdgeInsets.only(top: 4),
                        child: Text(
                          '${timeLabel(c.wall(t.start))}: ${t.minutes} min by ${travelModes[t.mode.clamp(0, travelModes.length - 1)]}, ${t.source == TravelSource.estimate ? 'estimated' : 'from the map'}',
                          style: TextStyle(
                            fontSize: wide ? 12 : 11,
                            color: dark ? slate300 : slate600,
                          ),
                        ),
                      ),
                  ],
                  if (plan.warnings.isNotEmpty ||
                      plan.problems.any((p) => p.blocking)) ...[
                    if (plan.travelChanges.added.isNotEmpty ||
                        plan.travelChanges.removed.isNotEmpty)
                      const SizedBox(height: 10),
                    Text(
                      'Things to know',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: scheme.onSurface,
                      ),
                    ),
                    const SizedBox(height: 6),
                    for (final w in plan.warnings)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 3),
                        child: Text(
                          '• ${c.titleOf(w.itemId)}: ${w.message}',
                          style: TextStyle(
                            fontSize: wide ? 12 : 11,
                            color: dark ? slate300 : slate600,
                          ),
                        ),
                      ),
                    for (final p in plan.problems.where((p) => p.blocking))
                      Padding(
                        padding: const EdgeInsets.only(bottom: 3),
                        child: Text(
                          '• ${c.titleOf(p.taskId)} was left out: ${p.messages.join(', ')}',
                          style: TextStyle(
                            fontSize: wide ? 12 : 11,
                            color: scheme.error,
                          ),
                        ),
                      ),
                  ],
                ],
              ),
          ];

          final applyLabel = ticked == 1
              ? 'Apply 1 change'
              : 'Apply $ticked changes';
          final canApply =
              !_busy &&
              !plan.blocked &&
              (changes.isNotEmpty ||
                  plan.travelChanges.added.isNotEmpty ||
                  plan.travelChanges.removed.isNotEmpty);

          if (wide) {
            return Scaffold(
              backgroundColor: Colors.black.withValues(alpha: 0.35),
              body: SafeArea(
                child: Center(
                  child: Padding(
                    padding: const EdgeInsets.all(20),
                    child: ConstrainedBox(
                      constraints: BoxConstraints(
                        maxWidth: 768,
                        maxHeight: box.maxHeight * 0.9,
                      ),
                      child: Container(
                        decoration: BoxDecoration(
                          color: dark ? obsidian950 : paper50,
                          borderRadius: BorderRadius.circular(24),
                          border: Border.all(
                            color: dark ? obsidian700 : paper200,
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withValues(
                                alpha: dark ? 0.55 : 0.22,
                              ),
                              blurRadius: 40,
                              offset: const Offset(0, 18),
                            ),
                          ],
                        ),
                        clipBehavior: Clip.antiAlias,
                        child: Column(
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 24,
                                vertical: 16,
                              ),
                              decoration: BoxDecoration(
                                color: dark ? obsidian900 : Colors.white,
                                border: Border(
                                  bottom: BorderSide(color: border),
                                ),
                              ),
                              child: Row(
                                children: [
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 10,
                                      vertical: 4,
                                    ),
                                    decoration: BoxDecoration(
                                      color: dark
                                          ? spruce900.withValues(alpha: 0.6)
                                          : spruce100,
                                      borderRadius: BorderRadius.circular(99),
                                    ),
                                    child: Text(
                                      'DRY RUN',
                                      style:
                                          mono(
                                            context,
                                            size: 10,
                                            weight: FontWeight.w700,
                                          ).copyWith(
                                            color: dark ? spruce200 : spruce700,
                                          ),
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          'Review the plan',
                                          style:
                                              displayFont(
                                                size: 16,
                                                weight: FontWeight.w800,
                                              ).copyWith(
                                                height: 1.0,
                                                color: scheme.onSurface,
                                              ),
                                        ),
                                        const SizedBox(height: 3),
                                        Text(
                                          'Nothing is written to Google Calendar until you click Apply.',
                                          style: TextStyle(
                                            fontSize: 12,
                                            color: scheme.onSurfaceVariant,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  Tooltip(
                                    message: 'Not now',
                                    child: Material(
                                      color: Colors.transparent,
                                      shape: const CircleBorder(),
                                      child: InkWell(
                                        customBorder: const CircleBorder(),
                                        onTap: _busy ? null : _discard,
                                        child: Padding(
                                          padding: const EdgeInsets.all(8),
                                          child: Icon(
                                            Icons.close,
                                            size: 16,
                                            color: scheme.onSurfaceVariant,
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            if (_busy)
                              const LinearProgressIndicator(minHeight: 2),
                            Expanded(
                              child: SingleChildScrollView(
                                padding: const EdgeInsets.all(24),
                                child: Row(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Expanded(
                                      flex: 7,
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.stretch,
                                        children: [
                                          for (
                                            var i = 0;
                                            i < diffCards.length;
                                            i++
                                          ) ...[
                                            if (i > 0)
                                              const SizedBox(height: 12),
                                            diffCards[i],
                                          ],
                                        ],
                                      ),
                                    ),
                                    const SizedBox(width: 20),
                                    Expanded(
                                      flex: 5,
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.stretch,
                                        children: [
                                          for (
                                            var i = 0;
                                            i < tripCards.length;
                                            i++
                                          ) ...[
                                            if (i > 0)
                                              const SizedBox(height: 12),
                                            tripCards[i],
                                          ],
                                          if (tripCards.isNotEmpty &&
                                              notes.isNotEmpty)
                                            const SizedBox(height: 16),
                                          if (tripCards.isEmpty &&
                                              notes.isNotEmpty)
                                            const SizedBox(height: 0),
                                          ...notes,
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 24,
                                vertical: 16,
                              ),
                              decoration: BoxDecoration(
                                color: dark ? obsidian900 : Colors.white,
                                border: Border(top: BorderSide(color: border)),
                              ),
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.end,
                                children: [
                                  TextButton(
                                    onPressed: _busy ? null : _discard,
                                    style: TextButton.styleFrom(
                                      foregroundColor: dark
                                          ? slate300
                                          : slate600,
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 16,
                                        vertical: 10,
                                      ),
                                    ),
                                    child: const Text('Not now'),
                                  ),
                                  const SizedBox(width: 12),
                                  FilledButton(
                                    onPressed: canApply ? _apply : null,
                                    style: FilledButton.styleFrom(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 24,
                                        vertical: 12,
                                      ),
                                      textStyle: displayFont(
                                        size: 12,
                                        weight: FontWeight.w700,
                                      ),
                                    ),
                                    child: Text(applyLabel),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            );
          }

          return Scaffold(
            backgroundColor: dark ? obsidian950 : paper50,
            body: Column(
              children: [
                Container(
                  decoration: BoxDecoration(
                    color: dark ? obsidian900 : Colors.white,
                    border: Border(bottom: BorderSide(color: border)),
                  ),
                  child: SafeArea(
                    bottom: false,
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
                      child: Row(
                        children: [
                          Tooltip(
                            message: 'Not now',
                            child: Material(
                              color: Colors.transparent,
                              shape: const CircleBorder(),
                              child: InkWell(
                                customBorder: const CircleBorder(),
                                onTap: _busy ? null : _discard,
                                child: SizedBox(
                                  width: 32,
                                  height: 32,
                                  child: Icon(
                                    Icons.close,
                                    size: 16,
                                    color: scheme.onSurfaceVariant,
                                  ),
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Review the plan',
                                  style:
                                      displayFont(
                                        size: 14,
                                        weight: FontWeight.w800,
                                      ).copyWith(
                                        height: 1.1,
                                        color: scheme.onSurface,
                                      ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  'DRY RUN · CALENDAR UNTOUCHED',
                                  style: mono(context, size: 10).copyWith(
                                    color: dark ? spruce300 : spruce700,
                                    letterSpacing: 0.4,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                if (_busy) const LinearProgressIndicator(minHeight: 2),
                Expanded(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        for (var i = 0; i < tripCards.length; i++) ...[
                          if (i > 0) const SizedBox(height: 12),
                          tripCards[i],
                        ],
                        if (tripCards.isNotEmpty && diffCards.isNotEmpty)
                          const SizedBox(height: 12),
                        for (var i = 0; i < diffCards.length; i++) ...[
                          if (i > 0) const SizedBox(height: 12),
                          diffCards[i],
                        ],
                        if (notes.isNotEmpty && diffCards.isNotEmpty)
                          const SizedBox(height: 12),
                        if (notes.isNotEmpty &&
                            tripCards.isNotEmpty &&
                            diffCards.isEmpty)
                          const SizedBox(height: 12),
                        ...notes,
                      ],
                    ),
                  ),
                ),
                Container(
                  decoration: BoxDecoration(
                    color: dark ? obsidian900 : Colors.white,
                    border: Border(top: BorderSide(color: border)),
                  ),
                  child: SafeArea(
                    top: false,
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
                      child: Row(
                        children: [
                          TextButton(
                            onPressed: _busy ? null : _discard,
                            style: TextButton.styleFrom(
                              foregroundColor: dark ? slate400 : slate500,
                              padding: const EdgeInsets.symmetric(
                                horizontal: 14,
                                vertical: 10,
                              ),
                            ),
                            child: const Text('Not now'),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: FilledButton(
                              onPressed: canApply ? _apply : null,
                              style: FilledButton.styleFrom(
                                padding: const EdgeInsets.symmetric(
                                  vertical: 11,
                                ),
                                textStyle: displayFont(
                                  size: 12,
                                  weight: FontWeight.w700,
                                ),
                              ),
                              child: Text(applyLabel),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _diffCard(
    BuildContext context,
    AppController c,
    PlannedChange ch,
    bool wide,
  ) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    final scheme = Theme.of(context).colorScheme;
    final ticked = s.isTicked(ch.taskId);
    return Opacity(
      opacity: ticked ? 1 : 0.6,
      child: Material(
        color: dark ? obsidian900 : Colors.white,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: BorderSide(
            color: ticked
                ? (dark ? spruce800 : spruce300)
                : (dark ? obsidian800 : paper200),
          ),
        ),
        clipBehavior: Clip.antiAlias,
        child: CheckboxListTile(
          contentPadding: const EdgeInsets.fromLTRB(8, 4, 14, 8),
          controlAffinity: ListTileControlAffinity.leading,
          visualDensity: VisualDensity.compact,
          value: ticked,
          onChanged: _busy ? null : (v) => _toggle(ch.taskId, v ?? true),
          title: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                _kind(ch),
                style:
                    mono(
                      context,
                      size: wide ? 10 : 9.5,
                      weight: FontWeight.w700,
                    ).copyWith(
                      letterSpacing: 0.4,
                      color: dark ? spruce300 : spruce700,
                    ),
              ),
              const SizedBox(height: 2),
              Text(
                c.titleOf(ch.taskId),
                style: TextStyle(
                  fontSize: wide ? 14 : 12,
                  fontWeight: FontWeight.w600,
                  color: scheme.onSurface,
                ),
              ),
            ],
          ),
          subtitle: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 6),
              for (final chunk in ch.before)
                Padding(
                  padding: const EdgeInsets.only(bottom: 4),
                  child: Text(
                    'was ${chunkLabel(c, chunk)}',
                    style: mono(context, size: wide ? 11 : 10.5).copyWith(
                      color: slate400,
                      decoration: TextDecoration.lineThrough,
                    ),
                  ),
                ),
              for (final chunk in ch.after)
                Container(
                  margin: const EdgeInsets.only(bottom: 4),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 2,
                  ),
                  decoration: BoxDecoration(
                    color: dark ? spruce900.withValues(alpha: 0.4) : spruce50,
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Text(
                    '→ ${chunkLabel(c, chunk)}',
                    style: mono(
                      context,
                      size: wide ? 11 : 10.5,
                    ).copyWith(color: dark ? spruce200 : spruce800),
                  ),
                ),
              if (ch.kind == ChangeKind.pushed)
                Text(
                  'No room this week. It stays in the queue.',
                  style: TextStyle(
                    fontSize: wide ? 11 : 10.5,
                    color: scheme.onSurfaceVariant,
                  ),
                ),
              if (ch.reason.isNotEmpty)
                Padding(
                  padding: const EdgeInsets.only(top: 4),
                  child: Text(
                    ch.reason,
                    style: TextStyle(
                      fontSize: wide ? 11 : 10.5,
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  String _kind(PlannedChange ch) => switch (ch.kind) {
    ChangeKind.placed => 'New',
    ChangeKind.split => 'Split into ${ch.after.length} parts',
    ChangeKind.moved => 'Moved',
    ChangeKind.pushed => 'Pushed out',
    ChangeKind.unchanged => 'Unchanged',
  };
}

class _TripQuestionCard extends StatelessWidget {
  const _TripQuestionCard({
    required this.title,
    required this.compact,
    required this.busy,
    required this.onFull,
    required this.onFixed,
    required this.onNone,
  });

  final String title;
  final bool compact;
  final bool busy;
  final VoidCallback onFull;
  final VoidCallback onFixed;
  final VoidCallback onNone;

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      padding: EdgeInsets.all(compact ? 14 : 16),
      decoration: BoxDecoration(
        color: dark ? amber950.withValues(alpha: 0.5) : amber50,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: dark ? amber800.withValues(alpha: 0.7) : amber200,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '🚗 Long trip needs your answer',
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w700,
              color: dark ? amber100 : const Color(0xFF451A03),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            title,
            style: TextStyle(
              fontSize: compact ? 11 : 11,
              height: compact ? 1.35 : 1.5,
              color: dark ? amber300 : amber800,
            ),
          ),
          const SizedBox(height: 10),
          if (compact)
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: [
                _PolicyChip('Full time', busy: busy, onTap: onFull),
                _PolicyChip('Set time', busy: busy, onTap: onFixed),
                _PolicyChip('Do not reserve', busy: busy, onTap: onNone),
              ],
            )
          else
            Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _PolicyChip(
                  'Reserve the full time',
                  busy: busy,
                  fullWidth: true,
                  onTap: onFull,
                ),
                const SizedBox(height: 6),
                _PolicyChip(
                  'Reserve a set time',
                  busy: busy,
                  fullWidth: true,
                  onTap: onFixed,
                ),
                const SizedBox(height: 6),
                _PolicyChip(
                  'Do not reserve',
                  busy: busy,
                  fullWidth: true,
                  onTap: onNone,
                ),
              ],
            ),
        ],
      ),
    );
  }
}

class _PolicyChip extends StatelessWidget {
  const _PolicyChip(
    this.label, {
    required this.busy,
    required this.onTap,
    this.fullWidth = false,
  });

  final String label;
  final bool busy;
  final VoidCallback onTap;
  final bool fullWidth;

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    return Material(
      color: dark ? obsidian900 : Colors.white,
      borderRadius: BorderRadius.circular(fullWidth ? 12 : 8),
      child: InkWell(
        borderRadius: BorderRadius.circular(fullWidth ? 12 : 8),
        onTap: busy ? null : onTap,
        child: Container(
          width: fullWidth ? double.infinity : null,
          padding: EdgeInsets.symmetric(
            horizontal: fullWidth ? 12 : 10,
            vertical: fullWidth ? 8 : 4,
          ),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(fullWidth ? 12 : 8),
            border: Border.all(
              color: dark
                  ? amber800.withValues(alpha: 0.6)
                  : amber300.withValues(alpha: 0.7),
            ),
          ),
          child: Text(
            label,
            style: TextStyle(
              fontSize: fullWidth ? 12 : 10.5,
              fontWeight: FontWeight.w600,
              color: dark ? amber200 : amber900,
            ),
          ),
        ),
      ),
    );
  }
}

class _NotesCard extends StatelessWidget {
  const _NotesCard({required this.compact, required this.children});

  final bool compact;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      padding: EdgeInsets.all(compact ? 14 : 16),
      decoration: BoxDecoration(
        color: dark ? obsidian900 : Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: dark ? obsidian800 : paper200),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: children,
      ),
    );
  }
}

/// Plans the week and opens the review. Says so when there is nothing to do.
Future<void> openPreview(BuildContext context) async {
  final c = AppScope.of(context);
  final nav = Navigator.of(context);
  final messenger = ScaffoldMessenger.of(context);
  final s = await c.startPreview();
  if (s.changes.isEmpty &&
      s.plan.problems.every((p) => !p.blocking) &&
      !s.plan.blocked) {
    await s.discard();
    messenger.showSnackBar(
      const SnackBar(
        content: Text('Nothing to change. Everything is already planned.'),
      ),
    );
    return;
  }
  await nav.push<void>(
    MaterialPageRoute(
      fullscreenDialog: true,
      builder: (_) => PreviewPage(session: s),
    ),
  );
}
