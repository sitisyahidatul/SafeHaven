import 'package:flutter/material.dart';

import '../models/shelter.dart';
import '../services/shelter_store.dart';
import '../theme/app_theme.dart';

/// Loads the shelters from the database with a FutureBuilder and shows ALL
/// FOUR states, so the screen is never blank:
///   1. loading  -> progress indicator + message
///   2. error    -> message + Retry button
///   3. empty    -> [emptyBuilder] (database has no shelters)
///   4. data     -> [builder] with the list, nearest first
///
/// It reloads by itself whenever a shelter is created, updated or deleted
/// (ShelterStore.dataVersion changes) and when the GPS position changes
/// (only the sort order is recalculated, the database is not queried again).
class ShelterLoader extends StatefulWidget {
  final Widget Function(BuildContext context, List<Shelter> shelters) builder;
  final Widget Function(BuildContext context) emptyBuilder;

  const ShelterLoader({
    super.key,
    required this.builder,
    required this.emptyBuilder,
  });

  @override
  State<ShelterLoader> createState() => _ShelterLoaderState();
}

class _ShelterLoaderState extends State<ShelterLoader> {
  final _store = ShelterStore.instance;
  late Future<List<Shelter>> _future;
  int _attempt = 0; // changes on Try again so the loading state shows again

  @override
  void initState() {
    super.initState();
    _future = _store.loadShelters();
    _store.dataVersion.addListener(_reload);
  }

  @override
  void dispose() {
    _store.dataVersion.removeListener(_reload);
    super.dispose();
  }

  void _reload() {
    if (!mounted) return;
    // Braces are needed: setState must not return the Future.
    setState(() {
      _future = _store.loadShelters();
    });
  }

  @override
  Widget build(BuildContext context) {
    // Rebuild (re-sort) when the location changes. The future is NOT recreated.
    return ListenableBuilder(
      listenable: _store,
      builder: (context, _) => FutureBuilder<List<Shelter>>(
        key: ValueKey(_attempt),
        future: _future,
        builder: (context, snapshot) {
          // 2. error
          if (snapshot.hasError) {
            return _Message(
              icon: Icons.error_outline_rounded,
              color: AppTheme.danger,
              title: 'Could not load shelters',
              detail: '${snapshot.error}',
              action: FilledButton.icon(
                onPressed: () {
                  _attempt++;
                  _reload();
                },
                icon: const Icon(Icons.refresh_rounded),
                label: const Text('Try again'),
              ),
            );
          }
          // 1. loading (no data yet)
          if (!snapshot.hasData) {
            return const Padding(
              padding: EdgeInsets.symmetric(vertical: 40),
              child: Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    CircularProgressIndicator(),
                    SizedBox(height: 14),
                    Text('Loading shelters...'),
                  ],
                ),
              ),
            );
          }
          final shelters = snapshot.data!;
          // 3. empty
          if (shelters.isEmpty) return widget.emptyBuilder(context);
          // 4. data
          return widget.builder(context, _store.sortNearest(shelters));
        },
      ),
    );
  }
}

/// Shared look for the error and empty messages.
class StateMessage extends StatelessWidget {
  final IconData icon;
  final String title;
  final String detail;
  const StateMessage(
      {super.key,
      required this.icon,
      required this.title,
      required this.detail});

  @override
  Widget build(BuildContext context) => _Message(
      icon: icon, color: AppTheme.primary, title: title, detail: detail);
}

class _Message extends StatelessWidget {
  final IconData icon;
  final Color color;
  final String title;
  final String detail;
  final Widget? action;
  const _Message(
      {required this.icon,
      required this.color,
      required this.title,
      required this.detail,
      this.action});

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 32, horizontal: 24),
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 48, color: color),
            const SizedBox(height: 12),
            Text(title, style: text.titleMedium, textAlign: TextAlign.center),
            const SizedBox(height: 6),
            Text(detail, style: text.bodySmall, textAlign: TextAlign.center),
            if (action != null) ...[const SizedBox(height: 16), action!],
          ],
        ),
      ),
    );
  }
}
      
