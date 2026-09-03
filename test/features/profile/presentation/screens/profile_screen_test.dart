import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nowdelivery_vendor_app/core/l10n/app_localizations.dart';
import 'package:nowdelivery_vendor_app/features/auth/domain/entities/vendor_session.dart';
import 'package:nowdelivery_vendor_app/features/auth/domain/exceptions/vendor_auth_exception.dart';
import 'package:nowdelivery_vendor_app/features/profile/presentation/screens/profile_screen.dart';
import 'package:nowdelivery_vendor_app/features/profile/presentation/controllers/vendor_profile_provider.dart';

const _session = VendorSession(
  token: 'token',
  actorType: 'vendor',
  vendorId: 12,
  email: 'owner@vendor.test',
  mustChangePassword: false,
  storeNameTranslations: {'en': 'أحمد حسام'},
  phone: '0570747516',
  cityName: 'الرياض',
);

Widget _buildTestable({required Future<VendorSession> Function() fetch}) {
  return ProviderScope(
    overrides: [vendorProfileDetailsProvider.overrideWith((ref) => fetch())],
    child: MaterialApp(
      locale: const Locale('en'),
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      home: const ProfileScreen(),
    ),
  );
}

void main() {
  testWidgets('renders the fetched profile details', (tester) async {
    await tester.pumpWidget(_buildTestable(fetch: () async => _session));
    await tester.pump();

    expect(find.text('أحمد حسام'), findsWidgets);
    expect(find.text('0570747516'), findsOneWidget);
    expect(find.text('owner@vendor.test'), findsOneWidget);
    expect(find.text('الرياض'), findsOneWidget);
    expect(find.text('Saudi Arabia'), findsOneWidget);
  });

  testWidgets('falls back to a placeholder when the city is missing', (
    tester,
  ) async {
    await tester.pumpWidget(
      _buildTestable(
        fetch: () async => const VendorSession(
          token: 'token',
          actorType: 'vendor',
          vendorId: 12,
          email: 'owner@vendor.test',
          mustChangePassword: false,
        ),
      ),
    );
    await tester.pump();

    expect(find.text('Not set'), findsOneWidget);
  });

  testWidgets(
    'a transport failure (offline/timeout) shows the network-specific message',
    (tester) async {
      await tester.pumpWidget(
        _buildTestable(
          fetch: () async => throw VendorAuthException.network('offline'),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text("Couldn't Load Profile"), findsOneWidget);
      expect(
        find.text(
          'Unable to load your profile. Please check your connection and try again.',
        ),
        findsOneWidget,
      );
      expect(find.text('Retry'), findsOneWidget);
    },
  );

  testWidgets(
    'a server failure shows the server-specific message, not the network one',
    (tester) async {
      await tester.pumpWidget(
        _buildTestable(fetch: () async => throw VendorAuthException.server()),
      );
      await tester.pumpAndSettle();

      expect(
        find.text('Something went wrong on our end. Please try again shortly.'),
        findsOneWidget,
      );
    },
  );

  testWidgets('tapping retry re-fetches the profile', (tester) async {
    var shouldSucceed = false;

    await tester.pumpWidget(
      _buildTestable(
        fetch: () async {
          if (!shouldSucceed) {
            throw VendorAuthException.network('offline');
          }
          return _session;
        },
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Retry'), findsOneWidget);

    shouldSucceed = true;
    await tester.tap(find.text('Retry'));
    await tester.pumpAndSettle();

    expect(find.text('owner@vendor.test'), findsOneWidget);
  });
}
