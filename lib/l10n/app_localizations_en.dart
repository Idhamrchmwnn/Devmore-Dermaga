// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'Dermaga';

  @override
  String get homeEmptyTitle => 'No servers yet';

  @override
  String get homeEmptyBody => 'Add a server to see it here.';

  @override
  String get homeErrorTitle => 'Could not load your servers';

  @override
  String get homeErrorBody => 'The list saved on this phone could not be read.';

  @override
  String get retryAction => 'Try again';

  @override
  String get addServerAction => 'Add server';

  @override
  String get addServerTitle => 'Add a Coolify server';

  @override
  String get serverNameLabel => 'Name';

  @override
  String get serverNameHelp => 'Only shown in this app';

  @override
  String get serverNameMissing => 'Enter a name';

  @override
  String get serverAddressLabel => 'Server address';

  @override
  String get serverAddressHelp =>
      'For example https://coolify.example.com or http://192.168.1.10:8000. LAN and VPN addresses work while this phone is on that network.';

  @override
  String get serverAddressMissing => 'Enter the server address';

  @override
  String get serverAddressScheme => 'Start with https:// or http://';

  @override
  String get serverAddressInvalid => 'This address is not valid';

  @override
  String get serverAddressCredentials =>
      'Remove the user name and password from the address';

  @override
  String get httpWarning =>
      'HTTP is not encrypted. Others on the network can read your token. Use HTTPS, or only connect through a VPN or a network you trust.';

  @override
  String get serverTokenLabel => 'API token';

  @override
  String get serverTokenHelp =>
      'Stored encrypted on this phone and only sent to this server';

  @override
  String get serverTokenMissing => 'Enter the API token';

  @override
  String get serverTokenInvalid => 'A token has no spaces or line breaks';

  @override
  String get showTokenAction => 'Show token';

  @override
  String get hideTokenAction => 'Hide token';

  @override
  String get tokenGuideTitle => 'How to get a token';

  @override
  String get tokenGuideEnableApi =>
      'In Coolify, open Settings > Advanced and set API access to Enabled. If Allowed IPs is filled in, it must include the address this phone connects from. Skip this step on Coolify Cloud.';

  @override
  String get tokenGuideCreate =>
      'Open Keys & Tokens > API Tokens and create a new token. Menu names can differ between Coolify versions.';

  @override
  String get tokenGuidePermissions =>
      'Choose only the read and deploy permissions. Dermaga does not need write, delete, or root. The read:sensitive permission is only for logs and also opens other secrets, so add it later if you need it.';

  @override
  String get tokenGuideCopy =>
      'Copy the token right away. Coolify shows it only once.';

  @override
  String get testAndSaveAction => 'Test and save';

  @override
  String get testingConnection => 'Testing connection…';

  @override
  String get saveAnywayAction => 'Save anyway';

  @override
  String get serverSaveFailed =>
      'The server could not be saved on this phone. Try again.';

  @override
  String connectionSucceeded(String version) {
    return 'Connected to Coolify $version';
  }

  @override
  String get connectionInvalidToken =>
      'The server rejected this token. Check that it was copied in full and has not expired.';

  @override
  String get connectionMissingReadPermission =>
      'This token has no read permission. Create one with read and deploy.';

  @override
  String get connectionApiDisabled =>
      'API access is turned off on this server. Turn it on in Coolify under Settings > Advanced.';

  @override
  String get connectionAddressNotAllowed =>
      'This server does not accept API requests from your current network. Check Allowed IPs in Coolify under Settings > Advanced.';

  @override
  String get connectionForbidden =>
      'The server refused access. A firewall or proxy in front of Coolify may be blocking it.';

  @override
  String connectionRedirected(String address) {
    return 'This address forwards to $address. If that is your server, use it as the server address.';
  }

  @override
  String get connectionNotCoolify =>
      'The address answered, but not like a Coolify server. Check the address and port.';

  @override
  String get connectionServerError =>
      'The server reported an internal error. Try again later.';

  @override
  String get connectionSecureConnectionFailed =>
      'A secure connection could not be made. The certificate may be invalid or self-signed, or the server may only support HTTP.';

  @override
  String get connectionTimedOut =>
      'The server took too long to answer. Check the address and whether you need a VPN.';

  @override
  String get connectionUnreachable =>
      'The server could not be reached. Check the address, your internet connection, and whether you need a VPN.';

  @override
  String serverOptionsTooltip(String name) {
    return 'Options for $name';
  }

  @override
  String get removeServerAction => 'Remove from this phone';

  @override
  String removeServerTitle(String name) {
    return 'Remove $name?';
  }

  @override
  String get removeServerBody =>
      'The server and its token will be removed from this phone. Nothing changes on the server. The token stays valid there until you revoke it in Coolify.';

  @override
  String get removeServerConfirm => 'Remove';

  @override
  String removeServerFailed(String name) {
    return 'Could not remove $name';
  }

  @override
  String get cancelAction => 'Cancel';

  @override
  String get refreshAction => 'Refresh';

  @override
  String get appsEmptyTitle => 'No apps found';

  @override
  String get appsEmptyBody =>
      'This token only sees applications in its own Coolify team. Databases and services are not shown here.';

  @override
  String get appsErrorTitle => 'Could not load the apps';

  @override
  String appsOutdated(String reason) {
    return 'The status below may be out of date. $reason';
  }

  @override
  String get serverBusy =>
      'The server is receiving too many requests. Wait a moment, then try again.';

  @override
  String get tokenUnavailable =>
      'The token for this server could not be read on this phone. If trying again does not help, remove the server and add it again.';

  @override
  String get appStateRunning => 'Running';

  @override
  String get appStateStarting => 'Starting';

  @override
  String get appStateRestarting => 'Restarting';

  @override
  String get appStateDegraded => 'Partly running';

  @override
  String get appStatePaused => 'Paused';

  @override
  String get appStateStopped => 'Stopped';

  @override
  String get appStateUnknown => 'Status unknown';

  @override
  String get appHealthHealthy => 'Healthy';

  @override
  String get appHealthUnhealthy => 'Unhealthy';

  @override
  String get appHealthStarting => 'Checking health';

  @override
  String get deployAction => 'Deploy';

  @override
  String deployTitle(String app) {
    return 'Deploy $app?';
  }

  @override
  String deployBody(String server) {
    return '$server will build this app again and replace the version that is running now.';
  }

  @override
  String deployAuthReason(String app, String server) {
    return 'Deploy $app on $server';
  }

  @override
  String get deployQueued =>
      'Deployment queued. The status can take a few minutes to change.';

  @override
  String get restartAction => 'Restart';

  @override
  String restartTitle(String app) {
    return 'Restart $app?';
  }

  @override
  String restartBody(String server) {
    return '$server will restart this app without deploying new code. The app may be unavailable for a moment.';
  }

  @override
  String restartAuthReason(String app, String server) {
    return 'Restart $app on $server';
  }

  @override
  String get restartQueued =>
      'Restart queued. The status can take a moment to change.';

  @override
  String get authTitle => 'Confirm it is you';

  @override
  String get authHint => 'Use your fingerprint, face, or screen lock';

  @override
  String get authNotSetUp =>
      'Set up a screen lock on this phone first. Dermaga asks for it before every deploy and restart. Nothing was sent to the server.';

  @override
  String get authLockedOut =>
      'Too many attempts. Lock your phone and unlock it with your PIN, pattern, or password, then try again. Nothing was sent to the server.';

  @override
  String get authFailed =>
      'This phone could not confirm that it is you. Nothing was sent to the server.';

  @override
  String get actionMissingPermission =>
      'This token has no deploy permission. Create one with read and deploy in Coolify, then remove this server from Dermaga and add it again.';

  @override
  String get actionForbidden =>
      'The server refused. The token\'s owner may not be allowed to deploy this app, or a firewall or proxy in front of Coolify may be blocking it.';

  @override
  String actionRejected(String message) {
    return 'The server refused: $message';
  }

  @override
  String actionUncertain(String reason) {
    return '$reason The server may have received the request anyway, so check in Coolify before trying again.';
  }

  @override
  String actionResultFor(String app, String message) {
    return '$app: $message';
  }

  @override
  String get appNotFound =>
      'This app is not on the server anymore, or this token cannot see it.';

  @override
  String get deploymentsTitle => 'Deployment history';

  @override
  String get deploymentsEmptyTitle => 'No deployments yet';

  @override
  String get deploymentsEmptyBody =>
      'Deployments and restarts of this app will appear here.';

  @override
  String get deploymentsErrorTitle => 'Could not load the deployment history';

  @override
  String get deploymentsLoadMore => 'Load older deployments';

  @override
  String get deploymentQueued => 'Queued';

  @override
  String get deploymentInProgress => 'In progress';

  @override
  String get deploymentFinished => 'Finished';

  @override
  String get deploymentFailed => 'Failed';

  @override
  String get deploymentCancelled => 'Cancelled';

  @override
  String get deploymentSkipped => 'Skipped';

  @override
  String get deploymentUnknown => 'Unknown status';

  @override
  String get deploymentRestart => 'Restart only';

  @override
  String get deploymentRollback => 'Rollback';

  @override
  String deploymentPreview(String id) {
    return 'Preview of PR #$id';
  }

  @override
  String get deploymentTimeUnknown => 'Unknown time';

  @override
  String get logsTitle => 'Logs';

  @override
  String get logsRiskTitle => 'Read logs in Dermaga?';

  @override
  String get logsRiskBody =>
      'Logs are optional and need a token with the read:sensitive permission. That permission opens more than logs: anyone who gets the token can also read passwords, private keys, and environment values through the Coolify API. Logs can contain secrets or data about your users too. Dermaga only loads them while this screen is open and does not save them on this phone.';

  @override
  String get logsPermissionGuide =>
      'To allow it, open Keys & Tokens > API Tokens in Coolify, edit the token, and add read:sensitive. If your version cannot edit tokens, create a new one, then remove this server from Dermaga and add it again. Everything else in Dermaga works without this permission.';

  @override
  String get logsHttpWarning =>
      'This server uses HTTP, so others on the network can read the logs and your token.';

  @override
  String get logsShowAction => 'Show logs';

  @override
  String logsMissingPermission(String guide) {
    return 'This token does not have the read:sensitive permission. $guide';
  }

  @override
  String get logsNotRunning =>
      'This app is not running, so the server has no logs to show.';

  @override
  String get logsErrorTitle => 'Could not load the logs';

  @override
  String get logsEmptyTitle => 'No logs yet';

  @override
  String get logsEmptyBody => 'Text that this app prints will appear here.';

  @override
  String logsLineLimit(int count) {
    return 'Up to $count of the latest lines, newest at the bottom';
  }

  @override
  String logsOutdated(String reason) {
    return 'The logs above may be out of date. $reason';
  }

  @override
  String get alertsTitle => 'Failed deployment alerts';

  @override
  String get alertsSwitch => 'Notify me when a deployment fails';

  @override
  String get alertsExplanation =>
      'Dermaga checks your servers from this phone about every 15 minutes while it is online. Android may delay a check to save battery. Servers on a LAN or VPN can only be checked while this phone is on that network. Failures from before you turn this on are not reported.';

  @override
  String alertsHttpWarning(String servers) {
    return 'These servers use HTTP: $servers. While alerts are on, this phone regularly sends their tokens without encryption, on any network it is connected to, including public Wi-Fi. Use HTTPS or a VPN with an encrypted connection.';
  }

  @override
  String get alertsBlocked =>
      'Android blocks notifications from Dermaga, so nothing is checked. Allow them to get alerts.';

  @override
  String get alertsOpenSettings => 'Open notification settings';

  @override
  String get alertsChangeFailed => 'Could not change the alerts. Try again.';

  @override
  String get alertsErrorTitle => 'Could not load the alerts';

  @override
  String get alertsErrorBody => 'The settings on this phone could not be read.';

  @override
  String get alertsNeverChecked => 'Not fully checked yet';

  @override
  String alertsLastChecked(String time) {
    return 'Last full check: $time';
  }

  @override
  String get alertsCheckFailed =>
      'The latest check failed. Open this server from the home screen to see why.';

  @override
  String get alertChannelName => 'Failed deployments';

  @override
  String alertDeploymentFailed(String app) {
    return '$app: deployment failed';
  }

  @override
  String alertPreviewFailed(String app, String id) {
    return '$app: preview of PR #$id failed';
  }

  @override
  String alertRestartFailed(String app) {
    return '$app: restart failed';
  }

  @override
  String alertBody(String server) {
    return 'On $server. Open Dermaga to see the deployment history.';
  }
}
