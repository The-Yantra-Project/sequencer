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

Color _syncDot(AppController c, ColorScheme scheme) {
  if (c.syncError != null) return scheme.error;
  if (!c.connection.signedIn) return scheme.outline;
  return emerald600;
}

const _destinations = [
  (Icons.calendar_view_week, 'Week'),
  (Icons.format_list_bulleted, 'Queue'),
  (Icons.tune, 'Settings'),
];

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

  void _select(int i) => setState(() => _index = i);

  void _onSync(AppController c) {
    if (c.syncing || c.signingIn) return;
    if (c.connection.signedIn) {
      c.syncNow();
    } else {
      _select(2);
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = AppScope.of(context);
    final dark = Theme.of(context).brightness == Brightness.dark;
    final scheme = Theme.of(context).colorScheme;
    final desktop = MediaQuery.sizeOf(context).width >= 720;
    const pages = [WeekPage(), QueuePage(), SettingsPage()];
    final schedulable = c.queue
        .where((t) => t.todo.durationMinutes != null)
        .length;
    final innerWidth = MediaQuery.sizeOf(context).width - (desktop ? 80 : 0);
    final phoneWeek = innerWidth < 840;
    final showFab = schedulable > 0 && _index != 2 && (!desktop || phoneWeek);
    final scaffold = Scaffold(
      backgroundColor: dark ? obsidian950 : paper50,
      body: desktop
          ? Column(
              children: [
                _DesktopTitlebar(
                  label: _syncLabel(c),
                  syncing: c.syncing || c.signingIn,
                  signedIn: c.connection.signedIn,
                  dot: _syncDot(c, scheme),
                  onSync: () => _onSync(c),
                ),
                Expanded(
                  child: Row(
                    children: [
                      _DesktopRail(
                        selected: _index,
                        queued: c.queue.length,
                        schedulable: schedulable,
                        onSelected: _select,
                        onPlan: () => openPreview(context),
                      ),
                      Expanded(child: pages[_index]),
                    ],
                  ),
                ),
              ],
            )
          : Column(
              children: [
                _PhoneTopBar(
                  label: _syncLabel(c),
                  syncing: c.syncing || c.signingIn,
                  signedIn: c.connection.signedIn,
                  dot: _syncDot(c, scheme),
                  onSync: () => _onSync(c),
                ),
                Expanded(child: pages[_index]),
              ],
            ),
      bottomNavigationBar: desktop
          ? null
          : _PhoneNav(
              selected: _index,
              queued: c.queue.length,
              onSelected: _select,
            ),
      floatingActionButton: !showFab
          ? null
          : FloatingActionButton.extended(
              onPressed: () => openPreview(context),
              elevation: 5,
              backgroundColor: spruce600,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
              icon: const Icon(Icons.auto_awesome, size: 15),
              label: Text(
                schedulable == 1
                    ? 'Schedule 1 task'
                    : 'Schedule $schedulable tasks',
                style: displayFont(size: 12, weight: FontWeight.w700),
              ),
            ),
    );
    return scaffold;
  }
}

class _BrandMark extends StatelessWidget {
  const _BrandMark({this.size = 24});

  final double size;

  @override
  Widget build(BuildContext context) => Container(
    width: size,
    height: size,
    decoration: BoxDecoration(
      color: spruce600,
      borderRadius: BorderRadius.circular(size * 0.32),
    ),
    child: Icon(
      Icons.view_agenda_outlined,
      size: size * 0.55,
      color: Colors.white,
    ),
  );
}

class _SyncPill extends StatelessWidget {
  const _SyncPill({
    required this.label,
    required this.syncing,
    required this.signedIn,
    required this.dot,
    required this.onSync,
    required this.desktop,
  });

