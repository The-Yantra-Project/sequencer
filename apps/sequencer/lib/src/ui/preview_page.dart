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
    builder: (context) => AlertDialog(
      title: const Text('Which time would you have preferred?'),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '"${prompt.taskText}" was planned for ${chunkLabel(c, prompt.rejected)}, and you turned it down.',
            ),
            const SizedBox(height: 12),
            for (final o in prompt.options)
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: OutlinedButton(
                  onPressed: () => Navigator.pop(context, o),
                  child: Text(chunkLabel(c, o.chunk)),
                ),
              ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('None of these'),
        ),
      ],
    ),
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
    // ignore: use_build_context_synchronously
    if (p != null && nav.context.mounted) {
      // ignore: use_build_context_synchronously
      await showFeedbackQuestion(nav.context, c, p);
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
    // ignore: use_build_context_synchronously
    if (p != null && nav.context.mounted) {
      // ignore: use_build_context_synchronously
      await showFeedbackQuestion(nav.context, c, p);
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
      child: Scaffold(
        appBar: AppBar(
          title: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Review the plan'),
              Text(
                'DRY RUN · CALENDAR UNTOUCHED',
                style: mono(
                  context,
                  size: 10,
                ).copyWith(color: scheme.primary, letterSpacing: 0.6),
              ),
            ],
          ),
          leading: IconButton(
            tooltip: 'Not now',
            onPressed: _busy ? null : _discard,
            icon: const Icon(Icons.close),
          ),
        ),
        body: Column(
          children: [
            if (_busy) const LinearProgressIndicator(),
            Expanded(
              child: LayoutBuilder(
                builder: (context, box) {
                  final wide = box.maxWidth >= 840;
                  final trustBanner = Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: scheme.primaryContainer.withValues(alpha: 0.45),
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(
                        color: scheme.primary.withValues(alpha: 0.25),
                      ),
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Icon(
                          Icons.verified_user_outlined,
                          size: 18,
                          color: scheme.primary,
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            changes.isEmpty
                                ? 'Nothing would change.'
                                : 'Nothing is written to your calendar until you apply. Untick anything you do not want.',
                            style: Theme.of(context).textTheme.bodyMedium
                                ?.copyWith(fontWeight: FontWeight.w500),
                          ),
                        ),
                      ],
                    ),
                  );

                  final tripCards = [
                    for (final key in plan.pendingTravel)
                      Card(
                        margin: const EdgeInsets.only(top: 12),
                        color: scheme.tertiaryContainer,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                          side: BorderSide(
                            color: scheme.tertiary.withValues(alpha: 0.4),
                          ),
                        ),
                        child: Padding(
                          padding: const EdgeInsets.all(14),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Icon(
                                    Icons.directions_car_outlined,
                                    size: 16,
                                    color: scheme.onTertiaryContainer,
                                  ),
                                  const SizedBox(width: 6),
                                  Expanded(
                                    child: Text(
                                      'A long trip needs your answer',
                                      style: Theme.of(context)
                                          .textTheme
                                          .titleSmall
                                          ?.copyWith(
                                            color: scheme.onTertiaryContainer,
                                            fontWeight: FontWeight.w700,
                                          ),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 6),
                              Text(
                                '${place(key.from)} to ${place(key.to)} by ${travelModes[key.mode]} takes longer than your limit of ${c.settings.askOverMin} minutes.',
                                style: TextStyle(
                                  color: scheme.onTertiaryContainer,
                                ),
                              ),
                              const SizedBox(height: 10),
                              Wrap(
                                spacing: 8,
                                runSpacing: 8,
                                children: [
                                  FilledButton.tonal(
                                    onPressed: _busy
                                        ? null
                                        : () => _answerTrip(
                                              key,
                                              TravelPolicy.full,
                                            ),
                                    child: const Text('Reserve the full time'),
                                  ),
                                  OutlinedButton(
                                    onPressed: _busy
                                        ? null
                                        : () => _answerTrip(
                                              key,
                                              TravelPolicy.fixed,
                                            ),
                                    child: const Text('Reserve a set time'),
                                  ),
                                  OutlinedButton(
                                    onPressed: _busy
                                        ? null
                                        : () => _answerTrip(
                                              key,
                                              TravelPolicy.none,
                                            ),
                                    child: const Text('Do not reserve'),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ),
                  ];

                  final diffCards = [
                    for (final ch in changes)
                      Opacity(
                        opacity: s.isTicked(ch.taskId) ? 1 : 0.6,
                        child: Card(
                          margin: const EdgeInsets.only(bottom: 10),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16),
                            side: BorderSide(
                              color: s.isTicked(ch.taskId)
                                  ? scheme.primary.withValues(alpha: 0.5)
                                  : scheme.outlineVariant,
                            ),
                          ),
                          child: CheckboxListTile(
                            contentPadding: const EdgeInsets.fromLTRB(
                              8,
                              6,
                              14,
                              10,
                            ),
                            controlAffinity: ListTileControlAffinity.leading,
                            value: s.isTicked(ch.taskId),
                            onChanged: _busy
                                ? null
                                : (v) => _toggle(ch.taskId, v ?? true),
                            title: Text(
                              c.titleOf(ch.taskId),
                              style: const TextStyle(
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            subtitle: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const SizedBox(height: 2),
                                Text(
                                  _kind(ch),
                                  style: mono(
                                    context,
                                    size: 10.5,
                                    weight: FontWeight.w700,
                                  ).copyWith(color: scheme.primary),
                                ),
                                for (final chunk in ch.after)
                                  Container(
                                    margin: const EdgeInsets.only(top: 5),
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 8,
                                      vertical: 3,
                                    ),
                                    decoration: BoxDecoration(
                                      color: scheme.primaryContainer,
                                      borderRadius: BorderRadius.circular(6),
                                    ),
                                    child: Text(
                                      chunkLabel(c, chunk),
                                      style: mono(context, size: 11.5).copyWith(
                                        color: scheme.onPrimaryContainer,
                                      ),
                                    ),
                                  ),
                                if (ch.kind == ChangeKind.pushed)
                                  const Padding(
                                    padding: EdgeInsets.only(top: 4),
                                    child: Text(
                                      'No room this week. It stays in the queue.',
                                    ),
                                  ),
                                for (final chunk in ch.before)
                                  Padding(
                                    padding: const EdgeInsets.only(top: 3),
                                    child: Text(
                                      'was ${chunkLabel(c, chunk)}',
                                      style: TextStyle(
                                        color: scheme.onSurfaceVariant,
                                        decoration: TextDecoration.lineThrough,
                                      ),
                                    ),
                                  ),
                                if (ch.reason.isNotEmpty &&
                                    ch.kind != ChangeKind.placed)
                                  Padding(
                                    padding: const EdgeInsets.only(top: 3),
                                    child: Text(
                                      ch.reason,
                                      style: TextStyle(
                                        color: scheme.onSurfaceVariant,
                                      ),
                                    ),
                                  ),
                              ],
                            ),
                          ),
                        ),
                      ),
                  ];

                  final extras = <Widget>[
                    if (plan.chooser == ChooserUsed.algorithmAfterRejections)
                      Padding(
                        padding: const EdgeInsets.only(top: 10),
                        child: Text(
                          'This plan used the algorithm, because the model was switched off after you rejected most of its proposals.',
                          style: TextStyle(color: scheme.onSurfaceVariant),
                        ),
                      ),
                    if (_error != null)
                      Padding(
                        padding: const EdgeInsets.only(top: 10),
                        child: Text(
                          _error!,
                          style: TextStyle(color: scheme.error),
                        ),
                      ),
                    if (plan.travelChanges.added.isNotEmpty ||
                        plan.travelChanges.removed.isNotEmpty) ...[
                      const SizedBox(height: 12),
                      Card(
                        child: Padding(
                          padding: const EdgeInsets.all(14),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Travel: ${plan.travelChanges.added.length} added, ${plan.travelChanges.removed.length} removed.',
                                style: const TextStyle(
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              for (final t in plan.travelChanges.added)
                                Padding(
                                  padding: const EdgeInsets.only(top: 4),
                                  child: Text(
                                    '${timeLabel(c.wall(t.start))}: ${t.minutes} min by ${travelModes[t.mode.clamp(0, travelModes.length - 1)]}, ${t.source == TravelSource.estimate ? 'estimated' : 'from the map'}',
                                    style: TextStyle(
                                      color: scheme.onSurfaceVariant,
                                    ),
                                  ),
                                ),
                            ],
                          ),
                        ),
                      ),
                    ],
                    if (plan.warnings.isNotEmpty ||
                        plan.problems.any((p) => p.blocking)) ...[
                      const SizedBox(height: 12),
                      Card(
                        child: Padding(
                          padding: const EdgeInsets.all(14),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Things to know',
                                style: Theme.of(context).textTheme.titleSmall,
                              ),
                              const SizedBox(height: 4),
                              for (final w in plan.warnings)
                                Text(
                                  '${c.titleOf(w.itemId)}: ${w.message}',
                                  style: TextStyle(
                                    color: scheme.onSurfaceVariant,
                                  ),
                                ),
                              for (final p
                                  in plan.problems.where((p) => p.blocking))
                                Text(
                                  '${c.titleOf(p.taskId)} was left out: ${p.messages.join(', ')}',
                                  style: TextStyle(color: scheme.error),
                                ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ];

                  if (wide) {
                    return SingleChildScrollView(
                      padding: const EdgeInsets.all(20),
                      child: Align(
                        alignment: Alignment.topCenter,
                        child: ConstrainedBox(
                          constraints: const BoxConstraints(maxWidth: 1040),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Expanded(
                                flex: 7,
                                child: Column(
                                  crossAxisAlignment:
                                      CrossAxisAlignment.stretch,
                                  children: diffCards,
                                ),
                              ),
                              const SizedBox(width: 20),
                              Expanded(
                                flex: 5,
                                child: Column(
                                  crossAxisAlignment:
                                      CrossAxisAlignment.stretch,
                                  children: [
                                    trustBanner,
                                    ...tripCards,
                                    ...extras,
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    );
                  }

                  return ListView(
                    padding: const EdgeInsets.all(16),
                    children: [
                      trustBanner,
                      ...tripCards,
                      const SizedBox(height: 12),
                      ...diffCards,
                      ...extras,
                    ],
                  );
                },
              ),
            ),
            Container(
              decoration: BoxDecoration(
                color: scheme.surfaceContainerLowest,
                border: Border(
                  top: BorderSide(color: scheme.outlineVariant),
                ),
              ),
              child: SafeArea(
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 12,
                  ),
                  child: Row(
                    children: [
                      TextButton(
                        onPressed: _busy ? null : _discard,
                        child: const Text('Not now'),
                      ),
                      const Spacer(),
                      FilledButton(
                        onPressed:
                            _busy ||
                                plan.blocked ||
                                (changes.isEmpty &&
                                    s.plan.travelChanges.added.isEmpty &&
                                    s.plan.travelChanges.removed.isEmpty)
                            ? null
                            : _apply,
                        child: Text(
                          ticked == 1
                              ? 'Apply 1 change'
                              : 'Apply $ticked changes',
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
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
