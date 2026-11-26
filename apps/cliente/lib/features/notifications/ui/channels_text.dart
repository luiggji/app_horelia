import 'package:horelia_cliente/app/l10n/formatters.dart';
import 'package:horelia_cliente/features/notifications/domain/entities/notification_channels.dart';
import 'package:horelia_cliente/l10n/gen/app_localizations.dart';

/// The channels that are on, in words: "pela lista de notificações do app
/// e por e-mail" (spec 005, research R18). The app comes first, as its
/// notification when push is on or as its list otherwise; the screen never
/// names a channel that is off.
String channelsPhrase(AppLocalizations l10n, NotificationChannels channels) =>
    formatList([
      if (channels.push) l10n.channelByPush else l10n.channelByAppList,
      if (channels.email) l10n.channelByEmail,
      if (channels.whatsapp) l10n.channelByWhatsapp,
    ], l10n.listAnd);