  final String label;
  final bool syncing;
  final bool signedIn;
  final Color dot;
  final VoidCallback onSync;
  final bool desktop;

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    final fg = dark ? const Color(0xFFCBD5E1) : slate600;
    final bg = desktop
        ? (dark ? obsidian800 : Colors.white.withValues(alpha: 0.8))
        : (dark ? obsidian800 : paper200.withValues(alpha: 0.75));
    return Tooltip(
      message: signedIn ? 'Sync now' : 'Sign in to sync your calendar',
      child: Material(
        color: bg,
        shape: StadiumBorder(
          side: desktop
              ? BorderSide(color: dark ? obsidian700 : paper200)
              : BorderSide.none,
        ),
        child: InkWell(
          customBorder: const StadiumBorder(),
          onTap: syncing ? null : onSync,
          child: Padding(
            padding: desktop
                ? const EdgeInsets.symmetric(horizontal: 10, vertical: 4)
                : const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (syncing)
                  const SizedBox(
                    width: 8,
                    height: 8,
                    child: CircularProgressIndicator(strokeWidth: 1.4),
                  )
                else
                  Container(
                    width: 6,
                    height: 6,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: dot,
                    ),
                  ),
                const SizedBox(width: 6),
                Flexible(
                  child: Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: mono(
                      context,
                      size: desktop ? 10 : 10.5,
                    ).copyWith(color: fg, height: 1.1),
                  ),
                ),
                if (desktop) ...[
                  const SizedBox(width: 6),
                  Icon(
                    Icons.refresh,
                    size: 12,
                    color: dark ? slate400 : slate500,
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _PhoneTopBar extends StatelessWidget {
  const _PhoneTopBar({
    required this.label,
    required this.syncing,
    required this.signedIn,
    required this.dot,
    required this.onSync,
  });

  final String label;
  final bool syncing;
  final bool signedIn;
  final Color dot;
  final VoidCallback onSync;

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      color: (dark ? obsidian950 : paper50).withValues(alpha: 0.95),
      child: SafeArea(
        bottom: false,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
          decoration: BoxDecoration(
            border: Border(
              bottom: BorderSide(color: dark ? obsidian800 : paper200),
            ),
          ),
          child: Row(
            children: [
              const _BrandMark(),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  'Sequencer',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: displayFont(size: 16, weight: FontWeight.w800)
                      .copyWith(
                        letterSpacing: -0.4,
                        color: dark ? slate100 : slate900,
                      ),
                ),
              ),
              const SizedBox(width: 8),
              Flexible(
                child: _SyncPill(
                  label: label,
                  syncing: syncing,
                  signedIn: signedIn,
                  dot: dot,
                  onSync: onSync,
                  desktop: false,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _DesktopTitlebar extends StatelessWidget {
  const _DesktopTitlebar({
    required this.label,
    required this.syncing,
    required this.signedIn,
    required this.dot,
    required this.onSync,
  });

  final String label;
  final bool syncing;
  final bool signedIn;
  final Color dot;
  final VoidCallback onSync;

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    final border = dark ? obsidian800 : paper200;
    return Container(
      height: 40,
      padding: const EdgeInsets.symmetric(horizontal: 16),
      decoration: BoxDecoration(
        color: (dark ? obsidian900 : paper100).withValues(alpha: 0.95),
        border: Border(bottom: BorderSide(color: border)),
      ),
      child: Row(
        children: [
          const _BrandMark(size: 20),
          const SizedBox(width: 8),
          Text(
            'Sequencer',
            style: displayFont(
              size: 12,
              weight: FontWeight.w700,
            ).copyWith(letterSpacing: -0.2, color: dark ? slate100 : slate900),
          ),
          const SizedBox(width: 8),
          Flexible(
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
              decoration: BoxDecoration(
                color: dark ? obsidian800 : paper200.withValues(alpha: 0.8),
                borderRadius: BorderRadius.circular(4),
              ),
              child: Text(
                'Linux · Flutter M3 · ≥840px',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: mono(
                  context,
                  size: 10,
                ).copyWith(color: dark ? slate400 : slate500),
              ),
            ),
          ),
          const Spacer(),
          _SyncPill(
            label: label,
            syncing: syncing,
            signedIn: signedIn,
            dot: dot,
            onSync: onSync,
            desktop: true,
          ),
          const SizedBox(width: 12),
          Container(
            padding: const EdgeInsets.only(left: 8),
            decoration: BoxDecoration(
              border: Border(
                left: BorderSide(color: dark ? obsidian700 : paper300),
              ),
            ),
            child: Row(
              children: [
                _windowDot(dark ? obsidian700 : paper300),
                const SizedBox(width: 5),
                _windowDot(dark ? obsidian700 : paper300),
                const SizedBox(width: 5),
                _windowDot(
                  dark ? obsidian700 : slate400.withValues(alpha: 0.7),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _windowDot(Color c) => Container(
    width: 12,
    height: 12,
    decoration: BoxDecoration(shape: BoxShape.circle, color: c),
  );
}

class _QueueBadge extends StatelessWidget {
  const _QueueBadge(this.count);

  final int count;

  @override
  Widget build(BuildContext context) => Container(
    constraints: const BoxConstraints(minWidth: 15, minHeight: 14),
    padding: const EdgeInsets.symmetric(horizontal: 3),
    alignment: Alignment.center,
    decoration: BoxDecoration(
      color: spruce600,
      borderRadius: BorderRadius.circular(99),
    ),
    child: Text(
      '$count',
      style: mono(
        context,
        size: 9,
        weight: FontWeight.w700,
      ).copyWith(color: Colors.white, height: 1.1),
    ),
  );
}

class _NavIcon extends StatelessWidget {
  const _NavIcon({
    required this.icon,
    required this.active,
    required this.badge,
  });

  final IconData icon;
  final bool active;
  final int badge;

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    final scheme = Theme.of(context).colorScheme;
    return Stack(
      clipBehavior: Clip.none,
      children: [
        Icon(
          icon,
          size: 18,
          color: active
              ? (dark ? spruce200 : spruce700)
              : scheme.onSurfaceVariant,
        ),
        if (badge > 0)
          Positioned(top: -6, right: -14, child: _QueueBadge(badge)),
      ],
    );
  }
}

class _PhoneNav extends StatelessWidget {
  const _PhoneNav({
    required this.selected,
    required this.queued,
    required this.onSelected,
  });

  final int selected;
  final int queued;
  final ValueChanged<int> onSelected;

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    final scheme = Theme.of(context).colorScheme;
    return Container(
      decoration: BoxDecoration(
        color: (dark ? obsidian900 : paper100).withValues(alpha: 0.95),
        border: Border(top: BorderSide(color: dark ? obsidian800 : paper200)),
      ),
      child: SafeArea(
        top: false,
        child: SizedBox(
          height: 64,
          child: Row(
            children: [
              for (var i = 0; i < _destinations.length; i++)
                Expanded(
                  child: Builder(
                    builder: (context) {
                      final (icon, label) = _destinations[i];
                      final active = selected == i;
                      return Semantics(
                        button: true,
                        selected: active,
                        child: InkWell(
                          onTap: () => onSelected(i),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 16,
                                  vertical: 4,
                                ),
                                decoration: BoxDecoration(
                                  color: active
                                      ? (dark
                                            ? spruce900.withValues(alpha: 0.7)
                                            : spruce100)
                                      : null,
                                  borderRadius: BorderRadius.circular(99),
                                ),
                                child: _NavIcon(
                                  icon: icon,
                                  active: active,
                                  badge: label == 'Queue' ? queued : 0,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                label,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontSize: 10.5,
                                  fontWeight: FontWeight.w600,
                                  color: active
                                      ? (dark ? spruce200 : spruce800)
                                      : scheme.onSurfaceVariant,
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _DesktopRail extends StatelessWidget {
  const _DesktopRail({
    required this.selected,
    required this.queued,
    required this.schedulable,
    required this.onSelected,
    required this.onPlan,
  });

  final int selected;
  final int queued;
  final int schedulable;
  final ValueChanged<int> onSelected;
  final VoidCallback onPlan;

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    final scheme = Theme.of(context).colorScheme;
    return Container(
      width: 80,
      decoration: BoxDecoration(
        color: (dark ? obsidian900 : paper100).withValues(alpha: 0.8),
        border: Border(right: BorderSide(color: dark ? obsidian800 : paper200)),
      ),
      child: SafeArea(
        right: false,
        child: Column(
          children: [
            const SizedBox(height: 16),
            if (schedulable > 0 && selected != 2) ...[
              Tooltip(
                message:
                    'Schedule $schedulable ${schedulable == 1 ? 'task' : 'tasks'}',
                child: Material(
                  color: spruce600,
                  borderRadius: BorderRadius.circular(16),
                  elevation: 3,
                  shadowColor: spruce900.withValues(alpha: 0.25),
                  child: InkWell(
                    borderRadius: BorderRadius.circular(16),
                    onTap: onPlan,
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 10,
                      ),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(
                            Icons.auto_awesome,
                            size: 14,
                            color: Colors.white,
                          ),
                          const SizedBox(height: 2),
                          Text(
                            'Plan $schedulable',
                            style: mono(
                              context,
                              size: 9,
                              weight: FontWeight.w700,
                            ).copyWith(color: Colors.white),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 12),
            ] else
              const SizedBox(height: 8),
            for (var i = 0; i < _destinations.length; i++)
              Padding(
                padding: const EdgeInsets.only(bottom: 4),
                child: Builder(
                  builder: (context) {
                    final (icon, label) = _destinations[i];
                    final active = selected == i;
                    return Semantics(
                      button: true,
                      selected: active,
                      child: InkWell(
                        borderRadius: BorderRadius.circular(12),
                        onTap: () => onSelected(i),
                        child: SizedBox(
                          width: 80,
                          child: Column(
                            children: [
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 14,
                                  vertical: 6,
                                ),
                                decoration: BoxDecoration(
                                  color: active
                                      ? (dark
                                            ? spruce900.withValues(alpha: 0.7)
                                            : spruce100)
                                      : null,
                                  borderRadius: BorderRadius.circular(99),
                                ),
                                child: _NavIcon(
                                  icon: icon,
                                  active: active,
                                  badge: label == 'Queue' ? queued : 0,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                label,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontSize: 10.5,
                                  fontWeight: FontWeight.w600,
                                  color: active
                                      ? (dark ? spruce200 : spruce800)
                                      : scheme.onSurfaceVariant,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
            const Spacer(),
            Tooltip(
              message: 'Light and dark follow your system',
              child: Padding(
                padding: const EdgeInsets.only(bottom: 16),
                child: Icon(
                  dark ? Icons.light_mode_outlined : Icons.dark_mode_outlined,
                  size: 16,
                  color: dark ? amber300 : slate500,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
