import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'session.dart';

typedef HomeTab = ({String label, IconData icon, Widget view});

/// The signed-in frame: title, sign-out and bottom navigation.
class TabbedHome extends ConsumerStatefulWidget {
  const TabbedHome({super.key, required this.tabs});

  final List<HomeTab> tabs;

  @override
  ConsumerState<TabbedHome> createState() => _TabbedHomeState();
}

class _TabbedHomeState extends ConsumerState<TabbedHome> {
  int _selected = 0;

  // The list can shrink while this is open, e.g. for a manager who signs out.
  int get _index => _selected < widget.tabs.length ? _selected : 0;

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: Text(widget.tabs[_index].label),
      actions: [
        IconButton(
          tooltip: 'Sign out',
          icon: const Icon(Icons.logout),
          onPressed: ref.read(sessionProvider.notifier).signOut,
        ),
      ],
    ),
    body: widget.tabs[_index].view,
    bottomNavigationBar: NavigationBar(
      selectedIndex: _index,
      onDestinationSelected: (index) => setState(() => _selected = index),
      destinations: [
        for (final tab in widget.tabs)
          NavigationDestination(icon: Icon(tab.icon), label: tab.label),
      ],
    ),
  );
}
