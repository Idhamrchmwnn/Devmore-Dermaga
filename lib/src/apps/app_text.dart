import '../../l10n/app_localizations.dart';
import '../platform/platform_adapter.dart';

String appStatusText(AppLocalizations l10n, AppStatus status) {
  final state = switch (status.state) {
    AppState.running => l10n.appStateRunning,
    AppState.starting => l10n.appStateStarting,
    AppState.restarting => l10n.appStateRestarting,
    AppState.degraded => l10n.appStateDegraded,
    AppState.paused => l10n.appStatePaused,
    AppState.stopped => l10n.appStateStopped,
    AppState.unknown => l10n.appStateUnknown,
  };
  // The health of a stopped app is left over from when it was running.
  if (status.state == AppState.stopped) return state;

  final health = switch (status.health) {
    AppHealth.healthy => l10n.appHealthHealthy,
    AppHealth.unhealthy => l10n.appHealthUnhealthy,
    AppHealth.starting => l10n.appHealthStarting,
    AppHealth.unknown => null,
  };
  return health == null ? state : '$state · $health';
}

/// Explains why the apps could not be loaded. Every [error] that is not a
/// [PlatformException] comes from reading the token on this phone.
String appListFailureText(
  AppLocalizations l10n,
  Object error,
) => switch (error) {
  PlatformException(:final failure, :final redirectTarget) => switch (failure) {
    PlatformFailure.invalidToken => l10n.connectionInvalidToken,
    PlatformFailure.missingPermission => l10n.connectionMissingReadPermission,
    PlatformFailure.apiDisabled => l10n.connectionApiDisabled,
    PlatformFailure.addressNotAllowed => l10n.connectionAddressNotAllowed,
    PlatformFailure.forbidden => l10n.connectionForbidden,
    PlatformFailure.redirected => l10n.connectionRedirected(
      redirectTarget.toString(),
    ),
    PlatformFailure.busy => l10n.serverBusy,
    PlatformFailure.serverError => l10n.connectionServerError,
    PlatformFailure.secureConnectionFailed =>
      l10n.connectionSecureConnectionFailed,
    PlatformFailure.timedOut => l10n.connectionTimedOut,
    PlatformFailure.unreachable => l10n.connectionUnreachable,
    PlatformFailure.notFound ||
    PlatformFailure.rejected ||
    PlatformFailure.appNotRunning ||
    PlatformFailure.unexpectedResponse => l10n.connectionNotCoolify,
  },
  _ => l10n.tokenUnavailable,
};
