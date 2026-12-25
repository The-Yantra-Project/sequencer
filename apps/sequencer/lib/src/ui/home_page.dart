import 'package:material_ui/material_ui.dart';

import '../controller.dart';
import 'format.dart';
import 'preview_page.dart';
import 'queue_page.dart';
import 'settings_page.dart';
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
        title: const Text('Sequencer'),
        actions: [
          Center(
            child: Padding(
              padding: const EdgeInsets.only(right: 4),
              child: Text(
                _syncLabel(c),
                style: Theme.of(context).textTheme.labelMedium,
              ),
            ),
          ),
          if (c.syncing || c.signingIn)
            const Padding(
              padding: EdgeInsets.all(14),
              child: SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(strokeWidth: 2),
              ),
            )
          else
            IconButton(
              tooltip: c.connection.signedIn
                  ? 'Sync now'
                  : 'Sign in to sync your calendar',
              icon: Icon(
                c.connection.signedIn ? Icons.sync : Icons.sync_disabled,
              ),
              onPressed: c.connection.signedIn
                  ? c.syncNow
                  : () => setState(() => _index = 2),
            ),
        ],
      ),
      body: Row(
        children: [
          if (wide)
            NavigationRail(
              selectedIndex: _index,
              onDestinationSelected: (i) => setState(() => _index = i),
              labelType: NavigationRailLabelType.all,
              destinations: [
                for (final (icon, label) in destinations)
                  NavigationRailDestination(
                    icon: Icon(icon),
                    label: Text(label),
                  ),
              ],
            ),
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
                  NavigationDestination(icon: Icon(icon), label: label),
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
