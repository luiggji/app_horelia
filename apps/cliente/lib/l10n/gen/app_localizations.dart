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

  /// CLI-16 com o catálogo real e sem o mapa de verdade (spec 004, Q11).
  ///
  /// In pt, this message translates to:
  /// **'O mapa chega em breve'**
  String get discoverMapUnavailableTitle;

  /// CLI-16 sem o mapa de verdade (Q11).
  ///
  /// In pt, this message translates to:
  /// **'Enquanto isso, os mesmos lugares estão na lista, do mais relevante para o menos.'**
  String get discoverMapUnavailableMessage;

  /// CLI-16 sem o mapa: volta para a lista.
  ///
  /// In pt, this message translates to:
  /// **'Ver a lista'**
  String get discoverMapUnavailableAction;

  /// CLI-13 sem a localização da cliente: Mais perto e Distância desligados (spec 004, Q10a).
  ///
  /// In pt, this message translates to:
  /// **'Para ver o que está mais perto e filtrar pela distância, permita a localização nos ajustes do celular.'**
  String get filtersLocationOff;

  /// Título de uma tela que ainda não entrou.
  ///
  /// In pt, this message translates to:
  /// **'Em breve'**
  String get comingSoonTitle;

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

  /// Tela de um endereço que não existe (link errado ou antigo).
  ///
  /// In pt, this message translates to:
  /// **'Não encontramos esta página'**
  String get notFoundTitle;

  /// Tela de um endereço que não existe.
  ///
  /// In pt, this message translates to:
  /// **'O endereço pode ter mudado ou não existe mais.'**
  String get notFoundMessage;

  /// Tela de um endereço que não existe, botão.
  ///
  /// In pt, this message translates to:
  /// **'Ir para o Início'**
  String get notFoundAction;

  /// Tela que só existe com conta (meus dados, remarcar, avaliar), aberta por uma convidada.
  ///
  /// In pt, this message translates to:
  /// **'Entre para continuar'**
  String get accountOnlyTitle;

  /// Tela que só existe com conta, aberta por uma convidada.
  ///
  /// In pt, this message translates to:
  /// **'Esta parte é da sua conta. Entre ou crie a sua em segundos.'**
  String get accountOnlyMessage;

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
  /// **'Só aparece nos builds de teste. Salões, horários e agendamentos são fictícios; a sua conta é de verdade.'**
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

  /// No description provided for @demoRestart.
  ///
  /// In pt, this message translates to:
  /// **'Recomeçar do início'**
  String get demoRestart;

  /// No description provided for @demoRestartHint.
  ///
  /// In pt, this message translates to:
  /// **'Volta os dados dos salões ao começo e abre a splash. A sua conta continua como está.'**
  String get demoRestartHint;

  /// No description provided for @entryTitle.
  ///
  /// In pt, this message translates to:
  /// **'Seu tempo\ntambém é beleza.'**
  String get entryTitle;

  /// No description provided for @entrySubtitle.
  ///
  /// In pt, this message translates to:
  /// **'Veja os horários livres e marque na hora.'**
  String get entrySubtitle;

  /// No description provided for @entryPhoto.
  ///
  /// In pt, this message translates to:
  /// **'Mulher jovem de cabelo castanho liso e comprido, sorrindo de perto num salão de parede rosada'**
  String get entryPhoto;

  /// No description provided for @entryHeading.
  ///
  /// In pt, this message translates to:
  /// **'Entre ou crie sua conta em segundos'**
  String get entryHeading;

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

  /// No description provided for @signInEmail.
  ///
  /// In pt, this message translates to:
  /// **'Continuar com e-mail'**
  String get signInEmail;

  /// No description provided for @signInLastUsed.
  ///
  /// In pt, this message translates to:
  /// **'Último acesso'**
  String get signInLastUsed;

  /// No description provided for @emailTitle.
  ///
  /// In pt, this message translates to:
  /// **'Entrar com e-mail'**
  String get emailTitle;

  /// No description provided for @emailSubtitle.
  ///
  /// In pt, this message translates to:
  /// **'Sem senha: enviamos um código de 6 dígitos. Se for a sua primeira vez, a conta é criada na hora.'**
  String get emailSubtitle;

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
  /// **'Código incorreto ou vencido. Confira ou peça um novo.'**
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
  /// **'Avisamos antes do seu horário e quando abrir uma vaga para você.'**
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
  /// **'Lembrete: amanhã às 14:30 · Studio Bela Flor'**
  String get notificationsSampleReminderTitle;

  /// No description provided for @notificationsSampleReminderBody.
  ///
  /// In pt, this message translates to:
  /// **'Você vem? Toque para confirmar.'**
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

  /// Saída de uma folha aberta sozinha por link, sem tela embaixo (regra de fluxo 15).
  ///
  /// In pt, this message translates to:
  /// **'Fechar'**
  String get close;

  /// CLI-04, enquanto o código é conferido.
  ///
  /// In pt, this message translates to:
  /// **'Conferindo o código…'**
  String get codeChecking;

  /// CLI-10, saudação com o primeiro nome.
  ///
  /// In pt, this message translates to:
  /// **'Olá, {name}!'**
  String homeGreeting(String name);

  /// CLI-11, saudação da convidada.
  ///
  /// In pt, this message translates to:
  /// **'Bem-vinda!'**
  String get homeGreetingGuest;

  /// CLI-10, abaixo da saudação.
  ///
  /// In pt, this message translates to:
  /// **'O que vamos cuidar hoje?'**
  String get homeSubtitle;

  /// Texto do campo de busca.
  ///
  /// In pt, this message translates to:
  /// **'Buscar serviços ou lugares'**
  String get searchHint;

  /// Botão que apaga o texto da busca.
  ///
  /// In pt, this message translates to:
  /// **'Limpar busca'**
  String get searchClear;

  /// Nome da fileira de nichos, para leitor de tela.
  ///
  /// In pt, this message translates to:
  /// **'Tipos de serviço'**
  String get nichesLabel;

  /// CLI-10, frase do destaque.
  ///
  /// In pt, this message translates to:
  /// **'Seu tempo também é beleza'**
  String get homeBannerTitle;

  /// CLI-10, ação do destaque.
  ///
  /// In pt, this message translates to:
  /// **'Agendar agora'**
  String get homeBannerAction;

  /// CLI-10, título da seção.
  ///
  /// In pt, this message translates to:
  /// **'Seu próximo horário'**
  String get homeNextAppointment;

  /// Link que abre a lista completa.
  ///
  /// In pt, this message translates to:
  /// **'Ver todos'**
  String get seeAll;

  /// CLI-10, botão de agendar de novo.
  ///
  /// In pt, this message translates to:
  /// **'Repetir'**
  String get repeat;

  /// O mesmo botão, para leitor de tela.
  ///
  /// In pt, this message translates to:
  /// **'Repetir {service} em {place}'**
  String repeatLabel(String service, String place);

  /// CLI-10 e CLI-11, título da seção.
  ///
  /// In pt, this message translates to:
  /// **'Perto de você'**
  String get homeNearby;

  /// Link que abre o Descobrir no mapa.
  ///
  /// In pt, this message translates to:
  /// **'Ver no mapa'**
  String get seeOnMap;

  /// CLI-11, convite para criar conta.
  ///
  /// In pt, this message translates to:
  /// **'Entre para agendar'**
  String get homeGuestTitle;

  /// CLI-11, convite para criar conta.
  ///
  /// In pt, this message translates to:
  /// **'Crie sua conta em segundos e acompanhe seus horários.'**
  String get homeGuestMessage;

  /// Botão e link curtos que abrem o login.
  ///
  /// In pt, this message translates to:
  /// **'Entrar'**
  String get signInShort;

  /// Sino do Início, sem aviso novo.
  ///
  /// In pt, this message translates to:
  /// **'Notificações'**
  String get notificationsLabel;

  /// Sino do Início, com avisos novos.
  ///
  /// In pt, this message translates to:
  /// **'{count, plural, =1{Notificações, 1 não lida} other{Notificações, {count} não lidas}}'**
  String notificationsUnread(int count);

  /// Foto do Início que abre o perfil.
  ///
  /// In pt, this message translates to:
  /// **'Meu perfil'**
  String get myProfile;

  /// Início sem lugares na região.
  ///
  /// In pt, this message translates to:
  /// **'Ainda não há lugares por perto'**
  String get homeNoPlacesTitle;

  /// Início sem lugares na região.
  ///
  /// In pt, this message translates to:
  /// **'Estamos chegando à sua região. Volte em breve para ver os primeiros lugares.'**
  String get homeNoPlacesMessage;

  /// Cartão do próximo horário: lugar e quem atende.
  ///
  /// In pt, this message translates to:
  /// **'{place} · com {professional}'**
  String appointmentWith(String place, String professional);

  /// Etiqueta do agendamento confirmado.
  ///
  /// In pt, this message translates to:
  /// **'Confirmado'**
  String get statusConfirmed;

  /// Dia relativo, em minúsculas.
  ///
  /// In pt, this message translates to:
  /// **'hoje'**
  String get dayToday;

  /// Dia relativo, em minúsculas.
  ///
  /// In pt, this message translates to:
  /// **'amanhã'**
  String get dayTomorrow;

  /// Dia da semana por extenso, em minúsculas. d1 é segunda.
  ///
  /// In pt, this message translates to:
  /// **'{day, select, d1{segunda} d2{terça} d3{quarta} d4{quinta} d5{sexta} d6{sábado} other{domingo}}'**
  String weekdayName(String day);

  /// Próximo horário livre: "hoje às 16:30".
  ///
  /// In pt, this message translates to:
  /// **'{day} às {time}'**
  String slotAt(String day, String time);

  /// Dia e hora de um agendamento: "Hoje, às 16:00".
  ///
  /// In pt, this message translates to:
  /// **'{day}, às {time}'**
  String dayCommaTime(String day, String time);

  /// Mês por extenso, em minúsculas. m1 é janeiro.
  ///
  /// In pt, this message translates to:
  /// **'{month, select, m1{janeiro} m2{fevereiro} m3{março} m4{abril} m5{maio} m6{junho} m7{julho} m8{agosto} m9{setembro} m10{outubro} m11{novembro} other{dezembro}}'**
  String monthName(String month);

  /// Mês em três letras, em minúsculas.
  ///
  /// In pt, this message translates to:
  /// **'{month, select, m1{jan} m2{fev} m3{mar} m4{abr} m5{mai} m6{jun} m7{jul} m8{ago} m9{set} m10{out} m11{nov} other{dez}}'**
  String monthShort(String month);

  /// Dia da semana em três letras, em minúsculas. d1 é segunda.
  ///
  /// In pt, this message translates to:
  /// **'{day, select, d1{seg} d2{ter} d3{qua} d4{qui} d5{sex} d6{sáb} other{dom}}'**
  String weekdayShort(String day);

  /// Inicial do dia da semana, no topo do calendário.
  ///
  /// In pt, this message translates to:
  /// **'{day, select, d1{S} d2{T} d3{Q} d4{Q} d5{S} d6{S} other{D}}'**
  String weekdayInitial(String day);

  /// Data por extenso: "13 de novembro".
  ///
  /// In pt, this message translates to:
  /// **'{day} de {month}'**
  String dateLong(int day, String month);

  /// Data curta com o dia da semana: "sex, 13 nov".
  ///
  /// In pt, this message translates to:
  /// **'{weekday}, {day} {month}'**
  String dateWeekdayShort(String weekday, int day, String month);

  /// Data por extenso com o dia da semana: "sexta, 13 de novembro".
  ///
  /// In pt, this message translates to:
  /// **'{weekday}, {date}'**
  String dateWeekdayLong(String weekday, String date);

  /// Título do calendário: "novembro de 2026" (a tela põe a maiúscula).
  ///
  /// In pt, this message translates to:
  /// **'{month} de {year}'**
  String monthYear(String month, int year);

  /// Duração de menos de uma hora: "40 min".
  ///
  /// In pt, this message translates to:
  /// **'{minutes} min'**
  String durationMinutes(int minutes);

  /// Duração de horas inteiras: "2h".
  ///
  /// In pt, this message translates to:
  /// **'{hours}h'**
  String durationHours(int hours);

  /// Duração com horas e minutos: "1h15".
  ///
  /// In pt, this message translates to:
  /// **'{hours}h{minutes}'**
  String durationHoursMinutes(int hours, String minutes);

  /// Junta dois nomes: "Ana Paula e Bianca".
  ///
  /// In pt, this message translates to:
  /// **'{first} e {last}'**
  String listAnd(String first, String last);

  /// Junta duas opções: "manhã ou tarde".
  ///
  /// In pt, this message translates to:
  /// **'{first} ou {last}'**
  String listOr(String first, String last);

  /// Depois do rótulo de um campo que pode ficar vazio.
  ///
  /// In pt, this message translates to:
  /// **'(opcional)'**
  String get optionalSuffix;

  /// Aviso rápido ao tocar num atalho que sai do app (WhatsApp, Instagram, mapa, calendário ou compartilhar), só no modo demonstração.
  ///
  /// In pt, this message translates to:
  /// **'Na demonstração, este atalho ainda não abre.'**
  String get demoOutsideApp;

  /// CLI-40, o que o alternador escolhe, para o leitor de tela.
  ///
  /// In pt, this message translates to:
  /// **'Próximos ou anteriores'**
  String get appointmentsTabsLabel;

  /// CLI-40.
  ///
  /// In pt, this message translates to:
  /// **'Próximos'**
  String get appointmentsUpcoming;

  /// CLI-40.
  ///
  /// In pt, this message translates to:
  /// **'Anteriores'**
  String get appointmentsPast;

  /// Selo do horário depois que a cliente confirma que vai (DS-06).
  ///
  /// In pt, this message translates to:
  /// **'Presença confirmada'**
  String get appointmentStatusAttendance;

  /// Selo neutro de um horário cancelado pela cliente (DS-06).
  ///
  /// In pt, this message translates to:
  /// **'Cancelado por você'**
  String get appointmentStatusCancelledByYou;

  /// CLI-40 e CLI-41, quando o salão pede a confirmação de presença.
  ///
  /// In pt, this message translates to:
  /// **'Você vem?'**
  String get appointmentAttendanceQuestion;

  /// CLI-41, abaixo de "Você vem?".
  ///
  /// In pt, this message translates to:
  /// **'Avise o salão.'**
  String get appointmentAttendanceHint;

  /// CLI-40 e CLI-41.
  ///
  /// In pt, this message translates to:
  /// **'Confirmar presença'**
  String get appointmentConfirmAttendance;

  /// Botão de confirmar presença, enquanto confirma.
  ///
  /// In pt, this message translates to:
  /// **'Confirmando…'**
  String get appointmentConfirmingAttendance;

  /// CLI-41, aviso verde depois de confirmar.
  ///
  /// In pt, this message translates to:
  /// **'Presença confirmada.'**
  String get appointmentAttendanceDoneLead;

  /// CLI-41, aviso verde depois de confirmar.
  ///
  /// In pt, this message translates to:
  /// **'O salão já sabe que você vem.'**
  String get appointmentAttendanceDoneMessage;

  /// Aviso de erro ao confirmar presença.
  ///
  /// In pt, this message translates to:
  /// **'Não deu para confirmar a sua presença.'**
  String get appointmentAttendanceFailedLead;

  /// Segunda frase dos avisos de erro de uma ação.
  ///
  /// In pt, this message translates to:
  /// **'Tente de novo em instantes.'**
  String get appointmentTryAgainSoon;

  /// CLI-40, o cartão inteiro para o leitor de tela.
  ///
  /// In pt, this message translates to:
  /// **'{day}, às {time}, no {place}. {services}. {status}'**
  String appointmentCardLabel(
    String day,
    String time,
    String place,
    String services,
    String status,
  );

  /// CLI-40.
  ///
  /// In pt, this message translates to:
  /// **'Na lista de espera'**
  String get appointmentsWaitlistTitle;

  /// CLI-40, cartão da lista de espera.
  ///
  /// In pt, this message translates to:
  /// **'{place} · {service}'**
  String waitlistItemTitle(String place, String service);

  /// CLI-40, dia e período da lista de espera: "Sáb, 14 nov · manhã ou tarde".
  ///
  /// In pt, this message translates to:
  /// **'{day} · {periods}'**
  String waitlistItemWhen(String day, String periods);

  /// Período do dia, em minúsculas.
  ///
  /// In pt, this message translates to:
  /// **'{period, select, morning{manhã} afternoon{tarde} other{noite}}'**
  String periodName(String period);

  /// Título de um grupo de horários (CLI-31, CLI-43).
  ///
  /// In pt, this message translates to:
  /// **'{period, select, morning{Manhã} afternoon{Tarde} other{Noite}}'**
  String periodTitle(String period);

  /// Nome do grupo de horários, para o leitor de tela.
  ///
  /// In pt, this message translates to:
  /// **'{period, select, morning{Horários da manhã} afternoon{Horários da tarde} other{Horários da noite}}'**
  String periodSlotsLabel(String period);

  /// CLI-40, link do cartão da lista de espera.
  ///
  /// In pt, this message translates to:
  /// **'Sair'**
  String get waitlistLeave;

  /// O que o link "Sair" faz, para o leitor de tela.
  ///
  /// In pt, this message translates to:
  /// **'Sair da lista de espera do {place}'**
  String waitlistLeaveLabel(String place);

  /// Folha de confirmação (DS-06, decisão com risco).
  ///
  /// In pt, this message translates to:
  /// **'Sair da lista de espera?'**
  String get waitlistLeaveTitle;

  /// Folha de confirmação de sair da lista de espera.
  ///
  /// In pt, this message translates to:
  /// **'Você deixa de ser avisada se abrir um horário de {service} no {place} em {day}.'**
  String waitlistLeaveMessage(String service, String place, String day);

  /// Ação principal da folha de sair da lista de espera.
  ///
  /// In pt, this message translates to:
  /// **'Continuar na lista'**
  String get waitlistStay;

  /// Ação que tira a cliente da lista de espera.
  ///
  /// In pt, this message translates to:
  /// **'Sair da lista'**
  String get waitlistLeaveConfirm;

  /// Aviso de erro ao sair da lista de espera.
  ///
  /// In pt, this message translates to:
  /// **'Não deu para sair da lista.'**
  String get waitlistLeaveFailedLead;

  /// CLI-45.
  ///
  /// In pt, this message translates to:
  /// **'Nenhum horário marcado'**
  String get appointmentsEmptyTitle;

  /// CLI-45.
  ///
  /// In pt, this message translates to:
  /// **'Quando você agendar, seu horário aparece aqui, com lembrete e o caminho até o salão.'**
  String get appointmentsEmptyMessage;

  /// CLI-45.
  ///
  /// In pt, this message translates to:
  /// **'Encontrar um horário'**
  String get appointmentsEmptyAction;

  /// Aba Anteriores sem nada.
  ///
  /// In pt, this message translates to:
  /// **'Nenhum atendimento ainda'**
  String get appointmentsPastEmptyTitle;

  /// Aba Anteriores sem nada.
  ///
  /// In pt, this message translates to:
  /// **'Depois do seu primeiro horário, o histórico fica aqui, para avaliar e agendar de novo.'**
  String get appointmentsPastEmptyMessage;

  /// Aba Agendamentos para convidada.
  ///
  /// In pt, this message translates to:
  /// **'Entre para ver seus horários'**
  String get appointmentsGuestTitle;

  /// Aba Agendamentos para convidada.
  ///
  /// In pt, this message translates to:
  /// **'Com a sua conta, os horários que você marcar ficam aqui, com lembrete e o caminho até o salão.'**
  String get appointmentsGuestMessage;

  /// CLI-40, Anteriores.
  ///
  /// In pt, this message translates to:
  /// **'Agendar de novo'**
  String get appointmentBookAgain;

  /// CLI-40, Anteriores.
  ///
  /// In pt, this message translates to:
  /// **'Avaliar'**
  String get appointmentReview;

  /// CLI-40, a nota dada, para o leitor de tela.
  ///
  /// In pt, this message translates to:
  /// **'{rating, plural, =1{Você avaliou com 1 estrela} other{Você avaliou com {rating} estrelas}}'**
  String appointmentReviewedLabel(int rating);

  /// CLI-40, Anteriores: "com Bianca · R$ 85,00".
  ///
  /// In pt, this message translates to:
  /// **'com {professional} · {price}'**
  String appointmentWithPrice(String professional, String price);

  /// CLI-41.
  ///
  /// In pt, this message translates to:
  /// **'Seu horário'**
  String get appointmentDetailTitle;

  /// CLI-41, acima da hora no cartão. Aparece em maiúsculas.
  ///
  /// In pt, this message translates to:
  /// **'Horário'**
  String get appointmentTimeLabel;

  /// CLI-41.
  ///
  /// In pt, this message translates to:
  /// **'Total, pago no salão'**
  String get appointmentTotalLabel;

  /// CLI-41, o topo do cartão, para o leitor de tela.
  ///
  /// In pt, this message translates to:
  /// **'Abrir o perfil do {place}'**
  String appointmentOpenPlace(String place);

  /// CLI-41.
  ///
  /// In pt, this message translates to:
  /// **'Como chegar'**
  String get appointmentDirections;

  /// CLI-41, a linha Como chegar para o leitor de tela: abre o perfil do salão dentro do app (spec 002).
  ///
  /// In pt, this message translates to:
  /// **'Como chegar, abre o perfil do {place}'**
  String appointmentDirectionsLabel(String place);

  /// CLI-41, antes de quando o lembrete chega.
  ///
  /// In pt, this message translates to:
  /// **'Lembrete'**
  String get appointmentReminder;

  /// CLI-41, quando o lembrete chega, curto.
  ///
  /// In pt, this message translates to:
  /// **'{lead, select, hours24{24 h antes} hours6{6 h antes} hours2{2 h antes} other{30 min antes}}'**
  String reminderLeadShort(String lead);

  /// CLI-41, link do lembrete.
  ///
  /// In pt, this message translates to:
  /// **'Alterar'**
  String get appointmentReminderChange;

  /// CLI-41, a linha do lembrete, para o leitor de tela.
  ///
  /// In pt, this message translates to:
  /// **'Lembrete {lead}. Alterar'**
  String appointmentReminderLabel(String lead);

  /// CLI-41.
  ///
  /// In pt, this message translates to:
  /// **'Pôr no calendário do celular'**
  String get appointmentAddToCalendar;

  /// CLI-41, link discreto de contato com o salão.
  ///
  /// In pt, this message translates to:
  /// **'Tirar uma dúvida pelo WhatsApp'**
  String get appointmentWhatsapp;

  /// Leitor de tela, linha que sai do app.
  ///
  /// In pt, this message translates to:
  /// **'{label}, abre fora do app'**
  String opensOutside(String label);

  /// CLI-41, o prazo.
  ///
  /// In pt, this message translates to:
  /// **'Você pode cancelar ou remarcar até {day}, às {time}.'**
  String appointmentChangeUntil(String day, String time);

  /// CLI-41, quando o prazo já passou.
  ///
  /// In pt, this message translates to:
  /// **'Falta menos de {hours} horas para o seu horário. Se precisar mudar, prefira remarcar.'**
  String appointmentNoticePassed(int hours);

  /// CLI-41, ação em vermelho.
  ///
  /// In pt, this message translates to:
  /// **'Cancelar'**
  String get appointmentCancel;

  /// CLI-41 e CLI-42.
  ///
  /// In pt, this message translates to:
  /// **'Remarcar'**
  String get appointmentReschedule;

  /// Detalhe de um horário que não existe mais.
  ///
  /// In pt, this message translates to:
  /// **'Não achamos esse horário'**
  String get appointmentNotFoundTitle;

  /// Detalhe de um horário que não existe mais.
  ///
  /// In pt, this message translates to:
  /// **'Ele pode ter sido cancelado ou remarcado. Confira os seus agendamentos.'**
  String get appointmentNotFoundMessage;

  /// Volta para a aba Agendamentos.
  ///
  /// In pt, this message translates to:
  /// **'Ver meus agendamentos'**
  String get appointmentsSeeMine;

  /// CLI-42.
  ///
  /// In pt, this message translates to:
  /// **'Cancelar este horário?'**
  String get cancelTitle;

  /// CLI-42: "Sexta, 13 de novembro, às 15:00, no Studio Bela Flor."
  ///
  /// In pt, this message translates to:
  /// **'{day}, às {time}, no {place}.'**
  String cancelWhen(String day, String time, String place);

  /// CLI-42.
  ///
  /// In pt, this message translates to:
  /// **'Está dentro do prazo.'**
  String get cancelWithinLead;

  /// CLI-42.
  ///
  /// In pt, this message translates to:
  /// **'A vaga volta para a agenda e vai para quem está na lista de espera.'**
  String get cancelWithinMessage;

  /// CLI-42.
  ///
  /// In pt, this message translates to:
  /// **'Quer contar o motivo?'**
  String get cancelReasonQuestion;

  /// CLI-42, os motivos.
  ///
  /// In pt, this message translates to:
  /// **'{reason, select, unforeseen{Tive um imprevisto} changedMind{Mudei de ideia} foundOtherTime{Achei outro horário} other{Outro}}'**
  String cancelReason(String reason);

  /// CLI-42, a ação que preserva o horário.
  ///
  /// In pt, this message translates to:
  /// **'Manter meu horário'**
  String get cancelKeep;

  /// CLI-42.
  ///
  /// In pt, this message translates to:
  /// **'Cancelar agendamento'**
  String get cancelConfirm;

  /// CLI-42, enquanto cancela.
  ///
  /// In pt, this message translates to:
  /// **'Cancelando…'**
  String get cancelConfirming;

  /// CLI-42.
  ///
  /// In pt, this message translates to:
  /// **'Prefiro remarcar'**
  String get cancelPreferReschedule;

  /// CLI-42 fora do prazo.
  ///
  /// In pt, this message translates to:
  /// **'Falta menos de {hours} horas'**
  String cancelLateTitle(int hours);

  /// CLI-42 fora do prazo: "Seu horário é hoje, às 15:00, no Studio Bela Flor."
  ///
  /// In pt, this message translates to:
  /// **'Seu horário é {day}, às {time}, no {place}.'**
  String cancelLateWhen(String day, String time, String place);

  /// CLI-42 fora do prazo.
  ///
  /// In pt, this message translates to:
  /// **'O salão pede {hours} h de antecedência.'**
  String cancelLateLead(int hours);

  /// CLI-42 fora do prazo.
  ///
  /// In pt, this message translates to:
  /// **'Cancelando agora, é difícil outra cliente ocupar a vaga. Se der, prefira remarcar.'**
  String get cancelLateMessage;

  /// CLI-42 fora do prazo.
  ///
  /// In pt, this message translates to:
  /// **'Cancelar mesmo assim'**
  String get cancelAnyway;

  /// Aviso de erro ao cancelar.
  ///
  /// In pt, this message translates to:
  /// **'Não deu para cancelar.'**
  String get cancelFailedLead;

  /// Aviso de erro ao cancelar.
  ///
  /// In pt, this message translates to:
  /// **'Seu horário continua marcado. Tente de novo.'**
  String get cancelFailedMessage;

  /// CLI-46.
  ///
  /// In pt, this message translates to:
  /// **'Quando avisar você?'**
  String get reminderTitle;

  /// CLI-46: "Vale para o horário de sexta, 13 de novembro, às 15:00."
  ///
  /// In pt, this message translates to:
  /// **'Vale para o horário de {day}, às {time}.'**
  String reminderFor(String day, String time);

  /// CLI-46 aberta pelas preferências de notificação (CLI-62).
  ///
  /// In pt, this message translates to:
  /// **'Vale para os próximos horários que você marcar.'**
  String get reminderForNext;

  /// CLI-46.
  ///
  /// In pt, this message translates to:
  /// **'O aviso chega pela notificação do app e pelo WhatsApp.'**
  String get reminderChannels;

  /// Aviso de erro ao salvar o lembrete.
  ///
  /// In pt, this message translates to:
  /// **'Não deu para salvar o lembrete.'**
  String get reminderFailedLead;

  /// CLI-43.
  ///
  /// In pt, this message translates to:
  /// **'Novo dia e horário'**
  String get rescheduleHeading;

  /// CLI-43, antes do dia e da hora atuais.
  ///
  /// In pt, this message translates to:
  /// **'Hoje está marcado para'**
  String get rescheduleCurrent;

  /// Calendário.
  ///
  /// In pt, this message translates to:
  /// **'Mês anterior'**
  String get calendarPrevious;

  /// Calendário.
  ///
  /// In pt, this message translates to:
  /// **'Próximo mês'**
  String get calendarNext;

  /// Situação de um dia do calendário, para o leitor de tela (DS-06).
  ///
  /// In pt, this message translates to:
  /// **'{level, select, available{com vagas} few{poucas vagas} full{lotado} other{fechado}}'**
  String availabilityName(String level);

  /// CLI-43, o dia em que o horário está hoje, para o leitor de tela.
  ///
  /// In pt, this message translates to:
  /// **'dia marcado hoje'**
  String get calendarMarkedDay;

  /// Dia escolhido no calendário, para o leitor de tela.
  ///
  /// In pt, this message translates to:
  /// **'selecionado'**
  String get calendarSelectedDay;

  /// CLI-31 e CLI-43.
  ///
  /// In pt, this message translates to:
  /// **'{count, plural, =1{1 horário livre} other{{count} horários livres}}'**
  String slotsFree(int count);

  /// CLI-43, rodapé.
  ///
  /// In pt, this message translates to:
  /// **'Mesmos serviços e equipe'**
  String get rescheduleSame;

  /// CLI-43.
  ///
  /// In pt, this message translates to:
  /// **'Confirmar'**
  String get rescheduleConfirm;

  /// CLI-43, enquanto remarca.
  ///
  /// In pt, this message translates to:
  /// **'Remarcando…'**
  String get rescheduleConfirming;

  /// CLI-43, rodapé antes de escolher.
  ///
  /// In pt, this message translates to:
  /// **'Escolha o dia e o horário'**
  String get reschedulePick;

  /// CLI-43, antes de escolher o dia.
  ///
  /// In pt, this message translates to:
  /// **'Toque num dia para ver os horários livres.'**
  String get reschedulePickDay;

  /// CLI-43, rodapé com o dia escolhido e sem horário.
  ///
  /// In pt, this message translates to:
  /// **'Escolha um horário'**
  String get reschedulePickSlot;

  /// CLI-31 e CLI-43, resumo do rodapé: "Seg, 16 nov · 10:30".
  ///
  /// In pt, this message translates to:
  /// **'{day} · {time}'**
  String summaryDayTime(String day, String time);

  /// CLI-32: "Sábado, 14, está lotado".
  ///
  /// In pt, this message translates to:
  /// **'{weekday}, {day}, está lotado'**
  String dayFullTitle(String weekday, int day);

  /// CLI-43, dia lotado.
  ///
  /// In pt, this message translates to:
  /// **'Todos os horários deste dia já foram reservados. Escolha outro dia.'**
  String get dayFullMessage;

  /// Aviso quando outra cliente pega o horário antes (DS-06).
  ///
  /// In pt, this message translates to:
  /// **'Esse horário acabou de ser reservado.'**
  String get slotTakenLead;

  /// Aviso quando outra cliente pega o horário antes.
  ///
  /// In pt, this message translates to:
  /// **'Outra cliente confirmou um instante antes. Escolha outro horário.'**
  String get slotTakenMessage;

  /// Aviso de erro ao remarcar.
  ///
  /// In pt, this message translates to:
  /// **'Não deu para remarcar.'**
  String get rescheduleFailedLead;

  /// Aviso de erro ao remarcar.
  ///
  /// In pt, this message translates to:
  /// **'Seu horário continua como estava. Tente de novo.'**
  String get rescheduleFailedMessage;

  /// Aviso de erro ao buscar os horários de um dia.
  ///
  /// In pt, this message translates to:
  /// **'Não deu para ver os horários deste dia.'**
  String get slotsFailedLead;

  /// CLI-44.
  ///
  /// In pt, this message translates to:
  /// **'Como foi?'**
  String get reviewTitle;

  /// CLI-44, para o leitor de tela.
  ///
  /// In pt, this message translates to:
  /// **'Nota de 1 a 5 para o lugar'**
  String get reviewStarsLabel;

  /// CLI-44.
  ///
  /// In pt, this message translates to:
  /// **'O que você mais gostou?'**
  String get reviewPraiseQuestion;

  /// CLI-44, os elogios.
  ///
  /// In pt, this message translates to:
  /// **'{praise, select, service{Atendimento} punctuality{Pontualidade} result{Resultado} ambience{Ambiente} other{Preço justo}}'**
  String reviewPraise(String praise);

  /// CLI-44.
  ///
  /// In pt, this message translates to:
  /// **'Quer contar como foi?'**
  String get reviewCommentLabel;

  /// CLI-44.
  ///
  /// In pt, this message translates to:
  /// **'Ex.: a Bianca foi caprichosa e o esmalte durou.'**
  String get reviewCommentHint;

  /// CLI-44.
  ///
  /// In pt, this message translates to:
  /// **'Adicionar foto'**
  String get reviewAddPhoto;

  /// CLI-44.
  ///
  /// In pt, this message translates to:
  /// **'Enviar avaliação'**
  String get reviewSend;

  /// CLI-44, enquanto envia.
  ///
  /// In pt, this message translates to:
  /// **'Enviando…'**
  String get reviewSending;

  /// Avaliar, aberto para um horário que ainda não aconteceu ou foi cancelado.
  ///
  /// In pt, this message translates to:
  /// **'Não dá para avaliar este horário'**
  String get reviewNotPossibleTitle;

  /// Avaliar, botão quando não há o que avaliar.
  ///
  /// In pt, this message translates to:
  /// **'Ver meus agendamentos'**
  String get reviewSeeAppointments;

  /// Cartão de lugar, antes do horário livre.
  ///
  /// In pt, this message translates to:
  /// **'Próximo horário:'**
  String get placeNextSlot;

  /// Nota do lugar, para leitor de tela.
  ///
  /// In pt, this message translates to:
  /// **'{count, plural, =1{Nota {rating} de 5, 1 avaliação} other{Nota {rating} de 5, {count} avaliações}}'**
  String placeRatingLabel(String rating, int count);

  /// Coração do cartão, lugar ainda não salvo.
  ///
  /// In pt, this message translates to:
  /// **'Favoritar {name}'**
  String favoriteAdd(String name);

  /// Coração do cartão, lugar já salvo.
  ///
  /// In pt, this message translates to:
  /// **'Tirar {name} dos favoritos'**
  String favoriteRemove(String name);

  /// Distância curta.
  ///
  /// In pt, this message translates to:
  /// **'{meters} m'**
  String distanceInMeters(int meters);

  /// Distância em quilômetros, já com vírgula.
  ///
  /// In pt, this message translates to:
  /// **'{km} km'**
  String distanceInKm(String km);

  /// Nome do alternador do Descobrir, para leitor de tela.
  ///
  /// In pt, this message translates to:
  /// **'Ver em lista ou em mapa'**
  String get discoverViewToggle;

  /// Alternador do Descobrir.
  ///
  /// In pt, this message translates to:
  /// **'Lista'**
  String get viewList;

  /// Alternador do Descobrir.
  ///
  /// In pt, this message translates to:
  /// **'Mapa'**
  String get viewMap;

  /// Botão e título dos filtros.
  ///
  /// In pt, this message translates to:
  /// **'Filtros'**
  String get filtersLabel;

  /// Botão dos filtros quando há filtro ligado.
  ///
  /// In pt, this message translates to:
  /// **'{count, plural, =1{Filtros, 1 em uso} other{Filtros, {count} em uso}}'**
  String filtersActive(int count);

  /// Nome da fileira de filtros rápidos, para leitor de tela.
  ///
  /// In pt, this message translates to:
  /// **'Filtros rápidos'**
  String get quickFiltersLabel;

  /// Filtro rápido.
  ///
  /// In pt, this message translates to:
  /// **'Horário hoje'**
  String get quickToday;

  /// Filtro rápido e ordem.
  ///
  /// In pt, this message translates to:
  /// **'Mais perto'**
  String get quickNearest;

  /// Filtro rápido e ordem.
  ///
  /// In pt, this message translates to:
  /// **'Melhor avaliados'**
  String get quickBestRated;

  /// Filtro rápido.
  ///
  /// In pt, this message translates to:
  /// **'Aberto agora'**
  String get quickOpenNow;

  /// Quantos lugares a busca achou.
  ///
  /// In pt, this message translates to:
  /// **'{count, plural, =1{1 lugar} other{{count} lugares}}'**
  String placesCount(int count);

  /// CLI-15a, para leitor de tela.
  ///
  /// In pt, this message translates to:
  /// **'Buscando lugares'**
  String get discoverSearching;

  /// CLI-15b.
  ///
  /// In pt, this message translates to:
  /// **'Nenhum horário livre hoje'**
  String get emptyTodayTitle;

  /// CLI-15b, com o que foi buscado.
  ///
  /// In pt, this message translates to:
  /// **'Os lugares com {query} em {city} já estão com a agenda de hoje cheia.'**
  String emptyTodayMessage(String query, String city);

  /// CLI-15b, sem texto na busca.
  ///
  /// In pt, this message translates to:
  /// **'Os lugares em {city} já estão com a agenda de hoje cheia.'**
  String emptyTodayMessageNoQuery(String city);

  /// CLI-15b, tira o filtro de hoje.
  ///
  /// In pt, this message translates to:
  /// **'Ver os próximos dias'**
  String get emptyTodayAction;

  /// Busca sem resultado, sem o filtro de hoje.
  ///
  /// In pt, this message translates to:
  /// **'Nada encontrado por aqui'**
  String get emptySearchTitle;

  /// Busca sem resultado.
  ///
  /// In pt, this message translates to:
  /// **'Não achamos lugares com “{query}” em {city}. Confira o nome ou tire algum filtro.'**
  String emptySearchMessage(String query, String city);

  /// Busca sem resultado e sem texto.
  ///
  /// In pt, this message translates to:
  /// **'Não achamos lugares em {city} com esses filtros.'**
  String emptySearchMessageNoQuery(String city);

  /// Tira todos os filtros da busca.
  ///
  /// In pt, this message translates to:
  /// **'Limpar filtros'**
  String get clearFilters;

  /// CLI-15b, acima das buscas sugeridas.
  ///
  /// In pt, this message translates to:
  /// **'Com horário hoje por aqui'**
  String get emptyAlternatives;

  /// CLI-15d, segunda saída.
  ///
  /// In pt, this message translates to:
  /// **'Voltar para o Início'**
  String get backToHome;

  /// CLI-16, descrição do mapa.
  ///
  /// In pt, this message translates to:
  /// **'{count, plural, =1{Mapa de {city} com 1 lugar marcado} other{Mapa de {city} com {count} lugares marcados}}'**
  String mapLabel(String city, int count);

  /// CLI-16.
  ///
  /// In pt, this message translates to:
  /// **'Buscar nesta área'**
  String get mapSearchArea;

  /// CLI-16.
  ///
  /// In pt, this message translates to:
  /// **'Centralizar em mim'**
  String get mapLocate;

  /// CLI-16.
  ///
  /// In pt, this message translates to:
  /// **'Você está aqui'**
  String get mapYouAreHere;

  /// CLI-16, marcador escolhido.
  ///
  /// In pt, this message translates to:
  /// **'{name}, selecionado'**
  String mapSelected(String name);

  /// CLI-13.
  ///
  /// In pt, this message translates to:
  /// **'Fechar filtros'**
  String get filtersClose;

  /// CLI-13.
  ///
  /// In pt, this message translates to:
  /// **'Ordenar por'**
  String get filterSort;

  /// CLI-13.
  ///
  /// In pt, this message translates to:
  /// **'Relevância'**
  String get sortRelevance;

  /// CLI-13.
  ///
  /// In pt, this message translates to:
  /// **'Menor preço'**
  String get sortLowestPrice;

  /// CLI-13.
  ///
  /// In pt, this message translates to:
  /// **'Quando'**
  String get filterWhen;

  /// CLI-13.
  ///
  /// In pt, this message translates to:
  /// **'Hoje'**
  String get whenToday;

  /// CLI-13.
  ///
  /// In pt, this message translates to:
  /// **'Amanhã'**
  String get whenTomorrow;

  /// CLI-13.
  ///
  /// In pt, this message translates to:
  /// **'Distância de você'**
  String get filterDistance;

  /// CLI-13.
  ///
  /// In pt, this message translates to:
  /// **'Faixa de preço'**
  String get filterPrice;

  /// CLI-13, faixa de preço escolhida.
  ///
  /// In pt, this message translates to:
  /// **'{min} a {max}'**
  String priceRange(String min, String max);

  /// CLI-13.
  ///
  /// In pt, this message translates to:
  /// **'Atende a domicílio'**
  String get filterHomeService;

  /// CLI-13.
  ///
  /// In pt, this message translates to:
  /// **'Acessível para cadeira de rodas'**
  String get filterWheelchair;

  /// CLI-13, rodapé.
  ///
  /// In pt, this message translates to:
  /// **'Limpar'**
  String get filtersClear;

  /// CLI-13, enquanto conta os lugares.
  ///
  /// In pt, this message translates to:
  /// **'Ver lugares'**
  String get filtersApply;

  /// CLI-13, botão que aplica.
  ///
  /// In pt, this message translates to:
  /// **'{count, plural, =1{Ver 1 lugar} other{Ver {count} lugares}}'**
  String filtersApplyCount(int count);

  /// CLI-13, quando nada combina.
  ///
  /// In pt, this message translates to:
  /// **'Nenhum lugar com esses filtros'**
  String get filtersApplyNone;

  /// CLI-14.
  ///
  /// In pt, this message translates to:
  /// **'Serviços'**
  String get searchServices;

  /// CLI-14.
  ///
  /// In pt, this message translates to:
  /// **'Lugares'**
  String get searchPlaces;

  /// CLI-14.
  ///
  /// In pt, this message translates to:
  /// **'Buscas recentes'**
  String get searchRecent;

  /// CLI-14, apaga as buscas recentes.
  ///
  /// In pt, this message translates to:
  /// **'Limpar'**
  String get searchClearRecent;

  /// CLI-14, ao lado do serviço sugerido.
  ///
  /// In pt, this message translates to:
  /// **'{count, plural, =1{{niche} · 1 lugar} other{{niche} · {count} lugares}}'**
  String serviceSuggestionInfo(String niche, int count);

  /// CLI-14, sem sugestão.
  ///
  /// In pt, this message translates to:
  /// **'Nada com “{query}” por enquanto. Confira se o nome está certo ou busque assim mesmo.'**
  String searchNothing(String query);

  /// CLI-14, busca exatamente o que foi digitado.
  ///
  /// In pt, this message translates to:
  /// **'Buscar por “{query}”'**
  String searchFor(String query);

  /// CLI-20, aba do perfil do lugar.
  ///
  /// In pt, this message translates to:
  /// **'Serviços'**
  String get placeTabServices;

  /// CLI-22, aba do perfil do lugar.
  ///
  /// In pt, this message translates to:
  /// **'Equipe'**
  String get placeTabTeam;

  /// CLI-24, aba do perfil do lugar.
  ///
  /// In pt, this message translates to:
  /// **'Avaliações'**
  String get placeTabReviews;

  /// CLI-25, aba do perfil do lugar.
  ///
  /// In pt, this message translates to:
  /// **'Sobre'**
  String get placeTabAbout;

  /// CLI-20, nome das abas para o leitor de tela.
  ///
  /// In pt, this message translates to:
  /// **'Seções do lugar'**
  String get placeTabsLabel;

  /// CLI-20, botão do topo do perfil.
  ///
  /// In pt, this message translates to:
  /// **'Compartilhar'**
  String get placeShare;

  /// CLI-20 e CLI-23, contador sobre a foto.
  ///
  /// In pt, this message translates to:
  /// **'{current}/{total}'**
  String placePhotoCounter(int current, int total);

  /// CLI-20 e CLI-23, contador para o leitor de tela.
  ///
  /// In pt, this message translates to:
  /// **'Foto {current} de {total}'**
  String placePhotoLabel(int current, int total);

  /// CLI-20, ao lado da nota.
  ///
  /// In pt, this message translates to:
  /// **'{count, plural, =1{(1 avaliação)} other{({count} avaliações)}}'**
  String placeReviewCount(int count);

  /// CLI-20 e CLI-25, distância até o lugar.
  ///
  /// In pt, this message translates to:
  /// **'a {distance} de você'**
  String placeDistanceAway(String distance);

  /// CLI-20 e CLI-25, o lugar está aberto agora.
  ///
  /// In pt, this message translates to:
  /// **'Aberto'**
  String get placeOpen;

  /// CLI-20 e CLI-25, o lugar está fechado agora ou no dia.
  ///
  /// In pt, this message translates to:
  /// **'Fechado'**
  String get placeClosed;

  /// CLI-20, depois de "Aberto".
  ///
  /// In pt, this message translates to:
  /// **'fecha às {time}'**
  String placeClosesAt(String time);

  /// CLI-20, depois de "Fechado": "abre amanhã às 09:00".
  ///
  /// In pt, this message translates to:
  /// **'abre {when}'**
  String placeOpensAt(String when);

  /// CLI-22, CLI-24 e CLI-25, botão principal do perfil.
  ///
  /// In pt, this message translates to:
  /// **'Agendar'**
  String get placeBook;

  /// CLI-20 seleção, segue para o agendamento.
  ///
  /// In pt, this message translates to:
  /// **'Continuar'**
  String get placeContinue;

  /// Perfil de um lugar que não existe mais.
  ///
  /// In pt, this message translates to:
  /// **'Não encontramos este lugar'**
  String get placeNotFoundTitle;

  /// Perfil de um lugar que não existe mais.
  ///
  /// In pt, this message translates to:
  /// **'Ele pode ter saído da Horélia. Volte e escolha outro lugar.'**
  String get placeNotFoundMessage;

  /// Perfil do lugar carregando, para o leitor de tela.
  ///
  /// In pt, this message translates to:
  /// **'Abrindo o lugar'**
  String get placeLoading;

  /// CLI-20, chip que mostra todas as categorias.
  ///
  /// In pt, this message translates to:
  /// **'Todos'**
  String get servicesAll;

  /// CLI-20, nome dos chips para o leitor de tela.
  ///
  /// In pt, this message translates to:
  /// **'Categorias'**
  String get servicesCategoriesLabel;

  /// CLI-20, botão redondo do serviço.
  ///
  /// In pt, this message translates to:
  /// **'Adicionar {name}'**
  String serviceAdd(String name);

  /// CLI-20, botão redondo do serviço escolhido.
  ///
  /// In pt, this message translates to:
  /// **'Tirar {name}'**
  String serviceRemove(String name);

  /// CLI-20, antes do preço que varia.
  ///
  /// In pt, this message translates to:
  /// **'a partir de'**
  String get servicePriceFrom;

  /// CLI-20, serviço com preço definido pelo salão.
  ///
  /// In pt, this message translates to:
  /// **'Sob avaliação'**
  String get servicePriceOnRequest;

  /// CLI-20 seleção, resumo na barra de baixo.
  ///
  /// In pt, this message translates to:
  /// **'{count, plural, =1{1 serviço} other{{count} serviços}} · {duration}'**
  String selectionSummary(int count, String duration);

  /// CLI-20, lugar sem serviços publicados.
  ///
  /// In pt, this message translates to:
  /// **'Ainda sem serviços'**
  String get servicesEmptyTitle;

  /// CLI-20, lugar sem serviços publicados.
  ///
  /// In pt, this message translates to:
  /// **'Este lugar ainda não publicou os serviços dele. Volte em breve.'**
  String get servicesEmptyMessage;

  /// CLI-21, abaixo do nome do serviço.
  ///
  /// In pt, this message translates to:
  /// **'{category} · {place}'**
  String serviceSubtitle(String category, String place);

  /// CLI-21, ao lado da pergunta que precisa de resposta.
  ///
  /// In pt, this message translates to:
  /// **'Obrigatório'**
  String get serviceRequired;

  /// CLI-21, ao lado dos adicionais.
  ///
  /// In pt, this message translates to:
  /// **'Opcional'**
  String get serviceOptional;

  /// CLI-21, título dos adicionais.
  ///
  /// In pt, this message translates to:
  /// **'Adicionais'**
  String get serviceAddOns;

  /// CLI-21, quanto o adicional soma.
  ///
  /// In pt, this message translates to:
  /// **'+ {price}'**
  String serviceAddOnPrice(String price);

  /// CLI-21, começo do aviso de preparo.
  ///
  /// In pt, this message translates to:
  /// **'Antes de vir:'**
  String get servicePreparationLead;

  /// CLI-21, botão principal.
  ///
  /// In pt, this message translates to:
  /// **'Adicionar · {price}'**
  String serviceAddToBooking(String price);

  /// CLI-21, botão principal de um serviço já escolhido.
  ///
  /// In pt, this message translates to:
  /// **'Atualizar · {price}'**
  String serviceUpdateBooking(String price);

  /// CLI-21, botão desligado enquanto falta escolher uma opção.
  ///
  /// In pt, this message translates to:
  /// **'Adicionar'**
  String get serviceAddDisabled;

  /// CLI-21, serviço que não existe mais.
  ///
  /// In pt, this message translates to:
  /// **'Não encontramos este serviço'**
  String get serviceNotFoundTitle;

  /// CLI-21, serviço que não existe mais.
  ///
  /// In pt, this message translates to:
  /// **'Ele pode ter saído da lista do lugar. Volte e escolha outro.'**
  String get serviceNotFoundMessage;

  /// CLI-22, link do cartão da profissional.
  ///
  /// In pt, this message translates to:
  /// **'Ver perfil e portfólio'**
  String get teamProfileAndPortfolio;

  /// CLI-22, link do cartão da profissional sem fotos.
  ///
  /// In pt, this message translates to:
  /// **'Ver perfil'**
  String get teamProfile;

  /// CLI-22, fotos do cartão para o leitor de tela.
  ///
  /// In pt, this message translates to:
  /// **'{count, plural, =1{Ver o portfólio de {name}, 1 foto} other{Ver o portfólio de {name}, {count} fotos}}'**
  String teamPortfolioLabel(String name, int count);

  /// CLI-22 e CLI-23, agenda com a profissional.
  ///
  /// In pt, this message translates to:
  /// **'Agendar com {name}'**
  String teamBookWith(String name);

  /// CLI-22, lugar sem profissionais publicadas.
  ///
  /// In pt, this message translates to:
  /// **'Equipe ainda não publicada'**
  String get teamEmptyTitle;

  /// CLI-22, lugar sem profissionais publicadas.
  ///
  /// In pt, this message translates to:
  /// **'Este lugar ainda não mostrou quem atende. Você pode agendar pelos serviços.'**
  String get teamEmptyMessage;

  /// CLI-23, etiqueta verde.
  ///
  /// In pt, this message translates to:
  /// **'Próximo horário: {slot}'**
  String professionalNextSlot(String slot);

  /// CLI-23, título das fotos.
  ///
  /// In pt, this message translates to:
  /// **'Portfólio'**
  String get professionalPortfolio;

  /// CLI-23, ao lado do título das fotos.
  ///
  /// In pt, this message translates to:
  /// **'Toque numa foto para agendar igual'**
  String get professionalPortfolioHint;

  /// CLI-23, nome da grade para o leitor de tela.
  ///
  /// In pt, this message translates to:
  /// **'Fotos de trabalhos de {name}'**
  String professionalPortfolioList(String name);

  /// CLI-23, atalho do topo para o lugar.
  ///
  /// In pt, this message translates to:
  /// **'Ir para {place}'**
  String professionalGoToPlace(String place);

  /// CLI-23, profissional que não atende mais no lugar.
  ///
  /// In pt, this message translates to:
  /// **'Não encontramos esta profissional'**
  String get professionalNotFoundTitle;

  /// CLI-23, profissional que não atende mais no lugar.
  ///
  /// In pt, this message translates to:
  /// **'Ela pode não atender mais neste lugar. Volte e veja a equipe.'**
  String get professionalNotFoundMessage;

  /// CLI-23, cada foto para o leitor de tela.
  ///
  /// In pt, this message translates to:
  /// **'{title}. Toque para ver e agendar'**
  String portfolioItemLabel(String title);

  /// CLI-23 aberta por link, profissional sem fotos e sem apresentação (spec 004).
  ///
  /// In pt, this message translates to:
  /// **'{name} ainda não tem fotos de trabalhos por aqui.'**
  String portfolioEmpty(String name);

  /// CLI-23 aberta por link, foto tirada do ar, apagada ou de outra profissional (spec 004, FR-062).
  ///
  /// In pt, this message translates to:
  /// **'Esta foto não está mais disponível'**
  String get portfolioPhotoGoneTitle;

  /// CLI-23 aberta por link, foto que não está mais no portfólio (spec 004, FR-062).
  ///
  /// In pt, this message translates to:
  /// **'Ela pode ter saído do portfólio de {name}. Veja os outros trabalhos dela.'**
  String portfolioPhotoGoneMessage(String name);

  /// CLI-23 aberta por link, foto que não está mais no portfólio: botão que leva à página da profissional.
  ///
  /// In pt, this message translates to:
  /// **'Ver a página de {name}'**
  String portfolioPhotoGoneAction(String name);

  /// CLI-23 foto, botão sobre a foto.
  ///
  /// In pt, this message translates to:
  /// **'Fechar'**
  String get portfolioClose;

  /// CLI-23 foto, antes do nome da profissional.
  ///
  /// In pt, this message translates to:
  /// **'Feito por'**
  String get portfolioMadeBy;

  /// CLI-23 foto, título do serviço.
  ///
  /// In pt, this message translates to:
  /// **'Serviço desta foto'**
  String get portfolioService;

  /// CLI-23 foto, aviso abaixo do serviço.
  ///
  /// In pt, this message translates to:
  /// **'É a foto de um trabalho feito aqui. O resultado muda de pessoa para pessoa: {name} combina os detalhes com você.'**
  String portfolioDisclaimer(String name);

  /// CLI-23 foto, botão principal.
  ///
  /// In pt, this message translates to:
  /// **'Agendar este serviço'**
  String get portfolioBookService;

  /// CLI-24, chip que mostra todas as avaliações.
  ///
  /// In pt, this message translates to:
  /// **'Todas'**
  String get reviewsAll;

  /// CLI-24, chip das avaliações com foto.
  ///
  /// In pt, this message translates to:
  /// **'Com fotos'**
  String get reviewsWithPhotos;

  /// CLI-24, nome dos chips para o leitor de tela.
  ///
  /// In pt, this message translates to:
  /// **'Filtrar avaliações'**
  String get reviewsFilterLabel;

  /// CLI-24, abaixo da nota.
  ///
  /// In pt, this message translates to:
  /// **'{count, plural, =1{1 avaliação} other{{count} avaliações}}'**
  String reviewsCount(int count);

  /// CLI-24, resumo para o leitor de tela.
  ///
  /// In pt, this message translates to:
  /// **'{count, plural, =1{Nota {rating} de 5, com 1 avaliação} other{Nota {rating} de 5, com {count} avaliações}}'**
  String reviewsSummaryLabel(String rating, int count);

  /// Spec 007, CLI-24 (FR-022): as barras de 5 a 1 estrela para o leitor de tela, depois do resumo.
  ///
  /// In pt, this message translates to:
  /// **'5 estrelas: {five}; 4 estrelas: {four}; 3 estrelas: {three}; 2 estrelas: {two}; 1 estrela: {one}'**
  String reviewsStarCountsLabel(
    int five,
    int four,
    int three,
    int two,
    int one,
  );

  /// CLI-24, estrelas para o leitor de tela.
  ///
  /// In pt, this message translates to:
  /// **'{count} de 5 estrelas'**
  String reviewStars(int count);

  /// CLI-24, abaixo do nome de quem avaliou.
  ///
  /// In pt, this message translates to:
  /// **'{date} · {service}'**
  String reviewMeta(String date, String service);

  /// Mês abreviado com ponto, de m1 a m12: "nov."
  ///
  /// In pt, this message translates to:
  /// **'{month, select, m1{jan.} m2{fev.} m3{mar.} m4{abr.} m5{maio} m6{jun.} m7{jul.} m8{ago.} m9{set.} m10{out.} m11{nov.} other{dez.}}'**
  String monthAbbreviation(String month);

  /// CLI-24, título da resposta do lugar.
  ///
  /// In pt, this message translates to:
  /// **'Resposta do salão'**
  String get reviewReplyTitle;

  /// CLI-24 vazio.
  ///
  /// In pt, this message translates to:
  /// **'Ainda sem avaliações'**
  String get reviewsEmptyTitle;

  /// CLI-24 vazio.
  ///
  /// In pt, this message translates to:
  /// **'Este lugar chegou há pouco na Horélia. Só avalia quem já foi atendida aqui.'**
  String get reviewsEmptyMessage;

  /// CLI-24, filtro sem resultado.
  ///
  /// In pt, this message translates to:
  /// **'Nenhuma avaliação com este filtro.'**
  String get reviewsFilterEmpty;

  /// Texto do leitor de tela para foto da capa ou do espaço sem descrição do salão (spec 004, FR-033).
  ///
  /// In pt, this message translates to:
  /// **'Foto {number} de {total} do {place}'**
  String photoAutoPlace(int number, int total, String place);

  /// Texto do leitor de tela para foto de serviço sem descrição (FR-033).
  ///
  /// In pt, this message translates to:
  /// **'Foto do serviço {service}'**
  String photoAutoService(String service);

  /// Texto do leitor de tela para foto do portfólio sem descrição (FR-033).
  ///
  /// In pt, this message translates to:
  /// **'{title}, trabalho de {name}'**
  String photoAutoPortfolio(String title, String name);

  /// CLI-25, nome da galeria para o leitor de tela.
  ///
  /// In pt, this message translates to:
  /// **'Fotos do espaço'**
  String get aboutPhotosLabel;

  /// CLI-25, título.
  ///
  /// In pt, this message translates to:
  /// **'Horário de funcionamento'**
  String get aboutHours;

  /// CLI-25, linha do dia de hoje.
  ///
  /// In pt, this message translates to:
  /// **'Hoje, {weekday}'**
  String aboutToday(String weekday);

  /// CLI-25, horário de um dia.
  ///
  /// In pt, this message translates to:
  /// **'{open} às {close}'**
  String aboutHoursRange(String open, String close);

  /// CLI-25, abre a semana inteira.
  ///
  /// In pt, this message translates to:
  /// **'Ver todos os dias'**
  String get aboutAllDays;

  /// CLI-25, recolhe a semana.
  ///
  /// In pt, this message translates to:
  /// **'Mostrar só hoje'**
  String get aboutFewerDays;

  /// CLI-25, título.
  ///
  /// In pt, this message translates to:
  /// **'Endereço'**
  String get aboutAddress;

  /// CLI-25, mapa para o leitor de tela.
  ///
  /// In pt, this message translates to:
  /// **'Mapa com a localização de {place}'**
  String aboutMapLabel(String place);

  /// CLI-25, o lugar também vai até a cliente (Q7).
  ///
  /// In pt, this message translates to:
  /// **'Também atende a domicílio'**
  String get aboutGoesToClient;

  /// CLI-25, bairro e distância.
  ///
  /// In pt, this message translates to:
  /// **'{neighborhood} · {distance}'**
  String aboutAddressLine(String neighborhood, String distance);

  /// CLI-25, título.
  ///
  /// In pt, this message translates to:
  /// **'Contato'**
  String get aboutContact;

  /// CLI-25, abaixo do link de WhatsApp.
  ///
  /// In pt, this message translates to:
  /// **'Para agendar, use o app.'**
  String get aboutWhatsappHint;

  /// CLI-25, perfil do lugar no Instagram.
  ///
  /// In pt, this message translates to:
  /// **'@{handle}'**
  String aboutInstagramHandle(String handle);

  /// CLI-25, depois do perfil.
  ///
  /// In pt, this message translates to:
  /// **'no Instagram'**
  String get aboutInstagramSuffix;

  /// CLI-25, título.
  ///
  /// In pt, this message translates to:
  /// **'Comodidades'**
  String get aboutAmenities;

  /// CLI-25, comodidades: wifi, coffee, parking, accessible, kidsArea e privateRoom (spec 004).
  ///
  /// In pt, this message translates to:
  /// **'{amenity, select, wifi{Wi-Fi} coffee{Café} parking{Estacionamento} kidsArea{Espaço para crianças} privateRoom{Sala reservada} other{Acessível}}'**
  String amenityName(String amenity);

  /// CLI-25, título.
  ///
  /// In pt, this message translates to:
  /// **'Pagamento'**
  String get aboutPayment;

  /// CLI-25, como se paga.
  ///
  /// In pt, this message translates to:
  /// **'Você paga no salão, depois do atendimento'**
  String get aboutPaymentTitle;

  /// CLI-25, formas de pagamento.
  ///
  /// In pt, this message translates to:
  /// **'Aceita {methods}.'**
  String aboutPaymentMethods(String methods);

  /// CLI-25, formas de pagamento: pix, card e cash.
  ///
  /// In pt, this message translates to:
  /// **'{method, select, pix{Pix} card{cartão} other{dinheiro}}'**
  String paymentMethodName(String method);

  /// CLI-25, título.
  ///
  /// In pt, this message translates to:
  /// **'Combinados do salão'**
  String get aboutPolicies;

  /// CLI-25, prazo de cancelamento.
  ///
  /// In pt, this message translates to:
  /// **'Cancele ou remarque até {hours} h antes'**
  String policyCancel(int hours);

  /// CLI-25, atraso tolerado.
  ///
  /// In pt, this message translates to:
  /// **'Tolerância de atraso: {minutes} min'**
  String policyLate(int minutes);

  /// CLI-30 a CLI-33, topo: "Passo 1 de 3".
  ///
  /// In pt, this message translates to:
  /// **'Passo {step} de {count}'**
  String bookingStep(int step, int count);

  /// CLI-30 a CLI-33, o passo para leitor de tela.
  ///
  /// In pt, this message translates to:
  /// **'Passo {step} de {count}: {title}'**
  String bookingProgressLabel(int step, int count, String title);

  /// CLI-30, título.
  ///
  /// In pt, this message translates to:
  /// **'Com quem?'**
  String get bookingWhoTitle;

  /// CLI-30, etiqueta quando há mais de um serviço.
  ///
  /// In pt, this message translates to:
  /// **'Serviço {index} de {count}'**
  String bookingServiceCount(int index, int count);

  /// CLI-30, opção sem escolher profissional.
  ///
  /// In pt, this message translates to:
  /// **'Sem preferência'**
  String get bookingNoPreference;

  /// CLI-30, apoio de "Sem preferência".
  ///
  /// In pt, this message translates to:
  /// **'O primeiro horário livre'**
  String get bookingNoPreferenceHint;

  /// CLI-30, título da lista de profissionais.
  ///
  /// In pt, this message translates to:
  /// **'Ou escolha quem atende'**
  String get bookingChooseProfessional;

  /// CLI-30, rodapé, sem profissional escolhida.
  ///
  /// In pt, this message translates to:
  /// **'sem preferência'**
  String get bookingWithNoPreference;

  /// CLI-30, rodapé: "com Ana Paula".
  ///
  /// In pt, this message translates to:
  /// **'com {name}'**
  String bookingWith(String name);

  /// CLI-30 e CLI-31, botão.
  ///
  /// In pt, this message translates to:
  /// **'Continuar'**
  String get bookingContinue;

  /// CLI-31, título.
  ///
  /// In pt, this message translates to:
  /// **'Quando fica bom?'**
  String get bookingWhenTitle;

  /// CLI-31, rodapé: "Termina às 17:00".
  ///
  /// In pt, this message translates to:
  /// **'Termina às {time}'**
  String bookingEndsAt(String time);

  /// CLI-32, texto do dia lotado.
  ///
  /// In pt, this message translates to:
  /// **'Todos os horários deste dia já foram reservados. Estes são os mais próximos:'**
  String get bookingDayFullMessage;

  /// CLI-32, dia lotado sem horário próximo para sugerir.
  ///
  /// In pt, this message translates to:
  /// **'Todos os horários deste dia já foram reservados. Escolha outro dia ou entre na lista de espera.'**
  String get bookingDayFullAlone;

  /// CLI-32 e CLI-37, botão de um horário sugerido.
  ///
  /// In pt, this message translates to:
  /// **'Escolher'**
  String get bookingChoose;

  /// CLI-32 e CLI-37, botão para leitor de tela: "Escolher sexta, 13 nov · 15:00".
  ///
  /// In pt, this message translates to:
  /// **'Escolher {when}'**
  String bookingChooseLabel(String when);

  /// CLI-32, botão: "Entrar na lista de espera de sábado".
  ///
  /// In pt, this message translates to:
  /// **'Entrar na lista de espera de {weekday}'**
  String bookingJoinWaitlistOf(String weekday);

  /// CLI-31, aviso de erro.
  ///
  /// In pt, this message translates to:
  /// **'Não foi possível carregar o calendário.'**
  String get bookingCalendarFailedLead;

  /// CLI-33, título.
  ///
  /// In pt, this message translates to:
  /// **'Confira e confirme'**
  String get bookingReviewTitle;

  /// CLI-33: "Das 15:00 às 17:00".
  ///
  /// In pt, this message translates to:
  /// **'Das {start} às {end}'**
  String bookingTimeRange(String start, String end);

  /// CLI-33, link para trocar o dia e o horário.
  ///
  /// In pt, this message translates to:
  /// **'Trocar'**
  String get bookingChangeTime;

  /// CLI-33, link para leitor de tela.
  ///
  /// In pt, this message translates to:
  /// **'Trocar o dia e o horário'**
  String get bookingChangeTimeLabel;

  /// CLI-33, linha de um serviço: "Ana Paula · 45 min".
  ///
  /// In pt, this message translates to:
  /// **'{who} · {duration}'**
  String bookingLineDetail(String who, String duration);

  /// CLI-33.
  ///
  /// In pt, this message translates to:
  /// **'Total'**
  String get bookingTotal;

  /// CLI-33, apoio do total.
  ///
  /// In pt, this message translates to:
  /// **'Você paga no salão, depois do atendimento'**
  String get bookingPayAtPlace;

  /// CLI-33, rótulo do recado.
  ///
  /// In pt, this message translates to:
  /// **'Quer avisar algo ao salão?'**
  String get bookingNoteLabel;

  /// CLI-33, ao lado do rótulo do recado.
  ///
  /// In pt, this message translates to:
  /// **'(opcional)'**
  String get bookingNoteOptional;

  /// CLI-33, exemplo dentro do campo do recado.
  ///
  /// In pt, this message translates to:
  /// **'Ex.: tenho alergia a acetona'**
  String get bookingNoteHint;

  /// CLI-33, prazo do salão.
  ///
  /// In pt, this message translates to:
  /// **'Você pode cancelar ou remarcar pelo app até {hours} h antes.'**
  String bookingCancelPolicy(int hours);

  /// CLI-33, botão.
  ///
  /// In pt, this message translates to:
  /// **'Confirmar agendamento'**
  String get bookingConfirm;

  /// CLI-33, botão enquanto agenda.
  ///
  /// In pt, this message translates to:
  /// **'Confirmando…'**
  String get bookingConfirming;

  /// CLI-33, aviso de erro.
  ///
  /// In pt, this message translates to:
  /// **'Não foi possível agendar.'**
  String get bookingFailedLead;

  /// CLI-35, título.
  ///
  /// In pt, this message translates to:
  /// **'Horário marcado!'**
  String get bookingDoneTitle;

  /// CLI-35: "Studio Bela Flor já sabe que você vem."
  ///
  /// In pt, this message translates to:
  /// **'{place} já sabe que você vem.'**
  String bookingDoneMessage(String place);

  /// CLI-35, link.
  ///
  /// In pt, this message translates to:
  /// **'Pôr no calendário'**
  String get bookingAddToCalendar;

  /// CLI-37, título.
  ///
  /// In pt, this message translates to:
  /// **'Esse horário acabou de ser reservado'**
  String get bookingTakenTitle;

  /// CLI-37: "as 15:00 de sexta".
  ///
  /// In pt, this message translates to:
  /// **'Outra cliente confirmou as {time} de {weekday} um instante antes. Nada foi marcado no seu nome.'**
  String bookingTakenMessage(String time, String weekday);

  /// CLI-37, título da lista.
  ///
  /// In pt, this message translates to:
  /// **'Horários mais próximos'**
  String get bookingNearest;

  /// CLI-37, apoio de um horário no mesmo dia.
  ///
  /// In pt, this message translates to:
  /// **'Mesmo dia, mesma equipe'**
  String get bookingSameDay;

  /// CLI-37, apoio de um horário na mesma hora de outro dia.
  ///
  /// In pt, this message translates to:
  /// **'Mesma hora, {days, plural, =1{um dia depois} other{{days} dias depois}}'**
  String bookingSameTimeLater(int days);

  /// CLI-32 e CLI-37, apoio de um horário em outro dia.
  ///
  /// In pt, this message translates to:
  /// **'{days, plural, =1{Um dia depois} other{{days} dias depois}}'**
  String bookingDaysLater(int days);

  /// CLI-32, apoio de um horário num dia anterior.
  ///
  /// In pt, this message translates to:
  /// **'{days, plural, =1{Um dia antes} other{{days} dias antes}}'**
  String bookingDaysEarlier(int days);

  /// CLI-37, sem horário para sugerir.
  ///
  /// In pt, this message translates to:
  /// **'Não achamos outro horário perto deste. Veja o calendário.'**
  String get bookingNoAlternatives;

  /// CLI-37, botão.
  ///
  /// In pt, this message translates to:
  /// **'Ver todos os horários'**
  String get bookingSeeAllTimes;

  /// Agendar sem serviço escolhido.
  ///
  /// In pt, this message translates to:
  /// **'Escolha um serviço para começar'**
  String get bookingNoServicesTitle;

  /// Agendar sem serviço escolhido.
  ///
  /// In pt, this message translates to:
  /// **'Veja os serviços do salão e toque no + do que você quer agendar.'**
  String get bookingNoServicesMessage;

  /// Agendar sem serviço escolhido, botão.
  ///
  /// In pt, this message translates to:
  /// **'Ver serviços'**
  String get bookingSeeServices;

  /// Agendar num salão que não existe mais.
  ///
  /// In pt, this message translates to:
  /// **'Não achamos este salão'**
  String get bookingPlaceMissingTitle;

  /// Agendar num salão que não existe mais.
  ///
  /// In pt, this message translates to:
  /// **'Ele pode ter saído da Horélia. Veja outros lugares perto de você.'**
  String get bookingPlaceMissingMessage;

  /// Agendar num salão que não existe mais, botão.
  ///
  /// In pt, this message translates to:
  /// **'Ver lugares'**
  String get bookingSeePlaces;

  /// CLI-36, título.
  ///
  /// In pt, this message translates to:
  /// **'Lista de espera'**
  String get waitlistTitle;

  /// CLI-36, subtítulo.
  ///
  /// In pt, this message translates to:
  /// **'Se abrir uma vaga, você fica sabendo na hora.'**
  String get waitlistLead;

  /// CLI-36, passo 1.
  ///
  /// In pt, this message translates to:
  /// **'Marque os dias e os períodos que servem para você.'**
  String get waitlistStep1;

  /// CLI-36, passo 2.
  ///
  /// In pt, this message translates to:
  /// **'Quando alguém cancelar, avisamos quem está na lista.'**
  String get waitlistStep2;

  /// CLI-36, passo 3.
  ///
  /// In pt, this message translates to:
  /// **'Quem confirmar primeiro fica com a vaga.'**
  String get waitlistStep3;

  /// CLI-36, título dos dias.
  ///
  /// In pt, this message translates to:
  /// **'Dias que servem'**
  String get waitlistDays;

  /// CLI-36, título dos períodos.
  ///
  /// In pt, this message translates to:
  /// **'Períodos'**
  String get waitlistPeriods;

  /// CLI-36, título do resumo.
  ///
  /// In pt, this message translates to:
  /// **'Seu pedido'**
  String get waitlistRequest;

  /// CLI-36, por onde chega o aviso.
  ///
  /// In pt, this message translates to:
  /// **'Aviso pela notificação do app e pelo WhatsApp'**
  String get waitlistChannels;

  /// CLI-36 e CLI-37, botão e link.
  ///
  /// In pt, this message translates to:
  /// **'Entrar na lista de espera'**
  String get waitlistJoin;

  /// CLI-36, botão enquanto envia.
  ///
  /// In pt, this message translates to:
  /// **'Entrando na lista…'**
  String get waitlistJoining;

  /// CLI-36, aviso rápido depois de entrar.
  ///
  /// In pt, this message translates to:
  /// **'Você está na lista de espera.'**
  String get waitlistJoined;

  /// CLI-36, aviso de erro.
  ///
  /// In pt, this message translates to:
  /// **'Não foi possível entrar na lista.'**
  String get waitlistJoinFailedLead;

  /// CLI-36, apoio com nada marcado.
  ///
  /// In pt, this message translates to:
  /// **'Marque pelo menos um dia e um período.'**
  String get waitlistNeedsChoice;

  /// CLI-36, dia: "Sáb, 14".
  ///
  /// In pt, this message translates to:
  /// **'{weekday}, {day}'**
  String waitlistDayChip(String weekday, int day);

  /// Tela provisória de um fluxo que ainda não entrou.
  ///
  /// In pt, this message translates to:
  /// **'Esta parte do app chega em breve.'**
  String get comingSoonScreen;

  /// CLI-10, link do lembrete de manutenção.
  ///
  /// In pt, this message translates to:
  /// **'Ver horários'**
  String get homeReminderAction;

  /// Aviso rápido, desfaz o que acabou de ser feito.
  ///
  /// In pt, this message translates to:
  /// **'Desfazer'**
  String get undo;

  /// Botão que guarda um formulário.
  ///
  /// In pt, this message translates to:
  /// **'Salvar'**
  String get save;

  /// Botão de salvar, enquanto guarda.
  ///
  /// In pt, this message translates to:
  /// **'Salvando…'**
  String get saving;

  /// CLI-50 vazio.
  ///
  /// In pt, this message translates to:
  /// **'Seus lugares preferidos ficam aqui'**
  String get favoritesEmptyTitle;

  /// CLI-50 vazio.
  ///
  /// In pt, this message translates to:
  /// **'Toque no coração de um lugar para guardar e agendar de novo em dois toques.'**
  String get favoritesEmptyMessage;

  /// CLI-50 vazio, leva ao Descobrir.
  ///
  /// In pt, this message translates to:
  /// **'Descobrir lugares'**
  String get favoritesEmptyAction;

  /// Favoritos, convidada.
  ///
  /// In pt, this message translates to:
  /// **'Entre para guardar seus lugares'**
  String get favoritesGuestTitle;

  /// Favoritos, convidada.
  ///
  /// In pt, this message translates to:
  /// **'Com a sua conta, os lugares que você favoritar ficam aqui, prontos para agendar de novo.'**
  String get favoritesGuestMessage;

  /// Aviso rápido depois de tirar um lugar dos favoritos.
  ///
  /// In pt, this message translates to:
  /// **'Lugar tirado dos favoritos'**
  String get favoriteRemoved;

  /// Aviso rápido quando tirar dos favoritos falha.
  ///
  /// In pt, this message translates to:
  /// **'Não deu para tirar dos favoritos. Tente de novo.'**
  String get favoriteRemoveFailed;

  /// CLI-51, marca todas as notificações como lidas.
  ///
  /// In pt, this message translates to:
  /// **'Marcar como lidas'**
  String get notificationsMarkAllRead;

  /// CLI-51, grupo das notificações de hoje.
  ///
  /// In pt, this message translates to:
  /// **'Hoje'**
  String get notificationsToday;

  /// CLI-51, grupo das notificações dos últimos dias.
  ///
  /// In pt, this message translates to:
  /// **'Esta semana'**
  String get notificationsThisWeek;

  /// CLI-51, grupo das notificações mais antigas.
  ///
  /// In pt, this message translates to:
  /// **'Antes'**
  String get notificationsEarlier;

  /// CLI-51 vazio.
  ///
  /// In pt, this message translates to:
  /// **'Tudo em dia por aqui'**
  String get notificationsEmptyTitle;

  /// CLI-51 vazio.
  ///
  /// In pt, this message translates to:
  /// **'Confirmações, lembretes e vagas da lista de espera aparecem aqui quando chegarem.'**
  String get notificationsEmptyMessage;

  /// CLI-51 vazio, leva às preferências.
  ///
  /// In pt, this message translates to:
  /// **'Escolher o que quero receber'**
  String get notificationsEmptyAction;

  /// Notificações, convidada.
  ///
  /// In pt, this message translates to:
  /// **'Entre para receber avisos'**
  String get notificationsGuestTitle;

  /// Notificações, convidada.
  ///
  /// In pt, this message translates to:
  /// **'Com a sua conta, as confirmações, os lembretes e as vagas da lista de espera chegam aqui.'**
  String get notificationsGuestMessage;

  /// Lido pelo leitor de tela numa notificação com o ponto.
  ///
  /// In pt, this message translates to:
  /// **'Não lida'**
  String get notificationUnread;

  /// CLI-51, resposta a uma vaga que abriu.
  ///
  /// In pt, this message translates to:
  /// **'Quero a vaga'**
  String get notificationWaitlistAction;

  /// Quando algo acabou de chegar.
  ///
  /// In pt, this message translates to:
  /// **'Agora'**
  String get timeNow;

  /// Há quantos minutos algo chegou.
  ///
  /// In pt, this message translates to:
  /// **'Há {minutes} min'**
  String timeMinutesAgo(int minutes);

  /// Há quantas horas algo chegou.
  ///
  /// In pt, this message translates to:
  /// **'Há {hours} h'**
  String timeHoursAgo(int hours);

  /// Dia e hora de uma notificação: Segunda, 16:00.
  ///
  /// In pt, this message translates to:
  /// **'{day}, {time}'**
  String dayAndTime(String day, String time);

  /// CLI-62, primeiro grupo.
  ///
  /// In pt, this message translates to:
  /// **'Sobre os seus horários'**
  String get preferencesSectionAppointments;

  /// CLI-62, avisos que não desligam.
  ///
  /// In pt, this message translates to:
  /// **'Confirmações e lembretes'**
  String get preferencesAlwaysOnTitle;

  /// CLI-62, por que não desligam. Spec 008: cobre também os avisos de horário marcado ou mudado pelo salão e o pedido para juntar o histórico.
  ///
  /// In pt, this message translates to:
  /// **'Sempre ligados: fazem parte do agendamento, inclusive dos horários marcados ou mudados pelo salão'**
  String get preferencesAlwaysOnMessage;

  /// CLI-62.
  ///
  /// In pt, this message translates to:
  /// **'Antecedência do lembrete'**
  String get preferencesReminderLeadTitle;

  /// Quanto tempo antes do horário o lembrete chega.
  ///
  /// In pt, this message translates to:
  /// **'{lead, select, minutes30{30 minutos antes} hours2{2 horas antes} hours6{6 horas antes} other{24 horas antes}}'**
  String reminderLead(String lead);

  /// CLI-62, segundo grupo.
  ///
  /// In pt, this message translates to:
  /// **'O que mais você quer receber'**
  String get preferencesSectionMore;

  /// CLI-62.
  ///
  /// In pt, this message translates to:
  /// **'Vagas da lista de espera'**
  String get preferencesWaitlistTitle;

  /// CLI-62.
  ///
  /// In pt, this message translates to:
  /// **'Quando abrir um horário que serve para você'**
  String get preferencesWaitlistMessage;

  /// CLI-62.
  ///
  /// In pt, this message translates to:
  /// **'Hora de voltar'**
  String get preferencesCareTitle;

  /// CLI-62.
  ///
  /// In pt, this message translates to:
  /// **'Lembrete de manutenção dos seus serviços'**
  String get preferencesCareMessage;

  /// CLI-62, terceiro grupo.
  ///
  /// In pt, this message translates to:
  /// **'Por onde avisar'**
  String get preferencesSectionChannels;

  /// CLI-62, canal.
  ///
  /// In pt, this message translates to:
  /// **'Notificação do app'**
  String get channelPush;

  /// CLI-62, canal.
  ///
  /// In pt, this message translates to:
  /// **'WhatsApp'**
  String get channelWhatsapp;

  /// CLI-62, horário de silêncio.
  ///
  /// In pt, this message translates to:
  /// **'Das 21h às 8h a Horélia não envia avisos, só o que for do mesmo dia.'**
  String get preferencesQuietHours;

  /// CLI-62, aviso de erro ao salvar uma chave.
  ///
  /// In pt, this message translates to:
  /// **'Não deu para guardar a sua escolha.'**
  String get preferencesSaveFailedLead;

  /// CLI-62, aviso de erro ao salvar uma chave.
  ///
  /// In pt, this message translates to:
  /// **'Ela voltou ao que era. Tente de novo.'**
  String get preferencesSaveFailedMessage;

  /// CLI-60 e título da CLI-61.
  ///
  /// In pt, this message translates to:
  /// **'Meus dados'**
  String get profileMyData;

  /// CLI-60, lido pelo leitor de tela no cartão com a foto.
  ///
  /// In pt, this message translates to:
  /// **'Meus dados, {name}'**
  String profileOpenAccount(String name);

  /// CLI-60 e título da CLI-63.
  ///
  /// In pt, this message translates to:
  /// **'Privacidade'**
  String get profilePrivacy;

  /// CLI-60.
  ///
  /// In pt, this message translates to:
  /// **'Ajuda'**
  String get profileHelp;

  /// CLI-60.
  ///
  /// In pt, this message translates to:
  /// **'Termos e privacidade'**
  String get profileTerms;

  /// CLI-60.
  ///
  /// In pt, this message translates to:
  /// **'Sobre a Horélia'**
  String get profileAbout;

  /// CLI-60, versão do app.
  ///
  /// In pt, this message translates to:
  /// **'Versão {version}'**
  String profileVersion(String version);

  /// CLI-60, convite para a Horélia Negócios.
  ///
  /// In pt, this message translates to:
  /// **'Tem um salão ou atende por conta?'**
  String get profileBusinessTitle;

  /// CLI-60, convite para a Horélia Negócios.
  ///
  /// In pt, this message translates to:
  /// **'Conheça a Horélia Negócios'**
  String get profileBusinessMessage;

  /// Nome do app do negócio.
  ///
  /// In pt, this message translates to:
  /// **'Horélia Negócios'**
  String get profileBusinessName;

  /// CLI-60.
  ///
  /// In pt, this message translates to:
  /// **'Sair da conta'**
  String get profileSignOut;

  /// CLI-60, enquanto sai da conta.
  ///
  /// In pt, this message translates to:
  /// **'Saindo…'**
  String get profileSigningOut;

  /// CLI-60, aviso rápido quando sair da conta falha.
  ///
  /// In pt, this message translates to:
  /// **'Não deu para sair agora. Tente de novo.'**
  String get profileSignOutFailed;

  /// CLI-60 convidada.
  ///
  /// In pt, this message translates to:
  /// **'Você está como convidada'**
  String get profileGuestTitle;

  /// CLI-60 convidada.
  ///
  /// In pt, this message translates to:
  /// **'Entre para agendar, guardar seus lugares preferidos e receber lembretes.'**
  String get profileGuestMessage;

  /// CLI-61.
  ///
  /// In pt, this message translates to:
  /// **'Trocar foto'**
  String get accountChangePhoto;

  /// CLI-61, ajuda do celular.
  ///
  /// In pt, this message translates to:
  /// **'É por aqui que o salão fala com você e chegam os lembretes.'**
  String get accountPhoneHelp;

  /// CLI-61, ajuda do e-mail travado.
  ///
  /// In pt, this message translates to:
  /// **'É o e-mail da sua conta. Para trocar, fale com a ajuda.'**
  String get accountEmailHelp;

  /// CLI-61.
  ///
  /// In pt, this message translates to:
  /// **'Formas de entrar'**
  String get accountSignInMethods;

  /// CLI-61, nome de cada forma de entrar.
  ///
  /// In pt, this message translates to:
  /// **'{method, select, google{Google} apple{Apple} other{Código por e-mail}}'**
  String signInMethodName(String method);

  /// CLI-61, etiqueta de uma forma de entrar que está ligada à conta.
  ///
  /// In pt, this message translates to:
  /// **'Ligado'**
  String get accountLinked;

  /// Aviso rápido depois de salvar os dados.
  ///
  /// In pt, this message translates to:
  /// **'Dados salvos'**
  String get accountSaved;

  /// CLI-61, aviso de erro.
  ///
  /// In pt, this message translates to:
  /// **'Não deu para salvar os seus dados.'**
  String get accountSaveFailedLead;

  /// CLI-61, aviso de erro.
  ///
  /// In pt, this message translates to:
  /// **'Nada mudou. Tente de novo.'**
  String get accountSaveFailedMessage;

  /// CLI-63, aviso no alto.
  ///
  /// In pt, this message translates to:
  /// **'A Horélia guarda o seu nome, o seu celular e o seu e-mail para o salão atender você.'**
  String get privacyNotice;

  /// CLI-63, frase forte do aviso.
  ///
  /// In pt, this message translates to:
  /// **'Não vendemos nem repassamos esses dados.'**
  String get privacyNoticeStrong;

  /// CLI-63.
  ///
  /// In pt, this message translates to:
  /// **'Permissões do aparelho'**
  String get privacySectionDevice;

  /// CLI-63.
  ///
  /// In pt, this message translates to:
  /// **'Localização'**
  String get privacyLocationTitle;

  /// CLI-63.
  ///
  /// In pt, this message translates to:
  /// **'Só enquanto você usa o app'**
  String get privacyLocationMessage;

  /// CLI-63.
  ///
  /// In pt, this message translates to:
  /// **'Fotos'**
  String get privacyPhotosTitle;

  /// CLI-63.
  ///
  /// In pt, this message translates to:
  /// **'Só quando você envia uma foto na avaliação'**
  String get privacyPhotosMessage;

  /// CLI-63.
  ///
  /// In pt, this message translates to:
  /// **'Seus dados'**
  String get privacySectionData;

  /// CLI-63.
  ///
  /// In pt, this message translates to:
  /// **'Baixar uma cópia dos meus dados'**
  String get privacyExportTitle;

  /// CLI-63.
  ///
  /// In pt, this message translates to:
  /// **'Enviamos para o seu e-mail'**
  String get privacyExportMessage;

  /// CLI-63.
  ///
  /// In pt, this message translates to:
  /// **'Conta'**
  String get privacySectionAccount;

  /// CLI-63 e botão da CLI-64.
  ///
  /// In pt, this message translates to:
  /// **'Excluir minha conta'**
  String get deleteAccountAction;

  /// CLI-63.
  ///
  /// In pt, this message translates to:
  /// **'Apaga os seus dados da Horélia'**
  String get privacyDeleteMessage;

  /// CLI-64.
  ///
  /// In pt, this message translates to:
  /// **'Excluir a sua conta'**
  String get deleteAccountTitle;

  /// CLI-64.
  ///
  /// In pt, this message translates to:
  /// **'Vamos sentir a sua falta, {name}. Antes de confirmar, veja o que acontece.'**
  String deleteAccountIntro(String name);

  /// CLI-64. O trecho entre asteriscos aparece em destaque.
  ///
  /// In pt, this message translates to:
  /// **'{count, plural, =0{Você não tem horários marcados para cancelar.} =1{O seu *horário marcado* é cancelado, e o salão é avisado.} other{Os seus *{count} horários marcados* são cancelados, e os salões são avisados.}}'**
  String deleteAccountAppointments(int count);

  /// CLI-64.
  ///
  /// In pt, this message translates to:
  /// **'O seu nome, o seu celular, o seu e-mail e a sua foto são apagados.'**
  String get deleteAccountData;

  /// CLI-64.
  ///
  /// In pt, this message translates to:
  /// **'O registro dos atendimentos já feitos fica guardado pelo prazo que a lei pede, sem os seus dados de contato.'**
  String get deleteAccountRecords;

  /// CLI-64, caixa de marcar.
  ///
  /// In pt, this message translates to:
  /// **'Entendo que não dá para desfazer.'**
  String get deleteAccountUnderstand;

  /// CLI-64, enquanto exclui.
  ///
  /// In pt, this message translates to:
  /// **'Excluindo…'**
  String get deleteAccountDeleting;

  /// CLI-64.
  ///
  /// In pt, this message translates to:
  /// **'Manter minha conta'**
  String get deleteAccountKeep;

  /// CLI-64, aviso de erro.
  ///
  /// In pt, this message translates to:
  /// **'Não deu para excluir a sua conta.'**
  String get deleteAccountFailedLead;

  /// CLI-64, aviso de erro.
  ///
  /// In pt, this message translates to:
  /// **'Nada foi apagado. Tente de novo.'**
  String get deleteAccountFailedMessage;

  /// Folha final da exclusão da conta (FR-028), sobre a CLI-64.
  ///
  /// In pt, this message translates to:
  /// **'Excluir a sua conta?'**
  String get deleteConfirmTitle;

  /// Folha final da exclusão da conta (FR-028): o que acontece, em uma linha.
  ///
  /// In pt, this message translates to:
  /// **'{count, plural, =0{Os seus dados são apagados e não podem ser recuperados.} =1{O seu horário marcado é cancelado, e os seus dados não podem ser recuperados.} other{Os seus {count} horários marcados são cancelados, e os seus dados não podem ser recuperados.}}'**
  String deleteConfirmMessage(int count);

  /// Folha final da exclusão da conta (FR-028). Seguido do e-mail da conta, em destaque, e de um ponto.
  ///
  /// In pt, this message translates to:
  /// **'Para confirmar, digite o código de 6 dígitos que enviamos para'**
  String get deleteConfirmCodeSentTo;

  /// Folha final da exclusão da conta (FR-028), enquanto o código vai para o e-mail.
  ///
  /// In pt, this message translates to:
  /// **'Enviando o código…'**
  String get deleteConfirmSending;

  /// Folha final da exclusão da conta (FR-028): o botão vermelho, que só funciona com os 6 dígitos.
  ///
  /// In pt, this message translates to:
  /// **'Sim, excluir'**
  String get deleteConfirmAction;

  /// Agendar com uma profissional sem serviço escolhido: título da escolha do serviço.
  ///
  /// In pt, this message translates to:
  /// **'Qual serviço?'**
  String get bookingPickServiceTitle;

  /// Agendar com uma profissional sem serviço escolhido: os serviços que ela faz.
  ///
  /// In pt, this message translates to:
  /// **'Escolha o que você quer fazer com {name}.'**
  String bookingPickServiceLead(String name);

  /// CLI-36 aberta por link com um dia que já passou, fora do prazo ou com o salão fechado.
  ///
  /// In pt, this message translates to:
  /// **'Este dia não está na agenda'**
  String get waitlistDayUnavailableTitle;

  /// CLI-36 aberta por link com um dia que não vale.
  ///
  /// In pt, this message translates to:
  /// **'Ele já passou, está fora do prazo de agendamento ou o salão não abre. Escolha um dia no calendário.'**
  String get waitlistDayUnavailableMessage;

  /// CLI-41, depois do prazo, quando ela já remarcou uma vez fora do prazo (só sobra cancelar).
  ///
  /// In pt, this message translates to:
  /// **'Falta menos de {hours} horas para o seu horário, e você já remarcou uma vez. Se precisar, cancele ou fale com o salão.'**
  String appointmentNoticePassedRescheduled(int hours);

  /// CLI-42 e CLI-43 depois do prazo: aviso de que dá para remarcar uma vez.
  ///
  /// In pt, this message translates to:
  /// **'Faltam menos de {hours} h.'**
  String lateRescheduleLead(int hours);

  /// CLI-42 e CLI-43 depois do prazo: aviso de que dá para remarcar uma vez.
  ///
  /// In pt, this message translates to:
  /// **'Você pode remarcar uma vez, e o salão é avisado na hora.'**
  String get lateRescheduleMessage;

  /// CLI-42 fora do prazo, quando ela já remarcou uma vez fora do prazo.
  ///
  /// In pt, this message translates to:
  /// **'Você já remarcou este horário uma vez. Cancelando agora, é difícil outra cliente ocupar a vaga.'**
  String get cancelLateRescheduledMessage;

  /// CLI-43 de um agendamento já remarcado uma vez fora do prazo.
  ///
  /// In pt, this message translates to:
  /// **'Não dá para remarcar de novo'**
  String get rescheduleUsedTitle;

  /// CLI-43 de um agendamento já remarcado uma vez fora do prazo.
  ///
  /// In pt, this message translates to:
  /// **'Você já remarcou este horário uma vez depois do prazo. Se precisar, cancele ou fale com o salão.'**
  String get rescheduleUsedMessage;

  /// CLI-43 de um agendamento já remarcado: volta ao detalhe.
  ///
  /// In pt, this message translates to:
  /// **'Ver agendamento'**
  String get rescheduleUsedAction;

  /// CLI-40, dia, período e profissional da lista de espera: "Sáb, 14 nov · manhã ou tarde · com Lívia".
  ///
  /// In pt, this message translates to:
  /// **'{day} · {periods} · com {professional}'**
  String waitlistItemWhenWith(String day, String periods, String professional);

  /// Spec 003 (FR-014): o e-mail com o código não saiu (limite de envio ou falha do serviço). Nunca dizer que foi enviado.
  ///
  /// In pt, this message translates to:
  /// **'Não deu para enviar o código agora. Tente de novo daqui a pouco ou entre com o Google.'**
  String get signInCodeNotSent;

  /// Spec 003 (FR-015): o aparelho não tem os serviços do Google, ou o build não tem o cliente do Google.
  ///
  /// In pt, this message translates to:
  /// **'Entrar com Google não está disponível neste aparelho. Use o código por e-mail.'**
  String get signInGoogleUnavailable;

  /// Spec 003 (FR-024): aviso único quando o servidor encerra a sessão (conta excluída, sessão revogada). O app segue como convidada.
  ///
  /// In pt, this message translates to:
  /// **'A sua sessão terminou. Entre de novo para continuar.'**
  String get sessionEndedNotice;

  /// Spec 003 (Q2, research R3): ela é a única dona ativa de um salão em análise, aprovado ou suspenso.
  ///
  /// In pt, this message translates to:
  /// **'Ainda não dá para excluir a sua conta'**
  String get deleteAccountRefusedTitle;

  /// Spec 003: a recusa da exclusão, com os nomes dos salões.
  ///
  /// In pt, this message translates to:
  /// **'Você é a única dona de {names}. Antes, convide outra dona ou peça à Horélia para encerrar o salão.'**
  String deleteAccountRefusedMessage(String names);

  /// Spec 003 (P1): rascunhos de salão em que ela é a única dona, encerrados com a conta.
  ///
  /// In pt, this message translates to:
  /// **'O cadastro de {names}, que ainda não foi enviado, será encerrado junto com a conta.'**
  String deleteAccountDraftNotice(String names);

  /// Spec 003 (FR-028): o banco pediu um código conferido há menos de 10 minutos.
  ///
  /// In pt, this message translates to:
  /// **'O código venceu. Peça outro.'**
  String get deleteConfirmCodeExpired;

  /// Spec 003 (FR-037): aviso depois de pedir a cópia dos dados.
  ///
  /// In pt, this message translates to:
  /// **'Pedido recebido. A cópia chega no e-mail da sua conta em até 15 dias.'**
  String get dataCopyRequested;

  /// Spec 004 (Links do perfil): o celular não abriu o WhatsApp, o Instagram ou o mapa do salão.
  ///
  /// In pt, this message translates to:
  /// **'Não deu para abrir agora. Tente de novo em instantes.'**
  String get externalLinkFailed;

  /// Spec 003 (R20): o navegador do app não abriu os Termos ou a Política.
  ///
  /// In pt, this message translates to:
  /// **'Não deu para abrir a página agora. Tente de novo.'**
  String get legalOpenFailed;

  /// Spec 005 (FR-052): selo neutro de um horário que o salão cancelou (DS-06).
  ///
  /// In pt, this message translates to:
  /// **'Cancelado pelo salão'**
  String get appointmentStatusCancelledByPlace;

  /// Spec 005 (FR-052): selo neutro quando o salão registrou a falta (DS-06).
  ///
  /// In pt, this message translates to:
  /// **'Não compareceu'**
  String get appointmentStatusNoShow;

  /// Spec 005 (FR-055): selo de alerta de um horário que já passou e o salão ainda não fechou (DS-06).
  ///
  /// In pt, this message translates to:
  /// **'A confirmar pelo salão'**
  String get appointmentStatusAwaitingClose;

  /// Spec 005 (FR-068, service_unavailable): o serviço saiu do ar enquanto ela escolhia; volta aos serviços do salão (regra 14).
  ///
  /// In pt, this message translates to:
  /// **'Esse serviço saiu da agenda'**
  String get bookingServiceLeftTitle;

  /// Spec 005 (service_unavailable).
  ///
  /// In pt, this message translates to:
  /// **'O salão tirou esse serviço da agenda enquanto você escolhia. Veja os serviços e escolha de novo.'**
  String get bookingServiceLeftMessage;

  /// Spec 005 (establishment_unavailable): salão suspenso, encerrado ou ainda não aprovado (DS-06).
  ///
  /// In pt, this message translates to:
  /// **'Esse salão não está recebendo agendamentos'**
  String get bookingPlaceUnavailableTitle;

  /// Spec 005 (establishment_unavailable).
  ///
  /// In pt, this message translates to:
  /// **'Agora não dá para marcar horário aqui. Veja outros salões no início.'**
  String get bookingPlaceUnavailableMessage;

  /// Spec 005: saída do aviso de salão indisponível.
  ///
  /// In pt, this message translates to:
  /// **'Ir para o início'**
  String get bookingGoHome;

  /// Spec 005 (professional_unavailable): volta ao Com quem? (regra 14).
  ///
  /// In pt, this message translates to:
  /// **'Essa profissional não faz mais esse serviço. Escolha outra profissional ou “Sem preferência”.'**
  String get bookingProfessionalLeftNotice;

  /// Spec 005 (no_preference_disabled): o salão desligou o sem preferência.
  ///
  /// In pt, this message translates to:
  /// **'Este salão pede que você escolha a profissional.'**
  String get bookingNoPreferenceOffNotice;

  /// Spec 005: frase forte do aviso quando a escolha de profissional deixou de valer.
  ///
  /// In pt, this message translates to:
  /// **'Escolha de novo.'**
  String get bookingChooseAgainLead;

  /// Spec 005 (booking_limit_reached, FR-068), com o limite do salão.
  ///
  /// In pt, this message translates to:
  /// **'Você já tem {count, plural, =1{1 horário marcado} other{{count} horários marcados}} neste salão, o máximo que ele aceita. Para marcar outro, espere um passar ou cancele um deles.'**
  String bookingLimitReachedMessage(int count);

  /// Spec 005 (booking_limit_reached) quando o limite não veio na resposta.
  ///
  /// In pt, this message translates to:
  /// **'Você já tem o máximo de horários marcados que este salão aceita. Para marcar outro, espere um passar ou cancele um deles.'**
  String get bookingLimitReachedNoCount;

  /// Review: the salon changed a price after she opened it; nothing was booked (spec 009, US-097).
  ///
  /// In pt, this message translates to:
  /// **'O preço mudou para {total}. Confira e confirme de novo.'**
  String bookingPriceChanged(String total);

  /// No description provided for @bookingPriceChangedNoTotal.
  ///
  /// In pt, this message translates to:
  /// **'O preço mudou. Confira e confirme de novo.'**
  String get bookingPriceChangedNoTotal;

  /// Spec 005: frase forte do aviso de limite.
  ///
  /// In pt, this message translates to:
  /// **'Limite de horários.'**
  String get bookingLimitLead;

  /// Spec 005 (client_overlap): outro agendamento dela ao mesmo tempo, em qualquer salão.
  ///
  /// In pt, this message translates to:
  /// **'Você já tem um horário nessa hora.'**
  String get bookingOverlapLead;

  /// Spec 005 (client_overlap).
  ///
  /// In pt, this message translates to:
  /// **'Escolha outro horário ou veja o que já está marcado.'**
  String get bookingOverlapMessage;

  /// Spec 005 (client_overlap): link para Agendamentos.
  ///
  /// In pt, this message translates to:
  /// **'Ver meus agendamentos'**
  String get bookingSeeAppointments;

  /// Spec 005 (note_too_long): erro no campo do recado, com o texto mantido.
  ///
  /// In pt, this message translates to:
  /// **'Escreva até 300 caracteres.'**
  String get bookingNoteTooLong;

  /// Spec 005 (research R20, establishment_unavailable): salão suspenso ou encerrado; o horário dela continua, mas não muda de hora.
  ///
  /// In pt, this message translates to:
  /// **'Esse salão não está remarcando agora'**
  String get reschedulePlaceUnavailableTitle;

  /// Spec 005 (R20).
  ///
  /// In pt, this message translates to:
  /// **'Seu horário continua marcado. Se não puder ir, cancele pelo agendamento.'**
  String get reschedulePlaceUnavailableMessage;

  /// Spec 005: saída do aviso de remarcação indisponível.
  ///
  /// In pt, this message translates to:
  /// **'Ver agendamento'**
  String get rescheduleSeeAppointment;

  /// Spec 005 (regra 15, invalid_appointment_status): o horário já começou, já foi cancelado (por ela ou pelo salão) ou já passou.
  ///
  /// In pt, this message translates to:
  /// **'Esse horário não pode mais ser cancelado'**
  String get cancelNotPossibleTitle;

  /// Spec 005 (invalid_appointment_status).
  ///
  /// In pt, this message translates to:
  /// **'Ele já começou, já passou ou foi cancelado. Veja como ele está agora.'**
  String get cancelNotPossibleMessage;

  /// Spec 005 (waitlist_date_invalid): um dia já passou, saiu do horizonte ou o salão fechou.
  ///
  /// In pt, this message translates to:
  /// **'Um dos dias não está mais aberto.'**
  String get waitlistDayInvalidLead;

  /// Spec 005 (waitlist_date_invalid).
  ///
  /// In pt, this message translates to:
  /// **'Desmarque esse dia ou escolha outro e tente de novo.'**
  String get waitlistDayInvalidMessage;

  /// Spec 005 (establishment_unavailable) na lista de espera.
  ///
  /// In pt, this message translates to:
  /// **'Esse salão não está recebendo agendamentos.'**
  String get waitlistPlaceUnavailableLead;

  /// Spec 005 (establishment_unavailable) na lista de espera.
  ///
  /// In pt, this message translates to:
  /// **'Agora não dá para entrar na lista de espera dele.'**
  String get waitlistPlaceUnavailableMessage;

  /// Spec 005 (regra 15): lembrete aberto por link de um horário que já passou, começou ou foi cancelado.
  ///
  /// In pt, this message translates to:
  /// **'Esse horário não tem mais lembrete'**
  String get reminderNotPossibleTitle;

  /// Spec 005 (regra 15).
  ///
  /// In pt, this message translates to:
  /// **'Ele já passou ou foi cancelado. Veja como ele está agora.'**
  String get reminderNotPossibleMessage;

  /// Spec 005 (CLI-51, regra 15): Quero a vaga de um pedido que venceu, saiu ou já foi atendido.
  ///
  /// In pt, this message translates to:
  /// **'Essa vaga não está mais disponível.'**
  String get notificationOfferExpiredLead;

  /// Spec 005 (CLI-51).
  ///
  /// In pt, this message translates to:
  /// **'Outra pessoa confirmou primeiro ou o prazo do seu pedido na lista de espera acabou.'**
  String get notificationOfferExpiredMessage;

  /// Spec 005 (CLI-51): Quero a vaga sem resposta.
  ///
  /// In pt, this message translates to:
  /// **'Não deu para abrir a vaga.'**
  String get notificationOfferFailedLead;

  /// Spec 005 (research R18): canal sempre ligado, a lista de avisos do app (CLI-51).
  ///
  /// In pt, this message translates to:
  /// **'pela lista de notificações do app'**
  String get channelByAppList;

  /// Spec 005 (R18): canal de notificação no celular, quando ligado.
  ///
  /// In pt, this message translates to:
  /// **'pela notificação do app'**
  String get channelByPush;

  /// Spec 005 (R18): canal de e-mail, quando ligado.
  ///
  /// In pt, this message translates to:
  /// **'por e-mail'**
  String get channelByEmail;

  /// Spec 005 (R18): canal de WhatsApp, quando ligado.
  ///
  /// In pt, this message translates to:
  /// **'pelo WhatsApp'**
  String get channelByWhatsapp;

  /// Spec 005 (CLI-36): por onde chega o aviso da vaga, com os canais ligados.
  ///
  /// In pt, this message translates to:
  /// **'Aviso {channels}'**
  String waitlistChannelsOn(String channels);

  /// Spec 005 (CLI-46): por onde chega o lembrete, com os canais ligados.
  ///
  /// In pt, this message translates to:
  /// **'O aviso chega {channels}.'**
  String reminderChannelsOn(String channels);

  /// Spec 005 (CLI-62, P8): linha informativa no lugar das chaves de canal até a spec de notificações.
  ///
  /// In pt, this message translates to:
  /// **'Avisamos {channels}. Confirmações e lembretes não se desligam.'**
  String preferencesChannelsOn(String channels);

  /// Spec 005 (FR-071): título do evento no calendário do celular: os serviços e o salão.
  ///
  /// In pt, this message translates to:
  /// **'{services} · {place}'**
  String calendarEventTitle(String services, String place);

  /// Spec 005 (FR-071): o aparelho não consegue abrir a tela de novo evento sem pedir acesso ao calendário.
  ///
  /// In pt, this message translates to:
  /// **'Não deu para abrir o calendário do celular. O horário continua guardado aqui, em Agendamentos.'**
  String get calendarUnavailable;

  /// Spec 005 (FR-071): depois de remarcar; a Horélia nunca mexe no evento do celular.
  ///
  /// In pt, this message translates to:
  /// **'Horário remarcado. Se você pôs no calendário do celular, ajuste por lá também.'**
  String get calendarAdjustAfterReschedule;

  /// Spec 005 (FR-071): depois de cancelar; a Horélia nunca mexe no evento do celular.
  ///
  /// In pt, this message translates to:
  /// **'Horário cancelado. Se você pôs no calendário do celular, apague por lá também.'**
  String get calendarAdjustAfterCancel;

  /// Spec 005 (client_overlap): link para o outro agendamento dela na mesma hora.
  ///
  /// In pt, this message translates to:
  /// **'Ver o outro horário'**
  String get bookingSeeOtherAppointment;

  /// Spec 005: total de um horário com serviço de preço que varia, como o catálogo mostra.
  ///
  /// In pt, this message translates to:
  /// **'a partir de {total}'**
  String appointmentTotalFrom(String total);

  /// Spec 005: total de um horário com serviço que o salão avalia na hora.
  ///
  /// In pt, this message translates to:
  /// **'{total} + sob avaliação'**
  String appointmentTotalPlusOnRequest(String total);

  /// Spec 005: os adicionais de um serviço, embaixo dele no cartão do horário.
  ///
  /// In pt, this message translates to:
  /// **'+ {names}'**
  String appointmentAddOns(String names);

  /// Spec 005 (invalid_period): ano, mês ou dia vazio ou fora do intervalo.
  ///
  /// In pt, this message translates to:
  /// **'Esse período não está disponível. Escolha outro mês.'**
  String get invalidPeriodMessage;

  /// Spec 005 (waitlist_limit_reached): frase forte do aviso.
  ///
  /// In pt, this message translates to:
  /// **'Limite da lista de espera.'**
  String get waitlistLimitLead;

  /// Spec 005 (waitlist_limit_reached), com o limite do salão.
  ///
  /// In pt, this message translates to:
  /// **'Você já está na lista de espera de {count, plural, =1{1 dia} other{{count} dias}} neste salão, o máximo que ele aceita. Saia de um para entrar em outro.'**
  String waitlistLimitMessage(int count);

  /// Spec 005 (waitlist_limit_reached) quando o limite não veio.
  ///
  /// In pt, this message translates to:
  /// **'Você já está na lista de espera do máximo de dias que este salão aceita. Saia de um para entrar em outro.'**
  String get waitlistLimitNoCount;

  /// Spec 005 (professional_unavailable ao remarcar).
  ///
  /// In pt, this message translates to:
  /// **'Essa profissional não atende mais esse serviço'**
  String get rescheduleProfessionalGoneTitle;

  /// Spec 005 (service_unavailable ao remarcar).
  ///
  /// In pt, this message translates to:
  /// **'Esse serviço saiu da agenda do salão'**
  String get rescheduleServiceGoneTitle;

  /// Spec 005: remarcar mantém os mesmos serviços e profissionais; quando um deles saiu, só cancelar e marcar de novo.
  ///
  /// In pt, this message translates to:
  /// **'Seu horário continua marcado. Para outro horário, cancele e marque de novo.'**
  String get rescheduleChoiceGoneMessage;

  /// Spec 006 (FR-003, Q7): título da notificação do lembrete no celular, sem serviço nem profissional.
  ///
  /// In pt, this message translates to:
  /// **'Lembrete: {day} às {time} · {place}'**
  String pushReminderTitle(String day, String time, String place);

  /// Spec 006 (FR-003): texto do lembrete enquanto a presença não foi confirmada.
  ///
  /// In pt, this message translates to:
  /// **'Você vem? Toque para confirmar.'**
  String get pushReminderAskBody;

  /// Spec 006 (FR-003): texto do lembrete depois de a presença ser confirmada.
  ///
  /// In pt, this message translates to:
  /// **'Toque para ver os detalhes.'**
  String get pushReminderBody;

  /// Spec 006 (FR-003): título da notificação do cancelamento pelo salão.
  ///
  /// In pt, this message translates to:
  /// **'Horário cancelado: {day} às {time} · {place}'**
  String pushCancelledTitle(String day, String time, String place);

  /// Spec 006 (FR-003): texto do cancelamento pelo salão.
  ///
  /// In pt, this message translates to:
  /// **'Toque para escolher outro horário.'**
  String get pushCancelledBody;

  /// Spec 006 (FR-003): título da notificação da vaga da lista de espera.
  ///
  /// In pt, this message translates to:
  /// **'Abriu uma vaga: {day}, {period} · {place}'**
  String pushWaitlistTitle(String day, String period, String place);

  /// Spec 006 (FR-003): texto da vaga da lista de espera.
  ///
  /// In pt, this message translates to:
  /// **'Quem confirmar primeiro fica com ela.'**
  String get pushWaitlistBody;

  /// Spec 006 (FR-003): o dia de uma notificação que não é hoje nem amanhã, como "sexta, 5/12".
  ///
  /// In pt, this message translates to:
  /// **'{weekday}, {day}/{month}'**
  String pushWeekdayDate(String weekday, int day, int month);

  /// Spec 006 (FR-009): nome da categoria das notificações de lembrete e cancelamento nos ajustes do Android.
  ///
  /// In pt, this message translates to:
  /// **'Seus horários'**
  String get pushCategoryAppointments;

  /// Spec 006 (FR-009): nome da categoria das notificações de vaga nos ajustes do Android.
  ///
  /// In pt, this message translates to:
  /// **'Vagas da lista de espera'**
  String get pushCategoryWaitlist;

  /// Spec 006 (FR-016): aviso da CLI-62 quando a permissão foi negada no Android.
  ///
  /// In pt, this message translates to:
  /// **'As notificações estão desligadas no celular.'**
  String get preferencesPushOffDevice;

  /// Spec 006 (FR-016): botão da CLI-62 que abre os ajustes de notificação da Horélia no Android.
  ///
  /// In pt, this message translates to:
  /// **'Abrir ajustes'**
  String get preferencesOpenSettings;

  /// Spec 006: "Abrir ajustes" falhou (aviso de erro do DS-06).
  ///
  /// In pt, this message translates to:
  /// **'Não deu para abrir os ajustes. Procure a Horélia nos ajustes do celular.'**
  String get preferencesOpenSettingsFailed;

  /// Spec 006 (FR-040): linha do resumo da exclusão (CLI-64) quando algum aparelho recebe notificações.
  ///
  /// In pt, this message translates to:
  /// **'As notificações param em todos os seus aparelhos.'**
  String get deleteAccountPushDevices;

  /// Spec 007 (CLI-44): palavra da nota 1.
  ///
  /// In pt, this message translates to:
  /// **'Não gostei'**
  String get reviewRatingWord1;

  /// Spec 007 (CLI-44): palavra da nota 2.
  ///
  /// In pt, this message translates to:
  /// **'Poderia ser melhor'**
  String get reviewRatingWord2;

  /// Spec 007 (CLI-44): palavra da nota 3.
  ///
  /// In pt, this message translates to:
  /// **'Foi bom'**
  String get reviewRatingWord3;

  /// Spec 007 (CLI-44): palavra da nota 4.
  ///
  /// In pt, this message translates to:
  /// **'Gostei muito'**
  String get reviewRatingWord4;

  /// Spec 007 (CLI-44): palavra da nota 5.
  ///
  /// In pt, this message translates to:
  /// **'Adorei'**
  String get reviewRatingWord5;

  /// Spec 007 (CLI-44): leitor de tela de cada estrela da nota.
  ///
  /// In pt, this message translates to:
  /// **'{count, plural, =1{1 estrela} other{{count} estrelas}}'**
  String reviewStarSemantics(int count);

  /// Spec 007 (CLI-44, FR-017): declaração, só com foto.
  ///
  /// In pt, this message translates to:
  /// **'Tenho autorização de quem aparece nestas fotos'**
  String get reviewPhotoStatement;

  /// Spec 007 (CLI-44): motivo do botão desligado sem a declaração.
  ///
  /// In pt, this message translates to:
  /// **'Marque a autorização para enviar com fotos.'**
  String get reviewPhotoStatementNeeded;

  /// Spec 007 (CLI-44): como o nome dela aparece.
  ///
  /// In pt, this message translates to:
  /// **'A avaliação aparece com o seu primeiro nome e a inicial do sobrenome.'**
  String get reviewNameNotice;

  /// Spec 007 (CLI-44, estado not_yet).
  ///
  /// In pt, this message translates to:
  /// **'Você poderá avaliar depois do atendimento.'**
  String get reviewNotYet;

  /// Spec 007 (CLI-44, estado window_closed e código review_window_closed).
  ///
  /// In pt, this message translates to:
  /// **'O prazo para avaliar este atendimento terminou.'**
  String get reviewWindowClosed;

  /// Spec 007 (CLI-44, link de atendimento que não existe ou não é dela).
  ///
  /// In pt, this message translates to:
  /// **'Não encontramos este atendimento.'**
  String get reviewNotFound;

  /// Spec 007 (CLI-44, código review_already_exists).
  ///
  /// In pt, this message translates to:
  /// **'Você já avaliou este atendimento.'**
  String get reviewAlreadyDone;

  /// Spec 007 (CLI-44, estado not_allowed e código review_not_allowed).
  ///
  /// In pt, this message translates to:
  /// **'Este atendimento não pode mais ser avaliado.'**
  String get reviewNoLongerAllowed;

  /// Spec 007 (CLI-44, código review_photo_invalid).
  ///
  /// In pt, this message translates to:
  /// **'Não deu para usar uma das fotos. Tire e escolha de novo.'**
  String get reviewPhotoInvalid;

  /// Spec 007 (CLI-40): cartão de Anteriores já avaliado, antes da nota.
  ///
  /// In pt, this message translates to:
  /// **'Você avaliou'**
  String get reviewYouRated;

  /// Spec 007 (CLI-40, FR-011): avaliação substituída por outra mais nova no mesmo salão.
  ///
  /// In pt, this message translates to:
  /// **'Substituída pela sua avaliação de {date}.'**
  String reviewReplaced(String date);

  /// Spec 007 (CLI-40): avaliação tirada do ar, com o motivo.
  ///
  /// In pt, this message translates to:
  /// **'A sua avaliação foi tirada do ar: {reason}'**
  String reviewTakenDown(String reason);

  /// Spec 007 (CLI-44): ação de apagar a avaliação.
  ///
  /// In pt, this message translates to:
  /// **'Apagar avaliação'**
  String get reviewDelete;

  /// Spec 007 (CLI-44): confirmação de apagar.
  ///
  /// In pt, this message translates to:
  /// **'Apagar a sua avaliação? Ela sai do perfil do salão.'**
  String get reviewDeleteConfirm;

  /// Spec 007 (CLI-24): destaques, só com 3 avaliações ou mais.
  ///
  /// In pt, this message translates to:
  /// **'As clientes destacam: {list}'**
  String reviewsHighlightsLine(String list);

  /// Spec 007 (CLI-24 poucas): com 1 ou 2 avaliações, embaixo do número; a nota aparece a partir de 3 (resposta 5).
  ///
  /// In pt, this message translates to:
  /// **'A nota do lugar aparece a partir de 3 avaliações.'**
  String get reviewsFewNote;

  /// Spec 007 (CLI-24): ação do vazio de filtro.
  ///
  /// In pt, this message translates to:
  /// **'Ver todas'**
  String get reviewsFilterSeeAll;

  /// Spec 007 (CLI-24): título da resposta do salão.
  ///
  /// In pt, this message translates to:
  /// **'Resposta do {name}'**
  String reviewsReplyFrom(String name);

  /// Spec 007 (CLI-24): leitor de tela de cada foto da avaliação.
  ///
  /// In pt, this message translates to:
  /// **'Foto {index} de {count} da avaliação de {name}'**
  String reviewPhotoSemantics(int index, int count, String name);

  /// Spec 007 (CLI-44): foto acima de 15 MB.
  ///
  /// In pt, this message translates to:
  /// **'Esta foto passa de 15 MB.'**
  String get reviewPhotoTooLarge;

  /// Spec 007 (CLI-44): formato de foto recusado.
  ///
  /// In pt, this message translates to:
  /// **'Use uma foto em JPG, PNG ou WebP.'**
  String get reviewPhotoFormat;

  /// Spec 007 (CLI-50, FR-004): título com o total de lugares guardados.
  ///
  /// In pt, this message translates to:
  /// **'{count, plural, =1{1 lugar} other{{count} lugares}}'**
  String favoritesCount(int count);

  /// Spec 007 (código favorites_limit_reached).
  ///
  /// In pt, this message translates to:
  /// **'Você chegou ao limite de 500 favoritos.'**
  String get favoritesLimitReached;

  /// Spec 007 (FR-003): aviso do DS-06 quando guardar falha e o coração volta.
  ///
  /// In pt, this message translates to:
  /// **'Não deu para guardar nos favoritos. Tente de novo.'**
  String get favoriteSaveFailed;

  /// Spec 007 (CLI-13, resposta P1): título da linha de nota.
  ///
  /// In pt, this message translates to:
  /// **'Nota'**
  String get filtersRatingTitle;

  /// Spec 007 (CLI-13): chip de nota mínima 4.
  ///
  /// In pt, this message translates to:
  /// **'4 ou mais'**
  String get filtersRating4;

  /// Spec 007 (CLI-13): chip de nota mínima 4,5.
  ///
  /// In pt, this message translates to:
  /// **'4,5 ou mais'**
  String get filtersRating45;

  /// Spec 007 (CLI-62): chave do convite para avaliar.
  ///
  /// In pt, this message translates to:
  /// **'Como foi o atendimento'**
  String get notificationPrefReviewInvitation;

  /// Spec 007 (push): título do convite para avaliar, como na lista de avisos.
  ///
  /// In pt, this message translates to:
  /// **'Como foi?'**
  String get pushReviewInvitationTitle;

  /// Spec 007 (push, Q7 da spec 006): convite para avaliar, sem o nome do serviço.
  ///
  /// In pt, this message translates to:
  /// **'{place}: como foi o seu atendimento?'**
  String pushReviewInvitation(String place);

  /// Spec 007, CLI-44: contador do texto da avaliação.
  ///
  /// In pt, this message translates to:
  /// **'{count}/{max}'**
  String reviewBodyCounter(int count, int max);

  /// Spec 007, CLI-44: o contador para o leitor de tela.
  ///
  /// In pt, this message translates to:
  /// **'{count} de {max} caracteres'**
  String reviewBodyCounterSemantics(int count, int max);

  /// Spec 007, CLI-44: por que o botão de enviar está desligado sem nota.
  ///
  /// In pt, this message translates to:
  /// **'Escolha uma nota para enviar.'**
  String get reviewRatingNeeded;

  /// Spec 007, CLI-44: por que o botão de enviar está desligado com texto longo.
  ///
  /// In pt, this message translates to:
  /// **'O texto passa de 500 caracteres.'**
  String get reviewBodyTooLong;

  /// Spec 007, CLI-44: começo, em negrito, do aviso de falha no envio (DS-06).
  ///
  /// In pt, this message translates to:
  /// **'Não deu para enviar.'**
  String get reviewSendFailedLead;

  /// Spec 007, CLI-44: resto do aviso de falha no envio, sem fotos.
  ///
  /// In pt, this message translates to:
  /// **'O que você escreveu continua aqui. Tente de novo.'**
  String get reviewSendFailedMessage;

  /// Spec 007, CLI-44: resto do aviso de falha no envio, com fotos.
  ///
  /// In pt, this message translates to:
  /// **'O que você escreveu e as fotos continuam aqui. Tente de novo.'**
  String get reviewSendFailedMessageWithPhotos;

  /// Spec 007, CLI-44: o botão de fechar para o leitor de tela durante o envio.
  ///
  /// In pt, this message translates to:
  /// **'Fechar (indisponível enquanto envia)'**
  String get reviewCloseLocked;

  /// Spec 007, CLI-44: título quando o atendimento já tem a avaliação dela.
  ///
  /// In pt, this message translates to:
  /// **'Você já avaliou'**
  String get reviewReviewedTitle;

  /// Spec 007, CLI-44: abaixo do título, com a avaliação no ar.
  ///
  /// In pt, this message translates to:
  /// **'Esta é a avaliação que está no perfil do salão.'**
  String get reviewReviewedOnProfile;

  /// Spec 007, CLI-44: abaixo do título, com a avaliação fora do ar porque o salão marcou a falta.
  ///
  /// In pt, this message translates to:
  /// **'Esta avaliação não está no perfil do salão.'**
  String get reviewReviewedOffProfile;

  /// Spec 007, CLI-44: aviso abaixo da avaliação dela.
  ///
  /// In pt, this message translates to:
  /// **'Não dá para editar. Na sua próxima visita você avalia de novo, e a nova fica no lugar desta.'**
  String get reviewCannotEdit;

  /// Spec 007: a lista de destaques de uma avaliação, para o leitor de tela.
  ///
  /// In pt, this message translates to:
  /// **'Destaques marcados'**
  String get reviewHighlightsLabel;

  /// Spec 007, CLI-44: descrição de cada foto da avaliação dela.
  ///
  /// In pt, this message translates to:
  /// **'Foto {index} de {count} da sua avaliação'**
  String reviewOwnPhotoSemantics(int index, int count);

  /// Spec 007, CLI-44: título da confirmação de apagar.
  ///
  /// In pt, this message translates to:
  /// **'Apagar a sua avaliação?'**
  String get reviewDeleteTitle;

  /// Spec 007, CLI-44: texto da confirmação de apagar.
  ///
  /// In pt, this message translates to:
  /// **'Ela sai do perfil do salão e da nota. Se ainda estiver no prazo, você pode avaliar de novo.'**
  String get reviewDeleteMessage;

  /// Spec 007, CLI-44: desiste de apagar.
  ///
  /// In pt, this message translates to:
  /// **'Manter avaliação'**
  String get reviewDeleteKeep;

  /// Spec 007, CLI-44: o botão enquanto apaga.
  ///
  /// In pt, this message translates to:
  /// **'Apagando…'**
  String get reviewDeleting;

  /// Spec 007, CLI-44: começo do aviso de falha ao apagar.
  ///
  /// In pt, this message translates to:
  /// **'Não deu para apagar a avaliação.'**
  String get reviewDeleteFailedLead;

  /// Spec 007, CLI-44 por link: atendimento que ainda não aconteceu.
  ///
  /// In pt, this message translates to:
  /// **'Ainda não dá para avaliar'**
  String get reviewNotYetTitle;

  /// Spec 007, CLI-44 por link: mais de 30 dias depois.
  ///
  /// In pt, this message translates to:
  /// **'O prazo terminou'**
  String get reviewWindowClosedTitle;

  /// Spec 007, CLI-44 por link: texto do prazo encerrado.
  ///
  /// In pt, this message translates to:
  /// **'O prazo para avaliar este atendimento terminou. Dá para avaliar até 30 dias depois de cada visita.'**
  String get reviewWindowClosedMessage;

  /// Spec 007, CLI-44 por link: não existe ou não é dela.
  ///
  /// In pt, this message translates to:
  /// **'Não encontramos este atendimento'**
  String get reviewNotFoundTitle;

  /// Spec 007, CLI-44 por link: texto do não encontrado.
  ///
  /// In pt, this message translates to:
  /// **'Confira o link ou veja os seus agendamentos.'**
  String get reviewNotFoundMessage;

  /// Spec 007, CLI-44: saída para a aba Anteriores de Agendamentos.
  ///
  /// In pt, this message translates to:
  /// **'Ver Anteriores'**
  String get reviewSeePast;

  /// Spec 007, CLI-62: explicação da chave "Como foi o atendimento".
  ///
  /// In pt, this message translates to:
  /// **'Um convite para avaliar, depois de cada atendimento.'**
  String get notificationPrefReviewInvitationMessage;

  /// Spec 007, CLI-64: as avaliações no ar ficam, sem o nome dela. Só com 1 ou mais.
  ///
  /// In pt, this message translates to:
  /// **'{count, plural, =1{A sua avaliação continua no ar, sem o seu nome.} other{As suas {count} avaliações continuam no ar, sem o seu nome.}}'**
  String deleteAccountReviewsLive(int count);

  /// Spec 007, CLI-64: as fotos de todas as avaliações dela são apagadas, no ar ou não. Só com 1 ou mais. O número é o das fotos.
  ///
  /// In pt, this message translates to:
  /// **'{count, plural, =1{A foto das suas avaliações é apagada.} other{As {count} fotos das suas avaliações são apagadas.}}'**
  String deleteAccountReviewPhotos(int count);

  /// Spec 008, CLI-40 e CLI-41: etiqueta discreta do horário que o salão marcou ou remarcou para ela.
  ///
  /// In pt, this message translates to:
  /// **'Marcado pelo salão'**
  String get appointmentBySalon;

  /// Spec 008, CLI-40: o que o leitor de tela lê no cartão de um horário marcado pelo salão. {card} é a leitura do cartão.
  ///
  /// In pt, this message translates to:
  /// **'{card}. Marcado pelo salão.'**
  String appointmentCardBySalonLabel(String card);

  /// Spec 008, CLI-47: título do pedido do salão para juntar o histórico.
  ///
  /// In pt, this message translates to:
  /// **'Juntar o seu histórico'**
  String get mergeRequestTitle;

  /// Spec 008, CLI-47: abre o pedido. Sem artigo antes do nome do salão (o nome pode ser masculino ou feminino).
  ///
  /// In pt, this message translates to:
  /// **'{salon} quer juntar à sua conta o histórico que registrou para você:'**
  String mergeRequestBody(String salon);

  /// Spec 008, CLI-47: quantos atendimentos passam para a conta.
  ///
  /// In pt, this message translates to:
  /// **'{count, plural, =1{1 atendimento} other{{count} atendimentos}}'**
  String mergeRequestVisits(int count);

  /// Spec 008, CLI-47: quantos horários futuros passam para a conta.
  ///
  /// In pt, this message translates to:
  /// **'{count, plural, =1{1 horário marcado} other{{count} horários marcados}}'**
  String mergeRequestUpcoming(int count);

  /// Spec 008, CLI-47: os números do pedido em destaque, como "6 atendimentos e 1 horário marcado.".
  ///
  /// In pt, this message translates to:
  /// **'{counts}.'**
  String mergeRequestCounts(String counts);

  /// Spec 008, CLI-47: o que acontece depois do aceite.
  ///
  /// In pt, this message translates to:
  /// **'{upcoming, plural, =0{Os atendimentos aparecem em Agendamentos.} =1{Os atendimentos e o horário marcado aparecem em Agendamentos, com lembrete.} other{Os atendimentos e os horários marcados aparecem em Agendamentos, com lembrete.}}'**
  String mergeRequestAfterAppointments(int upcoming);

  /// Spec 008, CLI-47: a observação do salão continua.
  ///
  /// In pt, this message translates to:
  /// **'O salão continua com as anotações dele sobre você.'**
  String get mergeRequestAfterNote;

  /// Spec 008, CLI-47.
  ///
  /// In pt, this message translates to:
  /// **'Se você não aceitar, nada muda.'**
  String get mergeRequestAfterDecline;

  /// Spec 008, CLI-47: fim do prazo de 7 dias, no fuso do salão ("9 de dezembro").
  ///
  /// In pt, this message translates to:
  /// **'Você decide até {date}.'**
  String mergeRequestDeadline(String date);

  /// Spec 008, CLI-47: botão principal.
  ///
  /// In pt, this message translates to:
  /// **'Aceitar'**
  String get mergeRequestAccept;

  /// Spec 008, CLI-47: o botão enquanto envia o aceite.
  ///
  /// In pt, this message translates to:
  /// **'Aceitando'**
  String get mergeRequestAccepting;

  /// Spec 008, CLI-47: recusar o pedido.
  ///
  /// In pt, this message translates to:
  /// **'Agora não'**
  String get mergeRequestDecline;

  /// Spec 008, CLI-47: o botão "Agora não" enquanto envia.
  ///
  /// In pt, this message translates to:
  /// **'Enviando'**
  String get mergeRequestDeclining;

  /// Spec 008, CLI-47: o envio falhou; o pedido continua para responder de novo.
  ///
  /// In pt, this message translates to:
  /// **'Não deu para enviar a sua resposta.'**
  String get mergeRequestFailedLead;

  /// Spec 008, CLI-47.
  ///
  /// In pt, this message translates to:
  /// **'Tente de novo em instantes.'**
  String get mergeRequestFailedMessage;

  /// Spec 008, CLI-47: aceito agora.
  ///
  /// In pt, this message translates to:
  /// **'Pronto'**
  String get mergeRequestAcceptedTitle;

  /// Spec 008, CLI-47: aceito agora.
  ///
  /// In pt, this message translates to:
  /// **'{upcoming, plural, =0{O histórico que {salon} registrou está em Agendamentos.} =1{O histórico que {salon} registrou está em Agendamentos. O horário marcado já tem lembrete.} other{O histórico que {salon} registrou está em Agendamentos. Os horários marcados já têm lembrete.}}'**
  String mergeRequestAccepted(String salon, int upcoming);

  /// Spec 008, CLI-47: leva a Agendamentos.
  ///
  /// In pt, this message translates to:
  /// **'Ver agendamentos'**
  String get mergeRequestSeeAppointments;

  /// Spec 008, CLI-47: fecha o pedido.
  ///
  /// In pt, this message translates to:
  /// **'Fechar'**
  String get mergeRequestClose;

  /// Spec 008, CLI-47: aviso rápido depois de "Agora não".
  ///
  /// In pt, this message translates to:
  /// **'Tudo certo. Nada mudou no seu histórico.'**
  String get mergeRequestDeclined;

  /// Spec 008, CLI-47: passou o prazo de 7 dias.
  ///
  /// In pt, this message translates to:
  /// **'Este pedido venceu'**
  String get mergeRequestExpiredTitle;

  /// Spec 008, CLI-47.
  ///
  /// In pt, this message translates to:
  /// **'Passaram os 7 dias para responder e nada mudou. Se quiser juntar, fale com o salão.'**
  String get mergeRequestExpired;

  /// Spec 008, CLI-47: respondido antes, neste ou em outro aparelho.
  ///
  /// In pt, this message translates to:
  /// **'Você já respondeu'**
  String get mergeRequestAnsweredTitle;

  /// Spec 008, CLI-47: já aceito.
  ///
  /// In pt, this message translates to:
  /// **'Você aceitou este pedido. O histórico que {salon} registrou está em Agendamentos.'**
  String mergeRequestAnsweredAccepted(String salon);

  /// Spec 008, CLI-47: já recusado.
  ///
  /// In pt, this message translates to:
  /// **'Você não aceitou este pedido, e nada mudou no seu histórico.'**
  String get mergeRequestAnsweredDeclined;

  /// Spec 008, CLI-47: já aceito, com a data da resposta no fuso do salão ("4 de dezembro").
  ///
  /// In pt, this message translates to:
  /// **'Você aceitou este pedido em {date}. O histórico que {salon} registrou está em Agendamentos.'**
  String mergeRequestAnsweredAcceptedOn(String date, String salon);

  /// Spec 008, CLI-47: já recusado, com a data da resposta no fuso do salão ("4 de dezembro").
  ///
  /// In pt, this message translates to:
  /// **'Você não aceitou este pedido em {date}, e nada mudou no seu histórico.'**
  String mergeRequestAnsweredDeclinedOn(String date);

  /// Spec 008, CLI-47: leitor de tela no logo do salão (ou nas iniciais, quando não há logo).
  ///
  /// In pt, this message translates to:
  /// **'Logo de {salon}'**
  String mergeRequestSalonLogo(String salon);

  /// Spec 008, CLI-47 por link: não existe ou não é dela.
  ///
  /// In pt, this message translates to:
  /// **'Não encontramos este pedido'**
  String get mergeRequestNotFoundTitle;

  /// Spec 008, CLI-47.
  ///
  /// In pt, this message translates to:
  /// **'Confira o link ou veja as suas notificações.'**
  String get mergeRequestNotFound;

  /// Spec 008, CLI-47: o salão apagou a ficha, ou o celular da conta mudou (merge_not_suggested).
  ///
  /// In pt, this message translates to:
  /// **'Este pedido não vale mais'**
  String get mergeRequestNoLongerValidTitle;

  /// Spec 008, CLI-47.
  ///
  /// In pt, this message translates to:
  /// **'Nada mudou no seu histórico. Se quiser juntar, fale com o salão.'**
  String get mergeRequestNoLongerValid;

  /// Spec 008, CLI-47: saída para a lista de notificações.
  ///
  /// In pt, this message translates to:
  /// **'Ver notificações'**
  String get mergeRequestSeeNotifications;

  /// Spec 008, CLI-47 aberto sem conta (regra 16).
  ///
  /// In pt, this message translates to:
  /// **'Entre para ver este pedido'**
  String get mergeRequestGuestTitle;

  /// Spec 008, CLI-47 aberto sem conta.
  ///
  /// In pt, this message translates to:
  /// **'O pedido é para a sua conta. Depois de entrar, você volta direto para ele.'**
  String get mergeRequestGuest;

  /// Spec 008 (FR-026, Q7 da 006): título da notificação do horário que o salão marcou para a cliente, sem serviço nem profissional. Rascunho até a T006.
  ///
  /// In pt, this message translates to:
  /// **'Horário marcado pelo salão: {day} às {time} · {place}'**
  String pushBookedTitle(String day, String time, String place);

  /// Spec 008 (FR-026): texto da notificação do horário marcado pelo salão.
  ///
  /// In pt, this message translates to:
  /// **'Toque para ver os detalhes.'**
  String get pushBookedBody;

  /// Spec 008 (FR-026, Q7 da 006): título da notificação do horário que o salão mudou, com o horário novo, sem serviço nem profissional. Rascunho até a T006.
  ///
  /// In pt, this message translates to:
  /// **'Seu horário mudou: {day} às {time} · {place}'**
  String pushRescheduledTitle(String day, String time, String place);

  /// Spec 008 (FR-026): texto da notificação do horário mudado pelo salão.
  ///
  /// In pt, this message translates to:
  /// **'Toque para ver o novo horário.'**
  String get pushRescheduledBody;

  /// Spec 008 (FR-024): título da notificação do pedido do salão para juntar o histórico, como o assunto do aviso. Rascunho até a T006.
  ///
  /// In pt, this message translates to:
  /// **'Juntar o seu histórico'**
  String get pushMergeRequestTitle;

  /// Spec 008 (FR-024): texto da notificação do pedido para juntar o histórico, sem as contagens nem a nota do salão.
  ///
  /// In pt, this message translates to:
  /// **'{place} quer juntar o seu histórico de lá à sua conta. Toque para responder.'**
  String pushMergeRequest(String place);

  /// Spec 010 (FR-030, ADR-0039): rótulo do botão "Receber código" enquanto a verificação de entrada (Turnstile) confere, antes de enviar o código.
  ///
  /// In pt, this message translates to:
  /// **'Conferindo…'**
  String get entryCheckChecking;

  /// Spec 010 (FR-030): a verificação de entrada não respondeu a tempo, deu erro ou foi recusada pelo servidor; nenhum código foi pedido.
  ///
  /// In pt, this message translates to:
  /// **'Não conseguimos confirmar agora. Tente de novo em instantes.'**
  String get entryCheckFailed;

  /// Spec 010 (FR-030): título da folha que mostra o desafio da verificação de entrada, quando ela pede algo à pessoa.
  ///
  /// In pt, this message translates to:
  /// **'Só um instante'**
  String get entryCheckTitle;

  /// Spec 010 (FR-030): texto da folha do desafio da verificação de entrada.
  ///
  /// In pt, this message translates to:
  /// **'Confirme que é você para receber o código.'**
  String get entryCheckMessage;

  /// Spec 010 (FR-030): rótulo do leitor de tela para a área da página da verificação, dentro da folha do desafio.
  ///
  /// In pt, this message translates to:
  /// **'Verificação de segurança'**
  String get entryCheckFrameLabel;

  /// Spec 010 (FR-030): botão que fecha a folha do desafio e volta ao e-mail, sem pedir o código.
  ///
  /// In pt, this message translates to:
  /// **'Cancelar'**
  String get entryCheckCancel;

  /// Spec 010 (FR-029): rótulo do grupo de "Sair de todos os lugares" em Meus dados.
  ///
  /// In pt, this message translates to:
  /// **'Segurança'**
  String get accountSecurity;

  /// Spec 010 (FR-029): item de Meus dados e título curto da ação que encerra a conta em todos os aparelhos.
  ///
  /// In pt, this message translates to:
  /// **'Sair de todos os lugares'**
  String get signOutEverywhereAction;

  /// Spec 010 (FR-029): texto de apoio do item "Sair de todos os lugares" em Meus dados.
  ///
  /// In pt, this message translates to:
  /// **'Encerra a sua conta em todos os aparelhos, inclusive neste.'**
  String get signOutEverywhereSubtitle;

  /// Spec 010 (FR-029): título da folha de confirmação.
  ///
  /// In pt, this message translates to:
  /// **'Sair de todos os lugares?'**
  String get signOutEverywhereTitle;

  /// Spec 010 (FR-029, T008: o dono aceitou até 1 hora no app da cliente): texto da folha de confirmação.
  ///
  /// In pt, this message translates to:
  /// **'Você sai da sua conta neste celular agora. Nos outros aparelhos em que você entrou no app, a saída vale em até 1 hora.'**
  String get signOutEverywhereMessage;

  /// Spec 010 (FR-029): botão principal da confirmação, que fecha a folha sem sair.
  ///
  /// In pt, this message translates to:
  /// **'Continuar conectada'**
  String get signOutEverywhereKeep;

  /// Spec 010 (FR-029): botão de perigo da confirmação, que encerra todas as sessões.
  ///
  /// In pt, this message translates to:
  /// **'Sair de todos'**
  String get signOutEverywhereConfirm;

  /// Spec 010 (FR-029): rótulo do botão de perigo enquanto as sessões são encerradas; a folha fica travada (regra 13).
  ///
  /// In pt, this message translates to:
  /// **'Saindo…'**
  String get signOutEverywhereLeaving;

  /// Spec 010 (FR-029): a saída de todos falhou (sem conexão ou erro); nada mudou e a folha continua aberta.
  ///
  /// In pt, this message translates to:
  /// **'Não deu para sair de todos os lugares agora. Tente de novo.'**
  String get signOutEverywhereFailed;

  /// Spec 010 (FR-029): a sessão deste celular terminou, mas o servidor não encerrou as outras; aparece na entrada.
  ///
  /// In pt, this message translates to:
  /// **'Você saiu deste celular, mas não deu para encerrar os outros aparelhos. Entre de novo e tente outra vez.'**
  String get signOutEverywhereOnlyHere;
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
