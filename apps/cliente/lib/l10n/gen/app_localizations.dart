import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_pt.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'gen/app_localizations.dart';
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
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[Locale('pt')];

  /// Nome do app no sistema e no navegador.
  ///
  /// In pt, this message translates to:
  /// **'Horélia'**
  String get appTitle;

  /// Frase da marca, na splash. Aparece em maiúsculas.
  ///
  /// In pt, this message translates to:
  /// **'Beleza no seu tempo'**
  String get brandTagline;

  /// O que o leitor de tela lê para a marca na splash.
  ///
  /// In pt, this message translates to:
  /// **'Horélia. Beleza no seu tempo'**
  String get splashSemanticLabel;

  /// O que o leitor de tela lê para um carregador sem texto.
  ///
  /// In pt, this message translates to:
  /// **'Carregando'**
  String get loading;

  /// No description provided for @tabHome.
  ///
  /// In pt, this message translates to:
  /// **'Início'**
  String get tabHome;

  /// No description provided for @tabAppointments.
  ///
  /// In pt, this message translates to:
  /// **'Agendamentos'**
  String get tabAppointments;

  /// No description provided for @tabDiscover.
  ///
  /// In pt, this message translates to:
  /// **'Descobrir'**
  String get tabDiscover;

  /// No description provided for @tabFavorites.
  ///
  /// In pt, this message translates to:
  /// **'Favoritos'**
  String get tabFavorites;

  /// No description provided for @tabProfile.
  ///
  /// In pt, this message translates to:
  /// **'Perfil'**
  String get tabProfile;

  /// Título das abas que ainda não têm conteúdo.
  ///
  /// In pt, this message translates to:
  /// **'Em breve'**
  String get comingSoonTitle;

  /// No description provided for @comingSoonHome.
  ///
  /// In pt, this message translates to:
  /// **'Aqui você vai ver os seus próximos horários e os lugares perto de você.'**
  String get comingSoonHome;

  /// No description provided for @comingSoonAppointments.
  ///
  /// In pt, this message translates to:
  /// **'Aqui vão ficar os horários que você marcar, com lembrete e histórico.'**
  String get comingSoonAppointments;

  /// No description provided for @comingSoonDiscover.
  ///
  /// In pt, this message translates to:
  /// **'Aqui você vai buscar serviços e lugares, na lista ou no mapa.'**
  String get comingSoonDiscover;

  /// No description provided for @comingSoonFavorites.
  ///
  /// In pt, this message translates to:
  /// **'Os lugares e as profissionais que você salvar vão aparecer aqui.'**
  String get comingSoonFavorites;

  /// No description provided for @comingSoonProfile.
  ///
  /// In pt, this message translates to:
  /// **'Aqui você vai cuidar da sua conta e das suas preferências.'**
  String get comingSoonProfile;

  /// No description provided for @errorOfflineTitle.
  ///
  /// In pt, this message translates to:
  /// **'Você está sem conexão'**
  String get errorOfflineTitle;

  /// No description provided for @errorOfflineMessage.
  ///
  /// In pt, this message translates to:
  /// **'Confira o Wi-Fi ou os dados móveis. Quando a internet voltar, é só tentar de novo.'**
  String get errorOfflineMessage;

  /// No description provided for @errorGenericTitle.
  ///
  /// In pt, this message translates to:
  /// **'Algo deu errado do nosso lado'**
  String get errorGenericTitle;

  /// No description provided for @errorGenericMessage.
  ///
  /// In pt, this message translates to:
  /// **'Não foi nada que você fez. Tente de novo em instantes.'**
  String get errorGenericMessage;

  /// No description provided for @tryAgain.
  ///
  /// In pt, this message translates to:
  /// **'Tentar de novo'**
  String get tryAgain;

  /// Nome do botão do painel, para o leitor de tela. Só nos builds de teste.
  ///
  /// In pt, this message translates to:
  /// **'Painel de demonstração'**
  String get demoPanelButton;

  /// No description provided for @demoPanelTitle.
  ///
  /// In pt, this message translates to:
  /// **'Demonstração'**
  String get demoPanelTitle;

  /// No description provided for @demoPanelMessage.
  ///
  /// In pt, this message translates to:
  /// **'Só aparece nos builds de teste. Os dados são fictícios e nada é gravado.'**
  String get demoPanelMessage;

  /// No description provided for @demoScenarioTitle.
  ///
  /// In pt, this message translates to:
  /// **'O que as telas recebem'**
  String get demoScenarioTitle;

  /// No description provided for @demoScenarioNormal.
  ///
  /// In pt, this message translates to:
  /// **'Normal'**
  String get demoScenarioNormal;

  /// No description provided for @demoScenarioLoading.
  ///
  /// In pt, this message translates to:
  /// **'Carregando'**
  String get demoScenarioLoading;

  /// No description provided for @demoScenarioEmpty.
  ///
  /// In pt, this message translates to:
  /// **'Vazio'**
  String get demoScenarioEmpty;

  /// No description provided for @demoScenarioOffline.
  ///
  /// In pt, this message translates to:
  /// **'Sem internet'**
  String get demoScenarioOffline;

  /// No description provided for @demoScenarioError.
  ///
  /// In pt, this message translates to:
  /// **'Erro'**
  String get demoScenarioError;

  /// No description provided for @demoScenarioSlotUnavailable.
  ///
  /// In pt, this message translates to:
  /// **'Horário indisponível'**
  String get demoScenarioSlotUnavailable;

  /// No description provided for @demoSessionTitle.
  ///
  /// In pt, this message translates to:
  /// **'Quem está usando'**
  String get demoSessionTitle;

  /// No description provided for @demoSessionGuest.
  ///
  /// In pt, this message translates to:
  /// **'Convidada'**
  String get demoSessionGuest;

  /// No description provided for @demoSessionSignedIn.
  ///
  /// In pt, this message translates to:
  /// **'Com conta'**
  String get demoSessionSignedIn;

  /// No description provided for @demoRestart.
  ///
  /// In pt, this message translates to:
  /// **'Recomeçar do início'**
  String get demoRestart;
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
      <String>['pt'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'pt':
      return AppLocalizationsPt();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
