import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nowdelivery_vendor_app/features/support_tickets/presentation/providers/support_tickets_provider.dart';

void main() {
  test(
    'vendorSupportTicketsRepositoryProvider stays alive across reads with no '
    'active watcher (regression: as an autoDispose provider, it used to get '
    'torn down — closing its http.Client — right after being ref.read() from '
    "a Notifier method, since a Notifier can't ref.watch() outside build(). "
    'That raced with slower requests, e.g. multi-image uploads, and surfaced '
    'as "HTTP request failed. Client is already closed.")',
    () async {
      final container = ProviderContainer();
      addTearDown(container.dispose);

      final first = container.read(vendorSupportTicketsRepositoryProvider);

      // Give any autoDispose GC timer the same window it would have had
      // between a Notifier method reading the repository and awaiting a
      // slow network call on it.
      await Future<void>.delayed(const Duration(milliseconds: 50));

      final second = container.read(vendorSupportTicketsRepositoryProvider);
      expect(identical(first, second), isTrue);
    },
  );
}
