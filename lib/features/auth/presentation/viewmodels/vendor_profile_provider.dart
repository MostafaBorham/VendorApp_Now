import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/models/vendor_session.dart';
import '../../data/repositories/vendor_auth_repository.dart';

final vendorProfileProvider = FutureProvider.autoDispose<VendorSession?>((
  ref,
) async {
  final repository = VendorAuthRepository();
  ref.onDispose(repository.dispose);
  return repository.restoreSession();
});
