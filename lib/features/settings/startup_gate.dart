import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:package_info_plus/package_info_plus.dart';

import '../../core/utils/version.dart';
import '../../providers/firebase_providers.dart';

class StartupGate extends ConsumerStatefulWidget {
  const StartupGate({super.key, required this.child});
  final Widget child;
  @override
  ConsumerState<StartupGate> createState() => _StartupGateState();
}

class _StartupGateState extends ConsumerState<StartupGate> {
  String? _version;
  bool _retrying = false;
  bool _dismissedUpdate = false;
  @override
  void initState() {
    super.initState();
    PackageInfo.fromPlatform()
        .then((info) {
          if (mounted) setState(() => _version = info.version);
        })
        .catchError((Object _) {
          if (mounted) setState(() => _version = '0.0.0');
        });
  }

  Future<void> _retry() async {
    setState(() => _retrying = true);
    await ref.read(configProvider).initialize();
    if (mounted) setState(() => _retrying = false);
  }

  @override
  Widget build(BuildContext context) {
    final config = ref.read(configProvider);
    if (_version == null) {
      return const MaterialApp(
        home: Scaffold(body: Center(child: CircularProgressIndicator())),
      );
    }
    final updateRequired =
        compareReleaseVersions(_version!, config.minimumVersion) < 0;
    if (config.maintenance || updateRequired) {
      return MaterialApp(
        home: Scaffold(
          body: Center(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    config.maintenance
                        ? 'EV Charger is undergoing maintenance.'
                        : 'Please update EV Charger to continue.',
                  ),
                  const SizedBox(height: 16),
                  FilledButton(
                    onPressed: _retrying ? null : _retry,
                    child: const Text('Retry'),
                  ),
                ],
              ),
            ),
          ),
        ),
      );
    }
    if (!_dismissedUpdate &&
        compareReleaseVersions(_version!, config.latestVersion) < 0) {
      return MaterialApp(
        home: Scaffold(
          body: Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text('Version ${config.latestVersion} is available.'),
                TextButton(
                  onPressed: () => setState(() => _dismissedUpdate = true),
                  child: const Text('Continue'),
                ),
              ],
            ),
          ),
        ),
      );
    }
    return widget.child;
  }
}
