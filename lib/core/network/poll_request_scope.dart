import 'dart:async';

/// Zone flag marking HTTP traffic that originates from a *background poll*
/// (e.g. the 20s orders refresh) rather than an initial load or a user-initiated
/// refresh.
///
/// [LoggingHttpClient] mutes successful requests made inside this zone so the
/// periodic polling does not flood the terminal, while initial loads, manual
/// pull-to-refresh and retries stay fully logged (with their timing).
const Object kPollRequestZoneFlag = #nowDeliveryPollRequest;

/// Runs [body] in a zone marked as a background poll. Any HTTP request issued
/// while [body] (and its awaited continuations) run is treated as polling
/// traffic by [LoggingHttpClient]. Returns the body's result.
Future<T> runAsPollRequest<T>(Future<T> Function() body) {
  return runZoned(body, zoneValues: {kPollRequestZoneFlag: true});
}

/// Whether the current execution zone was started by [runAsPollRequest].
bool get isPollRequestZone => Zone.current[kPollRequestZoneFlag] == true;
