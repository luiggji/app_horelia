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

  /// No description provided for @welcomeTitle1.
  ///
  /// In pt, this message translates to:
  /// **'Agende. Cuide. Viva a sua melhor versão.'**
  String get welcomeTitle1;

  /// No description provided for @welcomeBody1.
  ///
  /// In pt, this message translates to:
  /// **'Encontre profissionais de confiança perto de você e agende em poucos toques.'**
  String get welcomeBody1;

  /// No description provided for @welcomePhoto1.
  ///
  /// In pt, this message translates to:
  /// **'Mulher de cabelos cacheados sorrindo num salão claro'**
  String get welcomePhoto1;

  /// No description provided for @welcomeTitle2.
  ///
  /// In pt, this message translates to:
  /// **'Seu tempo também é beleza.'**
  String get welcomeTitle2;

  /// No description provided for @welcomeBody2.
  ///
  /// In pt, this message translates to:
  /// **'Veja os horários livres e marque na hora, sem ligar e sem esperar resposta.'**
  String get welcomeBody2;

  /// No description provided for @welcomePhoto2.
  ///
  /// In pt, this message translates to:
  /// **'Mulher de roupão, sorrindo e cuidando da pele num ambiente claro'**
  String get welcomePhoto2;

  /// No description provided for @welcomeTitle3.
  ///
  /// In pt, this message translates to:
  /// **'Mãos de confiança, pertinho de você.'**
  String get welcomeTitle3;

  /// No description provided for @welcomeBody3.
  ///
  /// In pt, this message translates to:
  /// **'Conheça o trabalho, os preços e as avaliações de quem já foi antes de escolher.'**
  String get welcomeBody3;

  /// No description provided for @welcomePhoto3.
  ///
  /// In pt, this message translates to:
  /// **'Profissional de cabelos cacheados sorrindo no salão'**
  String get welcomePhoto3;

  /// No description provided for @welcomeStep.
  ///
  /// In pt, this message translates to:
  /// **'Foto {current} de {total}'**
  String welcomeStep(int current, int total);

  /// No description provided for @signInOrCreate.
  ///
  /// In pt, this message translates to:
  /// **'Entrar ou criar conta'**
  String get signInOrCreate;

  /// No description provided for @continueAsGuest.
  ///
  /// In pt, this message translates to:
  /// **'Continuar como convidada'**
  String get continueAsGuest;

  /// No description provided for @signInTitle.
  ///
  /// In pt, this message translates to:
  /// **'Bem-vinda à Horélia'**
  String get signInTitle;

  /// No description provided for @signInSubtitle.
  ///
  /// In pt, this message translates to:
  /// **'Entre em segundos. Se for a sua primeira vez, a conta é criada na hora.'**
  String get signInSubtitle;

  /// No description provided for @signInGoogle.
  ///
  /// In pt, this message translates to:
  /// **'Continuar com Google'**
  String get signInGoogle;

  /// No description provided for @signInApple.
  ///
  /// In pt, this message translates to:
  /// **'Continuar com Apple'**
  String get signInApple;

  /// No description provided for @signInLastUsed.
  ///
  /// In pt, this message translates to:
  /// **'Último acesso'**
  String get signInLastUsed;

  /// No description provided for @signInOrEmail.
  ///
  /// In pt, this message translates to:
  /// **'ou com o seu e-mail'**
  String get signInOrEmail;

  /// No description provided for @emailLabel.
  ///
  /// In pt, this message translates to:
  /// **'E-mail'**
  String get emailLabel;

  /// No description provided for @emailHint.
  ///
  /// In pt, this message translates to:
  /// **'voce@email.com'**
  String get emailHint;

  /// No description provided for @emailErrorRequired.
  ///
  /// In pt, this message translates to:
  /// **'Digite o seu e-mail.'**
  String get emailErrorRequired;

  /// No description provided for @emailErrorInvalid.
  ///
  /// In pt, this message translates to:
  /// **'Confira o e-mail: parece que falta alguma coisa.'**
  String get emailErrorInvalid;

  /// No description provided for @signInSendCode.
  ///
  /// In pt, this message translates to:
  /// **'Receber código'**
  String get signInSendCode;

  /// No description provided for @signInNoPassword.
  ///
  /// In pt, this message translates to:
  /// **'Sem senha: enviamos um código de 6 dígitos.'**
  String get signInNoPassword;

  /// No description provided for @legalContinue.
  ///
  /// In pt, this message translates to:
  /// **'Ao continuar, você aceita os'**
  String get legalContinue;

  /// No description provided for @legalTerms.
  ///
  /// In pt, this message translates to:
  /// **'Termos de Uso'**
  String get legalTerms;

  /// No description provided for @legalAnd.
  ///
  /// In pt, this message translates to:
  /// **'e a'**
  String get legalAnd;

  /// No description provided for @legalPrivacy.
  ///
  /// In pt, this message translates to:
  /// **'Política de Privacidade'**
  String get legalPrivacy;

  /// No description provided for @codeTitle.
  ///
  /// In pt, this message translates to:
  /// **'Digite o código'**
  String get codeTitle;

  /// No description provided for @codeSentTo.
  ///
  /// In pt, this message translates to:
  /// **'Enviamos um código de 6 dígitos para'**
  String get codeSentTo;

  /// No description provided for @codeChangeEmail.
  ///
  /// In pt, this message translates to:
  /// **'Trocar e-mail'**
  String get codeChangeEmail;

  /// No description provided for @codeFieldLabel.
  ///
  /// In pt, this message translates to:
  /// **'Código de 6 dígitos'**
  String get codeFieldLabel;

  /// No description provided for @codeResendIn.
  ///
  /// In pt, this message translates to:
  /// **'Reenviar código em'**
  String get codeResendIn;

  /// No description provided for @codeResend.
  ///
  /// In pt, this message translates to:
  /// **'Enviar um código novo'**
  String get codeResend;

  /// No description provided for @codeSpamHint.
  ///
  /// In pt, this message translates to:
  /// **'Não achou? Confira a caixa de spam. O código é conferido assim que você digitar o último número.'**
  String get codeSpamHint;

  /// No description provided for @codeError.
  ///
  /// In pt, this message translates to:
  /// **'Código incorreto. Confira e tente de novo.'**
  String get codeError;

  /// No description provided for @codeTooManyAttempts.
  ///
  /// In pt, this message translates to:
  /// **'Muitas tentativas. Espere um pouco e tente de novo.'**
  String get codeTooManyAttempts;

  /// No description provided for @signUpTitle.
  ///
  /// In pt, this message translates to:
  /// **'Vamos nos conhecer'**
  String get signUpTitle;

  /// No description provided for @signUpSubtitle.
  ///
  /// In pt, this message translates to:
  /// **'Com esses dados, o salão sabe quem vai atender.'**
  String get signUpSubtitle;

  /// No description provided for @nameLabel.
  ///
  /// In pt, this message translates to:
  /// **'Nome completo'**
  String get nameLabel;

  /// No description provided for @nameErrorRequired.
  ///
  /// In pt, this message translates to:
  /// **'Digite o seu nome.'**
  String get nameErrorRequired;

  /// No description provided for @nameErrorFull.
  ///
  /// In pt, this message translates to:
  /// **'Digite nome e sobrenome.'**
  String get nameErrorFull;

  /// No description provided for @nameErrorInvalid.
  ///
  /// In pt, this message translates to:
  /// **'Use só letras no nome.'**
  String get nameErrorInvalid;

  /// No description provided for @nameErrorTooLong.
  ///
  /// In pt, this message translates to:
  /// **'Esse nome está comprido demais.'**
  String get nameErrorTooLong;

  /// No description provided for @phoneLabel.
  ///
  /// In pt, this message translates to:
  /// **'Celular com WhatsApp'**
  String get phoneLabel;

  /// No description provided for @phoneHint.
  ///
  /// In pt, this message translates to:
  /// **'(43) 99999-0000'**
  String get phoneHint;

  /// No description provided for @phoneHelp.
  ///
  /// In pt, this message translates to:
  /// **'É por aqui que chegam a confirmação e o lembrete do seu horário.'**
  String get phoneHelp;

  /// No description provided for @phoneErrorRequired.
  ///
  /// In pt, this message translates to:
  /// **'Digite o seu celular.'**
  String get phoneErrorRequired;

  /// No description provided for @phoneErrorInvalid.
  ///
  /// In pt, this message translates to:
  /// **'Confira o número: DDD e 9 dígitos.'**
  String get phoneErrorInvalid;

  /// No description provided for @signUpAdult.
  ///
  /// In pt, this message translates to:
  /// **'Tenho 18 anos ou mais e aceito os'**
  String get signUpAdult;

  /// No description provided for @signUpAdultLabel.
  ///
  /// In pt, this message translates to:
  /// **'Tenho 18 anos ou mais e aceito os Termos de Uso e a Política de Privacidade'**
  String get signUpAdultLabel;

  /// No description provided for @signUpAdultRequired.
  ///
  /// In pt, this message translates to:
  /// **'Para criar a conta, confirme que tem 18 anos ou mais e aceite os termos.'**
  String get signUpAdultRequired;

  /// No description provided for @signUpMarketing.
  ///
  /// In pt, this message translates to:
  /// **'Quero receber novidades e ofertas.'**
  String get signUpMarketing;

  /// No description provided for @signUpPrivacy.
  ///
  /// In pt, this message translates to:
  /// **'Só pedimos o seu nome e o seu celular. Seus dados não são vendidos nem compartilhados.'**
  String get signUpPrivacy;

  /// No description provided for @signUpSubmit.
  ///
  /// In pt, this message translates to:
  /// **'Concluir'**
  String get signUpSubmit;

  /// No description provided for @permissionStep.
  ///
  /// In pt, this message translates to:
  /// **'Passo {current} de {total}'**
  String permissionStep(int current, int total);

  /// No description provided for @notNow.
  ///
  /// In pt, this message translates to:
  /// **'Agora não'**
  String get notNow;

  /// No description provided for @locationTitle.
  ///
  /// In pt, this message translates to:
  /// **'Veja o que está perto de você'**
  String get locationTitle;

  /// No description provided for @locationBody.
  ///
  /// In pt, this message translates to:
  /// **'Usamos a sua localização só para mostrar salões e profissionais próximos. Você pode desligar quando quiser.'**
  String get locationBody;

  /// No description provided for @locationAllow.
  ///
  /// In pt, this message translates to:
  /// **'Ativar localização'**
  String get locationAllow;

  /// No description provided for @locationIllustration.
  ///
  /// In pt, this message translates to:
  /// **'Mapa com três lugares marcados perto de você'**
  String get locationIllustration;

  /// No description provided for @locationSamplePlace.
  ///
  /// In pt, this message translates to:
  /// **'Studio Bela Flor'**
  String get locationSamplePlace;

  /// No description provided for @locationSampleDetail.
  ///
  /// In pt, this message translates to:
  /// **'Cabelo · Unhas'**
  String get locationSampleDetail;

  /// No description provided for @locationSampleDistance.
  ///
  /// In pt, this message translates to:
  /// **'450 m'**
  String get locationSampleDistance;

  /// No description provided for @notificationsTitle.
  ///
  /// In pt, this message translates to:
  /// **'Nunca perca um horário'**
  String get notificationsTitle;

  /// No description provided for @notificationsBody.
  ///
  /// In pt, this message translates to:
  /// **'Avisamos quando o salão confirmar, antes do atendimento e quando abrir uma vaga para você.'**
  String get notificationsBody;

  /// No description provided for @notificationsAllow.
  ///
  /// In pt, this message translates to:
  /// **'Ativar notificações'**
  String get notificationsAllow;

  /// No description provided for @notificationsIllustration.
  ///
  /// In pt, this message translates to:
  /// **'Exemplo de avisos: um lembrete de horário e uma vaga que abriu'**
  String get notificationsIllustration;

  /// No description provided for @notificationsSampleReminderTitle.
  ///
  /// In pt, this message translates to:
  /// **'Lembrete: amanhã às 14:30'**
  String get notificationsSampleReminderTitle;

  /// No description provided for @notificationsSampleReminderBody.
  ///
  /// In pt, this message translates to:
  /// **'Manicure em gel no Studio Bela Flor'**
  String get notificationsSampleReminderBody;

  /// No description provided for @notificationsSampleReminderTime.
  ///
  /// In pt, this message translates to:
  /// **'agora'**
  String get notificationsSampleReminderTime;

  /// No description provided for @notificationsSampleSlotTitle.
  ///
  /// In pt, this message translates to:
  /// **'Abriu uma vaga'**
  String get notificationsSampleSlotTitle;

  /// No description provided for @notificationsSampleSlotBody.
  ///
  /// In pt, this message translates to:
  /// **'Sábado às 10:00 com Ana Paula'**
  String get notificationsSampleSlotBody;

  /// No description provided for @notificationsSampleSlotTime.
  ///
  /// In pt, this message translates to:
  /// **'há 2 h'**
  String get notificationsSampleSlotTime;

  /// Botão de voltar da barra de cima.
  ///
  /// In pt, this message translates to:
  /// **'Voltar'**
  String get back;

  /// CLI-04, enquanto o código é conferido.
  ///
  /// In pt, this message translates to:
  /// **'Conferindo o código…'**
  String get codeChecking;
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
