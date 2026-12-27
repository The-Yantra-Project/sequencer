import 'package:material_ui/material_ui.dart';

import '../controller.dart';
import 'format.dart';
import 'preview_page.dart';
import 'queue_page.dart';
import 'settings_page.dart';
import 'theme.dart';
import 'week_page.dart';

String _syncLabel(AppController c) {
  if (c.signingIn) return 'Signing in…';
  if (c.syncing) return 'Syncing…';
  if (!c.connection.signedIn) return 'Not signed in';
  if (c.syncError != null) return 'Sync problem';
  final t = c.lastSync;
  return t == null ? 'Signed in' : 'Synced ${timeLabel(c.wall(t))}';
}

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> with WidgetsBindingObserver {
  int _index = 0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) AppScope.of(context).syncIfDue();
  }

  @override
  Widget build(BuildContext context) {
    final c = AppScope.of(context);
    final scheme = Theme.of(context).colorScheme;
    const pages = [WeekPage(), QueuePage(), SettingsPage()];
    const destinations = [
      (Icons.calendar_view_week, 'Week'),
      (Icons.list_alt, 'Queue'),
      (Icons.tune, 'Settings'),
    ];
    final wide = MediaQuery.sizeOf(context).width >= 720;
    final queued = c.queue.length;
    return Scaffold(
      appBar: AppBar(
        titleSpacing: 16,
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1),
          child: Divider(
            height: 1,
            color: scheme.outlineVariant.withValues(alpha: 0.7),
          ),
        ),
        title: FittedBox(
          fit: BoxFit.scaleDown,
          alignment: Alignment.centerLeft,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 26,
                height: 26,
                decoration: BoxDecoration(
                  color: scheme.primary,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(
                  Icons.view_agenda_outlined,
                  size: 15,
                  color: scheme.onPrimary,
                ),
              ),
              const SizedBox(width: 10),
              const Text('Sequencer'),
            ],
          ),
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: Tooltip(
              message: c.connection.signedIn
                  ? 'Sync now'
                  : 'Sign in to sync your calendar',
              child: InkWell(
                borderRadius: BorderRadius.circular(99),
                onTap: c.syncing || c.signingIn
                    ? null
                    : c.connection.signedIn
                    ? c.syncNow
                    : () => setState(() => _index = 2),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: scheme.surfaceContainerHigh,
                    borderRadius: BorderRadius.circular(99),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (c.syncing || c.signingIn)
                        const SizedBox(
                          width: 10,
                          height: 10,
                          child: CircularProgressIndicator(strokeWidth: 1.5),
                        )
                      else
                        Container(
                          width: 7,
                          height: 7,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: !c.connection.signedIn
                                ? scheme.outline
                                : c.syncError != null
                                ? scheme.error
                                : const Color(0xFF10B981),
                          ),
                        ),
                      const SizedBox(width: 7),
                      Text(_syncLabel(c), style: mono(context, size: 11)),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
      body: Row(
        children: [
          if (wide) ...[
            NavigationRail(
              selectedIndex: _index,
              onDestinationSelected: (i) => setState(() => _index = i),
              labelType: NavigationRailLabelType.all,
              destinations: [
                for (final (icon, label) in destinations)
                  NavigationRailDestination(
                    icon: label == 'Queue' && queued > 0
                        ? Badge(label: Text('$queued'), child: Icon(icon))
                        : Icon(icon),
                    label: Text(label),
                  ),
              ],
            ),
            VerticalDivider(
              width: 1,
              color: scheme.outlineVariant.withValues(alpha: 0.7),
            ),
          ],
          Expanded(child: pages[_index]),
        ],
      ),
      bottomNavigationBar: wide
          ? null
          : NavigationBar(
              selectedIndex: _index,
              onDestinationSelected: (i) => setState(() => _index = i),
              destinations: [
                for (final (icon, label) in destinations)
                  NavigationDestination(
                    icon: label == 'Queue' && queued > 0
                        ? Badge(label: Text('$queued'), child: Icon(icon))
                        : Icon(icon),
                    label: label,
                  ),
              ],
            ),
      floatingActionButton: queued == 0 || _index == 2
          ? null
          : FloatingActionButton.extended(
              onPressed: () => openPreview(context),
              icon: const Icon(Icons.auto_awesome),
              label: Text(
                queued == 1 ? 'Schedule 1 task' : 'Schedule $queued tasks',
              ),
            ),
    );
  }
}
