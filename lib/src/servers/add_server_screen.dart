import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../l10n/app_localizations.dart';
import 'connection_tester.dart';
import 'server.dart';
import 'server_address.dart';
import 'server_providers.dart';

class AddServerScreen extends ConsumerStatefulWidget {
  const AddServerScreen({super.key});

  @override
  ConsumerState<AddServerScreen> createState() => _AddServerScreenState();
}

class _AddServerScreenState extends ConsumerState<AddServerScreen> {
  final _formKey = GlobalKey<FormState>();
  final _failureKey = GlobalKey();
  final _name = TextEditingController();
  final _address = TextEditingController();
  final _token = TextEditingController();

  bool _isBusy = false;
  bool _isTokenVisible = false;
  ConnectionResult? _failure;
  bool _saveFailed = false;

  @override
  void dispose() {
    _name.dispose();
    _address.dispose();
    _token.dispose();
    super.dispose();
  }

  Future<void> _submit({required bool testFirst}) async {
    if (!_formKey.currentState!.validate()) return;
    FocusScope.of(context).unfocus();
    final name = _name.text.trim();
    final baseUrl = ServerAddress.parse(_address.text).uri!;
    final token = _token.text.trim();
    setState(() {
      _isBusy = true;
      _failure = null;
      _saveFailed = false;
    });

    ConnectionResult? result;
    if (testFirst) {
      result = await ref.read(connectionTesterProvider).test(baseUrl, token);
      if (!mounted) return;
      if (result.status != ConnectionStatus.connected) {
        _stop(failure: result);
        return;
      }
    }

    try {
      await ref
          .read(serverRepositoryProvider)
          .add(
            name: name,
            baseUrl: baseUrl,
            platform: ServerPlatform.coolify,
            token: token,
          );
    } catch (_) {
      if (mounted) _stop(saveFailed: true);
      return;
    }
    if (!mounted) return;
    if (result?.version case final version?) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            AppLocalizations.of(context).connectionSucceeded(version),
          ),
        ),
      );
    }
    Navigator.of(context).pop();
  }

  void _stop({ConnectionResult? failure, bool saveFailed = false}) {
    setState(() {
      _isBusy = false;
      _failure = failure;
      _saveFailed = saveFailed;
    });
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final failureContext = _failureKey.currentContext;
      if (failureContext != null) Scrollable.ensureVisible(failureContext);
    });
  }

  void _clearFailure() {
    if (_failure == null && !_saveFailed) return;
    setState(() {
      _failure = null;
      _saveFailed = false;
    });
  }

  String? _validateAddress(String? input) {
    final l10n = AppLocalizations.of(context);
    return switch (ServerAddress.parse(input ?? '').error) {
      null => null,
      ServerAddressError.missing => l10n.serverAddressMissing,
      ServerAddressError.unsupportedScheme => l10n.serverAddressScheme,
      ServerAddressError.invalid => l10n.serverAddressInvalid,
      ServerAddressError.credentials => l10n.serverAddressCredentials,
    };
  }

  String? _validateToken(String? input) {
    final l10n = AppLocalizations.of(context);
    final token = (input ?? '').trim();
    if (token.isEmpty) return l10n.serverTokenMissing;
    // Anything else cannot be sent in an HTTP header.
    if (!RegExp(r'^[\x21-\x7E]+$').hasMatch(token)) {
      return l10n.serverTokenInvalid;
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final failureMessage = switch (_failure) {
      final failure? => connectionFailureMessage(l10n, failure),
      null => _saveFailed ? l10n.serverSaveFailed : null,
    };

    return Scaffold(
      appBar: AppBar(title: Text(l10n.addServerTitle)),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Form(
            key: _formKey,
            onChanged: _clearFailure,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const _TokenGuide(),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _name,
                  enabled: !_isBusy,
                  textInputAction: TextInputAction.next,
                  textCapitalization: TextCapitalization.sentences,
                  decoration: InputDecoration(
                    labelText: l10n.serverNameLabel,
                    helperText: l10n.serverNameHelp,
                    helperMaxLines: 3,
                    errorMaxLines: 3,
                  ),
                  validator: (input) => (input ?? '').trim().isEmpty
                      ? l10n.serverNameMissing
                      : null,
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _address,
                  enabled: !_isBusy,
                  autocorrect: false,
                  keyboardType: TextInputType.url,
                  textInputAction: TextInputAction.next,
                  decoration: InputDecoration(
                    labelText: l10n.serverAddressLabel,
                    helperText: l10n.serverAddressHelp,
                    helperMaxLines: 5,
                    errorMaxLines: 3,
                  ),
                  validator: _validateAddress,
                ),
                ListenableBuilder(
                  listenable: _address,
                  builder: (context, _) {
                    final uri = ServerAddress.parse(_address.text).uri;
                    if (uri?.scheme != 'http') return const SizedBox.shrink();
                    return Padding(
                      padding: const EdgeInsets.only(top: 8),
                      child: _Notice(
                        icon: Icons.lock_open_outlined,
                        text: l10n.httpWarning,
                      ),
                    );
                  },
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _token,
                  enabled: !_isBusy,
                  obscureText: !_isTokenVisible,
                  autocorrect: false,
                  enableSuggestions: false,
                  enableIMEPersonalizedLearning: false,
                  decoration: InputDecoration(
                    labelText: l10n.serverTokenLabel,
                    helperText: l10n.serverTokenHelp,
                    helperMaxLines: 5,
                    errorMaxLines: 3,
                    suffixIcon: IconButton(
                      tooltip: _isTokenVisible
                          ? l10n.hideTokenAction
                          : l10n.showTokenAction,
                      icon: Icon(
                        _isTokenVisible
                            ? Icons.visibility_off_outlined
                            : Icons.visibility_outlined,
                      ),
                      onPressed: () =>
                          setState(() => _isTokenVisible = !_isTokenVisible),
                    ),
                  ),
                  validator: _validateToken,
                ),
                const SizedBox(height: 24),
                if (failureMessage != null) ...[
                  _Notice(
                    key: _failureKey,
                    icon: Icons.error_outline,
                    text: failureMessage,
                  ),
                  const SizedBox(height: 16),
                ],
                FilledButton(
                  onPressed: _isBusy ? null : () => _submit(testFirst: true),
                  child: Text(
                    _isBusy ? l10n.testingConnection : l10n.testAndSaveAction,
                  ),
                ),
                if (_failure != null)
                  TextButton(
                    onPressed: () => _submit(testFirst: false),
                    child: Text(l10n.saveAnywayAction),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

String connectionFailureMessage(
  AppLocalizations l10n,
  ConnectionResult result,
) => switch (result.status) {
  ConnectionStatus.connected => throw ArgumentError.value(
    result.status,
    'result',
    'is not a failure',
  ),
  ConnectionStatus.invalidToken => l10n.connectionInvalidToken,
  ConnectionStatus.missingReadPermission =>
    l10n.connectionMissingReadPermission,
  ConnectionStatus.apiDisabled => l10n.connectionApiDisabled,
  ConnectionStatus.addressNotAllowed => l10n.connectionAddressNotAllowed,
  ConnectionStatus.forbidden => l10n.connectionForbidden,
  ConnectionStatus.redirected => l10n.connectionRedirected(
    result.redirectTarget.toString(),
  ),
  ConnectionStatus.notCoolify => l10n.connectionNotCoolify,
  ConnectionStatus.serverError => l10n.connectionServerError,
  ConnectionStatus.secureConnectionFailed =>
    l10n.connectionSecureConnectionFailed,
  ConnectionStatus.timedOut => l10n.connectionTimedOut,
  ConnectionStatus.unreachable => l10n.connectionUnreachable,
};

class _TokenGuide extends StatelessWidget {
  const _TokenGuide();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final steps = [
      l10n.tokenGuideEnableApi,
      l10n.tokenGuideCreate,
      l10n.tokenGuidePermissions,
      l10n.tokenGuideCopy,
    ];

    return Card(
      margin: EdgeInsets.zero,
      clipBehavior: Clip.antiAlias,
      child: ExpansionTile(
        leading: const Icon(Icons.help_outline),
        title: Text(l10n.tokenGuideTitle),
        childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
        expandedCrossAxisAlignment: CrossAxisAlignment.start,
        children: [
          for (final (index, step) in steps.indexed)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Text('${index + 1}. $step'),
            ),
        ],
      ),
    );
  }
}

class _Notice extends StatelessWidget {
  const _Notice({super.key, required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return Semantics(
      liveRegion: true,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: colors.errorContainer,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(icon, color: colors.onErrorContainer),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  text,
                  style: TextStyle(color: colors.onErrorContainer),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
