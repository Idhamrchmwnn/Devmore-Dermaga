import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:material_ui/material_ui.dart' show GlobalMaterialLocalizations;
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_id.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegates.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        ...GlobalMaterialLocalizations.delegates,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('id'),
  ];

  /// Application name. Do not translate.
  ///
  /// In en, this message translates to:
  /// **'Dermaga'**
  String get appTitle;

  /// Heading on the home screen when no server has been added.
  ///
  /// In en, this message translates to:
  /// **'No servers yet'**
  String get homeEmptyTitle;

  /// Explanation below the empty home screen heading.
  ///
  /// In en, this message translates to:
  /// **'Add a server to see it here.'**
  String get homeEmptyBody;

  /// Heading on the home screen when the local server list cannot be read.
  ///
  /// In en, this message translates to:
  /// **'Could not load your servers'**
  String get homeErrorTitle;

  /// Explanation below the home screen error heading.
  ///
  /// In en, this message translates to:
  /// **'The list saved on this phone could not be read.'**
  String get homeErrorBody;

  /// Button that repeats an action that failed.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get retryAction;

  /// Button on the home screen that opens the add server form.
  ///
  /// In en, this message translates to:
  /// **'Add server'**
  String get addServerAction;

  /// Title of the add server screen.
  ///
  /// In en, this message translates to:
  /// **'Add a Coolify server'**
  String get addServerTitle;

  /// Label of the server name field.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get serverNameLabel;

  /// Help below the server name field.
  ///
  /// In en, this message translates to:
  /// **'Only shown in this app'**
  String get serverNameHelp;

  /// Error when the server name is empty.
  ///
  /// In en, this message translates to:
  /// **'Enter a name'**
  String get serverNameMissing;

  /// Label of the server address field.
  ///
  /// In en, this message translates to:
  /// **'Server address'**
  String get serverAddressLabel;

  /// Help below the server address field.
  ///
  /// In en, this message translates to:
  /// **'For example https://coolify.example.com or http://192.168.1.10:8000. LAN and VPN addresses work while this phone is on that network.'**
  String get serverAddressHelp;

  /// Error when the server address is empty.
  ///
  /// In en, this message translates to:
  /// **'Enter the server address'**
  String get serverAddressMissing;

  /// Error when the address has no supported scheme.
  ///
  /// In en, this message translates to:
  /// **'Start with https:// or http://'**
  String get serverAddressScheme;

  /// Error when the address cannot be read.
  ///
  /// In en, this message translates to:
  /// **'This address is not valid'**
  String get serverAddressInvalid;

  /// Error when the address contains credentials.
  ///
  /// In en, this message translates to:
  /// **'Remove the user name and password from the address'**
  String get serverAddressCredentials;

  /// Warning shown when the address uses HTTP.
  ///
  /// In en, this message translates to:
  /// **'HTTP is not encrypted. Others on the network can read your token. Use HTTPS, or only connect through a VPN or a network you trust.'**
  String get httpWarning;

  /// Label of the token field.
  ///
  /// In en, this message translates to:
  /// **'API token'**
  String get serverTokenLabel;

  /// Help below the token field.
  ///
  /// In en, this message translates to:
  /// **'Stored encrypted on this phone and only sent to this server'**
  String get serverTokenHelp;

  /// Error when the token is empty.
  ///
  /// In en, this message translates to:
  /// **'Enter the API token'**
  String get serverTokenMissing;

  /// Error when the token has characters that cannot be sent.
  ///
  /// In en, this message translates to:
  /// **'A token has no spaces or line breaks'**
  String get serverTokenInvalid;

  /// Tooltip of the button that reveals the token.
  ///
  /// In en, this message translates to:
  /// **'Show token'**
  String get showTokenAction;

  /// Tooltip of the button that hides the token.
  ///
  /// In en, this message translates to:
  /// **'Hide token'**
  String get hideTokenAction;

  /// Title of the expandable token instructions.
  ///
  /// In en, this message translates to:
  /// **'How to get a token'**
  String get tokenGuideTitle;

  /// Token instructions, step 1. Keep Coolify menu names in English.
  ///
  /// In en, this message translates to:
  /// **'In Coolify, open Settings > Advanced and set API access to Enabled. If Allowed IPs is filled in, it must include the address this phone connects from. Skip this step on Coolify Cloud.'**
  String get tokenGuideEnableApi;

  /// Token instructions, step 2. Keep Coolify menu names in English.
  ///
  /// In en, this message translates to:
  /// **'Open Keys & Tokens > API Tokens and create a new token. Menu names can differ between Coolify versions.'**
  String get tokenGuideCreate;

  /// Token instructions, step 3. Keep permission names in English.
  ///
  /// In en, this message translates to:
  /// **'Choose only the read and deploy permissions. Dermaga does not need write, delete, or root. The read:sensitive permission is only for logs and also opens other secrets, so add it later if you need it.'**
  String get tokenGuidePermissions;

  /// Token instructions, step 4.
  ///
  /// In en, this message translates to:
  /// **'Copy the token right away. Coolify shows it only once.'**
  String get tokenGuideCopy;

  /// Button that tests the connection and saves the server when it works.
  ///
  /// In en, this message translates to:
  /// **'Test and save'**
  String get testAndSaveAction;

  /// Button label while the connection is tested.
  ///
  /// In en, this message translates to:
  /// **'Testing connection…'**
  String get testingConnection;

  /// Button that saves the server although the connection test failed.
  ///
  /// In en, this message translates to:
  /// **'Save anyway'**
  String get saveAnywayAction;

  /// Error when local storage fails.
  ///
  /// In en, this message translates to:
  /// **'The server could not be saved on this phone. Try again.'**
  String get serverSaveFailed;

  /// Message after a successful connection test.
  ///
  /// In en, this message translates to:
  /// **'Connected to Coolify {version}'**
  String connectionSucceeded(String version);

  /// Connection test failure.
  ///
  /// In en, this message translates to:
  /// **'The server rejected this token. Check that it was copied in full and has not expired.'**
  String get connectionInvalidToken;

  /// Connection test failure.
  ///
  /// In en, this message translates to:
  /// **'This token has no read permission. Create one with read and deploy.'**
  String get connectionMissingReadPermission;

  /// Connection test failure.
  ///
  /// In en, this message translates to:
  /// **'API access is turned off on this server. Turn it on in Coolify under Settings > Advanced.'**
  String get connectionApiDisabled;

  /// Connection test failure.
  ///
  /// In en, this message translates to:
  /// **'This server does not accept API requests from your current network. Check Allowed IPs in Coolify under Settings > Advanced.'**
  String get connectionAddressNotAllowed;

  /// Connection test failure.
  ///
  /// In en, this message translates to:
  /// **'The server refused access. A firewall or proxy in front of Coolify may be blocking it.'**
  String get connectionForbidden;

  /// Connection test failure.
  ///
  /// In en, this message translates to:
  /// **'This address forwards to {address}. If that is your server, use it as the server address.'**
  String connectionRedirected(String address);

  /// Connection test failure.
  ///
  /// In en, this message translates to:
  /// **'The address answered, but not like a Coolify server. Check the address and port.'**
  String get connectionNotCoolify;

  /// Connection test failure.
  ///
  /// In en, this message translates to:
  /// **'The server reported an internal error. Try again later.'**
  String get connectionServerError;

  /// Connection test failure.
  ///
  /// In en, this message translates to:
  /// **'A secure connection could not be made. The certificate may be invalid or self-signed, or the server may only support HTTP.'**
  String get connectionSecureConnectionFailed;

  /// Connection test failure.
  ///
  /// In en, this message translates to:
  /// **'The server took too long to answer. Check the address and whether you need a VPN.'**
  String get connectionTimedOut;

  /// Connection test failure.
  ///
  /// In en, this message translates to:
  /// **'The server could not be reached. Check the address, your internet connection, and whether you need a VPN.'**
  String get connectionUnreachable;

  /// Tooltip of the menu button next to a server.
  ///
  /// In en, this message translates to:
  /// **'Options for {name}'**
  String serverOptionsTooltip(String name);

  /// Menu item that removes a server from the app.
  ///
  /// In en, this message translates to:
  /// **'Remove from this phone'**
  String get removeServerAction;

  /// Title of the removal confirmation.
  ///
  /// In en, this message translates to:
  /// **'Remove {name}?'**
  String removeServerTitle(String name);

  /// Body of the removal confirmation.
  ///
  /// In en, this message translates to:
  /// **'The server and its token will be removed from this phone. Nothing changes on the server. The token stays valid there until you revoke it in Coolify.'**
  String get removeServerBody;

  /// Button that confirms the removal.
  ///
  /// In en, this message translates to:
  /// **'Remove'**
  String get removeServerConfirm;

  /// Message when removing a server fails.
  ///
  /// In en, this message translates to:
  /// **'Could not remove {name}'**
  String removeServerFailed(String name);

  /// Button that closes a dialog without doing anything.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancelAction;

  /// Tooltip of the button that loads the app list again.
  ///
  /// In en, this message translates to:
  /// **'Refresh'**
  String get refreshAction;

  /// Heading when a server has no apps.
  ///
  /// In en, this message translates to:
  /// **'No apps found'**
  String get appsEmptyTitle;

  /// Explanation below the empty app list heading.
  ///
  /// In en, this message translates to:
  /// **'This token only sees applications in its own Coolify team. Databases and services are not shown here.'**
  String get appsEmptyBody;

  /// Heading when the apps of a server cannot be loaded.
  ///
  /// In en, this message translates to:
  /// **'Could not load the apps'**
  String get appsErrorTitle;

  /// Shown above the app list when updating it failed. The reason is one or more full sentences.
  ///
  /// In en, this message translates to:
  /// **'The status below may be out of date. {reason}'**
  String appsOutdated(String reason);

  /// Failure when the server limits requests.
  ///
  /// In en, this message translates to:
  /// **'The server is receiving too many requests. Wait a moment, then try again.'**
  String get serverBusy;

  /// Failure when the saved token is missing or cannot be decrypted.
  ///
  /// In en, this message translates to:
  /// **'The token for this server could not be read on this phone. If trying again does not help, remove the server and add it again.'**
  String get tokenUnavailable;

  /// App status.
  ///
  /// In en, this message translates to:
  /// **'Running'**
  String get appStateRunning;

  /// App status.
  ///
  /// In en, this message translates to:
  /// **'Starting'**
  String get appStateStarting;

  /// App status.
  ///
  /// In en, this message translates to:
  /// **'Restarting'**
  String get appStateRestarting;

  /// App status when only some containers work.
  ///
  /// In en, this message translates to:
  /// **'Partly running'**
  String get appStateDegraded;

  /// App status.
  ///
  /// In en, this message translates to:
  /// **'Paused'**
  String get appStatePaused;

  /// App status.
  ///
  /// In en, this message translates to:
  /// **'Stopped'**
  String get appStateStopped;

  /// App status when the server did not report a known one.
  ///
  /// In en, this message translates to:
  /// **'Status unknown'**
  String get appStateUnknown;

  /// Health check result, shown after the app status.
  ///
  /// In en, this message translates to:
  /// **'Healthy'**
  String get appHealthHealthy;

  /// Health check result, shown after the app status.
  ///
  /// In en, this message translates to:
  /// **'Unhealthy'**
  String get appHealthUnhealthy;

  /// Health check result, shown after the app status.
  ///
  /// In en, this message translates to:
  /// **'Checking health'**
  String get appHealthStarting;

  /// Button that deploys an app, and the button that confirms it.
  ///
  /// In en, this message translates to:
  /// **'Deploy'**
  String get deployAction;

  /// Title of the deploy confirmation.
  ///
  /// In en, this message translates to:
  /// **'Deploy {app}?'**
  String deployTitle(String app);

  /// Body of the deploy confirmation.
  ///
  /// In en, this message translates to:
  /// **'{server} will build this app again and replace the version that is running now.'**
  String deployBody(String server);

  /// Shown in the system prompt for biometrics or the screen lock.
  ///
  /// In en, this message translates to:
  /// **'Deploy {app} on {server}'**
  String deployAuthReason(String app, String server);

  /// Shown after the server accepted a deploy.
  ///
  /// In en, this message translates to:
  /// **'Deployment queued. The status can take a few minutes to change.'**
  String get deployQueued;

  /// Button that restarts an app, and the button that confirms it.
  ///
  /// In en, this message translates to:
  /// **'Restart'**
  String get restartAction;

  /// Title of the restart confirmation.
  ///
  /// In en, this message translates to:
  /// **'Restart {app}?'**
  String restartTitle(String app);

  /// Body of the restart confirmation.
  ///
  /// In en, this message translates to:
  /// **'{server} will restart this app without deploying new code. The app may be unavailable for a moment.'**
  String restartBody(String server);

  /// Shown in the system prompt for biometrics or the screen lock.
  ///
  /// In en, this message translates to:
  /// **'Restart {app} on {server}'**
  String restartAuthReason(String app, String server);

  /// Shown after the server accepted a restart.
  ///
  /// In en, this message translates to:
  /// **'Restart queued. The status can take a moment to change.'**
  String get restartQueued;

  /// Title of the system prompt. At most 60 characters.
  ///
  /// In en, this message translates to:
  /// **'Confirm it is you'**
  String get authTitle;

  /// Hint in the system prompt. At most 60 characters.
  ///
  /// In en, this message translates to:
  /// **'Use your fingerprint, face, or screen lock'**
  String get authHint;

  /// Shown when the phone has no screen lock or biometrics.
  ///
  /// In en, this message translates to:
  /// **'Set up a screen lock on this phone first. Dermaga asks for it before every deploy and restart. Nothing was sent to the server.'**
  String get authNotSetUp;

  /// Shown when the phone blocks biometrics for a while.
  ///
  /// In en, this message translates to:
  /// **'Too many attempts. Lock your phone and unlock it with your PIN, pattern, or password, then try again. Nothing was sent to the server.'**
  String get authLockedOut;

  /// Shown when the system prompt failed.
  ///
  /// In en, this message translates to:
  /// **'This phone could not confirm that it is you. Nothing was sent to the server.'**
  String get authFailed;

  /// Failure of a deploy or restart. Keep permission names in English.
  ///
  /// In en, this message translates to:
  /// **'This token has no deploy permission. Create one with read and deploy in Coolify, then remove this server from Dermaga and add it again.'**
  String get actionMissingPermission;

  /// Failure of a deploy or restart.
  ///
  /// In en, this message translates to:
  /// **'The server refused. The token\'s owner may not be allowed to deploy this app, or a firewall or proxy in front of Coolify may be blocking it.'**
  String get actionForbidden;

  /// Failure of a deploy or restart. The message comes from the server, usually in English.
  ///
  /// In en, this message translates to:
  /// **'The server refused: {message}'**
  String actionRejected(String message);

  /// Failure of a deploy or restart that may have started. The reason is one or more full sentences.
  ///
  /// In en, this message translates to:
  /// **'{reason} The server may have received the request anyway, so check in Coolify before trying again.'**
  String actionUncertain(String reason);

  /// Result of a deploy or restart, shown after leaving the screen of the app.
  ///
  /// In en, this message translates to:
  /// **'{app}: {message}'**
  String actionResultFor(String app, String message);

  /// Failure when the server does not know the app.
  ///
  /// In en, this message translates to:
  /// **'This app is not on the server anymore, or this token cannot see it.'**
  String get appNotFound;

  /// Title of the deployment history, and the row that opens it.
  ///
  /// In en, this message translates to:
  /// **'Deployment history'**
  String get deploymentsTitle;

  /// Shown when the app was never deployed.
  ///
  /// In en, this message translates to:
  /// **'No deployments yet'**
  String get deploymentsEmptyTitle;

  /// Shown when the app was never deployed.
  ///
  /// In en, this message translates to:
  /// **'Deployments and restarts of this app will appear here.'**
  String get deploymentsEmptyBody;

  /// Title when the deployment history could not be loaded.
  ///
  /// In en, this message translates to:
  /// **'Could not load the deployment history'**
  String get deploymentsErrorTitle;

  /// Button at the end of the deployment history.
  ///
  /// In en, this message translates to:
  /// **'Load older deployments'**
  String get deploymentsLoadMore;

  /// Status of a deployment.
  ///
  /// In en, this message translates to:
  /// **'Queued'**
  String get deploymentQueued;

  /// Status of a deployment.
  ///
  /// In en, this message translates to:
  /// **'In progress'**
  String get deploymentInProgress;

  /// Status of a deployment.
  ///
  /// In en, this message translates to:
  /// **'Finished'**
  String get deploymentFinished;

  /// Status of a deployment.
  ///
  /// In en, this message translates to:
  /// **'Failed'**
  String get deploymentFailed;

  /// Status of a deployment.
  ///
  /// In en, this message translates to:
  /// **'Cancelled'**
  String get deploymentCancelled;

  /// Status of a deployment.
  ///
  /// In en, this message translates to:
  /// **'Skipped'**
  String get deploymentSkipped;

  /// Status of a deployment.
  ///
  /// In en, this message translates to:
  /// **'Unknown status'**
  String get deploymentUnknown;

  /// Added to the status of a deployment that did not build the app.
  ///
  /// In en, this message translates to:
  /// **'Restart only'**
  String get deploymentRestart;

  /// Added to the status of a deployment that went back to an earlier version.
  ///
  /// In en, this message translates to:
  /// **'Rollback'**
  String get deploymentRollback;

  /// Added to the status of a deployment of a pull request.
  ///
  /// In en, this message translates to:
  /// **'Preview of PR #{id}'**
  String deploymentPreview(String id);

  /// Shown when the server sent no readable time.
  ///
  /// In en, this message translates to:
  /// **'Unknown time'**
  String get deploymentTimeUnknown;

  /// Title of the log screen and the row that opens it.
  ///
  /// In en, this message translates to:
  /// **'Logs'**
  String get logsTitle;

  /// Heading of the explanation before any log is loaded.
  ///
  /// In en, this message translates to:
  /// **'Read logs in Dermaga?'**
  String get logsRiskTitle;

  /// Explains the risk of the log permission.
  ///
  /// In en, this message translates to:
  /// **'Logs are optional and need a token with the read:sensitive permission. That permission opens more than logs: anyone who gets the token can also read passwords, private keys, and environment values through the Coolify API. Logs can contain secrets or data about your users too. Dermaga only loads them while this screen is open and does not save them on this phone.'**
  String get logsRiskBody;

  /// How to give the token the log permission.
  ///
  /// In en, this message translates to:
  /// **'To allow it, open Keys & Tokens > API Tokens in Coolify, edit the token, and add read:sensitive. If your version cannot edit tokens, create a new one, then remove this server from Dermaga and add it again. Everything else in Dermaga works without this permission.'**
  String get logsPermissionGuide;

  /// Warning before loading logs over HTTP.
  ///
  /// In en, this message translates to:
  /// **'This server uses HTTP, so others on the network can read the logs and your token.'**
  String get logsHttpWarning;

  /// Button that accepts the risk and loads the logs.
  ///
  /// In en, this message translates to:
  /// **'Show logs'**
  String get logsShowAction;

  /// Failure when the token may not read logs. The guide is logsPermissionGuide.
  ///
  /// In en, this message translates to:
  /// **'This token does not have the read:sensitive permission. {guide}'**
  String logsMissingPermission(String guide);

  /// Failure when the app has no container.
  ///
  /// In en, this message translates to:
  /// **'This app is not running, so the server has no logs to show.'**
  String get logsNotRunning;

  /// Heading when loading logs failed.
  ///
  /// In en, this message translates to:
  /// **'Could not load the logs'**
  String get logsErrorTitle;

  /// Heading when the app printed nothing.
  ///
  /// In en, this message translates to:
  /// **'No logs yet'**
  String get logsEmptyTitle;

  /// Explanation below the empty log heading.
  ///
  /// In en, this message translates to:
  /// **'Text that this app prints will appear here.'**
  String get logsEmptyBody;

  /// Says how much of the log is shown.
  ///
  /// In en, this message translates to:
  /// **'Up to {count} of the latest lines, newest at the bottom'**
  String logsLineLimit(int count);

  /// Shown below older logs when updating them failed.
  ///
  /// In en, this message translates to:
  /// **'The logs above may be out of date. {reason}'**
  String logsOutdated(String reason);

  /// Title of the alerts screen, and the button that opens it.
  ///
  /// In en, this message translates to:
  /// **'Failed deployment alerts'**
  String get alertsTitle;

  /// Switch that turns the alerts on.
  ///
  /// In en, this message translates to:
  /// **'Notify me when a deployment fails'**
  String get alertsSwitch;

  /// Explains the limits of the alerts.
  ///
  /// In en, this message translates to:
  /// **'Dermaga checks your servers from this phone about every 15 minutes while it is online. Android may delay a check to save battery. Servers on a LAN or VPN can only be checked while this phone is on that network. Failures from before you turn this on are not reported.'**
  String get alertsExplanation;

  /// Warning on the alerts screen when servers use HTTP.
  ///
  /// In en, this message translates to:
  /// **'These servers use HTTP: {servers}. While alerts are on, this phone regularly sends their tokens without encryption, on any network it is connected to, including public Wi-Fi. Use HTTPS or a VPN with an encrypted connection.'**
  String alertsHttpWarning(String servers);

  /// Shown when notifications are not allowed.
  ///
  /// In en, this message translates to:
  /// **'Android blocks notifications from Dermaga, so nothing is checked. Allow them to get alerts.'**
  String get alertsBlocked;

  /// Button that opens the Android settings of this app.
  ///
  /// In en, this message translates to:
  /// **'Open notification settings'**
  String get alertsOpenSettings;

  /// Error after using the switch.
  ///
  /// In en, this message translates to:
  /// **'Could not change the alerts. Try again.'**
  String get alertsChangeFailed;

  /// Heading when the alerts screen cannot be loaded.
  ///
  /// In en, this message translates to:
  /// **'Could not load the alerts'**
  String get alertsErrorTitle;

  /// Explanation below the alerts error heading.
  ///
  /// In en, this message translates to:
  /// **'The settings on this phone could not be read.'**
  String get alertsErrorBody;

  /// Below a server whose apps were never all checked.
  ///
  /// In en, this message translates to:
  /// **'Not fully checked yet'**
  String get alertsNeverChecked;

  /// Below a server. The time is already formatted.
  ///
  /// In en, this message translates to:
  /// **'Last full check: {time}'**
  String alertsLastChecked(String time);

  /// Below a server whose latest check failed.
  ///
  /// In en, this message translates to:
  /// **'The latest check failed. Open this server from the home screen to see why.'**
  String get alertsCheckFailed;

  /// Name of the notification category in the Android settings.
  ///
  /// In en, this message translates to:
  /// **'Failed deployments'**
  String get alertChannelName;

  /// Notification title.
  ///
  /// In en, this message translates to:
  /// **'{app}: deployment failed'**
  String alertDeploymentFailed(String app);

  /// Notification title for a preview of a pull request.
  ///
  /// In en, this message translates to:
  /// **'{app}: preview of PR #{id} failed'**
  String alertPreviewFailed(String app, String id);

  /// Notification title for a restart.
  ///
  /// In en, this message translates to:
  /// **'{app}: restart failed'**
  String alertRestartFailed(String app);

  /// Notification text.
  ///
  /// In en, this message translates to:
  /// **'On {server}. Open Dermaga to see the deployment history.'**
  String alertBody(String server);
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'id'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'id':
      return AppLocalizationsId();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
