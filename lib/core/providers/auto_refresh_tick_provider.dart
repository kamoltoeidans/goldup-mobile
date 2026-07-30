/// Shared provider for periodic refresh triggers.
///
/// Emits a new value every 30 seconds. Used by gold price and exchange rate
/// providers to auto-refresh. Watch from screen to keep stream active.
library;

import 'package:flutter_riverpod/flutter_riverpod.dart';

const autoRefreshInterval = Duration(seconds: 30);

/// Emits a new value every [autoRefreshInterval].
/// Providers that watch this will refetch when it emits.
final autoRefreshTickProvider = StreamProvider<int>((ref) async* {
  yield 0;
  await for (final _ in Stream.periodic(autoRefreshInterval)) {
    yield DateTime.now().millisecondsSinceEpoch;
  }
});
