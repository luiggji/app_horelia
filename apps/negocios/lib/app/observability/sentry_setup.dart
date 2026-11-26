import 'package:horelia_negocios/app/flavor.dart';
import 'package:horelia_negocios/app/observability/observability_config.dart';
import 'package:sentry_flutter/sentry_flutter.dart';
import 'package:supabase_flutter/supabase_flutter.dart' show AuthException;

/// The share of screen loads and requests timed by Sentry. Low, to stay in
/// the free quota.
const double sentryTracesSampleRate = 0.1;

/// Sets Sentry up for [flavor] without personal data: no IP or user data,
/// no screenshots and no view hierarchy (CLAUDE.md, section 13; ADR-0023),
/// and every event and breadcrumb filtered by [scrubEvent] and
/// [scrubBreadcrumb] (spec 003, FR-040, research R19).
void configureSentry(
  SentryFlutterOptions options, {
  required ObservabilityConfig config,
  required AppFlavor flavor,
}) {
  options
    ..dsn = config.sentryDsn
    ..environment = flavor.name
    ..sendDefaultPii = false
    ..attachScreenshot = false
    ..attachViewHierarchy = false
    ..tracesSampleRate = sentryTracesSampleRate
    ..beforeSend = scrubEvent
    ..beforeBreadcrumb = scrubBreadcrumb;
}

// A JWT (three base64url parts, the first one a JSON header).
final RegExp _jwt = RegExp(r'eyJ[\w-]+\.[\w-]+\.[\w-]*');
// Supabase keys: `sb_publishable_…`, `sb_secret_…`.
final RegExp _supabaseKey = RegExp('sb_[A-Za-z0-9_-]+');
final RegExp _email = RegExp(
  r'[A-Za-z0-9._%+-]+@[A-Za-z0-9-]+(\.[A-Za-z0-9-]+)*\.[A-Za-z]{2,}',
);
// Brazilian numbers as typed or stored: `+5543999998888`, `(43) 99999-8888`,
// `43 99999-8888`, `43999998888`.
final RegExp _phone = RegExp(
  r'\+?(\d{2}\s?)?\(?\d{2}\)?[\s.-]?9?\d{4}[\s.-]?\d{4}(?!\d)',
);
// The six digits of a sign-in code.
final RegExp _code = RegExp(r'(?<!\d)\d{6}(?!\d)');

/// [text] without e-mails, phone numbers, six-digit codes, JWTs nor Supabase
/// keys.
String scrubText(String text) => text
    .replaceAll(_jwt, '[token]')
    .replaceAll(_supabaseKey, '[key]')
    .replaceAll(_email, '[email]')
    .replaceAll(_phone, '[phone]')
    .replaceAll(_code, '[code]');

Object? _scrubValue(Object? value) => switch (value) {
  final String text => scrubText(text),
  final Map<dynamic, dynamic> map => {
    for (final entry in map.entries) entry.key: _scrubValue(entry.value),
  },
  final List<dynamic> list => [for (final item in list) _scrubValue(item)],
  _ => value,
};

Map<String, dynamic>? _scrubMap(Map<String, dynamic>? map) => map == null
    ? null
    : {for (final entry in map.entries) entry.key: _scrubValue(entry.value)};

/// The `beforeSend` of Sentry: no user at all, and no personal data nor
/// secret in the message, the exceptions, the request, the tags, the extras
/// or the breadcrumbs. An error of Supabase Auth goes with its type and
/// code only, because its message can carry the e-mail.
SentryEvent scrubEvent(SentryEvent event, Hint hint) {
  event
    ..user = null
    ..transaction = event.transaction == null
        ? null
        : scrubText(event.transaction!)
    ..tags = event.tags?.map((key, value) => MapEntry(key, scrubText(value)))
    // Deprecated by Sentry, but plugins may still fill it.
    // ignore: deprecated_member_use
    ..extra = _scrubMap(event.extra)
    ..breadcrumbs = [
      for (final breadcrumb in event.breadcrumbs ?? const <Breadcrumb>[])
        ?scrubBreadcrumb(breadcrumb, hint),
    ];
  final message = event.message;
  if (message != null) {
    message
      ..formatted = scrubText(message.formatted)
      ..template = message.template == null
          ? null
          : scrubText(message.template!)
      ..params = message.params?.map(_scrubValue).toList();
  }
  for (final exception in event.exceptions ?? const <SentryException>[]) {
    final throwable = exception.throwable ?? event.throwable;
    exception.value = throwable is AuthException
        ? 'code: ${throwable.code ?? throwable.statusCode ?? 'unknown'}'
        : exception.value == null
        ? null
        : scrubText(exception.value!);
  }
  final request = event.request;
  if (request != null) {
    request
      ..url = request.url == null ? null : scrubText(request.url!)
      ..queryString = request.queryString == null
          ? null
          : scrubText(request.queryString!)
      ..fragment = request.fragment == null
          ? null
          : scrubText(request.fragment!)
      ..cookies = null;
  }
  return event;
}

/// The `beforeBreadcrumb` of Sentry: the message and the data without
/// personal data nor secrets (a request URL with an e-mail, a log line).
Breadcrumb? scrubBreadcrumb(Breadcrumb? breadcrumb, Hint hint) {
  if (breadcrumb == null) return null;
  return breadcrumb
    ..message = breadcrumb.message == null
        ? null
        : scrubText(breadcrumb.message!)
    ..data = _scrubMap(breadcrumb.data);
}

/// The message sent when `SENTRY_TEST_EVENT` is on.
String sentryTestMessage(AppFlavor flavor) =>
    'Horelia test event from the ${flavor.name} build';
