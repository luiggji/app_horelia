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

  /// No description provided for @appTitle.
  ///
  /// In pt, this message translates to:
  /// **'Horélia Negócios'**
  String get appTitle;

  /// Etiqueta ao lado do nome Horélia no topo (pergunta 1 do dono: fica, por enquanto).
  ///
  /// In pt, this message translates to:
  /// **'Negócios'**
  String get brandTag;

  /// No description provided for @brandSemantic.
  ///
  /// In pt, this message translates to:
  /// **'Horélia Negócios'**
  String get brandSemantic;

  /// No description provided for @privacyLink.
  ///
  /// In pt, this message translates to:
  /// **'Privacidade'**
  String get privacyLink;

  /// No description provided for @termsLink.
  ///
  /// In pt, this message translates to:
  /// **'Termos de uso'**
  String get termsLink;

  /// No description provided for @linkSoon.
  ///
  /// In pt, this message translates to:
  /// **'Esta página fica pronta em breve.'**
  String get linkSoon;

  /// No description provided for @signInPhotoTitle.
  ///
  /// In pt, this message translates to:
  /// **'Sua agenda, ao vivo\ne no seu tempo.'**
  String get signInPhotoTitle;

  /// No description provided for @signInPhotoMessage.
  ///
  /// In pt, this message translates to:
  /// **'Cada horário que a cliente marca no app aparece aqui na hora, para toda a equipe.'**
  String get signInPhotoMessage;

  /// No description provided for @signInTitle.
  ///
  /// In pt, this message translates to:
  /// **'Entrar'**
  String get signInTitle;

  /// No description provided for @signInMessage.
  ///
  /// In pt, this message translates to:
  /// **'Use o e-mail com que você foi convidada para o salão. Enviamos um código de 6 dígitos, sem senha.'**
  String get signInMessage;

  /// No description provided for @signInEmailLabel.
  ///
  /// In pt, this message translates to:
  /// **'E-mail'**
  String get signInEmailLabel;

  /// No description provided for @signInEmailHint.
  ///
  /// In pt, this message translates to:
  /// **'seu@email.com.br'**
  String get signInEmailHint;

  /// No description provided for @signInEmailInvalid.
  ///
  /// In pt, this message translates to:
  /// **'Confira o e-mail. Ele precisa ter um @ e o endereço completo.'**
  String get signInEmailInvalid;

  /// No description provided for @signInSubmit.
  ///
  /// In pt, this message translates to:
  /// **'Receber código'**
  String get signInSubmit;

  /// No description provided for @signInNoAccess.
  ///
  /// In pt, this message translates to:
  /// **'Ainda não tem acesso? Peça o convite à dona do salão.'**
  String get signInNoAccess;

  /// Spec 003 (FR-024): aviso único na tela de entrar quando o servidor encerra a sessão de quem estava conectada (conta recusada).
  ///
  /// In pt, this message translates to:
  /// **'A sua sessão terminou. Entre de novo para continuar.'**
  String get sessionEndedNotice;

  /// No description provided for @codeTitle.
  ///
  /// In pt, this message translates to:
  /// **'Digite o código'**
  String get codeTitle;

  /// No description provided for @codeMessage.
  ///
  /// In pt, this message translates to:
  /// **'Enviamos um código de 6 dígitos para {email}. Ele vale por alguns minutos.'**
  String codeMessage(String email);

  /// No description provided for @codeFieldLabel.
  ///
  /// In pt, this message translates to:
  /// **'Código de 6 dígitos'**
  String get codeFieldLabel;

  /// No description provided for @codeWrong.
  ///
  /// In pt, this message translates to:
  /// **'Código errado ou vencido. Confira o e-mail ou peça um código novo.'**
  String get codeWrong;

  /// No description provided for @codeResendIn.
  ///
  /// In pt, this message translates to:
  /// **'Enviar um código novo em {seconds} s'**
  String codeResendIn(int seconds);

  /// No description provided for @codeResend.
  ///
  /// In pt, this message translates to:
  /// **'Enviar um código novo'**
  String get codeResend;

  /// No description provided for @codeChangeEmail.
  ///
  /// In pt, this message translates to:
  /// **'Usar outro e-mail'**
  String get codeChangeEmail;

  /// No description provided for @codeChecking.
  ///
  /// In pt, this message translates to:
  /// **'Conferindo o código'**
  String get codeChecking;

  /// No description provided for @back.
  ///
  /// In pt, this message translates to:
  /// **'Voltar'**
  String get back;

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

  /// No description provided for @errorRateLimited.
  ///
  /// In pt, this message translates to:
  /// **'Muitas tentativas seguidas. Espere um minuto e tente de novo.'**
  String get errorRateLimited;

  /// No description provided for @retry.
  ///
  /// In pt, this message translates to:
  /// **'Tentar de novo'**
  String get retry;

  /// No description provided for @loading.
  ///
  /// In pt, this message translates to:
  /// **'Carregando'**
  String get loading;

  /// No description provided for @signOut.
  ///
  /// In pt, this message translates to:
  /// **'Sair'**
  String get signOut;

  /// No description provided for @accountMenu.
  ///
  /// In pt, this message translates to:
  /// **'Conta: {name}'**
  String accountMenu(String name);

  /// No description provided for @accountFallbackName.
  ///
  /// In pt, this message translates to:
  /// **'Minha conta'**
  String get accountFallbackName;

  /// No description provided for @roleOwner.
  ///
  /// In pt, this message translates to:
  /// **'Dona'**
  String get roleOwner;

  /// No description provided for @roleManager.
  ///
  /// In pt, this message translates to:
  /// **'Gerência'**
  String get roleManager;

  /// No description provided for @roleProfessional.
  ///
  /// In pt, this message translates to:
  /// **'Profissional'**
  String get roleProfessional;

  /// No description provided for @establishmentsTitle.
  ///
  /// In pt, this message translates to:
  /// **'Escolha o salão'**
  String get establishmentsTitle;

  /// No description provided for @establishmentsCount.
  ///
  /// In pt, this message translates to:
  /// **'{count, plural, =1{Você faz parte de 1 salão.} other{Você faz parte de {count} salões. Troque quando quiser, no topo da agenda.}}'**
  String establishmentsCount(int count);

  /// No description provided for @establishmentClosed.
  ///
  /// In pt, this message translates to:
  /// **'Encerrado'**
  String get establishmentClosed;

  /// No description provided for @establishmentReadOnly.
  ///
  /// In pt, this message translates to:
  /// **'Somente leitura: dá para ver o histórico, sem marcar nada'**
  String get establishmentReadOnly;

  /// No description provided for @establishmentOpenSemantic.
  ///
  /// In pt, this message translates to:
  /// **'{name}, {role}. Abrir a agenda'**
  String establishmentOpenSemantic(String name, String role);

  /// No description provided for @invitationsTitle.
  ///
  /// In pt, this message translates to:
  /// **'Convite para você'**
  String get invitationsTitle;

  /// No description provided for @invitationMessage.
  ///
  /// In pt, this message translates to:
  /// **'Convidou você para a equipe como {role}.'**
  String invitationMessage(String role);

  /// No description provided for @invitationValidUntil.
  ///
  /// In pt, this message translates to:
  /// **'Vale até {date}'**
  String invitationValidUntil(String date);

  /// No description provided for @invitationAccept.
  ///
  /// In pt, this message translates to:
  /// **'Aceitar'**
  String get invitationAccept;

  /// No description provided for @invitationAcceptSemantic.
  ///
  /// In pt, this message translates to:
  /// **'Aceitar o convite do {name}'**
  String invitationAcceptSemantic(String name);

  /// No description provided for @invitationFailed.
  ///
  /// In pt, this message translates to:
  /// **'Não deu para aceitar o convite agora. Tente de novo.'**
  String get invitationFailed;

  /// No description provided for @invitationGone.
  ///
  /// In pt, this message translates to:
  /// **'Este convite não vale mais. Peça um novo à dona do salão.'**
  String get invitationGone;

  /// No description provided for @invitationExpired.
  ///
  /// In pt, this message translates to:
  /// **'Este convite venceu. Peça à dona do salão para enviar um novo.'**
  String get invitationExpired;

  /// No description provided for @invitationEstablishmentClosed.
  ///
  /// In pt, this message translates to:
  /// **'Este salão foi encerrado, então o convite não vale mais.'**
  String get invitationEstablishmentClosed;

  /// No description provided for @establishmentsEmptyTitle.
  ///
  /// In pt, this message translates to:
  /// **'Você ainda não faz parte de nenhum salão'**
  String get establishmentsEmptyTitle;

  /// No description provided for @establishmentsEmptyMessage.
  ///
  /// In pt, this message translates to:
  /// **'Quando a dona do salão convidar você, o convite aparece aqui. Ele vai para o e-mail com que você entrou.'**
  String get establishmentsEmptyMessage;

  /// No description provided for @establishmentsEmptyAction.
  ///
  /// In pt, this message translates to:
  /// **'Ver de novo'**
  String get establishmentsEmptyAction;

  /// No description provided for @notFoundTitle.
  ///
  /// In pt, this message translates to:
  /// **'Não encontramos esta página'**
  String get notFoundTitle;

  /// No description provided for @notFoundMessage.
  ///
  /// In pt, this message translates to:
  /// **'O endereço pode estar errado ou o horário não é deste salão.'**
  String get notFoundMessage;

  /// No description provided for @notFoundAction.
  ///
  /// In pt, this message translates to:
  /// **'Escolher o salão'**
  String get notFoundAction;

  /// No description provided for @liveLabel.
  ///
  /// In pt, this message translates to:
  /// **'Ao vivo'**
  String get liveLabel;

  /// No description provided for @liveSemantic.
  ///
  /// In pt, this message translates to:
  /// **'Agenda ao vivo'**
  String get liveSemantic;

  /// No description provided for @switchSalon.
  ///
  /// In pt, this message translates to:
  /// **'Trocar de salão'**
  String get switchSalon;

  /// No description provided for @todayButton.
  ///
  /// In pt, this message translates to:
  /// **'Hoje'**
  String get todayButton;

  /// No description provided for @previousDay.
  ///
  /// In pt, this message translates to:
  /// **'Dia anterior'**
  String get previousDay;

  /// No description provided for @nextDay.
  ///
  /// In pt, this message translates to:
  /// **'Dia seguinte'**
  String get nextDay;

  /// No description provided for @previousWeek.
  ///
  /// In pt, this message translates to:
  /// **'Semana anterior'**
  String get previousWeek;

  /// No description provided for @nextWeek.
  ///
  /// In pt, this message translates to:
  /// **'Semana seguinte'**
  String get nextWeek;

  /// No description provided for @viewDay.
  ///
  /// In pt, this message translates to:
  /// **'Dia'**
  String get viewDay;

  /// No description provided for @viewWeek.
  ///
  /// In pt, this message translates to:
  /// **'Semana'**
  String get viewWeek;

  /// No description provided for @allProfessionals.
  ///
  /// In pt, this message translates to:
  /// **'Todas as profissionais'**
  String get allProfessionals;

  /// No description provided for @allShort.
  ///
  /// In pt, this message translates to:
  /// **'Todas'**
  String get allShort;

  /// No description provided for @chooseProfessional.
  ///
  /// In pt, this message translates to:
  /// **'Escolher a profissional'**
  String get chooseProfessional;

  /// No description provided for @blockTimeButton.
  ///
  /// In pt, this message translates to:
  /// **'Bloquear horário'**
  String get blockTimeButton;

  /// No description provided for @weekRange.
  ///
  /// In pt, this message translates to:
  /// **'{start} a {end}'**
  String weekRange(String start, String end);

  /// No description provided for @unclosedChip.
  ///
  /// In pt, this message translates to:
  /// **'{count, plural, =1{1 sem fechar} other{{count} sem fechar}}'**
  String unclosedChip(int count);

  /// No description provided for @columnAppointments.
  ///
  /// In pt, this message translates to:
  /// **'{count, plural, =0{Nenhum horário} =1{1 horário} other{{count} horários}}'**
  String columnAppointments(int count);

  /// No description provided for @columnDayOff.
  ///
  /// In pt, this message translates to:
  /// **'Folga hoje'**
  String get columnDayOff;

  /// No description provided for @dayOffWholeDay.
  ///
  /// In pt, this message translates to:
  /// **'{label} · dia todo'**
  String dayOffWholeDay(String label);

  /// No description provided for @timeOffDayOff.
  ///
  /// In pt, this message translates to:
  /// **'Folga'**
  String get timeOffDayOff;

  /// No description provided for @timeOffVacation.
  ///
  /// In pt, this message translates to:
  /// **'Férias'**
  String get timeOffVacation;

  /// No description provided for @timeOffAbsence.
  ///
  /// In pt, this message translates to:
  /// **'Ausência'**
  String get timeOffAbsence;

  /// No description provided for @entryBuffer.
  ///
  /// In pt, this message translates to:
  /// **'Limpeza'**
  String get entryBuffer;

  /// No description provided for @entryBufferWithMinutes.
  ///
  /// In pt, this message translates to:
  /// **'Limpeza · {minutes} min'**
  String entryBufferWithMinutes(int minutes);

  /// No description provided for @entryBlocked.
  ///
  /// In pt, this message translates to:
  /// **'Bloqueado'**
  String get entryBlocked;

  /// No description provided for @entryBusy.
  ///
  /// In pt, this message translates to:
  /// **'Ocupado'**
  String get entryBusy;

  /// No description provided for @entryBusyDetail.
  ///
  /// In pt, this message translates to:
  /// **'{time} · em outro lugar'**
  String entryBusyDetail(String time);

  /// No description provided for @entryDetail.
  ///
  /// In pt, this message translates to:
  /// **'{time} · {service}'**
  String entryDetail(String time, String service);

  /// No description provided for @clientDeleted.
  ///
  /// In pt, this message translates to:
  /// **'Conta excluída'**
  String get clientDeleted;

  /// No description provided for @hour.
  ///
  /// In pt, this message translates to:
  /// **'{time}'**
  String hour(String time);

  /// No description provided for @nowSemantic.
  ///
  /// In pt, this message translates to:
  /// **'Agora, {time}'**
  String nowSemantic(String time);

  /// No description provided for @markUnclosed.
  ///
  /// In pt, this message translates to:
  /// **'Sem fechar'**
  String get markUnclosed;

  /// No description provided for @markOutsideSchedule.
  ///
  /// In pt, this message translates to:
  /// **'Fora da jornada'**
  String get markOutsideSchedule;

  /// No description provided for @markStaffInactive.
  ///
  /// In pt, this message translates to:
  /// **'Profissional desativada'**
  String get markStaffInactive;

  /// No description provided for @markServiceUnavailable.
  ///
  /// In pt, this message translates to:
  /// **'Serviço fora do ar'**
  String get markServiceUnavailable;

  /// No description provided for @markLateCancel.
  ///
  /// In pt, this message translates to:
  /// **'Cancelou fora do prazo'**
  String get markLateCancel;

  /// No description provided for @markLateReschedule.
  ///
  /// In pt, this message translates to:
  /// **'Remarcou fora do prazo'**
  String get markLateReschedule;

  /// No description provided for @markNoShow.
  ///
  /// In pt, this message translates to:
  /// **'Faltou'**
  String get markNoShow;

  /// No description provided for @markAutoClosed.
  ///
  /// In pt, this message translates to:
  /// **'Fechado sozinho'**
  String get markAutoClosed;

  /// No description provided for @markAccountDeleted.
  ///
  /// In pt, this message translates to:
  /// **'Conta excluída'**
  String get markAccountDeleted;

  /// No description provided for @attendanceConfirmed.
  ///
  /// In pt, this message translates to:
  /// **'Presença confirmada'**
  String get attendanceConfirmed;

  /// No description provided for @attendanceNoAnswer.
  ///
  /// In pt, this message translates to:
  /// **'Presença sem resposta'**
  String get attendanceNoAnswer;

  /// No description provided for @statusConfirmed.
  ///
  /// In pt, this message translates to:
  /// **'Confirmado'**
  String get statusConfirmed;

  /// No description provided for @statusCompleted.
  ///
  /// In pt, this message translates to:
  /// **'Concluído'**
  String get statusCompleted;

  /// No description provided for @statusNoShow.
  ///
  /// In pt, this message translates to:
  /// **'Faltou'**
  String get statusNoShow;

  /// No description provided for @statusCancelledByClient.
  ///
  /// In pt, this message translates to:
  /// **'Cancelado pela cliente'**
  String get statusCancelledByClient;

  /// No description provided for @statusCancelledByEstablishment.
  ///
  /// In pt, this message translates to:
  /// **'Cancelado pelo salão'**
  String get statusCancelledByEstablishment;

  /// No description provided for @entrySemantic.
  ///
  /// In pt, this message translates to:
  /// **'{start} a {end}, {client}, {service} com {professional}{extra}'**
  String entrySemantic(
    String start,
    String end,
    String client,
    String service,
    String professional,
    String extra,
  );

  /// No description provided for @bufferSemantic.
  ///
  /// In pt, this message translates to:
  /// **'{start} a {end}, limpeza'**
  String bufferSemantic(String start, String end);

  /// No description provided for @blockSemantic.
  ///
  /// In pt, this message translates to:
  /// **'{start} a {end}, bloqueado{note}. Abrir para liberar'**
  String blockSemantic(String start, String end, String note);

  /// No description provided for @busySemantic.
  ///
  /// In pt, this message translates to:
  /// **'{start} a {end}, ocupado em outro lugar'**
  String busySemantic(String start, String end);

  /// No description provided for @timeOffSemantic.
  ///
  /// In pt, this message translates to:
  /// **'{start} a {end}, {label}'**
  String timeOffSemantic(String start, String end, String label);

  /// No description provided for @weekCellSemantic.
  ///
  /// In pt, this message translates to:
  /// **'{professional}, {day}, {count, plural, =0{nenhum horário} =1{1 horário} other{{count} horários}}, {occupancy}. Abrir o dia'**
  String weekCellSemantic(
    String professional,
    String day,
    int count,
    String occupancy,
  );

  /// No description provided for @weekCellClosedSemantic.
  ///
  /// In pt, this message translates to:
  /// **'{professional}, {day}, {label}'**
  String weekCellClosedSemantic(String professional, String day, String label);

  /// No description provided for @weekMore.
  ///
  /// In pt, this message translates to:
  /// **'{count, plural, =1{+1 horário} other{+{count} horários}}'**
  String weekMore(int count);

  /// No description provided for @weekOccupancy.
  ///
  /// In pt, this message translates to:
  /// **'{booked} de {total} h ocupadas'**
  String weekOccupancy(String booked, String total);

  /// No description provided for @weekClosed.
  ///
  /// In pt, this message translates to:
  /// **'Fechado'**
  String get weekClosed;

  /// No description provided for @weekDayOff.
  ///
  /// In pt, this message translates to:
  /// **'Folga'**
  String get weekDayOff;

  /// No description provided for @weekStaffAppointments.
  ///
  /// In pt, this message translates to:
  /// **'{count, plural, =0{Nenhum horário} =1{1 horário} other{{count} horários}}'**
  String weekStaffAppointments(int count);

  /// No description provided for @dayHeaderSemantic.
  ///
  /// In pt, this message translates to:
  /// **'{day}{today, select, true{, hoje} other{}}'**
  String dayHeaderSemantic(String day, String today);

  /// No description provided for @unclosedTitle.
  ///
  /// In pt, this message translates to:
  /// **'Ficou sem fechar'**
  String get unclosedTitle;

  /// No description provided for @unclosedMessage.
  ///
  /// In pt, this message translates to:
  /// **'Marque como concluído ou falta. O que ficar aberto vira concluído no fim do dia seguinte.'**
  String get unclosedMessage;

  /// No description provided for @unclosedToday.
  ///
  /// In pt, this message translates to:
  /// **'Hoje'**
  String get unclosedToday;

  /// No description provided for @unclosedYesterday.
  ///
  /// In pt, this message translates to:
  /// **'Ontem'**
  String get unclosedYesterday;

  /// No description provided for @unclosedBanner.
  ///
  /// In pt, this message translates to:
  /// **'{count, plural, =1{1 ficou sem fechar.} other{{count} ficaram sem fechar.}}'**
  String unclosedBanner(int count);

  /// No description provided for @unclosedBannerAction.
  ///
  /// In pt, this message translates to:
  /// **'Marque como concluído ou falta.'**
  String get unclosedBannerAction;

  /// No description provided for @unclosedItemSemantic.
  ///
  /// In pt, this message translates to:
  /// **'{day}, {time}, {client}, {service}. Abrir'**
  String unclosedItemSemantic(
    String day,
    String time,
    String client,
    String service,
  );

  /// No description provided for @legendTitle.
  ///
  /// In pt, this message translates to:
  /// **'Como ler a agenda'**
  String get legendTitle;

  /// No description provided for @legendOpen.
  ///
  /// In pt, this message translates to:
  /// **'Como ler'**
  String get legendOpen;

  /// No description provided for @legendClose.
  ///
  /// In pt, this message translates to:
  /// **'Fechar a legenda'**
  String get legendClose;

  /// No description provided for @legendBooked.
  ///
  /// In pt, this message translates to:
  /// **'Marcado'**
  String get legendBooked;

  /// No description provided for @legendAttended.
  ///
  /// In pt, this message translates to:
  /// **'Já atendido'**
  String get legendAttended;

  /// No description provided for @legendBuffer.
  ///
  /// In pt, this message translates to:
  /// **'Limpeza'**
  String get legendBuffer;

  /// No description provided for @legendBlocked.
  ///
  /// In pt, this message translates to:
  /// **'Bloqueado'**
  String get legendBlocked;

  /// No description provided for @legendBusy.
  ///
  /// In pt, this message translates to:
  /// **'Ocupado em outro lugar'**
  String get legendBusy;

  /// No description provided for @legendMarks.
  ///
  /// In pt, this message translates to:
  /// **'Marcas'**
  String get legendMarks;

  /// No description provided for @agendaLoading.
  ///
  /// In pt, this message translates to:
  /// **'Carregando a agenda'**
  String get agendaLoading;

  /// No description provided for @agendaEmptyTitle.
  ///
  /// In pt, this message translates to:
  /// **'Nenhum horário neste dia'**
  String get agendaEmptyTitle;

  /// No description provided for @agendaEmptyMessage.
  ///
  /// In pt, this message translates to:
  /// **'Quando uma cliente marcar pelo app, o horário aparece aqui na hora.'**
  String get agendaEmptyMessage;

  /// No description provided for @agendaEmptyWeekTitle.
  ///
  /// In pt, this message translates to:
  /// **'Nenhum horário nesta semana'**
  String get agendaEmptyWeekTitle;

  /// No description provided for @agendaEmptyAction.
  ///
  /// In pt, this message translates to:
  /// **'Ver a semana'**
  String get agendaEmptyAction;

  /// No description provided for @agendaNoPermissionTitle.
  ///
  /// In pt, this message translates to:
  /// **'Sem acesso a este salão'**
  String get agendaNoPermissionTitle;

  /// No description provided for @agendaNoPermissionMessage.
  ///
  /// In pt, this message translates to:
  /// **'A dona pode ter retirado o seu acesso. Fale com ela ou escolha outro salão.'**
  String get agendaNoPermissionMessage;

  /// No description provided for @agendaChooseOther.
  ///
  /// In pt, this message translates to:
  /// **'Escolher outro salão'**
  String get agendaChooseOther;

  /// No description provided for @agendaAccessLost.
  ///
  /// In pt, this message translates to:
  /// **'Seu acesso a este salão foi retirado. Escolha outro salão.'**
  String get agendaAccessLost;

  /// No description provided for @agendaOfflineTitle.
  ///
  /// In pt, this message translates to:
  /// **'Você está sem conexão'**
  String get agendaOfflineTitle;

  /// No description provided for @agendaOfflineMessage.
  ///
  /// In pt, this message translates to:
  /// **'Confira o Wi-Fi ou os dados móveis. A agenda aparece assim que a internet voltar.'**
  String get agendaOfflineMessage;

  /// No description provided for @agendaOfflineSince.
  ///
  /// In pt, this message translates to:
  /// **'Sem conexão desde {time}.'**
  String agendaOfflineSince(String time);

  /// No description provided for @agendaOfflineExplain.
  ///
  /// In pt, this message translates to:
  /// **'A agenda é a daquele momento; bloquear, cancelar e fechar voltam com a internet.'**
  String get agendaOfflineExplain;

  /// No description provided for @agendaReadOnly.
  ///
  /// In pt, this message translates to:
  /// **'Salão encerrado: a agenda é só para consulta.'**
  String get agendaReadOnly;

  /// No description provided for @agendaSuspended.
  ///
  /// In pt, this message translates to:
  /// **'Salão suspenso: nada novo é marcado até a Horélia liberar.'**
  String get agendaSuspended;

  /// No description provided for @detailTitle.
  ///
  /// In pt, this message translates to:
  /// **'Detalhe do horário'**
  String get detailTitle;

  /// No description provided for @detailClose.
  ///
  /// In pt, this message translates to:
  /// **'Fechar o detalhe'**
  String get detailClose;

  /// No description provided for @detailLoading.
  ///
  /// In pt, this message translates to:
  /// **'Carregando o horário'**
  String get detailLoading;

  /// No description provided for @detailNotFoundTitle.
  ///
  /// In pt, this message translates to:
  /// **'Horário não encontrado'**
  String get detailNotFoundTitle;

  /// No description provided for @detailNotFoundMessage.
  ///
  /// In pt, this message translates to:
  /// **'Ele pode ser de outro salão ou estar fora do seu alcance.'**
  String get detailNotFoundMessage;

  /// No description provided for @detailWhatsapp.
  ///
  /// In pt, this message translates to:
  /// **'Conversar no WhatsApp'**
  String get detailWhatsapp;

  /// No description provided for @detailWhatsappSemantic.
  ///
  /// In pt, this message translates to:
  /// **'Conversar no WhatsApp com {name}. Abre fora do app'**
  String detailWhatsappSemantic(String name);

  /// No description provided for @detailTimeRange.
  ///
  /// In pt, this message translates to:
  /// **'{start} às {end}'**
  String detailTimeRange(String start, String end);

  /// No description provided for @detailServiceWith.
  ///
  /// In pt, this message translates to:
  /// **'com {professional} · {start} às {end}'**
  String detailServiceWith(String professional, String start, String end);

  /// No description provided for @detailBuffer.
  ///
  /// In pt, this message translates to:
  /// **'Limpeza de {minutes} min depois de cada uma'**
  String detailBuffer(int minutes);

  /// No description provided for @detailNote.
  ///
  /// In pt, this message translates to:
  /// **'Recado da cliente'**
  String get detailNote;

  /// No description provided for @detailClientReason.
  ///
  /// In pt, this message translates to:
  /// **'Motivo da cliente'**
  String get detailClientReason;

  /// No description provided for @detailHistory.
  ///
  /// In pt, this message translates to:
  /// **'Histórico'**
  String get detailHistory;

  /// No description provided for @detailHistoryCount.
  ///
  /// In pt, this message translates to:
  /// **'{count, plural, =1{1 registro} other{{count} registros}}'**
  String detailHistoryCount(int count);

  /// No description provided for @detailEnded.
  ///
  /// In pt, this message translates to:
  /// **'Esse horário já terminou.'**
  String get detailEnded;

  /// No description provided for @detailEndedExplain.
  ///
  /// In pt, this message translates to:
  /// **'Marque se a cliente veio. Se ninguém marcar, ele vira concluído no fim de amanhã.'**
  String get detailEndedExplain;

  /// No description provided for @detailActionsLater.
  ///
  /// In pt, this message translates to:
  /// **'Concluir e Marcar falta aparecem no início do horário.'**
  String get detailActionsLater;

  /// No description provided for @detailCancel.
  ///
  /// In pt, this message translates to:
  /// **'Cancelar horário'**
  String get detailCancel;

  /// No description provided for @detailComplete.
  ///
  /// In pt, this message translates to:
  /// **'Concluir'**
  String get detailComplete;

  /// No description provided for @detailNoShow.
  ///
  /// In pt, this message translates to:
  /// **'Marcar falta'**
  String get detailNoShow;

  /// No description provided for @detailCorrectNoShow.
  ///
  /// In pt, this message translates to:
  /// **'Corrigir para falta'**
  String get detailCorrectNoShow;

  /// No description provided for @detailCorrectCompleted.
  ///
  /// In pt, this message translates to:
  /// **'Corrigir para concluído'**
  String get detailCorrectCompleted;

  /// No description provided for @detailOfflineActions.
  ///
  /// In pt, this message translates to:
  /// **'Sem conexão: as ações voltam com a internet.'**
  String get detailOfflineActions;

  /// No description provided for @historyBooked.
  ///
  /// In pt, this message translates to:
  /// **'{name} marcou pelo app.'**
  String historyBooked(String name);

  /// No description provided for @historyRescheduled.
  ///
  /// In pt, this message translates to:
  /// **'{name} remarcou{late, select, true{, fora do prazo} other{}}.'**
  String historyRescheduled(String name, String late);

  /// No description provided for @historyAttendance.
  ///
  /// In pt, this message translates to:
  /// **'{name} confirmou presença pelo app.'**
  String historyAttendance(String name);

  /// No description provided for @historyCancelledByClient.
  ///
  /// In pt, this message translates to:
  /// **'{name} cancelou{late, select, true{, fora do prazo} other{}}.'**
  String historyCancelledByClient(String name, String late);

  /// No description provided for @historyCancelledByEstablishment.
  ///
  /// In pt, this message translates to:
  /// **'{name} cancelou pelo salão.'**
  String historyCancelledByEstablishment(String name);

  /// No description provided for @historyCancelReason.
  ///
  /// In pt, this message translates to:
  /// **'Motivo: {reason}'**
  String historyCancelReason(String reason);

  /// No description provided for @historyCompleted.
  ///
  /// In pt, this message translates to:
  /// **'{name} marcou como concluído.'**
  String historyCompleted(String name);

  /// No description provided for @historyNoShow.
  ///
  /// In pt, this message translates to:
  /// **'{name} marcou falta.'**
  String historyNoShow(String name);

  /// No description provided for @historyCorrected.
  ///
  /// In pt, this message translates to:
  /// **'{name} corrigiu o fechamento.'**
  String historyCorrected(String name);

  /// No description provided for @historyOther.
  ///
  /// In pt, this message translates to:
  /// **'{name} mudou o horário.'**
  String historyOther(String name);

  /// No description provided for @historySystem.
  ///
  /// In pt, this message translates to:
  /// **'A Horélia'**
  String get historySystem;

  /// No description provided for @historyClient.
  ///
  /// In pt, this message translates to:
  /// **'A cliente'**
  String get historyClient;

  /// No description provided for @historyWhen.
  ///
  /// In pt, this message translates to:
  /// **'{day}, {time}'**
  String historyWhen(String day, String time);

  /// No description provided for @cancelTitle.
  ///
  /// In pt, this message translates to:
  /// **'Cancelar horário'**
  String get cancelTitle;

  /// No description provided for @cancelReasonLabel.
  ///
  /// In pt, this message translates to:
  /// **'Motivo'**
  String get cancelReasonLabel;

  /// No description provided for @cancelReasonHelp.
  ///
  /// In pt, this message translates to:
  /// **'Obrigatório. Fica só no histórico do salão.'**
  String get cancelReasonHelp;

  /// No description provided for @cancelReasonRequired.
  ///
  /// In pt, this message translates to:
  /// **'Escreva o motivo para cancelar.'**
  String get cancelReasonRequired;

  /// No description provided for @cancelReasonTooLong.
  ///
  /// In pt, this message translates to:
  /// **'O motivo pode ter até 300 caracteres.'**
  String get cancelReasonTooLong;

  /// No description provided for @cancelNotice.
  ///
  /// In pt, this message translates to:
  /// **'A cliente recebe um aviso neutro de que o salão cancelou, sem o motivo. O horário volta a ficar livre.'**
  String get cancelNotice;

  /// No description provided for @cancelConfirm.
  ///
  /// In pt, this message translates to:
  /// **'Cancelar horário'**
  String get cancelConfirm;

  /// No description provided for @cancelKeep.
  ///
  /// In pt, this message translates to:
  /// **'Manter horário'**
  String get cancelKeep;

  /// No description provided for @cancelAlreadyStarted.
  ///
  /// In pt, this message translates to:
  /// **'Esse horário já começou e não pode mais ser cancelado. Use Concluir ou Marcar falta.'**
  String get cancelAlreadyStarted;

  /// No description provided for @cancelAlreadyCancelledByClient.
  ///
  /// In pt, this message translates to:
  /// **'A cliente já tinha cancelado este horário.'**
  String get cancelAlreadyCancelledByClient;

  /// No description provided for @cancelAlreadyCancelledBySalon.
  ///
  /// In pt, this message translates to:
  /// **'Este horário já foi cancelado por outra pessoa da equipe.'**
  String get cancelAlreadyCancelledBySalon;

  /// No description provided for @cancelAlreadyCompleted.
  ///
  /// In pt, this message translates to:
  /// **'Este horário já foi concluído por outra pessoa da equipe.'**
  String get cancelAlreadyCompleted;

  /// No description provided for @cancelAlreadyNoShow.
  ///
  /// In pt, this message translates to:
  /// **'Outra pessoa da equipe já marcou falta neste horário.'**
  String get cancelAlreadyNoShow;

  /// No description provided for @cancelDone.
  ///
  /// In pt, this message translates to:
  /// **'Horário cancelado. A cliente recebeu o aviso.'**
  String get cancelDone;

  /// No description provided for @textCounter.
  ///
  /// In pt, this message translates to:
  /// **'{count}/{max}'**
  String textCounter(int count, int max);

  /// No description provided for @noShowTitle.
  ///
  /// In pt, this message translates to:
  /// **'A cliente faltou?'**
  String get noShowTitle;

  /// No description provided for @noShowMessage.
  ///
  /// In pt, this message translates to:
  /// **'A falta fica no histórico do horário. A dona ou a gerência pode corrigir em até 7 dias.'**
  String get noShowMessage;

  /// No description provided for @noShowConfirm.
  ///
  /// In pt, this message translates to:
  /// **'Marcar falta'**
  String get noShowConfirm;

  /// No description provided for @completeTitle.
  ///
  /// In pt, this message translates to:
  /// **'Concluir o atendimento?'**
  String get completeTitle;

  /// No description provided for @completeMessage.
  ///
  /// In pt, this message translates to:
  /// **'O horário fica como concluído no histórico. A dona ou a gerência pode corrigir em até 7 dias.'**
  String get completeMessage;

  /// No description provided for @completeConfirm.
  ///
  /// In pt, this message translates to:
  /// **'Concluir'**
  String get completeConfirm;

  /// No description provided for @closeTooEarly.
  ///
  /// In pt, this message translates to:
  /// **'Ainda não dá para marcar falta: espere passar a tolerância depois do início do horário.'**
  String get closeTooEarly;

  /// No description provided for @closeNotStarted.
  ///
  /// In pt, this message translates to:
  /// **'O horário ainda não começou.'**
  String get closeNotStarted;

  /// No description provided for @closeWindowPassed.
  ///
  /// In pt, this message translates to:
  /// **'Passaram 7 dias: o fechamento não pode mais ser corrigido.'**
  String get closeWindowPassed;

  /// No description provided for @closeInvalid.
  ///
  /// In pt, this message translates to:
  /// **'A situação deste horário mudou. Veja o detalhe de novo.'**
  String get closeInvalid;

  /// No description provided for @closeDone.
  ///
  /// In pt, this message translates to:
  /// **'Horário fechado.'**
  String get closeDone;

  /// No description provided for @blockTitle.
  ///
  /// In pt, this message translates to:
  /// **'Bloquear horário'**
  String get blockTitle;

  /// No description provided for @blockMessage.
  ///
  /// In pt, this message translates to:
  /// **'O intervalo some dos horários livres na hora. A cliente não vê o recado.'**
  String get blockMessage;

  /// No description provided for @blockProfessional.
  ///
  /// In pt, this message translates to:
  /// **'Profissional'**
  String get blockProfessional;

  /// No description provided for @blockDay.
  ///
  /// In pt, this message translates to:
  /// **'Dia'**
  String get blockDay;

  /// No description provided for @blockStart.
  ///
  /// In pt, this message translates to:
  /// **'Começa'**
  String get blockStart;

  /// No description provided for @blockEnd.
  ///
  /// In pt, this message translates to:
  /// **'Termina'**
  String get blockEnd;

  /// No description provided for @blockNote.
  ///
  /// In pt, this message translates to:
  /// **'Recado (opcional)'**
  String get blockNote;

  /// No description provided for @blockNoteHelp.
  ///
  /// In pt, this message translates to:
  /// **'Só a equipe vê.'**
  String get blockNoteHelp;

  /// No description provided for @blockSubmit.
  ///
  /// In pt, this message translates to:
  /// **'Bloquear'**
  String get blockSubmit;

  /// No description provided for @blockConflictTitle.
  ///
  /// In pt, this message translates to:
  /// **'Já tem horário marcado aí.'**
  String get blockConflictTitle;

  /// No description provided for @blockConflictWithClient.
  ///
  /// In pt, this message translates to:
  /// **'{start} às {end}, {client}.'**
  String blockConflictWithClient(String start, String end, String client);

  /// No description provided for @blockConflictBusy.
  ///
  /// In pt, this message translates to:
  /// **'{start} às {end}, ocupado em outro lugar.'**
  String blockConflictBusy(String start, String end);

  /// No description provided for @blockConflictHelp.
  ///
  /// In pt, this message translates to:
  /// **'Escolha outro intervalo ou cancele o horário antes.'**
  String get blockConflictHelp;

  /// No description provided for @blockInPast.
  ///
  /// In pt, this message translates to:
  /// **'Esse intervalo já começou. Escolha um horário a partir de agora.'**
  String get blockInPast;

  /// No description provided for @blockInvalidPeriod.
  ///
  /// In pt, this message translates to:
  /// **'O fim precisa ser depois do início, num intervalo de até 24 horas.'**
  String get blockInvalidPeriod;

  /// No description provided for @blockEndBeforeStart.
  ///
  /// In pt, this message translates to:
  /// **'O fim precisa ser depois do início.'**
  String get blockEndBeforeStart;

  /// No description provided for @blockNoteTooLong.
  ///
  /// In pt, this message translates to:
  /// **'O recado pode ter até 300 caracteres.'**
  String get blockNoteTooLong;

  /// No description provided for @blockDone.
  ///
  /// In pt, this message translates to:
  /// **'Horário bloqueado.'**
  String get blockDone;

  /// No description provided for @blockRelease.
  ///
  /// In pt, this message translates to:
  /// **'Liberar horário'**
  String get blockRelease;

  /// No description provided for @blockReleaseMessage.
  ///
  /// In pt, this message translates to:
  /// **'O intervalo volta a ficar livre para as clientes na hora.'**
  String get blockReleaseMessage;

  /// No description provided for @blockReleaseDone.
  ///
  /// In pt, this message translates to:
  /// **'Horário liberado.'**
  String get blockReleaseDone;

  /// No description provided for @blockDetailTitle.
  ///
  /// In pt, this message translates to:
  /// **'Horário bloqueado'**
  String get blockDetailTitle;

  /// No description provided for @blockGone.
  ///
  /// In pt, this message translates to:
  /// **'Esse bloqueio não existe mais.'**
  String get blockGone;

  /// No description provided for @blockDayTomorrow.
  ///
  /// In pt, this message translates to:
  /// **'Amanhã, {day}'**
  String blockDayTomorrow(String day);

  /// No description provided for @forbiddenAction.
  ///
  /// In pt, this message translates to:
  /// **'Seu acesso a este salão não permite essa ação.'**
  String get forbiddenAction;

  /// No description provided for @readOnlyAction.
  ///
  /// In pt, this message translates to:
  /// **'Este salão está encerrado: a agenda é só para consulta.'**
  String get readOnlyAction;

  /// No description provided for @establishmentClosedAction.
  ///
  /// In pt, this message translates to:
  /// **'Este salão foi encerrado e a agenda não aceita mais mudanças. Atualize a página para ver como ela ficou.'**
  String get establishmentClosedAction;

  /// No description provided for @weekdayName.
  ///
  /// In pt, this message translates to:
  /// **'{day, select, d1{segunda} d2{terça} d3{quarta} d4{quinta} d5{sexta} d6{sábado} d7{domingo} other{}}'**
  String weekdayName(String day);

  /// No description provided for @weekdayShort.
  ///
  /// In pt, this message translates to:
  /// **'{day, select, d1{SEG} d2{TER} d3{QUA} d4{QUI} d5{SEX} d6{SÁB} d7{DOM} other{}}'**
  String weekdayShort(String day);

  /// No description provided for @weekdayLetter.
  ///
  /// In pt, this message translates to:
  /// **'{day, select, d1{S} d2{T} d3{Q} d4{Q} d5{S} d6{S} d7{D} other{}}'**
  String weekdayLetter(String day);

  /// No description provided for @monthName.
  ///
  /// In pt, this message translates to:
  /// **'{month, select, m1{janeiro} m2{fevereiro} m3{março} m4{abril} m5{maio} m6{junho} m7{julho} m8{agosto} m9{setembro} m10{outubro} m11{novembro} m12{dezembro} other{}}'**
  String monthName(String month);

  /// No description provided for @monthShort.
  ///
  /// In pt, this message translates to:
  /// **'{month, select, m1{jan} m2{fev} m3{mar} m4{abr} m5{mai} m6{jun} m7{jul} m8{ago} m9{set} m10{out} m11{nov} m12{dez} other{}}'**
  String monthShort(String month);

  /// No description provided for @dateLong.
  ///
  /// In pt, this message translates to:
  /// **'{day} de {month}'**
  String dateLong(int day, String month);

  /// No description provided for @dateWeekdayLong.
  ///
  /// In pt, this message translates to:
  /// **'{weekday}, {day} de {month}'**
  String dateWeekdayLong(String weekday, int day, String month);

  /// No description provided for @dateShort.
  ///
  /// In pt, this message translates to:
  /// **'{day} {month}'**
  String dateShort(int day, String month);

  /// No description provided for @todayLower.
  ///
  /// In pt, this message translates to:
  /// **'hoje'**
  String get todayLower;

  /// No description provided for @yesterdayLower.
  ///
  /// In pt, this message translates to:
  /// **'ontem'**
  String get yesterdayLower;

  /// No description provided for @blockConflictOccupiedTitle.
  ///
  /// In pt, this message translates to:
  /// **'Esse intervalo já está ocupado.'**
  String get blockConflictOccupiedTitle;

  /// No description provided for @blockConflictBlocked.
  ///
  /// In pt, this message translates to:
  /// **'{start} às {end}, bloqueado.'**
  String blockConflictBlocked(String start, String end);

  /// No description provided for @blockConflictTimeOff.
  ///
  /// In pt, this message translates to:
  /// **'{start} às {end}, folga ou ausência.'**
  String blockConflictTimeOff(String start, String end);

  /// No description provided for @blockConflictOccupiedHelp.
  ///
  /// In pt, this message translates to:
  /// **'Escolha outro intervalo.'**
  String get blockConflictOccupiedHelp;

  /// No description provided for @listAnd.
  ///
  /// In pt, this message translates to:
  /// **'{first} e {last}'**
  String listAnd(String first, String last);

  /// No description provided for @blockConflictBuffer.
  ///
  /// In pt, this message translates to:
  /// **'{start} às {end}, limpeza depois de um horário.'**
  String blockConflictBuffer(String start, String end);

  /// Item do menu do topo: a agenda do salão.
  ///
  /// In pt, this message translates to:
  /// **'Agenda'**
  String get navAgenda;

  /// Item do menu do topo: NGW-05.
  ///
  /// In pt, this message translates to:
  /// **'Avaliações'**
  String get navReviews;

  /// Leitor de tela do item "Avaliações" com o número das sem resposta.
  ///
  /// In pt, this message translates to:
  /// **'Avaliações, {count, plural, =1{1 sem resposta} other{{count} sem resposta}}'**
  String navReviewsUnanswered(int count);

  /// Leitor de tela da barra com Agenda e Avaliações.
  ///
  /// In pt, this message translates to:
  /// **'Menu do salão'**
  String get navMenu;

  /// No description provided for @reviewsTitle.
  ///
  /// In pt, this message translates to:
  /// **'Avaliações'**
  String get reviewsTitle;

  /// No description provided for @reviewsFilterLabel.
  ///
  /// In pt, this message translates to:
  /// **'Filtrar avaliações'**
  String get reviewsFilterLabel;

  /// No description provided for @reviewsFilterAll.
  ///
  /// In pt, this message translates to:
  /// **'Todas'**
  String get reviewsFilterAll;

  /// No description provided for @reviewsFilterUnanswered.
  ///
  /// In pt, this message translates to:
  /// **'Sem resposta'**
  String get reviewsFilterUnanswered;

  /// Rótulo do filtro com o número: "Todas 128".
  ///
  /// In pt, this message translates to:
  /// **'{label} {count}'**
  String reviewsFilterCount(String label, int count);

  /// Rótulo do filtro no celular: "Todas · 128".
  ///
  /// In pt, this message translates to:
  /// **'{label} · {count}'**
  String reviewsFilterCountPhone(String label, int count);

  /// No description provided for @reviewsUnansweredTag.
  ///
  /// In pt, this message translates to:
  /// **'Sem resposta'**
  String get reviewsUnansweredTag;

  /// No description provided for @reviewsReply.
  ///
  /// In pt, this message translates to:
  /// **'Responder'**
  String get reviewsReply;

  /// No description provided for @reviewsEditReply.
  ///
  /// In pt, this message translates to:
  /// **'Editar resposta'**
  String get reviewsEditReply;

  /// No description provided for @reviewsDeleteReply.
  ///
  /// In pt, this message translates to:
  /// **'Apagar resposta'**
  String get reviewsDeleteReply;

  /// No description provided for @reviewsRequestAnalysis.
  ///
  /// In pt, this message translates to:
  /// **'Pedir análise'**
  String get reviewsRequestAnalysis;

  /// Leitor de tela de um botão do cartão.
  ///
  /// In pt, this message translates to:
  /// **'{action}: avaliação de {author}'**
  String reviewsActionFor(String action, String author);

  /// No description provided for @reviewsReplyFrom.
  ///
  /// In pt, this message translates to:
  /// **'Resposta do {salon}'**
  String reviewsReplyFrom(String salon);

  /// No description provided for @reviewsReplyFromSalon.
  ///
  /// In pt, this message translates to:
  /// **'Resposta do salão'**
  String get reviewsReplyFromSalon;

  /// No description provided for @reviewsReplyEdited.
  ///
  /// In pt, this message translates to:
  /// **'editada'**
  String get reviewsReplyEdited;

  /// No description provided for @reviewsReplyNotPublicDeleted.
  ///
  /// In pt, this message translates to:
  /// **'A cliente excluiu a conta: esta resposta não aparece mais no app.'**
  String get reviewsReplyNotPublicDeleted;

  /// No description provided for @reviewsReplyNotPublic.
  ///
  /// In pt, this message translates to:
  /// **'Esta resposta não aparece no app.'**
  String get reviewsReplyNotPublic;

  /// Data e serviços da avaliação: "26 de nov. · Coloração".
  ///
  /// In pt, this message translates to:
  /// **'{date} · {services}'**
  String reviewsMeta(String date, String services);

  /// Linha do resumo nas folhas: "26 de nov. · Coloração · 3 estrelas".
  ///
  /// In pt, this message translates to:
  /// **'{date} · {services} · {stars}'**
  String reviewsMetaStars(String date, String services, String stars);

  /// No description provided for @reviewsStars.
  ///
  /// In pt, this message translates to:
  /// **'{rating, plural, =1{1 estrela} other{{rating} estrelas}}'**
  String reviewsStars(int rating);

  /// No description provided for @reviewsStarsLabel.
  ///
  /// In pt, this message translates to:
  /// **'{rating} de 5 estrelas'**
  String reviewsStarsLabel(int rating);

  /// "26 de nov.".
  ///
  /// In pt, this message translates to:
  /// **'{day} de {month}.'**
  String reviewsDate(int day, String month);

  /// No description provided for @reviewsHighlight.
  ///
  /// In pt, this message translates to:
  /// **'{highlight, select, service{Atendimento} punctuality{Pontualidade} result{Resultado} ambience{Ambiente} fairPrice{Preço justo} other{}}'**
  String reviewsHighlight(String highlight);

  /// No description provided for @reviewsSummaryTitle.
  ///
  /// In pt, this message translates to:
  /// **'Nota do salão'**
  String get reviewsSummaryTitle;

  /// No description provided for @reviewsCount.
  ///
  /// In pt, this message translates to:
  /// **'{count, plural, =0{Nenhuma avaliação} =1{1 avaliação} other{{count} avaliações}}'**
  String reviewsCount(int count);

  /// No description provided for @reviewsThreshold.
  ///
  /// In pt, this message translates to:
  /// **'As clientes veem a nota a partir de {threshold} avaliações.'**
  String reviewsThreshold(int threshold);

  /// No description provided for @reviewsAverageSemantic.
  ///
  /// In pt, this message translates to:
  /// **'Nota do salão {average} de 5, com {count}'**
  String reviewsAverageSemantic(String average, String count);

  /// No description provided for @reviewsHowTitle.
  ///
  /// In pt, this message translates to:
  /// **'Como funciona'**
  String get reviewsHowTitle;

  /// No description provided for @reviewsHowAppears.
  ///
  /// In pt, this message translates to:
  /// **'A avaliação aparece na hora, com o primeiro nome e a inicial do sobrenome da cliente.'**
  String get reviewsHowAppears;

  /// No description provided for @reviewsHowReply.
  ///
  /// In pt, this message translates to:
  /// **'O salão responde uma vez por avaliação e não muda nem apaga o que a cliente escreveu.'**
  String get reviewsHowReply;

  /// No description provided for @reviewsHowAnalysis.
  ///
  /// In pt, this message translates to:
  /// **'Avaliação com ofensa, dado pessoal, propaganda ou foto imprópria: peça análise. A equipe da Horélia decide se ela sai do ar.'**
  String get reviewsHowAnalysis;

  /// No description provided for @reviewsProfessionalNotice.
  ///
  /// In pt, this message translates to:
  /// **'Só a dona e a gerência respondem às avaliações.'**
  String get reviewsProfessionalNotice;

  /// No description provided for @reviewsReportOpenTag.
  ///
  /// In pt, this message translates to:
  /// **'Análise pedida'**
  String get reviewsReportOpenTag;

  /// No description provided for @reviewsReportOpenNotice.
  ///
  /// In pt, this message translates to:
  /// **'Pedido de análise: {reason}. A avaliação segue no ar até a decisão.'**
  String reviewsReportOpenNotice(String reason);

  /// No description provided for @reviewsReportOpenNoticeDated.
  ///
  /// In pt, this message translates to:
  /// **'Pedido de {date}: {reason}. A avaliação segue no ar até a decisão.'**
  String reviewsReportOpenNoticeDated(String date, String reason);

  /// No description provided for @reviewsReportDismissedTag.
  ///
  /// In pt, this message translates to:
  /// **'Análise: mantida'**
  String get reviewsReportDismissedTag;

  /// No description provided for @reviewsReportDismissedNotice.
  ///
  /// In pt, this message translates to:
  /// **'A Horélia analisou e manteve: a avaliação não fere as regras. Responder costuma ajudar.'**
  String get reviewsReportDismissedNotice;

  /// No description provided for @reviewsReportDismissedNoticeDated.
  ///
  /// In pt, this message translates to:
  /// **'A Horélia analisou em {date} e manteve: a avaliação não fere as regras. Responder costuma ajudar.'**
  String reviewsReportDismissedNoticeDated(String date);

  /// No description provided for @reviewsTakenDownTag.
  ///
  /// In pt, this message translates to:
  /// **'Tirada do ar'**
  String get reviewsTakenDownTag;

  /// No description provided for @reviewsTakenDownLead.
  ///
  /// In pt, this message translates to:
  /// **'Tirada do ar:'**
  String get reviewsTakenDownLead;

  /// No description provided for @reviewsTakenDownLeadDated.
  ///
  /// In pt, this message translates to:
  /// **'Tirada do ar em {date}:'**
  String reviewsTakenDownLeadDated(String date);

  /// No description provided for @reviewsTakenDownMessage.
  ///
  /// In pt, this message translates to:
  /// **'{reason}. Não aparece no app nem conta na nota.'**
  String reviewsTakenDownMessage(String reason);

  /// No description provided for @reviewsTakenDownMessagePlain.
  ///
  /// In pt, this message translates to:
  /// **'Não aparece no app nem conta na nota.'**
  String get reviewsTakenDownMessagePlain;

  /// No description provided for @reviewsPhotoTakenDownLead.
  ///
  /// In pt, this message translates to:
  /// **'Uma foto foi tirada do ar:'**
  String get reviewsPhotoTakenDownLead;

  /// No description provided for @reviewsPhotoTakenDownLeadPlain.
  ///
  /// In pt, this message translates to:
  /// **'Uma foto foi tirada do ar.'**
  String get reviewsPhotoTakenDownLeadPlain;

  /// No description provided for @reviewsPhotoTakenDownMessage.
  ///
  /// In pt, this message translates to:
  /// **'{reason}. O resto da avaliação segue no ar.'**
  String reviewsPhotoTakenDownMessage(String reason);

  /// No description provided for @reviewsPhotoTakenDownMessagePlain.
  ///
  /// In pt, this message translates to:
  /// **'O resto da avaliação segue no ar.'**
  String get reviewsPhotoTakenDownMessagePlain;

  /// No description provided for @reviewsPhotoLabel.
  ///
  /// In pt, this message translates to:
  /// **'Foto {index} da avaliação de {author}'**
  String reviewsPhotoLabel(int index, String author);

  /// No description provided for @reviewsPhotoTakenDownLabel.
  ///
  /// In pt, this message translates to:
  /// **'Foto tirada do ar'**
  String get reviewsPhotoTakenDownLabel;

  /// Os seis motivos do diálogo "Pedir análise".
  ///
  /// In pt, this message translates to:
  /// **'{reason, select, offensive{Ofensa ou xingamento} personalData{Dado pessoal (telefone, endereço, nome completo)} advertising{Propaganda ou link} inappropriatePhoto{Foto imprópria} wrongPlace{Não é deste salão} other{Outro motivo}}'**
  String reviewsReason(String reason);

  /// O motivo no aviso do cartão.
  ///
  /// In pt, this message translates to:
  /// **'{reason, select, offensive{ofensa} personalData{dado pessoal} advertising{propaganda} inappropriatePhoto{foto imprópria} wrongPlace{não é deste salão} other{outro motivo}}'**
  String reviewsReasonShort(String reason);

  /// No description provided for @reviewsReplyPanelTitle.
  ///
  /// In pt, this message translates to:
  /// **'Responder avaliação'**
  String get reviewsReplyPanelTitle;

  /// No description provided for @reviewsEditPanelTitle.
  ///
  /// In pt, this message translates to:
  /// **'Editar resposta'**
  String get reviewsEditPanelTitle;

  /// No description provided for @reviewsReplySheetTitle.
  ///
  /// In pt, this message translates to:
  /// **'Responder'**
  String get reviewsReplySheetTitle;

  /// No description provided for @reviewsReplyField.
  ///
  /// In pt, this message translates to:
  /// **'Sua resposta'**
  String get reviewsReplyField;

  /// No description provided for @reviewsReplyHelper.
  ///
  /// In pt, this message translates to:
  /// **'Aparece no app embaixo da avaliação, com o nome do salão.'**
  String get reviewsReplyHelper;

  /// No description provided for @reviewsReplyNotice.
  ///
  /// In pt, this message translates to:
  /// **'A {name} recebe um aviso no app. Você pode editar ou apagar depois; a avaliação dela nunca muda.'**
  String reviewsReplyNotice(String name);

  /// No description provided for @reviewsEditNotice.
  ///
  /// In pt, this message translates to:
  /// **'A edição aparece no app sem um aviso novo para a cliente. A avaliação dela nunca muda.'**
  String get reviewsEditNotice;

  /// No description provided for @reviewsPublishReply.
  ///
  /// In pt, this message translates to:
  /// **'Publicar resposta'**
  String get reviewsPublishReply;

  /// No description provided for @reviewsPublishing.
  ///
  /// In pt, this message translates to:
  /// **'Publicando…'**
  String get reviewsPublishing;

  /// No description provided for @reviewsCancel.
  ///
  /// In pt, this message translates to:
  /// **'Cancelar'**
  String get reviewsCancel;

  /// No description provided for @reviewsClose.
  ///
  /// In pt, this message translates to:
  /// **'Fechar'**
  String get reviewsClose;

  /// No description provided for @reviewsReplyFailedLead.
  ///
  /// In pt, this message translates to:
  /// **'Não deu para publicar.'**
  String get reviewsReplyFailedLead;

  /// No description provided for @reviewsReplyFailedMessage.
  ///
  /// In pt, this message translates to:
  /// **'O texto continua aqui. Tente de novo.'**
  String get reviewsReplyFailedMessage;

  /// No description provided for @reviewsNotPublished.
  ///
  /// In pt, this message translates to:
  /// **'Esta avaliação saiu do ar e não aceita mais resposta nem pedido.'**
  String get reviewsNotPublished;

  /// No description provided for @reviewsReplyPublished.
  ///
  /// In pt, this message translates to:
  /// **'Resposta publicada. A {name} já vê no app.'**
  String reviewsReplyPublished(String name);

  /// No description provided for @reviewsReplyUpdated.
  ///
  /// In pt, this message translates to:
  /// **'Resposta atualizada.'**
  String get reviewsReplyUpdated;

  /// No description provided for @reviewsReplySavedNotPublic.
  ///
  /// In pt, this message translates to:
  /// **'Resposta salva. Ela não aparece no app: a conta da cliente foi excluída.'**
  String get reviewsReplySavedNotPublic;

  /// No description provided for @reviewsReplyRemoved.
  ///
  /// In pt, this message translates to:
  /// **'Resposta apagada.'**
  String get reviewsReplyRemoved;

  /// No description provided for @reviewsDeleteTitle.
  ///
  /// In pt, this message translates to:
  /// **'Apagar a resposta?'**
  String get reviewsDeleteTitle;

  /// No description provided for @reviewsDeleteMessage.
  ///
  /// In pt, this message translates to:
  /// **'A resposta sai do app da cliente. A avaliação continua no ar, e você pode responder de novo depois.'**
  String get reviewsDeleteMessage;

  /// No description provided for @reviewsDeleteConfirm.
  ///
  /// In pt, this message translates to:
  /// **'Apagar resposta'**
  String get reviewsDeleteConfirm;

  /// No description provided for @reviewsDeleteKeep.
  ///
  /// In pt, this message translates to:
  /// **'Manter resposta'**
  String get reviewsDeleteKeep;

  /// No description provided for @reviewsDeleting.
  ///
  /// In pt, this message translates to:
  /// **'Apagando…'**
  String get reviewsDeleting;

  /// No description provided for @reviewsDeleteFailed.
  ///
  /// In pt, this message translates to:
  /// **'Não deu para apagar. Tente de novo.'**
  String get reviewsDeleteFailed;

  /// No description provided for @reviewsReportTitle.
  ///
  /// In pt, this message translates to:
  /// **'Pedir análise'**
  String get reviewsReportTitle;

  /// No description provided for @reviewsReportReasonLabel.
  ///
  /// In pt, this message translates to:
  /// **'Motivo'**
  String get reviewsReportReasonLabel;

  /// No description provided for @reviewsReportNotice.
  ///
  /// In pt, this message translates to:
  /// **'A avaliação continua no ar até a Horélia decidir. A cliente não fica sabendo do pedido.'**
  String get reviewsReportNotice;

  /// No description provided for @reviewsReportNoteLabel.
  ///
  /// In pt, this message translates to:
  /// **'Conte o motivo'**
  String get reviewsReportNoteLabel;

  /// No description provided for @reviewsReportNoteMissing.
  ///
  /// In pt, this message translates to:
  /// **'Obrigatório quando o motivo é “Outro”.'**
  String get reviewsReportNoteMissing;

  /// No description provided for @reviewsReportNoteTooShort.
  ///
  /// In pt, this message translates to:
  /// **'Escreva pelo menos {min} caracteres.'**
  String reviewsReportNoteTooShort(int min);

  /// No description provided for @reviewsReportSend.
  ///
  /// In pt, this message translates to:
  /// **'Enviar pedido'**
  String get reviewsReportSend;

  /// No description provided for @reviewsReportSending.
  ///
  /// In pt, this message translates to:
  /// **'Enviando…'**
  String get reviewsReportSending;

  /// No description provided for @reviewsReportSent.
  ///
  /// In pt, this message translates to:
  /// **'Pedido enviado. A avaliação segue no ar até a Horélia decidir.'**
  String get reviewsReportSent;

  /// No description provided for @reviewsReportAlreadyDecided.
  ///
  /// In pt, this message translates to:
  /// **'A Horélia já analisou esta avaliação e a manteve. Não dá para pedir de novo.'**
  String get reviewsReportAlreadyDecided;

  /// No description provided for @reviewsReportFailed.
  ///
  /// In pt, this message translates to:
  /// **'Não deu para enviar o pedido. Tente de novo.'**
  String get reviewsReportFailed;

  /// No description provided for @reviewsEmptyTitle.
  ///
  /// In pt, this message translates to:
  /// **'Ainda sem avaliações'**
  String get reviewsEmptyTitle;

  /// No description provided for @reviewsEmptyMessage.
  ///
  /// In pt, this message translates to:
  /// **'Elas aparecem aqui depois dos atendimentos concluídos.'**
  String get reviewsEmptyMessage;

  /// No description provided for @reviewsAllAnsweredTitle.
  ///
  /// In pt, this message translates to:
  /// **'Tudo respondido'**
  String get reviewsAllAnsweredTitle;

  /// No description provided for @reviewsAllAnsweredMessage.
  ///
  /// In pt, this message translates to:
  /// **'Nenhuma avaliação esperando a sua resposta.'**
  String get reviewsAllAnsweredMessage;

  /// No description provided for @reviewsSeeAll.
  ///
  /// In pt, this message translates to:
  /// **'Ver todas'**
  String get reviewsSeeAll;

  /// No description provided for @reviewsOfflineMessage.
  ///
  /// In pt, this message translates to:
  /// **'As avaliações aparecem assim que a internet voltar.'**
  String get reviewsOfflineMessage;

  /// No description provided for @reviewsLoading.
  ///
  /// In pt, this message translates to:
  /// **'Carregando as avaliações'**
  String get reviewsLoading;

  /// No description provided for @reviewsLoadingMore.
  ///
  /// In pt, this message translates to:
  /// **'Carregando mais avaliações'**
  String get reviewsLoadingMore;

  /// No description provided for @reviewsMoreFailed.
  ///
  /// In pt, this message translates to:
  /// **'Não deu para carregar mais avaliações.'**
  String get reviewsMoreFailed;

  /// No description provided for @reviewsChooseSalon.
  ///
  /// In pt, this message translates to:
  /// **'Escolher outro salão'**
  String get reviewsChooseSalon;

  /// No description provided for @reviewsTopHighlights.
  ///
  /// In pt, this message translates to:
  /// **'As clientes destacam:'**
  String get reviewsTopHighlights;

  /// "Pontualidade (32)".
  ///
  /// In pt, this message translates to:
  /// **'{highlight} ({count})'**
  String reviewsHighlightCount(String highlight, int count);

  /// Leitor de tela do filtro com o número: "Sem resposta, 3".
  ///
  /// In pt, this message translates to:
  /// **'{label}, {count}'**
  String reviewsFilterCountLabel(String label, int count);

  /// No description provided for @reviewsNotFoundMessage.
  ///
  /// In pt, this message translates to:
  /// **'O endereço pode estar errado ou o salão não existe mais.'**
  String get reviewsNotFoundMessage;

  /// No description provided for @navToDecide.
  ///
  /// In pt, this message translates to:
  /// **'Para decidir'**
  String get navToDecide;

  /// Leitor de tela do item do menu com o número de horários para decidir (spec 009, NGW-06).
  ///
  /// In pt, this message translates to:
  /// **'Para decidir, {count, plural, =1{1 horário} other{{count} horários}}'**
  String navToDecideCount(int count);

  /// No description provided for @navSalon.
  ///
  /// In pt, this message translates to:
  /// **'Salão'**
  String get navSalon;

  /// No description provided for @salonMenuTitle.
  ///
  /// In pt, this message translates to:
  /// **'Salão'**
  String get salonMenuTitle;

  /// No description provided for @salonMenuLabel.
  ///
  /// In pt, this message translates to:
  /// **'Partes do salão'**
  String get salonMenuLabel;

  /// No description provided for @salonPartServices.
  ///
  /// In pt, this message translates to:
  /// **'Serviços'**
  String get salonPartServices;

  /// No description provided for @salonPartTeam.
  ///
  /// In pt, this message translates to:
  /// **'Equipe'**
  String get salonPartTeam;

  /// No description provided for @salonPartHours.
  ///
  /// In pt, this message translates to:
  /// **'Horários'**
  String get salonPartHours;

  /// No description provided for @salonPartTimeOff.
  ///
  /// In pt, this message translates to:
  /// **'Folgas'**
  String get salonPartTimeOff;

  /// No description provided for @salonPartRules.
  ///
  /// In pt, this message translates to:
  /// **'Regras'**
  String get salonPartRules;

  /// No description provided for @salonPartIdentity.
  ///
  /// In pt, this message translates to:
  /// **'Identidade e fotos'**
  String get salonPartIdentity;

  /// No description provided for @salonHubIntro.
  ///
  /// In pt, this message translates to:
  /// **'O que a cliente vê e as regras da sua agenda.'**
  String get salonHubIntro;

  /// No description provided for @salonHubServices.
  ///
  /// In pt, this message translates to:
  /// **'Nomes, preços, duração e quem faz'**
  String get salonHubServices;

  /// No description provided for @salonHubTeam.
  ///
  /// In pt, this message translates to:
  /// **'Quem atende, perfis e serviços de cada uma'**
  String get salonHubTeam;

  /// No description provided for @salonHubHours.
  ///
  /// In pt, this message translates to:
  /// **'Horário do salão, fechamentos e feriados'**
  String get salonHubHours;

  /// No description provided for @salonHubTimeOff.
  ///
  /// In pt, this message translates to:
  /// **'Folgas e ausências da equipe'**
  String get salonHubTimeOff;

  /// No description provided for @salonHubRules.
  ///
  /// In pt, this message translates to:
  /// **'Antecedência, cancelamento e tolerância'**
  String get salonHubRules;

  /// No description provided for @salonHubIdentity.
  ///
  /// In pt, this message translates to:
  /// **'Logo, capa, cor, frase e fotos'**
  String get salonHubIdentity;

  /// No description provided for @salonSuspendedLead.
  ///
  /// In pt, this message translates to:
  /// **'Seu salão está suspenso.'**
  String get salonSuspendedLead;

  /// No description provided for @salonSuspendedBanner.
  ///
  /// In pt, this message translates to:
  /// **'As mudanças aparecem quando ele voltar.'**
  String get salonSuspendedBanner;

  /// No description provided for @salonReviewLead.
  ///
  /// In pt, this message translates to:
  /// **'Seu salão está em análise.'**
  String get salonReviewLead;

  /// No description provided for @salonDraftLead.
  ///
  /// In pt, this message translates to:
  /// **'Seu salão está em rascunho.'**
  String get salonDraftLead;

  /// No description provided for @salonNotPublicBanner.
  ///
  /// In pt, this message translates to:
  /// **'Pode mudar tudo à vontade: nada aparece para as clientes até a Horélia aprovar.'**
  String get salonNotPublicBanner;

  /// No description provided for @salonClosedLead.
  ///
  /// In pt, this message translates to:
  /// **'Salão encerrado: só consulta.'**
  String get salonClosedLead;

  /// No description provided for @salonClosedBanner.
  ///
  /// In pt, this message translates to:
  /// **'Nada daqui pode ser mudado.'**
  String get salonClosedBanner;

  /// No description provided for @readOnlyBadge.
  ///
  /// In pt, this message translates to:
  /// **'Só consulta'**
  String get readOnlyBadge;

  /// No description provided for @readOnlyBadgeSemantic.
  ///
  /// In pt, this message translates to:
  /// **'Só consulta: você vê, mas não muda'**
  String get readOnlyBadgeSemantic;

  /// No description provided for @salonPartComingTitle.
  ///
  /// In pt, this message translates to:
  /// **'Esta parte ainda está chegando'**
  String get salonPartComingTitle;

  /// No description provided for @salonPartComingMessage.
  ///
  /// In pt, this message translates to:
  /// **'Ela entra numa próxima versão do Horélia Negócios.'**
  String get salonPartComingMessage;

  /// No description provided for @unsavedChanges.
  ///
  /// In pt, this message translates to:
  /// **'Você tem mudanças não salvas. Sair mesmo assim?'**
  String get unsavedChanges;

  /// No description provided for @unsavedChangesTitle.
  ///
  /// In pt, this message translates to:
  /// **'Sair sem salvar?'**
  String get unsavedChangesTitle;

  /// No description provided for @unsavedChangesLeave.
  ///
  /// In pt, this message translates to:
  /// **'Sair sem salvar'**
  String get unsavedChangesLeave;

  /// No description provided for @unsavedChangesStay.
  ///
  /// In pt, this message translates to:
  /// **'Continuar editando'**
  String get unsavedChangesStay;

  /// No description provided for @refusalEstablishmentClosed.
  ///
  /// In pt, this message translates to:
  /// **'Este salão está encerrado. Nada pode ser mudado.'**
  String get refusalEstablishmentClosed;

  /// No description provided for @refusalAccountDeleted.
  ///
  /// In pt, this message translates to:
  /// **'Esta conta foi excluída.'**
  String get refusalAccountDeleted;

  /// No description provided for @refusalInvalidChange.
  ///
  /// In pt, this message translates to:
  /// **'Não conseguimos conferir esta mudança. Tente de novo.'**
  String get refusalInvalidChange;

  /// No description provided for @refusalStaffMemberInactive.
  ///
  /// In pt, this message translates to:
  /// **'Esta profissional está desativada. Reative antes de marcar serviços.'**
  String get refusalStaffMemberInactive;

  /// No description provided for @refusalStaffMemberActive.
  ///
  /// In pt, this message translates to:
  /// **'Desative a profissional antes de apagar os dados.'**
  String get refusalStaffMemberActive;

  /// No description provided for @refusalInvalidServiceName.
  ///
  /// In pt, this message translates to:
  /// **'Confira o nome do serviço: ele não pode ficar vazio nem passar do tamanho.'**
  String get refusalInvalidServiceName;

  /// No description provided for @refusalServiceNameTaken.
  ///
  /// In pt, this message translates to:
  /// **'Já existe um serviço com este nome no salão.'**
  String get refusalServiceNameTaken;

  /// No description provided for @refusalPriceRequired.
  ///
  /// In pt, this message translates to:
  /// **'Escreva o preço.'**
  String get refusalPriceRequired;

  /// No description provided for @refusalPriceNotAllowed.
  ///
  /// In pt, this message translates to:
  /// **'Serviço sob avaliação não leva preço.'**
  String get refusalPriceNotAllowed;

  /// No description provided for @refusalInvalidPrice.
  ///
  /// In pt, this message translates to:
  /// **'Confira o preço.'**
  String get refusalInvalidPrice;

  /// No description provided for @refusalInvalidDuration.
  ///
  /// In pt, this message translates to:
  /// **'Confira a duração.'**
  String get refusalInvalidDuration;

  /// No description provided for @refusalVariantsTooFew.
  ///
  /// In pt, this message translates to:
  /// **'Com opções, são pelo menos duas.'**
  String get refusalVariantsTooFew;

  /// No description provided for @refusalVariantsNotAllowed.
  ///
  /// In pt, this message translates to:
  /// **'Este modo de preço não leva opções.'**
  String get refusalVariantsNotAllowed;

  /// No description provided for @refusalVariantIncomplete.
  ///
  /// In pt, this message translates to:
  /// **'Cada opção precisa de nome, preço e duração.'**
  String get refusalVariantIncomplete;

  /// No description provided for @refusalAddonsNotAllowed.
  ///
  /// In pt, this message translates to:
  /// **'Este modo de preço não leva adicionais.'**
  String get refusalAddonsNotAllowed;

  /// No description provided for @refusalTooManyItems.
  ///
  /// In pt, this message translates to:
  /// **'São muitas opções ou adicionais. Tire alguns.'**
  String get refusalTooManyItems;

  /// No description provided for @refusalTextTooLong.
  ///
  /// In pt, this message translates to:
  /// **'Este texto passou do tamanho.'**
  String get refusalTextTooLong;

  /// No description provided for @refusalVetoedTerm.
  ///
  /// In pt, this message translates to:
  /// **'Este texto tem uma palavra que a Horélia não aceita.'**
  String get refusalVetoedTerm;

  /// No description provided for @refusalServiceTypeInactive.
  ///
  /// In pt, this message translates to:
  /// **'Este tipo de serviço saiu da Horélia. Escolha outro.'**
  String get refusalServiceTypeInactive;

  /// No description provided for @refusalInvalidBuffer.
  ///
  /// In pt, this message translates to:
  /// **'Confira o intervalo de limpeza.'**
  String get refusalInvalidBuffer;

  /// No description provided for @refusalInvalidMaintenanceCycle.
  ///
  /// In pt, this message translates to:
  /// **'Confira o ciclo de manutenção.'**
  String get refusalInvalidMaintenanceCycle;

  /// No description provided for @refusalServiceDeleted.
  ///
  /// In pt, this message translates to:
  /// **'Este serviço foi excluído.'**
  String get refusalServiceDeleted;

  /// No description provided for @refusalTakenDown.
  ///
  /// In pt, this message translates to:
  /// **'A Horélia tirou isto do ar. Só ela pode pôr de volta.'**
  String get refusalTakenDown;

  /// No description provided for @refusalInvalidStatusTransition.
  ///
  /// In pt, this message translates to:
  /// **'A situação mudou enquanto você olhava. Confira de novo.'**
  String get refusalInvalidStatusTransition;

  /// No description provided for @refusalInvalidOrder.
  ///
  /// In pt, this message translates to:
  /// **'A lista mudou enquanto você ordenava. Confira de novo.'**
  String get refusalInvalidOrder;

  /// No description provided for @refusalStaffServiceMismatch.
  ///
  /// In pt, this message translates to:
  /// **'Uma das profissionais não é deste salão.'**
  String get refusalStaffServiceMismatch;

  /// No description provided for @agendaConflictRefusal.
  ///
  /// In pt, this message translates to:
  /// **'Há horários marcados nesse período. Remarque ou cancele antes.'**
  String get agendaConflictRefusal;

  /// No description provided for @agendaConflictChanged.
  ///
  /// In pt, this message translates to:
  /// **'Um horário acabou de ser marcado.'**
  String get agendaConflictChanged;

  /// No description provided for @agendaConflictChangedHint.
  ///
  /// In pt, this message translates to:
  /// **'Confira a lista de novo.'**
  String get agendaConflictChangedHint;

  /// No description provided for @previewLoading.
  ///
  /// In pt, this message translates to:
  /// **'Conferindo o que muda'**
  String get previewLoading;

  /// No description provided for @previewFailureTitle.
  ///
  /// In pt, this message translates to:
  /// **'Não deu para conferir o que muda'**
  String get previewFailureTitle;

  /// No description provided for @previewFailureMessage.
  ///
  /// In pt, this message translates to:
  /// **'Sem isso, nada é mudado. Tente de novo.'**
  String get previewFailureMessage;

  /// No description provided for @previewRetry.
  ///
  /// In pt, this message translates to:
  /// **'Tentar de novo'**
  String get previewRetry;

  /// No description provided for @previewBack.
  ///
  /// In pt, this message translates to:
  /// **'Voltar'**
  String get previewBack;

  /// No description provided for @previewClose.
  ///
  /// In pt, this message translates to:
  /// **'Fechar'**
  String get previewClose;

  /// No description provided for @previewCloseSemantic.
  ///
  /// In pt, this message translates to:
  /// **'Fechar sem mudar nada'**
  String get previewCloseSemantic;

  /// No description provided for @previewUnderstood.
  ///
  /// In pt, this message translates to:
  /// **'Entendi'**
  String get previewUnderstood;

  /// No description provided for @previewSeeAgenda.
  ///
  /// In pt, this message translates to:
  /// **'Ver na agenda'**
  String get previewSeeAgenda;

  /// No description provided for @previewSeeToDecide.
  ///
  /// In pt, this message translates to:
  /// **'Ver em Para decidir'**
  String get previewSeeToDecide;

  /// Ao lado do número grande na folha "O que muda" (NGW-16).
  ///
  /// In pt, this message translates to:
  /// **'{count, plural, =1{horário já marcado continua valendo} other{horários já marcados continuam valendo}}'**
  String previewKeptAppointments(int count);

  /// No description provided for @servicePriceChangePreview.
  ///
  /// In pt, this message translates to:
  /// **'{count, plural, =1{1 horário já marcado continua com o preço de quando foi marcado} other{{count} horários já marcados continuam com o preço de quando foram marcados}}'**
  String servicePriceChangePreview(int count);

  /// No description provided for @previewBlockingAppointments.
  ///
  /// In pt, this message translates to:
  /// **'{count, plural, =1{horário marcado atrapalha esta mudança} other{horários marcados atrapalham esta mudança}}'**
  String previewBlockingAppointments(int count);

  /// No description provided for @previewReleased.
  ///
  /// In pt, this message translates to:
  /// **'{count, plural, =1{1 folga ou bloqueio deixa de valer e não volta} other{{count} folgas e bloqueios deixam de valer e não voltam}}'**
  String previewReleased(int count);

  /// No description provided for @previewTrimmed.
  ///
  /// In pt, this message translates to:
  /// **'A jornada de {names} muda para caber no horário do salão'**
  String previewTrimmed(String names);

  /// No description provided for @staffNobodyElse.
  ///
  /// In pt, this message translates to:
  /// **'Ninguém mais faz {service}: a cliente deixa de ver este serviço'**
  String staffNobodyElse(String service);

  /// No description provided for @previewKeptNote.
  ///
  /// In pt, this message translates to:
  /// **'Eles ficam marcados na agenda e você decide em cada um: manter ou cancelar com aviso à cliente.'**
  String get previewKeptNote;

  /// No description provided for @previewMore.
  ///
  /// In pt, this message translates to:
  /// **'e mais {count}'**
  String previewMore(int count);

  /// "Ter, 09/12".
  ///
  /// In pt, this message translates to:
  /// **'{weekday}, {day}/{month}'**
  String previewDay(String weekday, String day, String month);

  /// No description provided for @previewServiceWith.
  ///
  /// In pt, this message translates to:
  /// **'{services} · com {staff}'**
  String previewServiceWith(String services, String staff);

  /// No description provided for @previewAppointmentSemantic.
  ///
  /// In pt, this message translates to:
  /// **'{day}, {time}, {client}, {services}, com {staff}'**
  String previewAppointmentSemantic(
    String day,
    String time,
    String client,
    String services,
    String staff,
  );

  /// No description provided for @previewScheduleBefore.
  ///
  /// In pt, this message translates to:
  /// **'Antes'**
  String get previewScheduleBefore;

  /// No description provided for @previewScheduleAfter.
  ///
  /// In pt, this message translates to:
  /// **'Depois'**
  String get previewScheduleAfter;

  /// No description provided for @previewDoneIntro.
  ///
  /// In pt, this message translates to:
  /// **'Decida agora ou depois, em Para decidir. Ao cancelar, a cliente recebe o aviso do salão e o horário fica livre.'**
  String get previewDoneIntro;

  /// No description provided for @previewCancelWithNotice.
  ///
  /// In pt, this message translates to:
  /// **'Cancelar com aviso'**
  String get previewCancelWithNotice;

  /// No description provided for @previewCancelled.
  ///
  /// In pt, this message translates to:
  /// **'Cancelado · cliente avisada'**
  String get previewCancelled;

  /// No description provided for @previewCancelSemantic.
  ///
  /// In pt, this message translates to:
  /// **'Cancelar com aviso o horário de {client}'**
  String previewCancelSemantic(String client);

  /// No description provided for @previewRescheduleSemantic.
  ///
  /// In pt, this message translates to:
  /// **'Remarcar o horário de {client}'**
  String previewRescheduleSemantic(String client);

  /// No description provided for @previewNothingReached.
  ///
  /// In pt, this message translates to:
  /// **'Nenhum horário marcado foi atingido.'**
  String get previewNothingReached;

  /// No description provided for @servicesTitle.
  ///
  /// In pt, this message translates to:
  /// **'Serviços'**
  String get servicesTitle;

  /// No description provided for @servicesLoading.
  ///
  /// In pt, this message translates to:
  /// **'Carregando os serviços'**
  String get servicesLoading;

  /// No description provided for @servicesCreate.
  ///
  /// In pt, this message translates to:
  /// **'Criar serviço'**
  String get servicesCreate;

  /// No description provided for @servicesReorder.
  ///
  /// In pt, this message translates to:
  /// **'Mudar ordem'**
  String get servicesReorder;

  /// No description provided for @servicesReorderDone.
  ///
  /// In pt, this message translates to:
  /// **'Pronto'**
  String get servicesReorderDone;

  /// No description provided for @servicesCategoryCount.
  ///
  /// In pt, this message translates to:
  /// **'{count, plural, =1{1 serviço} other{{count} serviços}}'**
  String servicesCategoryCount(int count);

  /// No description provided for @servicesNoStaffWarning.
  ///
  /// In pt, this message translates to:
  /// **'Ninguém faz este serviço: a cliente não vê'**
  String get servicesNoStaffWarning;

  /// No description provided for @servicesNoScheduleWarning.
  ///
  /// In pt, this message translates to:
  /// **'Sem horário para agendar'**
  String get servicesNoScheduleWarning;

  /// No description provided for @servicesPaused.
  ///
  /// In pt, this message translates to:
  /// **'Pausado'**
  String get servicesPaused;

  /// No description provided for @servicesTakenDown.
  ///
  /// In pt, this message translates to:
  /// **'Tirado do ar pela Horélia'**
  String get servicesTakenDown;

  /// Depois de "Motivo:" (FR-015).
  ///
  /// In pt, this message translates to:
  /// **'{reason}. Você pode editar o serviço, mas não reativar.'**
  String servicesTakenDownReason(String reason);

  /// No description provided for @servicesTakenDownLead.
  ///
  /// In pt, this message translates to:
  /// **'Motivo:'**
  String get servicesTakenDownLead;

  /// No description provided for @servicesPriceFrom.
  ///
  /// In pt, this message translates to:
  /// **'a partir de {price}'**
  String servicesPriceFrom(String price);

  /// No description provided for @servicesPriceOnEvaluation.
  ///
  /// In pt, this message translates to:
  /// **'Sob avaliação'**
  String get servicesPriceOnEvaluation;

  /// No description provided for @servicesActions.
  ///
  /// In pt, this message translates to:
  /// **'Ações de {name}'**
  String servicesActions(String name);

  /// No description provided for @servicesEdit.
  ///
  /// In pt, this message translates to:
  /// **'Editar'**
  String get servicesEdit;

  /// No description provided for @servicesPause.
  ///
  /// In pt, this message translates to:
  /// **'Pausar'**
  String get servicesPause;

  /// No description provided for @servicesReactivate.
  ///
  /// In pt, this message translates to:
  /// **'Reativar'**
  String get servicesReactivate;

  /// No description provided for @servicesMoveUp.
  ///
  /// In pt, this message translates to:
  /// **'Mover para cima'**
  String get servicesMoveUp;

  /// No description provided for @servicesMoveDown.
  ///
  /// In pt, this message translates to:
  /// **'Mover para baixo'**
  String get servicesMoveDown;

  /// No description provided for @servicesMoveUpOf.
  ///
  /// In pt, this message translates to:
  /// **'Mover {name} para cima'**
  String servicesMoveUpOf(String name);

  /// No description provided for @servicesMoveDownOf.
  ///
  /// In pt, this message translates to:
  /// **'Mover {name} para baixo'**
  String servicesMoveDownOf(String name);

  /// No description provided for @servicesDelete.
  ///
  /// In pt, this message translates to:
  /// **'Excluir'**
  String get servicesDelete;

  /// No description provided for @servicesMoved.
  ///
  /// In pt, this message translates to:
  /// **'{name} agora é a {position}ª de {category}'**
  String servicesMoved(String name, int position, String category);

  /// No description provided for @servicesCategoryUp.
  ///
  /// In pt, this message translates to:
  /// **'Subir a categoria {category}'**
  String servicesCategoryUp(String category);

  /// No description provided for @servicesCategoryDown.
  ///
  /// In pt, this message translates to:
  /// **'Descer a categoria {category}'**
  String servicesCategoryDown(String category);

  /// No description provided for @servicesEmptyTitle.
  ///
  /// In pt, this message translates to:
  /// **'Seu salão ainda não tem serviços'**
  String get servicesEmptyTitle;

  /// No description provided for @servicesEmptyMessage.
  ///
  /// In pt, this message translates to:
  /// **'Crie o primeiro: a cliente vê assim que você salvar.'**
  String get servicesEmptyMessage;

  /// No description provided for @servicesEmptyReadOnly.
  ///
  /// In pt, this message translates to:
  /// **'Quando a dona criar os serviços, eles aparecem aqui.'**
  String get servicesEmptyReadOnly;

  /// No description provided for @servicesOfflineMessage.
  ///
  /// In pt, this message translates to:
  /// **'Os serviços aparecem assim que a internet voltar.'**
  String get servicesOfflineMessage;

  /// No description provided for @servicesReadOnlyHint.
  ///
  /// In pt, this message translates to:
  /// **'Só a dona muda os serviços.'**
  String get servicesReadOnlyHint;

  /// No description provided for @servicesHowClientSees.
  ///
  /// In pt, this message translates to:
  /// **'Como a cliente vê'**
  String get servicesHowClientSees;

  /// No description provided for @servicesHowOrder.
  ///
  /// In pt, this message translates to:
  /// **'Na mesma ordem desta lista, por categoria.'**
  String get servicesHowOrder;

  /// No description provided for @servicesHowMinute.
  ///
  /// In pt, this message translates to:
  /// **'Cada mudança aparece no perfil do salão em até 1 minuto.'**
  String get servicesHowMinute;

  /// No description provided for @servicesHowPaused.
  ///
  /// In pt, this message translates to:
  /// **'Pausado some para a cliente e volta no mesmo lugar quando você reativa.'**
  String get servicesHowPaused;

  /// No description provided for @servicesHowBooked.
  ///
  /// In pt, this message translates to:
  /// **'Horário já marcado nunca muda de preço nem de duração.'**
  String get servicesHowBooked;

  /// No description provided for @servicesCount.
  ///
  /// In pt, this message translates to:
  /// **'{count, plural, =1{serviço no salão} other{serviços no salão}}'**
  String servicesCount(int count);

  /// No description provided for @servicesVisible.
  ///
  /// In pt, this message translates to:
  /// **'{count, plural, =0{nenhum aparece para as clientes} =1{1 aparece para as clientes} other{{count} aparecem para as clientes}}'**
  String servicesVisible(int count);

  /// No description provided for @servicePauseTitle.
  ///
  /// In pt, this message translates to:
  /// **'Pausar {name}?'**
  String servicePauseTitle(String name);

  /// No description provided for @servicePauseIntro.
  ///
  /// In pt, this message translates to:
  /// **'O serviço some do perfil do salão para as clientes e volta no mesmo lugar quando você reativar.'**
  String get servicePauseIntro;

  /// No description provided for @servicePauseConfirm.
  ///
  /// In pt, this message translates to:
  /// **'Pausar serviço'**
  String get servicePauseConfirm;

  /// No description provided for @servicePausedTitle.
  ///
  /// In pt, this message translates to:
  /// **'O serviço {name} está pausado'**
  String servicePausedTitle(String name);

  /// No description provided for @servicePausedToast.
  ///
  /// In pt, this message translates to:
  /// **'Serviço {name} pausado. Ele some para as clientes em até 1 minuto.'**
  String servicePausedToast(String name);

  /// No description provided for @serviceDeleteTitle.
  ///
  /// In pt, this message translates to:
  /// **'Excluir {name}?'**
  String serviceDeleteTitle(String name);

  /// No description provided for @serviceDeleteIntro.
  ///
  /// In pt, this message translates to:
  /// **'Excluído não volta. Os horários já marcados continuam valendo.'**
  String get serviceDeleteIntro;

  /// No description provided for @serviceDeleteConfirm.
  ///
  /// In pt, this message translates to:
  /// **'Excluir serviço'**
  String get serviceDeleteConfirm;

  /// No description provided for @serviceDeletedTitle.
  ///
  /// In pt, this message translates to:
  /// **'O serviço {name} foi excluído'**
  String serviceDeletedTitle(String name);

  /// No description provided for @serviceDeletedToast.
  ///
  /// In pt, this message translates to:
  /// **'Serviço {name} excluído.'**
  String serviceDeletedToast(String name);

  /// No description provided for @serviceReactivatedToast.
  ///
  /// In pt, this message translates to:
  /// **'{name} voltou a aparecer para as clientes.'**
  String serviceReactivatedToast(String name);

  /// No description provided for @servicePriceSaveTitle.
  ///
  /// In pt, this message translates to:
  /// **'Salvar o preço novo?'**
  String get servicePriceSaveTitle;

  /// No description provided for @servicePriceSaveConfirm.
  ///
  /// In pt, this message translates to:
  /// **'Salvar'**
  String get servicePriceSaveConfirm;

  /// No description provided for @servicePriceSavedTitle.
  ///
  /// In pt, this message translates to:
  /// **'Serviço salvo'**
  String get servicePriceSavedTitle;

  /// No description provided for @servicePriceSavedToast.
  ///
  /// In pt, this message translates to:
  /// **'Serviço salvo. Nenhum horário marcado foi atingido.'**
  String get servicePriceSavedToast;

  /// No description provided for @serviceNewTitle.
  ///
  /// In pt, this message translates to:
  /// **'Novo serviço'**
  String get serviceNewTitle;

  /// No description provided for @serviceBack.
  ///
  /// In pt, this message translates to:
  /// **'Serviços'**
  String get serviceBack;

  /// No description provided for @serviceBackSemantic.
  ///
  /// In pt, this message translates to:
  /// **'Voltar para os serviços'**
  String get serviceBackSemantic;

  /// No description provided for @serviceStatusActive.
  ///
  /// In pt, this message translates to:
  /// **'Ativo'**
  String get serviceStatusActive;

  /// No description provided for @serviceSectionMain.
  ///
  /// In pt, this message translates to:
  /// **'O serviço'**
  String get serviceSectionMain;

  /// No description provided for @serviceNiche.
  ///
  /// In pt, this message translates to:
  /// **'Categoria'**
  String get serviceNiche;

  /// No description provided for @serviceType.
  ///
  /// In pt, this message translates to:
  /// **'Tipo de serviço'**
  String get serviceType;

  /// No description provided for @serviceTypeLoading.
  ///
  /// In pt, this message translates to:
  /// **'Carregando os tipos'**
  String get serviceTypeLoading;

  /// No description provided for @serviceTypeChooseNiche.
  ///
  /// In pt, this message translates to:
  /// **'Escolha a categoria primeiro'**
  String get serviceTypeChooseNiche;

  /// No description provided for @serviceChoose.
  ///
  /// In pt, this message translates to:
  /// **'Escolher'**
  String get serviceChoose;

  /// No description provided for @serviceName.
  ///
  /// In pt, this message translates to:
  /// **'Nome'**
  String get serviceName;

  /// No description provided for @serviceSectionPrice.
  ///
  /// In pt, this message translates to:
  /// **'Preço e duração'**
  String get serviceSectionPrice;

  /// No description provided for @servicePriceMode.
  ///
  /// In pt, this message translates to:
  /// **'Como a cliente vê o preço'**
  String get servicePriceMode;

  /// No description provided for @priceModeFixed.
  ///
  /// In pt, this message translates to:
  /// **'Fixo'**
  String get priceModeFixed;

  /// No description provided for @priceModeFrom.
  ///
  /// In pt, this message translates to:
  /// **'A partir de'**
  String get priceModeFrom;

  /// No description provided for @priceModeOnEvaluation.
  ///
  /// In pt, this message translates to:
  /// **'Sob avaliação'**
  String get priceModeOnEvaluation;

  /// No description provided for @servicePrice.
  ///
  /// In pt, this message translates to:
  /// **'Preço'**
  String get servicePrice;

  /// No description provided for @serviceDuration.
  ///
  /// In pt, this message translates to:
  /// **'Duração'**
  String get serviceDuration;

  /// No description provided for @serviceMinutes.
  ///
  /// In pt, this message translates to:
  /// **'min'**
  String get serviceMinutes;

  /// No description provided for @serviceSamePriceNote.
  ///
  /// In pt, this message translates to:
  /// **'O preço e a duração são os mesmos para qualquer profissional que faça o serviço.'**
  String get serviceSamePriceNote;

  /// No description provided for @serviceWithOptionsNote.
  ///
  /// In pt, this message translates to:
  /// **'Com opções, valem o preço e a duração de cada opção.'**
  String get serviceWithOptionsNote;

  /// No description provided for @serviceOptions.
  ///
  /// In pt, this message translates to:
  /// **'Opções'**
  String get serviceOptions;

  /// No description provided for @serviceOptionsHint.
  ///
  /// In pt, this message translates to:
  /// **'A cliente escolhe uma. Com opções, valem o preço e a duração da opção escolhida.'**
  String get serviceOptionsHint;

  /// No description provided for @serviceOptional.
  ///
  /// In pt, this message translates to:
  /// **'opcional'**
  String get serviceOptional;

  /// No description provided for @serviceOptionsTitle.
  ///
  /// In pt, this message translates to:
  /// **'Pergunta que apresenta as opções'**
  String get serviceOptionsTitle;

  /// No description provided for @serviceOptionName.
  ///
  /// In pt, this message translates to:
  /// **'Nome da opção'**
  String get serviceOptionName;

  /// No description provided for @serviceAddOption.
  ///
  /// In pt, this message translates to:
  /// **'Adicionar opção'**
  String get serviceAddOption;

  /// No description provided for @serviceRemoveItem.
  ///
  /// In pt, this message translates to:
  /// **'Tirar {name}'**
  String serviceRemoveItem(String name);

  /// No description provided for @serviceItemUnnamed.
  ///
  /// In pt, this message translates to:
  /// **'este item'**
  String get serviceItemUnnamed;

  /// No description provided for @serviceAddons.
  ///
  /// In pt, this message translates to:
  /// **'Adicionais'**
  String get serviceAddons;

  /// No description provided for @serviceAddonsHint.
  ///
  /// In pt, this message translates to:
  /// **'A cliente pode somar quantos quiser.'**
  String get serviceAddonsHint;

  /// No description provided for @serviceAddonName.
  ///
  /// In pt, this message translates to:
  /// **'Nome do adicional'**
  String get serviceAddonName;

  /// No description provided for @serviceAddAddon.
  ///
  /// In pt, this message translates to:
  /// **'Adicionar adicional'**
  String get serviceAddAddon;

  /// No description provided for @serviceSectionAbout.
  ///
  /// In pt, this message translates to:
  /// **'Para a cliente'**
  String get serviceSectionAbout;

  /// No description provided for @serviceDescription.
  ///
  /// In pt, this message translates to:
  /// **'Descrição'**
  String get serviceDescription;

  /// No description provided for @servicePreparation.
  ///
  /// In pt, this message translates to:
  /// **'Antes de vir'**
  String get servicePreparation;

  /// No description provided for @servicePreparationHint.
  ///
  /// In pt, this message translates to:
  /// **'Aparece para a cliente antes de confirmar.'**
  String get servicePreparationHint;

  /// No description provided for @serviceSectionCare.
  ///
  /// In pt, this message translates to:
  /// **'Agenda e retorno'**
  String get serviceSectionCare;

  /// No description provided for @serviceBuffer.
  ///
  /// In pt, this message translates to:
  /// **'Intervalo de limpeza'**
  String get serviceBuffer;

  /// No description provided for @serviceBufferHint.
  ///
  /// In pt, this message translates to:
  /// **'Tempo livre depois do atendimento, em minutos.'**
  String get serviceBufferHint;

  /// No description provided for @serviceCycle.
  ///
  /// In pt, this message translates to:
  /// **'Ciclo de manutenção'**
  String get serviceCycle;

  /// No description provided for @serviceCycleHint.
  ///
  /// In pt, this message translates to:
  /// **'Em quantos dias a cliente costuma voltar.'**
  String get serviceCycleHint;

  /// No description provided for @serviceCycleDays.
  ///
  /// In pt, this message translates to:
  /// **'dias'**
  String get serviceCycleDays;

  /// No description provided for @servicePhoto.
  ///
  /// In pt, this message translates to:
  /// **'Foto'**
  String get servicePhoto;

  /// No description provided for @servicePhotoNote.
  ///
  /// In pt, this message translates to:
  /// **'Sem foto, a cliente vê a imagem da categoria.'**
  String get servicePhotoNote;

  /// No description provided for @serviceStaff.
  ///
  /// In pt, this message translates to:
  /// **'Quem faz'**
  String get serviceStaff;

  /// No description provided for @serviceStaffHint.
  ///
  /// In pt, this message translates to:
  /// **'Só quem está marcada aparece para a cliente neste serviço.'**
  String get serviceStaffHint;

  /// No description provided for @serviceStaffEmpty.
  ///
  /// In pt, this message translates to:
  /// **'Ninguém na equipe ainda.'**
  String get serviceStaffEmpty;

  /// NGW-08: título da parte que leva à foto do serviço na tela de fotos (NGW-15).
  ///
  /// In pt, this message translates to:
  /// **'Foto do serviço'**
  String get servicePhotoSection;

  /// No description provided for @servicePhotoHint.
  ///
  /// In pt, this message translates to:
  /// **'A foto aparece para a cliente no serviço. Você escolhe e troca na tela de fotos.'**
  String get servicePhotoHint;

  /// No description provided for @servicePhotoOpen.
  ///
  /// In pt, this message translates to:
  /// **'Ver a foto do serviço'**
  String get servicePhotoOpen;

  /// No description provided for @serviceStatusSection.
  ///
  /// In pt, this message translates to:
  /// **'Tirar do ar'**
  String get serviceStatusSection;

  /// No description provided for @servicePauseHint.
  ///
  /// In pt, this message translates to:
  /// **'Pausado, o serviço some para a cliente e volta no mesmo lugar quando você reativar.'**
  String get servicePauseHint;

  /// No description provided for @servicePausedHint.
  ///
  /// In pt, this message translates to:
  /// **'Pausado: a cliente não vê este serviço.'**
  String get servicePausedHint;

  /// No description provided for @servicePauseButton.
  ///
  /// In pt, this message translates to:
  /// **'Pausar serviço'**
  String get servicePauseButton;

  /// No description provided for @serviceReactivateButton.
  ///
  /// In pt, this message translates to:
  /// **'Reativar serviço'**
  String get serviceReactivateButton;

  /// No description provided for @serviceDeleteHint.
  ///
  /// In pt, this message translates to:
  /// **'Excluído não volta. Os horários já marcados continuam valendo.'**
  String get serviceDeleteHint;

  /// No description provided for @serviceDeleteButton.
  ///
  /// In pt, this message translates to:
  /// **'Excluir serviço'**
  String get serviceDeleteButton;

  /// No description provided for @serviceUnsaved.
  ///
  /// In pt, this message translates to:
  /// **'Mudanças não salvas'**
  String get serviceUnsaved;

  /// No description provided for @serviceDiscard.
  ///
  /// In pt, this message translates to:
  /// **'Descartar mudanças'**
  String get serviceDiscard;

  /// No description provided for @serviceSave.
  ///
  /// In pt, this message translates to:
  /// **'Salvar'**
  String get serviceSave;

  /// No description provided for @serviceSavedToast.
  ///
  /// In pt, this message translates to:
  /// **'Serviço salvo. A cliente vê em até 1 minuto.'**
  String get serviceSavedToast;

  /// No description provided for @serviceCreatedToast.
  ///
  /// In pt, this message translates to:
  /// **'Serviço {name} criado. A cliente vê em até 1 minuto.'**
  String serviceCreatedToast(String name);

  /// No description provided for @serviceOnlyOwner.
  ///
  /// In pt, this message translates to:
  /// **'Só a dona muda os serviços'**
  String get serviceOnlyOwner;

  /// No description provided for @serviceNotFoundTitle.
  ///
  /// In pt, this message translates to:
  /// **'Este serviço não existe mais'**
  String get serviceNotFoundTitle;

  /// No description provided for @serviceNotFoundMessage.
  ///
  /// In pt, this message translates to:
  /// **'Ele pode ter sido excluído, ou o endereço está errado.'**
  String get serviceNotFoundMessage;

  /// No description provided for @serviceBackToList.
  ///
  /// In pt, this message translates to:
  /// **'Ver os serviços'**
  String get serviceBackToList;

  /// No description provided for @serviceLoading.
  ///
  /// In pt, this message translates to:
  /// **'Carregando o serviço'**
  String get serviceLoading;

  /// No description provided for @markStaffServiceRemoved.
  ///
  /// In pt, this message translates to:
  /// **'Não faz mais este serviço'**
  String get markStaffServiceRemoved;

  /// No description provided for @teamTitle.
  ///
  /// In pt, this message translates to:
  /// **'Equipe'**
  String get teamTitle;

  /// No description provided for @teamLoading.
  ///
  /// In pt, this message translates to:
  /// **'Carregando a equipe'**
  String get teamLoading;

  /// No description provided for @teamOfflineMessage.
  ///
  /// In pt, this message translates to:
  /// **'A equipe aparece assim que a internet voltar.'**
  String get teamOfflineMessage;

  /// No description provided for @teamEmptyTitle.
  ///
  /// In pt, this message translates to:
  /// **'Ninguém na equipe ainda'**
  String get teamEmptyTitle;

  /// No description provided for @teamEmptyMessage.
  ///
  /// In pt, this message translates to:
  /// **'Adicione quem atende no salão. Se você também atende, comece por você.'**
  String get teamEmptyMessage;

  /// No description provided for @teamEmptyReadOnly.
  ///
  /// In pt, this message translates to:
  /// **'Quando a dona adicionar a equipe, ela aparece aqui.'**
  String get teamEmptyReadOnly;

  /// No description provided for @teamAdd.
  ///
  /// In pt, this message translates to:
  /// **'Adicionar profissional'**
  String get teamAdd;

  /// No description provided for @teamAddMe.
  ///
  /// In pt, this message translates to:
  /// **'Eu também atendo'**
  String get teamAddMe;

  /// No description provided for @teamAddMeTitle.
  ///
  /// In pt, this message translates to:
  /// **'Você também atende?'**
  String get teamAddMeTitle;

  /// No description provided for @teamAddMeMessage.
  ///
  /// In pt, this message translates to:
  /// **'Crie o seu cadastro de profissional numa ação só. Ele conta para o limite do plano.'**
  String get teamAddMeMessage;

  /// No description provided for @teamReorder.
  ///
  /// In pt, this message translates to:
  /// **'Mudar ordem'**
  String get teamReorder;

  /// No description provided for @teamReorderDone.
  ///
  /// In pt, this message translates to:
  /// **'Pronto'**
  String get teamReorderDone;

  /// No description provided for @staffPlanUsage.
  ///
  /// In pt, this message translates to:
  /// **'{active} de {max} ativas no plano {plan}'**
  String staffPlanUsage(int active, int max, String plan);

  /// No description provided for @teamLimitLead.
  ///
  /// In pt, this message translates to:
  /// **'Seu plano {plan} permite {max} profissionais ativas.'**
  String teamLimitLead(String plan, int max);

  /// No description provided for @teamLimitMessage.
  ///
  /// In pt, this message translates to:
  /// **'Para ativar mais uma, o plano {next} permite {nextMax}. Fale com a Horélia para mudar de plano.'**
  String teamLimitMessage(String next, int nextMax);

  /// No description provided for @teamLimitNoNext.
  ///
  /// In pt, this message translates to:
  /// **'Fale com a Horélia para mudar de plano.'**
  String get teamLimitNoNext;

  /// No description provided for @teamLimitDismiss.
  ///
  /// In pt, this message translates to:
  /// **'Entendi'**
  String get teamLimitDismiss;

  /// No description provided for @teamOverPlanLead.
  ///
  /// In pt, this message translates to:
  /// **'O plano do salão mudou.'**
  String get teamOverPlanLead;

  /// No description provided for @teamOverPlanMessage.
  ///
  /// In pt, this message translates to:
  /// **'Ninguém foi desativado. Para ativar outra profissional, desative uma antes ou fale com a Horélia para mudar o plano.'**
  String get teamOverPlanMessage;

  /// No description provided for @teamPlanTitle.
  ///
  /// In pt, this message translates to:
  /// **'Plano {plan}'**
  String teamPlanTitle(String plan);

  /// No description provided for @teamPlanCount.
  ///
  /// In pt, this message translates to:
  /// **'{active} de {max}'**
  String teamPlanCount(int active, int max);

  /// No description provided for @teamPlanActive.
  ///
  /// In pt, this message translates to:
  /// **'profissionais ativas'**
  String get teamPlanActive;

  /// No description provided for @teamHowTitle.
  ///
  /// In pt, this message translates to:
  /// **'Como funciona'**
  String get teamHowTitle;

  /// No description provided for @teamHowOrder.
  ///
  /// In pt, this message translates to:
  /// **'A cliente vê a equipe nesta ordem.'**
  String get teamHowOrder;

  /// No description provided for @teamHowDeactivate.
  ///
  /// In pt, this message translates to:
  /// **'Desativar tira a profissional do perfil e guarda o cadastro.'**
  String get teamHowDeactivate;

  /// No description provided for @teamHowBooked.
  ///
  /// In pt, this message translates to:
  /// **'Horário já marcado com ela continua valendo até você decidir.'**
  String get teamHowBooked;

  /// No description provided for @teamStatusActive.
  ///
  /// In pt, this message translates to:
  /// **'Ativa'**
  String get teamStatusActive;

  /// No description provided for @teamStatusInactive.
  ///
  /// In pt, this message translates to:
  /// **'Desativada'**
  String get teamStatusInactive;

  /// No description provided for @teamNoAccess.
  ///
  /// In pt, this message translates to:
  /// **'Sem acesso'**
  String get teamNoAccess;

  /// No description provided for @teamNoAccessHint.
  ///
  /// In pt, this message translates to:
  /// **'Ela não entra mais no Horélia Negócios. O cadastro continua na equipe.'**
  String get teamNoAccessHint;

  /// No description provided for @teamServicesCount.
  ///
  /// In pt, this message translates to:
  /// **'{count, plural, =0{Nenhum serviço} one{1 serviço} other{{count} serviços}}'**
  String teamServicesCount(int count);

  /// No description provided for @teamMeBadge.
  ///
  /// In pt, this message translates to:
  /// **'Você'**
  String get teamMeBadge;

  /// No description provided for @teamInactiveTitle.
  ///
  /// In pt, this message translates to:
  /// **'Desativadas'**
  String get teamInactiveTitle;

  /// No description provided for @teamInactiveHint.
  ///
  /// In pt, this message translates to:
  /// **'não aparecem para as clientes'**
  String get teamInactiveHint;

  /// No description provided for @teamReactivate.
  ///
  /// In pt, this message translates to:
  /// **'Reativar'**
  String get teamReactivate;

  /// No description provided for @teamDeactivate.
  ///
  /// In pt, this message translates to:
  /// **'Desativar'**
  String get teamDeactivate;

  /// No description provided for @teamEdit.
  ///
  /// In pt, this message translates to:
  /// **'Editar'**
  String get teamEdit;

  /// No description provided for @teamMoveUp.
  ///
  /// In pt, this message translates to:
  /// **'Mover para cima'**
  String get teamMoveUp;

  /// No description provided for @teamMoveDown.
  ///
  /// In pt, this message translates to:
  /// **'Mover para baixo'**
  String get teamMoveDown;

  /// No description provided for @teamActions.
  ///
  /// In pt, this message translates to:
  /// **'Ações de {name}'**
  String teamActions(String name);

  /// No description provided for @teamMoveUpOf.
  ///
  /// In pt, this message translates to:
  /// **'Mover {name} para cima'**
  String teamMoveUpOf(String name);

  /// No description provided for @teamMoveDownOf.
  ///
  /// In pt, this message translates to:
  /// **'Mover {name} para baixo'**
  String teamMoveDownOf(String name);

  /// No description provided for @teamMoved.
  ///
  /// In pt, this message translates to:
  /// **'{name} agora é a {position}ª da equipe'**
  String teamMoved(String name, int position);

  /// No description provided for @teamReadOnlyHint.
  ///
  /// In pt, this message translates to:
  /// **'Só a dona muda a equipe.'**
  String get teamReadOnlyHint;

  /// No description provided for @teamDataErased.
  ///
  /// In pt, this message translates to:
  /// **'Dados apagados em {date}'**
  String teamDataErased(String date);

  /// No description provided for @teamReactivatedToast.
  ///
  /// In pt, this message translates to:
  /// **'{name} voltou para a equipe.'**
  String teamReactivatedToast(String name);

  /// No description provided for @teamDeactivateTitle.
  ///
  /// In pt, this message translates to:
  /// **'Desativar {name}?'**
  String teamDeactivateTitle(String name);

  /// No description provided for @staffDeactivatePreview.
  ///
  /// In pt, this message translates to:
  /// **'Os horários marcados continuam valendo e ficam marcados na agenda para você decidir. As folgas e os bloqueios futuros deixam de valer e não voltam se ela for reativada.'**
  String get staffDeactivatePreview;

  /// No description provided for @teamDeactivatedTitle.
  ///
  /// In pt, this message translates to:
  /// **'O cadastro de {name} está desativado'**
  String teamDeactivatedTitle(String name);

  /// No description provided for @teamDeactivatedToast.
  ///
  /// In pt, this message translates to:
  /// **'O cadastro de {name} foi desativado e não aparece mais para as clientes.'**
  String teamDeactivatedToast(String name);

  /// No description provided for @teamRefusalLimit.
  ///
  /// In pt, this message translates to:
  /// **'O plano do salão não tem vaga para mais uma profissional ativa.'**
  String get teamRefusalLimit;

  /// No description provided for @teamRefusalDisplayName.
  ///
  /// In pt, this message translates to:
  /// **'O nome precisa ter de 2 a 40 letras.'**
  String get teamRefusalDisplayName;

  /// No description provided for @teamRefusalAlreadyLinked.
  ///
  /// In pt, this message translates to:
  /// **'Você já tem um cadastro de profissional neste salão.'**
  String get teamRefusalAlreadyLinked;

  /// No description provided for @teamRefusalStillActive.
  ///
  /// In pt, this message translates to:
  /// **'Desative a profissional antes de apagar os dados dela.'**
  String get teamRefusalStillActive;

  /// No description provided for @staffInactiveRefusal.
  ///
  /// In pt, this message translates to:
  /// **'Esta profissional está desativada'**
  String get staffInactiveRefusal;

  /// No description provided for @staffBack.
  ///
  /// In pt, this message translates to:
  /// **'Equipe'**
  String get staffBack;

  /// No description provided for @staffBackSemantic.
  ///
  /// In pt, this message translates to:
  /// **'Voltar para a equipe'**
  String get staffBackSemantic;

  /// No description provided for @staffNewTitle.
  ///
  /// In pt, this message translates to:
  /// **'Nova profissional'**
  String get staffNewTitle;

  /// No description provided for @staffMyProfile.
  ///
  /// In pt, this message translates to:
  /// **'Meu perfil'**
  String get staffMyProfile;

  /// No description provided for @staffLoading.
  ///
  /// In pt, this message translates to:
  /// **'Carregando o cadastro'**
  String get staffLoading;

  /// No description provided for @staffNotFoundTitle.
  ///
  /// In pt, this message translates to:
  /// **'Não encontramos esta profissional'**
  String get staffNotFoundTitle;

  /// No description provided for @staffNotFoundMessage.
  ///
  /// In pt, this message translates to:
  /// **'Ela pode ser de outro salão ou o endereço está incompleto.'**
  String get staffNotFoundMessage;

  /// No description provided for @staffBackToTeam.
  ///
  /// In pt, this message translates to:
  /// **'Ver a equipe'**
  String get staffBackToTeam;

  /// No description provided for @staffOfflineMessage.
  ///
  /// In pt, this message translates to:
  /// **'O cadastro aparece assim que a internet voltar.'**
  String get staffOfflineMessage;

  /// No description provided for @staffOnlyOwner.
  ///
  /// In pt, this message translates to:
  /// **'Só a dona muda a equipe'**
  String get staffOnlyOwner;

  /// No description provided for @staffTabsSemantic.
  ///
  /// In pt, this message translates to:
  /// **'Partes do cadastro'**
  String get staffTabsSemantic;

  /// No description provided for @staffTabProfile.
  ///
  /// In pt, this message translates to:
  /// **'Perfil'**
  String get staffTabProfile;

  /// No description provided for @staffTabServices.
  ///
  /// In pt, this message translates to:
  /// **'Serviços'**
  String get staffTabServices;

  /// No description provided for @staffTabSchedule.
  ///
  /// In pt, this message translates to:
  /// **'Jornada'**
  String get staffTabSchedule;

  /// No description provided for @staffTabPortfolio.
  ///
  /// In pt, this message translates to:
  /// **'Portfólio'**
  String get staffTabPortfolio;

  /// No description provided for @staffSeeTimeOff.
  ///
  /// In pt, this message translates to:
  /// **'Ver folgas'**
  String get staffSeeTimeOff;

  /// No description provided for @staffMyTimeOff.
  ///
  /// In pt, this message translates to:
  /// **'Minhas folgas'**
  String get staffMyTimeOff;

  /// No description provided for @staffErase.
  ///
  /// In pt, this message translates to:
  /// **'Apagar dados pessoais'**
  String get staffErase;

  /// No description provided for @staffInactiveLead.
  ///
  /// In pt, this message translates to:
  /// **'O cadastro de {name} está desativado.'**
  String staffInactiveLead(String name);

  /// No description provided for @staffInactiveMessage.
  ///
  /// In pt, this message translates to:
  /// **'Não aparece para as clientes e fica guardado. Folgas e bloqueios que ela tinha não voltam ao reativar.'**
  String get staffInactiveMessage;

  /// No description provided for @staffDataErasedMessage.
  ///
  /// In pt, this message translates to:
  /// **'Sem foto, especialidades, apresentação e portfólio. Pode ser reativada, e volta assim.'**
  String get staffDataErasedMessage;

  /// No description provided for @staffProfileSection.
  ///
  /// In pt, this message translates to:
  /// **'Perfil público'**
  String get staffProfileSection;

  /// No description provided for @staffPhoto.
  ///
  /// In pt, this message translates to:
  /// **'Foto'**
  String get staffPhoto;

  /// No description provided for @staffPhotoHint.
  ///
  /// In pt, this message translates to:
  /// **'Rosto bem visível, luz natural. A foto se troca em Identidade e fotos.'**
  String get staffPhotoHint;

  /// NGW-10: abre a foto e o portfólio dela na tela de fotos (NGW-15).
  ///
  /// In pt, this message translates to:
  /// **'Trocar foto'**
  String get staffPhotoChange;

  /// No description provided for @staffDisplayName.
  ///
  /// In pt, this message translates to:
  /// **'Nome de exibição'**
  String get staffDisplayName;

  /// No description provided for @staffRoleShort.
  ///
  /// In pt, this message translates to:
  /// **'Especialidade curta'**
  String get staffRoleShort;

  /// No description provided for @staffRoleLong.
  ///
  /// In pt, this message translates to:
  /// **'Especialidades'**
  String get staffRoleLong;

  /// No description provided for @staffRoleLongHint.
  ///
  /// In pt, this message translates to:
  /// **'Aparece no perfil dela.'**
  String get staffRoleLongHint;

  /// No description provided for @staffBio.
  ///
  /// In pt, this message translates to:
  /// **'Apresentação'**
  String get staffBio;

  /// No description provided for @staffBioHint.
  ///
  /// In pt, this message translates to:
  /// **'Escreva como ela se apresentaria.'**
  String get staffBioHint;

  /// No description provided for @staffCounter.
  ///
  /// In pt, this message translates to:
  /// **'{count}/{max}'**
  String staffCounter(int count, int max);

  /// No description provided for @staffHowClientSees.
  ///
  /// In pt, this message translates to:
  /// **'Como a cliente vê'**
  String get staffHowClientSees;

  /// No description provided for @staffHiddenWhileInactive.
  ///
  /// In pt, this message translates to:
  /// **'Ela não aparece para as clientes enquanto estiver desativada.'**
  String get staffHiddenWhileInactive;

  /// No description provided for @staffPortfolioTitle.
  ///
  /// In pt, this message translates to:
  /// **'Portfólio'**
  String get staffPortfolioTitle;

  /// No description provided for @staffPortfolioCount.
  ///
  /// In pt, this message translates to:
  /// **'{count, plural, =0{Nenhuma foto ainda. Cada foto fica ligada a um serviço que ela faz.} one{1 foto, ligada a um serviço que ela faz.} other{{count} fotos, cada uma ligada a um serviço que ela faz.}}'**
  String staffPortfolioCount(int count);

  /// No description provided for @staffPortfolioOpen.
  ///
  /// In pt, this message translates to:
  /// **'Abrir o portfólio'**
  String get staffPortfolioOpen;

  /// No description provided for @staffServicesSection.
  ///
  /// In pt, this message translates to:
  /// **'Serviços que ela faz'**
  String get staffServicesSection;

  /// No description provided for @staffServicesHint.
  ///
  /// In pt, this message translates to:
  /// **'Preço e duração são os mesmos para qualquer profissional.'**
  String get staffServicesHint;

  /// No description provided for @staffServicesEmpty.
  ///
  /// In pt, this message translates to:
  /// **'O salão ainda não tem serviços.'**
  String get staffServicesEmpty;

  /// No description provided for @staffServicesUnavailable.
  ///
  /// In pt, this message translates to:
  /// **'Não deu para ler os serviços agora. Tente de novo em instantes.'**
  String get staffServicesUnavailable;

  /// No description provided for @staffBeforeSaveTitle.
  ///
  /// In pt, this message translates to:
  /// **'Antes de salvar'**
  String get staffBeforeSaveTitle;

  /// No description provided for @staffBeforeSaveBody.
  ///
  /// In pt, this message translates to:
  /// **'Desmarcar um serviço não muda nenhum horário já marcado. Ao salvar, a folha \"O que muda\" mostra a lista para você confirmar.'**
  String get staffBeforeSaveBody;

  /// No description provided for @staffScheduleSection.
  ///
  /// In pt, this message translates to:
  /// **'Jornada da semana'**
  String get staffScheduleSection;

  /// No description provided for @staffScheduleTimeZone.
  ///
  /// In pt, this message translates to:
  /// **'Horários no {zoneName}'**
  String staffScheduleTimeZone(String zoneName);

  /// No description provided for @staffZoneBrasilia.
  ///
  /// In pt, this message translates to:
  /// **'horário de Brasília'**
  String get staffZoneBrasilia;

  /// No description provided for @staffSameAsSalon.
  ///
  /// In pt, this message translates to:
  /// **'Igual ao horário do salão'**
  String get staffSameAsSalon;

  /// No description provided for @staffDayOffOf.
  ///
  /// In pt, this message translates to:
  /// **'{weekday}: não atende'**
  String staffDayOffOf(String weekday);

  /// No description provided for @staffRange.
  ///
  /// In pt, this message translates to:
  /// **'{start} às {end}'**
  String staffRange(String start, String end);

  /// No description provided for @staffRangeTo.
  ///
  /// In pt, this message translates to:
  /// **'às'**
  String get staffRangeTo;

  /// No description provided for @staffStartOf.
  ///
  /// In pt, this message translates to:
  /// **'Início em {weekday}: {time}'**
  String staffStartOf(String weekday, String time);

  /// No description provided for @staffEndOf.
  ///
  /// In pt, this message translates to:
  /// **'Fim em {weekday}: {time}'**
  String staffEndOf(String weekday, String time);

  /// No description provided for @staffAddRange.
  ///
  /// In pt, this message translates to:
  /// **'Mais uma faixa em {weekday}'**
  String staffAddRange(String weekday);

  /// No description provided for @staffRemoveRange.
  ///
  /// In pt, this message translates to:
  /// **'Tirar a faixa {range} de {weekday}'**
  String staffRemoveRange(String weekday, String range);

  /// No description provided for @staffScheduleUnavailable.
  ///
  /// In pt, this message translates to:
  /// **'Não deu para ler a jornada agora.'**
  String get staffScheduleUnavailable;

  /// No description provided for @staffScheduleInverted.
  ///
  /// In pt, this message translates to:
  /// **'O fim de cada faixa precisa ser depois do início.'**
  String get staffScheduleInverted;

  /// No description provided for @staffScheduleOverlap.
  ///
  /// In pt, this message translates to:
  /// **'As faixas de um dia não podem se sobrepor.'**
  String get staffScheduleOverlap;

  /// No description provided for @staffScheduleOutside.
  ///
  /// In pt, this message translates to:
  /// **'A jornada precisa caber no horário do salão.'**
  String get staffScheduleOutside;

  /// No description provided for @staffScheduleNone.
  ///
  /// In pt, this message translates to:
  /// **'Sem jornada'**
  String get staffScheduleNone;

  /// No description provided for @staffSalonHoursTitle.
  ///
  /// In pt, this message translates to:
  /// **'Horário do salão'**
  String get staffSalonHoursTitle;

  /// No description provided for @staffSalonHoursHint.
  ///
  /// In pt, this message translates to:
  /// **'A jornada precisa caber nele.'**
  String get staffSalonHoursHint;

  /// No description provided for @staffSalonClosed.
  ///
  /// In pt, this message translates to:
  /// **'Fechado'**
  String get staffSalonClosed;

  /// No description provided for @staffChangeSalonHours.
  ///
  /// In pt, this message translates to:
  /// **'Mudar o horário do salão'**
  String get staffChangeSalonHours;

  /// No description provided for @staffSetByOwner.
  ///
  /// In pt, this message translates to:
  /// **'Definidos pela dona'**
  String get staffSetByOwner;

  /// No description provided for @staffSetByOwnerLock.
  ///
  /// In pt, this message translates to:
  /// **'Só a dona muda'**
  String get staffSetByOwnerLock;

  /// No description provided for @staffMyServices.
  ///
  /// In pt, this message translates to:
  /// **'Serviços que faço'**
  String get staffMyServices;

  /// No description provided for @staffMySchedule.
  ///
  /// In pt, this message translates to:
  /// **'Minha jornada'**
  String get staffMySchedule;

  /// No description provided for @staffServicesNoneSelected.
  ///
  /// In pt, this message translates to:
  /// **'Nenhum serviço marcado'**
  String get staffServicesNoneSelected;

  /// No description provided for @staffUnsaved.
  ///
  /// In pt, this message translates to:
  /// **'Mudanças não salvas'**
  String get staffUnsaved;

  /// No description provided for @staffDiscard.
  ///
  /// In pt, this message translates to:
  /// **'Descartar mudanças'**
  String get staffDiscard;

  /// No description provided for @staffSave.
  ///
  /// In pt, this message translates to:
  /// **'Salvar'**
  String get staffSave;

  /// No description provided for @staffSavedToast.
  ///
  /// In pt, this message translates to:
  /// **'Cadastro salvo. A cliente vê em até 1 minuto.'**
  String get staffSavedToast;

  /// No description provided for @staffCreatedToast.
  ///
  /// In pt, this message translates to:
  /// **'{name} entrou na equipe.'**
  String staffCreatedToast(String name);

  /// No description provided for @staffSavePreviewTitle.
  ///
  /// In pt, this message translates to:
  /// **'Salvar as mudanças de {name}?'**
  String staffSavePreviewTitle(String name);

  /// No description provided for @staffSavePreviewIntro.
  ///
  /// In pt, this message translates to:
  /// **'Os horários já marcados continuam valendo e ficam marcados na agenda para você decidir.'**
  String get staffSavePreviewIntro;

  /// No description provided for @staffSavedDoneTitle.
  ///
  /// In pt, this message translates to:
  /// **'As mudanças de {name} estão salvas'**
  String staffSavedDoneTitle(String name);

  /// No description provided for @staffEraseTitle.
  ///
  /// In pt, this message translates to:
  /// **'Apagar os dados pessoais de {name}?'**
  String staffEraseTitle(String name);

  /// No description provided for @staffErasePhoto.
  ///
  /// In pt, this message translates to:
  /// **'A foto'**
  String get staffErasePhoto;

  /// No description provided for @staffEraseTexts.
  ///
  /// In pt, this message translates to:
  /// **'As especialidades e a apresentação'**
  String get staffEraseTexts;

  /// No description provided for @staffErasePortfolio.
  ///
  /// In pt, this message translates to:
  /// **'{count, plural, =0{O portfólio} one{A foto do portfólio} other{As {count} fotos do portfólio}}'**
  String staffErasePortfolio(int count);

  /// No description provided for @staffEraseWarnLead.
  ///
  /// In pt, this message translates to:
  /// **'Isso não dá para desfazer.'**
  String get staffEraseWarnLead;

  /// No description provided for @staffEraseWarnMessage.
  ///
  /// In pt, this message translates to:
  /// **'Os arquivos saem do armazenamento em até 24 horas. O nome continua só nos horários passados e no histórico do salão.'**
  String get staffEraseWarnMessage;

  /// No description provided for @staffEraseButton.
  ///
  /// In pt, this message translates to:
  /// **'Apagar dados'**
  String get staffEraseButton;

  /// No description provided for @staffEraseBack.
  ///
  /// In pt, this message translates to:
  /// **'Voltar'**
  String get staffEraseBack;

  /// No description provided for @staffErasedToast.
  ///
  /// In pt, this message translates to:
  /// **'Os dados pessoais de {name} foram apagados.'**
  String staffErasedToast(String name);

  /// No description provided for @staffLimitTitle.
  ///
  /// In pt, this message translates to:
  /// **'Seu plano está no limite'**
  String get staffLimitTitle;

  /// NGW-11 e NGW-12: o fuso do salão escrito na tela (R15).
  ///
  /// In pt, this message translates to:
  /// **'{zone, select, brasilia{horário de Brasília} amazonas{horário do Amazonas} acre{horário do Acre} noronha{horário de Fernando de Noronha} other{fuso {name}}}'**
  String scheduleZoneName(String zone, String name);

  /// No description provided for @hoursTimeZone.
  ///
  /// In pt, this message translates to:
  /// **'Horários no {zoneName}'**
  String hoursTimeZone(String zoneName);

  /// No description provided for @hoursTitle.
  ///
  /// In pt, this message translates to:
  /// **'Horários do salão'**
  String get hoursTitle;

  /// No description provided for @hoursLoading.
  ///
  /// In pt, this message translates to:
  /// **'Carregando os horários'**
  String get hoursLoading;

  /// No description provided for @hoursOfflineMessage.
  ///
  /// In pt, this message translates to:
  /// **'Os horários aparecem assim que a internet voltar.'**
  String get hoursOfflineMessage;

  /// No description provided for @hoursWeek.
  ///
  /// In pt, this message translates to:
  /// **'Semana'**
  String get hoursWeek;

  /// No description provided for @hoursClientSees.
  ///
  /// In pt, this message translates to:
  /// **'A cliente vê na aba Sobre'**
  String get hoursClientSees;

  /// No description provided for @hoursClosed.
  ///
  /// In pt, this message translates to:
  /// **'Fechado'**
  String get hoursClosed;

  /// No description provided for @hoursOpen.
  ///
  /// In pt, this message translates to:
  /// **'Aberto'**
  String get hoursOpen;

  /// No description provided for @hoursRangeTo.
  ///
  /// In pt, this message translates to:
  /// **'às'**
  String get hoursRangeTo;

  /// No description provided for @hoursRangeStart.
  ///
  /// In pt, this message translates to:
  /// **'{weekday}, faixa {number}: abre às'**
  String hoursRangeStart(String weekday, int number);

  /// No description provided for @hoursRangeEnd.
  ///
  /// In pt, this message translates to:
  /// **'{weekday}, faixa {number}: fecha às'**
  String hoursRangeEnd(String weekday, int number);

  /// No description provided for @hoursAddRange.
  ///
  /// In pt, this message translates to:
  /// **'Somar uma faixa na {weekday}'**
  String hoursAddRange(String weekday);

  /// No description provided for @hoursRemoveRange.
  ///
  /// In pt, this message translates to:
  /// **'Tirar a faixa {number} da {weekday}'**
  String hoursRemoveRange(String weekday, int number);

  /// No description provided for @hoursDayClosedSemantic.
  ///
  /// In pt, this message translates to:
  /// **'{weekday}: fechado'**
  String hoursDayClosedSemantic(String weekday);

  /// No description provided for @hoursIssueInvalidTime.
  ///
  /// In pt, this message translates to:
  /// **'Escreva a hora como 09:00.'**
  String get hoursIssueInvalidTime;

  /// No description provided for @hoursIssueInverted.
  ///
  /// In pt, this message translates to:
  /// **'A faixa termina antes de começar.'**
  String get hoursIssueInverted;

  /// No description provided for @hoursIssuePastMidnight.
  ///
  /// In pt, this message translates to:
  /// **'A faixa passa da meia-noite. Termine até as 23:59.'**
  String get hoursIssuePastMidnight;

  /// No description provided for @hoursIssueOverlaps.
  ///
  /// In pt, this message translates to:
  /// **'As faixas da {weekday} se sobrepõem: uma começa às {time}, antes da anterior terminar.'**
  String hoursIssueOverlaps(String weekday, String time);

  /// No description provided for @hoursIssuesCount.
  ///
  /// In pt, this message translates to:
  /// **'{count, plural, one{Confira a faixa marcada.} other{Confira as {count} faixas marcadas.}}'**
  String hoursIssuesCount(int count);

  /// No description provided for @hoursUnsaved.
  ///
  /// In pt, this message translates to:
  /// **'Mudanças não salvas'**
  String get hoursUnsaved;

  /// No description provided for @hoursDiscard.
  ///
  /// In pt, this message translates to:
  /// **'Descartar mudanças'**
  String get hoursDiscard;

  /// No description provided for @hoursSave.
  ///
  /// In pt, this message translates to:
  /// **'Salvar'**
  String get hoursSave;

  /// No description provided for @hoursSaveTitle.
  ///
  /// In pt, this message translates to:
  /// **'Salvar o horário do salão?'**
  String get hoursSaveTitle;

  /// No description provided for @hoursSaveIntro.
  ///
  /// In pt, this message translates to:
  /// **'Tudo no {zoneName}.'**
  String hoursSaveIntro(String zoneName);

  /// No description provided for @hoursSaveConfirm.
  ///
  /// In pt, this message translates to:
  /// **'Salvar horário e jornadas'**
  String get hoursSaveConfirm;

  /// No description provided for @hoursSavedTitle.
  ///
  /// In pt, this message translates to:
  /// **'Horário salvo'**
  String get hoursSavedTitle;

  /// No description provided for @hoursSavedToast.
  ///
  /// In pt, this message translates to:
  /// **'Horário salvo. A cliente vê em até 1 minuto.'**
  String get hoursSavedToast;

  /// No description provided for @hoursTrimmedToast.
  ///
  /// In pt, this message translates to:
  /// **'Horário salvo. A jornada de {names} foi ajustada.'**
  String hoursTrimmedToast(String names);

  /// No description provided for @hoursOnlyOwner.
  ///
  /// In pt, this message translates to:
  /// **'Só a dona muda os horários.'**
  String get hoursOnlyOwner;

  /// No description provided for @hoursClosures.
  ///
  /// In pt, this message translates to:
  /// **'Fechamentos'**
  String get hoursClosures;

  /// No description provided for @hoursClosuresHint.
  ///
  /// In pt, this message translates to:
  /// **'Recessos e feriados da cidade.'**
  String get hoursClosuresHint;

  /// No description provided for @hoursClosuresEmpty.
  ///
  /// In pt, this message translates to:
  /// **'Nenhum fechamento marcado.'**
  String get hoursClosuresEmpty;

  /// No description provided for @hoursClosureAdd.
  ///
  /// In pt, this message translates to:
  /// **'Lançar fechamento'**
  String get hoursClosureAdd;

  /// No description provided for @hoursClosureDefaultName.
  ///
  /// In pt, this message translates to:
  /// **'Fechamento'**
  String get hoursClosureDefaultName;

  /// No description provided for @hoursClosureRange.
  ///
  /// In pt, this message translates to:
  /// **'{start} a {end}'**
  String hoursClosureRange(String start, String end);

  /// No description provided for @hoursClosureRemove.
  ///
  /// In pt, this message translates to:
  /// **'Tirar o fechamento {name}'**
  String hoursClosureRemove(String name);

  /// No description provided for @hoursClosureRemovedToast.
  ///
  /// In pt, this message translates to:
  /// **'Fechamento tirado. Os horários livres voltam a aparecer.'**
  String get hoursClosureRemovedToast;

  /// No description provided for @hoursClosureAddedToast.
  ///
  /// In pt, this message translates to:
  /// **'Fechamento lançado. O salão aparece fechado nesses dias.'**
  String get hoursClosureAddedToast;

  /// No description provided for @hoursClosureName.
  ///
  /// In pt, this message translates to:
  /// **'Nome'**
  String get hoursClosureName;

  /// No description provided for @hoursClosureNameHint.
  ///
  /// In pt, this message translates to:
  /// **'Recesso de fim de ano'**
  String get hoursClosureNameHint;

  /// No description provided for @hoursClosureFrom.
  ///
  /// In pt, this message translates to:
  /// **'De'**
  String get hoursClosureFrom;

  /// No description provided for @hoursClosureTo.
  ///
  /// In pt, this message translates to:
  /// **'Até'**
  String get hoursClosureTo;

  /// No description provided for @hoursDateHint.
  ///
  /// In pt, this message translates to:
  /// **'DD/MM/AAAA'**
  String get hoursDateHint;

  /// No description provided for @hoursClosureFormNote.
  ///
  /// In pt, this message translates to:
  /// **'O salão aparece fechado nesses dias, e os horários livres somem.'**
  String get hoursClosureFormNote;

  /// No description provided for @hoursDateMissing.
  ///
  /// In pt, this message translates to:
  /// **'Escreva o dia como 24/12/2026.'**
  String get hoursDateMissing;

  /// No description provided for @hoursClosureEndBefore.
  ///
  /// In pt, this message translates to:
  /// **'O último dia vem depois do primeiro.'**
  String get hoursClosureEndBefore;

  /// No description provided for @hoursClosureTooLong.
  ///
  /// In pt, this message translates to:
  /// **'Um fechamento vai até 1 ano.'**
  String get hoursClosureTooLong;

  /// No description provided for @hoursClosureNoteTooLong.
  ///
  /// In pt, this message translates to:
  /// **'Use até 120 letras.'**
  String get hoursClosureNoteTooLong;

  /// No description provided for @hoursClosurePreviewTitle.
  ///
  /// In pt, this message translates to:
  /// **'Fechar de {start} a {end}?'**
  String hoursClosurePreviewTitle(String start, String end);

  /// No description provided for @hoursClosureRefusedTitle.
  ///
  /// In pt, this message translates to:
  /// **'Não dá para fechar nesses dias'**
  String get hoursClosureRefusedTitle;

  /// No description provided for @hoursClosureDoneTitle.
  ///
  /// In pt, this message translates to:
  /// **'Fechamento lançado'**
  String get hoursClosureDoneTitle;

  /// No description provided for @hoursHolidays.
  ///
  /// In pt, this message translates to:
  /// **'Feriados nacionais'**
  String get hoursHolidays;

  /// No description provided for @hoursHolidaysHint.
  ///
  /// In pt, this message translates to:
  /// **'Fechado por padrão. Ligue para abrir neste dia.'**
  String get hoursHolidaysHint;

  /// No description provided for @hoursHolidaysEmpty.
  ///
  /// In pt, this message translates to:
  /// **'Nenhum feriado nacional à frente.'**
  String get hoursHolidaysEmpty;

  /// No description provided for @hoursHolidayLine.
  ///
  /// In pt, this message translates to:
  /// **'{date} · {name} · {state}'**
  String hoursHolidayLine(String date, String name, String state);

  /// No description provided for @hoursHolidayOpenedToast.
  ///
  /// In pt, this message translates to:
  /// **'Aberto em {name}. Os horários livres seguem as jornadas.'**
  String hoursHolidayOpenedToast(String name);

  /// No description provided for @hoursHolidayClosedToast.
  ///
  /// In pt, this message translates to:
  /// **'Fechado em {name}.'**
  String hoursHolidayClosedToast(String name);

  /// No description provided for @hoursHolidayCloseTitle.
  ///
  /// In pt, this message translates to:
  /// **'Fechar em {date}?'**
  String hoursHolidayCloseTitle(String date);

  /// No description provided for @hoursHolidayRefusedTitle.
  ///
  /// In pt, this message translates to:
  /// **'Não dá para fechar em {date}'**
  String hoursHolidayRefusedTitle(String date);

  /// No description provided for @hoursHolidayCloseConfirm.
  ///
  /// In pt, this message translates to:
  /// **'Fechar neste dia'**
  String get hoursHolidayCloseConfirm;

  /// No description provided for @hoursHolidayDoneTitle.
  ///
  /// In pt, this message translates to:
  /// **'Fechado em {name}'**
  String hoursHolidayDoneTitle(String name);

  /// NGW-10: a jornada sai do horário do salão (work_schedule_outside_business_hours, spec 004, FR-024). weekday: "Sábado"; time: "18:00".
  ///
  /// In pt, this message translates to:
  /// **'A jornada precisa caber no horário do salão. {weekday}: o salão fecha às {time}.'**
  String scheduleMustFit(String weekday, String time);

  /// NGW-10: a jornada cai num dia em que o salão não abre (work_schedule_outside_business_hours). weekday: "Domingo".
  ///
  /// In pt, this message translates to:
  /// **'A jornada precisa caber no horário do salão. {weekday}: o salão fica fechado.'**
  String scheduleMustFitClosed(String weekday);

  /// No description provided for @scheduleRefusalInvalidWeekday.
  ///
  /// In pt, this message translates to:
  /// **'Confira os dias da semana.'**
  String get scheduleRefusalInvalidWeekday;

  /// No description provided for @scheduleRefusalInvalidTimeRange.
  ///
  /// In pt, this message translates to:
  /// **'Confira as faixas: cada uma termina depois de começar, até as 23:59.'**
  String get scheduleRefusalInvalidTimeRange;

  /// No description provided for @scheduleRefusalHoursOverlap.
  ///
  /// In pt, this message translates to:
  /// **'Duas faixas do mesmo dia se sobrepõem.'**
  String get scheduleRefusalHoursOverlap;

  /// No description provided for @scheduleRefusalOutsideHours.
  ///
  /// In pt, this message translates to:
  /// **'A jornada precisa caber no horário do salão.'**
  String get scheduleRefusalOutsideHours;

  /// No description provided for @scheduleRefusalInvalidClosureRange.
  ///
  /// In pt, this message translates to:
  /// **'Confira os dias do fechamento: até 1 ano, e o último depois do primeiro.'**
  String get scheduleRefusalInvalidClosureRange;

  /// No description provided for @scheduleRefusalInvalidTimeOffRange.
  ///
  /// In pt, this message translates to:
  /// **'Confira o começo e o fim: o fim vem depois, e a ausência vai até 366 dias.'**
  String get scheduleRefusalInvalidTimeOffRange;

  /// No description provided for @scheduleRefusalTimeOffOverlaps.
  ///
  /// In pt, this message translates to:
  /// **'Ela já tem uma folga ou ausência nesse período.'**
  String get scheduleRefusalTimeOffOverlaps;

  /// No description provided for @scheduleRefusalStaffInactive.
  ///
  /// In pt, this message translates to:
  /// **'Esta profissional está desativada.'**
  String get scheduleRefusalStaffInactive;

  /// No description provided for @timeOffTitle.
  ///
  /// In pt, this message translates to:
  /// **'Folgas e ausências'**
  String get timeOffTitle;

  /// No description provided for @timeOffLoading.
  ///
  /// In pt, this message translates to:
  /// **'Carregando as folgas'**
  String get timeOffLoading;

  /// No description provided for @timeOffOfflineMessage.
  ///
  /// In pt, this message translates to:
  /// **'As folgas aparecem assim que a internet voltar.'**
  String get timeOffOfflineMessage;

  /// No description provided for @timeOffAll.
  ///
  /// In pt, this message translates to:
  /// **'Todas'**
  String get timeOffAll;

  /// No description provided for @timeOffUnderWay.
  ///
  /// In pt, this message translates to:
  /// **'Em curso'**
  String get timeOffUnderWay;

  /// No description provided for @timeOffAhead.
  ///
  /// In pt, this message translates to:
  /// **'Próximas'**
  String get timeOffAhead;

  /// No description provided for @timeOffKindName.
  ///
  /// In pt, this message translates to:
  /// **'{kind, select, dayOff{Folga} vacation{Férias} block{Bloqueio do dia} other{Outra ausência}}'**
  String timeOffKindName(String kind);

  /// No description provided for @timeOffKindWithArticle.
  ///
  /// In pt, this message translates to:
  /// **'{kind, select, dayOff{a folga} vacation{as férias} block{o bloqueio} other{a ausência}}'**
  String timeOffKindWithArticle(String kind);

  /// No description provided for @timeOffDays.
  ///
  /// In pt, this message translates to:
  /// **'{start} a {end} · dia inteiro'**
  String timeOffDays(String start, String end);

  /// No description provided for @timeOffOneDay.
  ///
  /// In pt, this message translates to:
  /// **'{day} · dia inteiro'**
  String timeOffOneDay(String day);

  /// No description provided for @timeOffHours.
  ///
  /// In pt, this message translates to:
  /// **'{day} · {start} às {end}'**
  String timeOffHours(String day, String start, String end);

  /// No description provided for @timeOffReasonLine.
  ///
  /// In pt, this message translates to:
  /// **'Motivo interno: {reason}'**
  String timeOffReasonLine(String reason);

  /// No description provided for @timeOffCancel.
  ///
  /// In pt, this message translates to:
  /// **'Cancelar'**
  String get timeOffCancel;

  /// No description provided for @timeOffEnd.
  ///
  /// In pt, this message translates to:
  /// **'Encerrar'**
  String get timeOffEnd;

  /// No description provided for @timeOffCancelSemantic.
  ///
  /// In pt, this message translates to:
  /// **'Cancelar {what} de {name}'**
  String timeOffCancelSemantic(String what, String name);

  /// No description provided for @timeOffEndSemantic.
  ///
  /// In pt, this message translates to:
  /// **'Encerrar {what} de {name}'**
  String timeOffEndSemantic(String what, String name);

  /// No description provided for @timeOffAdd.
  ///
  /// In pt, this message translates to:
  /// **'Lançar folga'**
  String get timeOffAdd;

  /// No description provided for @timeOffEmptyTitle.
  ///
  /// In pt, this message translates to:
  /// **'Nenhuma folga marcada'**
  String get timeOffEmptyTitle;

  /// No description provided for @timeOffEmptyMessage.
  ///
  /// In pt, this message translates to:
  /// **'Lance folgas, férias e ausências da equipe. A cliente só vê o horário ocupado.'**
  String get timeOffEmptyMessage;

  /// No description provided for @timeOffEmptyReadOnly.
  ///
  /// In pt, this message translates to:
  /// **'A cliente só vê o horário ocupado.'**
  String get timeOffEmptyReadOnly;

  /// No description provided for @timeOffFilterEmptyTitle.
  ///
  /// In pt, this message translates to:
  /// **'Nenhuma folga de {name}'**
  String timeOffFilterEmptyTitle(String name);

  /// No description provided for @timeOffFilterEmptyMessage.
  ///
  /// In pt, this message translates to:
  /// **'Ela não tem folga nem ausência marcada.'**
  String get timeOffFilterEmptyMessage;

  /// No description provided for @timeOffSeeAll.
  ///
  /// In pt, this message translates to:
  /// **'Ver todas'**
  String get timeOffSeeAll;

  /// No description provided for @timeOffStaff.
  ///
  /// In pt, this message translates to:
  /// **'Profissional'**
  String get timeOffStaff;

  /// No description provided for @timeOffStaffHint.
  ///
  /// In pt, this message translates to:
  /// **'Escolha a profissional'**
  String get timeOffStaffHint;

  /// No description provided for @timeOffStaffInactiveOption.
  ///
  /// In pt, this message translates to:
  /// **'{name} · cadastro desativado'**
  String timeOffStaffInactiveOption(String name);

  /// No description provided for @timeOffKindLabel.
  ///
  /// In pt, this message translates to:
  /// **'Tipo'**
  String get timeOffKindLabel;

  /// No description provided for @timeOffAllDay.
  ///
  /// In pt, this message translates to:
  /// **'Dia inteiro'**
  String get timeOffAllDay;

  /// No description provided for @timeOffFrom.
  ///
  /// In pt, this message translates to:
  /// **'De'**
  String get timeOffFrom;

  /// No description provided for @timeOffTo.
  ///
  /// In pt, this message translates to:
  /// **'Até'**
  String get timeOffTo;

  /// No description provided for @timeOffDay.
  ///
  /// In pt, this message translates to:
  /// **'Dia'**
  String get timeOffDay;

  /// No description provided for @timeOffStartTime.
  ///
  /// In pt, this message translates to:
  /// **'Das'**
  String get timeOffStartTime;

  /// No description provided for @timeOffEndTime.
  ///
  /// In pt, this message translates to:
  /// **'Até as'**
  String get timeOffEndTime;

  /// No description provided for @timeOffTimeHint.
  ///
  /// In pt, this message translates to:
  /// **'14:00'**
  String get timeOffTimeHint;

  /// No description provided for @timeOffReason.
  ///
  /// In pt, this message translates to:
  /// **'Motivo interno'**
  String get timeOffReason;

  /// No description provided for @timeOffReasonOptional.
  ///
  /// In pt, this message translates to:
  /// **'(opcional)'**
  String get timeOffReasonOptional;

  /// No description provided for @timeOffReasonNote.
  ///
  /// In pt, this message translates to:
  /// **'Só a equipe vê. A cliente nunca vê a folga nem o motivo.'**
  String get timeOffReasonNote;

  /// No description provided for @timeOffSave.
  ///
  /// In pt, this message translates to:
  /// **'Lançar folga'**
  String get timeOffSave;

  /// No description provided for @timeOffClose.
  ///
  /// In pt, this message translates to:
  /// **'Fechar'**
  String get timeOffClose;

  /// No description provided for @timeOffStaffMissing.
  ///
  /// In pt, this message translates to:
  /// **'Escolha a profissional.'**
  String get timeOffStaffMissing;

  /// No description provided for @timeOffTimeInvalid.
  ///
  /// In pt, this message translates to:
  /// **'Escreva a hora como 14:00.'**
  String get timeOffTimeInvalid;

  /// No description provided for @timeOffEndBefore.
  ///
  /// In pt, this message translates to:
  /// **'O fim vem depois do começo.'**
  String get timeOffEndBefore;

  /// No description provided for @timeOffTooLong.
  ///
  /// In pt, this message translates to:
  /// **'Uma ausência vai até 366 dias.'**
  String get timeOffTooLong;

  /// No description provided for @timeOffReasonTooLong.
  ///
  /// In pt, this message translates to:
  /// **'Use até 200 letras.'**
  String get timeOffReasonTooLong;

  /// No description provided for @timeOffPreviewTitle.
  ///
  /// In pt, this message translates to:
  /// **'Lançar {what} de {name}?'**
  String timeOffPreviewTitle(String what, String name);

  /// No description provided for @timeOffRefusedTitle.
  ///
  /// In pt, this message translates to:
  /// **'Não dá para lançar nesse período'**
  String get timeOffRefusedTitle;

  /// No description provided for @timeOffDoneTitle.
  ///
  /// In pt, this message translates to:
  /// **'Folga lançada'**
  String get timeOffDoneTitle;

  /// No description provided for @timeOffSavedToast.
  ///
  /// In pt, this message translates to:
  /// **'Folga lançada. Os horários livres somem nesses dias.'**
  String get timeOffSavedToast;

  /// No description provided for @timeOffCancelTitle.
  ///
  /// In pt, this message translates to:
  /// **'Cancelar {what} de {name}?'**
  String timeOffCancelTitle(String what, String name);

  /// No description provided for @timeOffEndTitle.
  ///
  /// In pt, this message translates to:
  /// **'Encerrar {what} de {name}?'**
  String timeOffEndTitle(String what, String name);

  /// No description provided for @timeOffCancelMessage.
  ///
  /// In pt, this message translates to:
  /// **'Os horários livres voltam a aparecer, e quem está na lista de espera desses dias é avisada.'**
  String get timeOffCancelMessage;

  /// No description provided for @timeOffEndMessage.
  ///
  /// In pt, this message translates to:
  /// **'Já começou. Só o restante deixa de valer, a partir de agora. Os horários livres voltam a aparecer, e quem está na lista de espera desses dias é avisada.'**
  String get timeOffEndMessage;

  /// No description provided for @timeOffCancelConfirm.
  ///
  /// In pt, this message translates to:
  /// **'Cancelar'**
  String get timeOffCancelConfirm;

  /// No description provided for @timeOffEndConfirm.
  ///
  /// In pt, this message translates to:
  /// **'Encerrar'**
  String get timeOffEndConfirm;

  /// No description provided for @timeOffBack.
  ///
  /// In pt, this message translates to:
  /// **'Voltar'**
  String get timeOffBack;

  /// No description provided for @timeOffCancelledToast.
  ///
  /// In pt, this message translates to:
  /// **'Cancelada. Os horários livres voltam a aparecer.'**
  String get timeOffCancelledToast;

  /// No description provided for @timeOffEndedToast.
  ///
  /// In pt, this message translates to:
  /// **'Encerrada. Só o restante deixou de valer.'**
  String get timeOffEndedToast;

  /// No description provided for @rulesTitle.
  ///
  /// In pt, this message translates to:
  /// **'Regras de agendamento'**
  String get rulesTitle;

  /// No description provided for @rulesLoading.
  ///
  /// In pt, this message translates to:
  /// **'Carregando as regras'**
  String get rulesLoading;

  /// No description provided for @rulesReadOnlyHint.
  ///
  /// In pt, this message translates to:
  /// **'Só a dona muda as regras.'**
  String get rulesReadOnlyHint;

  /// No description provided for @rulesMinAdvanceTitle.
  ///
  /// In pt, this message translates to:
  /// **'Antecedência para marcar'**
  String get rulesMinAdvanceTitle;

  /// No description provided for @rulesHorizonTitle.
  ///
  /// In pt, this message translates to:
  /// **'Até quando dá para marcar'**
  String get rulesHorizonTitle;

  /// No description provided for @rulesSlotStepTitle.
  ///
  /// In pt, this message translates to:
  /// **'Passo dos horários'**
  String get rulesSlotStepTitle;

  /// No description provided for @rulesFreeCancelTitle.
  ///
  /// In pt, this message translates to:
  /// **'Cancelar e remarcar sem problema'**
  String get rulesFreeCancelTitle;

  /// No description provided for @rulesLateToleranceTitle.
  ///
  /// In pt, this message translates to:
  /// **'Tolerância de atraso'**
  String get rulesLateToleranceTitle;

  /// No description provided for @rulesMaxFutureTitle.
  ///
  /// In pt, this message translates to:
  /// **'Horários futuros por cliente'**
  String get rulesMaxFutureTitle;

  /// No description provided for @rulesNoPreferenceTitle.
  ///
  /// In pt, this message translates to:
  /// **'\"Sem preferência\" de profissional'**
  String get rulesNoPreferenceTitle;

  /// No description provided for @rulesUnitMinutes.
  ///
  /// In pt, this message translates to:
  /// **'min'**
  String get rulesUnitMinutes;

  /// No description provided for @rulesUnitMinutesLong.
  ///
  /// In pt, this message translates to:
  /// **'minutos'**
  String get rulesUnitMinutesLong;

  /// No description provided for @rulesUnitDays.
  ///
  /// In pt, this message translates to:
  /// **'dias'**
  String get rulesUnitDays;

  /// No description provided for @rulesUnitHours.
  ///
  /// In pt, this message translates to:
  /// **'horas'**
  String get rulesUnitHours;

  /// No description provided for @rulesUnitBookings.
  ///
  /// In pt, this message translates to:
  /// **'horários'**
  String get rulesUnitBookings;

  /// No description provided for @rulesMinutes.
  ///
  /// In pt, this message translates to:
  /// **'{count, plural, =1{1 minuto} other{{count} minutos}}'**
  String rulesMinutes(int count);

  /// No description provided for @rulesHours.
  ///
  /// In pt, this message translates to:
  /// **'{count, plural, =1{1 hora} other{{count} horas}}'**
  String rulesHours(int count);

  /// No description provided for @rulesDays.
  ///
  /// In pt, this message translates to:
  /// **'{count, plural, =1{1 dia} other{{count} dias}}'**
  String rulesDays(int count);

  /// No description provided for @rulesBookings.
  ///
  /// In pt, this message translates to:
  /// **'{count, plural, =1{1 horário} other{{count} horários}}'**
  String rulesBookings(int count);

  /// No description provided for @rulesHoursAndMinutes.
  ///
  /// In pt, this message translates to:
  /// **'{hours} e {minutes}'**
  String rulesHoursAndMinutes(String hours, String minutes);

  /// No description provided for @rulesShortMinutes.
  ///
  /// In pt, this message translates to:
  /// **'{count} min'**
  String rulesShortMinutes(int count);

  /// No description provided for @rulesMinAdvanceSentence.
  ///
  /// In pt, this message translates to:
  /// **'A cliente marca até {time} antes do horário.'**
  String rulesMinAdvanceSentence(String time);

  /// No description provided for @rulesMinAdvanceNone.
  ///
  /// In pt, this message translates to:
  /// **'A cliente pode marcar até o horário começar.'**
  String get rulesMinAdvanceNone;

  /// No description provided for @rulesHorizonSentence.
  ///
  /// In pt, this message translates to:
  /// **'A cliente vê horários até {days} à frente.'**
  String rulesHorizonSentence(String days);

  /// No description provided for @rulesSlotStepSentence.
  ///
  /// In pt, this message translates to:
  /// **'Os horários aparecem de {minutes} em {minutes} minutos: {first}, {second}…'**
  String rulesSlotStepSentence(int minutes, String first, String second);

  /// No description provided for @rulesFreeCancelSentence.
  ///
  /// In pt, this message translates to:
  /// **'A cliente cancela ou remarca sem problema até {time} antes.'**
  String rulesFreeCancelSentence(String time);

  /// No description provided for @rulesFreeCancelNone.
  ///
  /// In pt, this message translates to:
  /// **'A cliente cancela ou remarca sem problema até o horário começar.'**
  String get rulesFreeCancelNone;

  /// No description provided for @rulesLateToleranceSentence.
  ///
  /// In pt, this message translates to:
  /// **'O salão espera a cliente até {time} depois do horário.'**
  String rulesLateToleranceSentence(String time);

  /// No description provided for @rulesLateToleranceNone.
  ///
  /// In pt, this message translates to:
  /// **'O salão não espera: o horário vale na hora marcada.'**
  String get rulesLateToleranceNone;

  /// No description provided for @rulesMaxFutureSentence.
  ///
  /// In pt, this message translates to:
  /// **'Cada cliente pode ter até {count, plural, =1{1 horário marcado} other{{count} horários marcados}} no salão.'**
  String rulesMaxFutureSentence(int count);

  /// No description provided for @rulesNoPreferenceOn.
  ///
  /// In pt, this message translates to:
  /// **'A cliente pode deixar o salão escolher quem atende: vai a profissional menos ocupada no dia.'**
  String get rulesNoPreferenceOn;

  /// No description provided for @rulesNoPreferenceOff.
  ///
  /// In pt, this message translates to:
  /// **'A cliente sempre escolhe quem vai atender.'**
  String get rulesNoPreferenceOff;

  /// No description provided for @rulesSwitchOn.
  ///
  /// In pt, this message translates to:
  /// **'Ligado'**
  String get rulesSwitchOn;

  /// No description provided for @rulesSwitchOff.
  ///
  /// In pt, this message translates to:
  /// **'Desligado'**
  String get rulesSwitchOff;

  /// No description provided for @rulesDefault.
  ///
  /// In pt, this message translates to:
  /// **'Padrão da Horélia: {value}'**
  String rulesDefault(String value);

  /// No description provided for @rulesResetDefault.
  ///
  /// In pt, this message translates to:
  /// **'Voltar ao padrão'**
  String get rulesResetDefault;

  /// No description provided for @rulesResetDefaultSemantic.
  ///
  /// In pt, this message translates to:
  /// **'Voltar {rule} ao padrão da Horélia'**
  String rulesResetDefaultSemantic(String rule);

  /// No description provided for @rulesRange.
  ///
  /// In pt, this message translates to:
  /// **'De {min} a {max} {unit}'**
  String rulesRange(int min, int max, String unit);

  /// No description provided for @rulesNotNumber.
  ///
  /// In pt, this message translates to:
  /// **'Use só números'**
  String get rulesNotNumber;

  /// No description provided for @rulesNewOnly.
  ///
  /// In pt, this message translates to:
  /// **'Vale para os agendamentos novos. Os já marcados seguem a regra de quando foram marcados.'**
  String get rulesNewOnly;

  /// No description provided for @rulesNewOnlyShort.
  ///
  /// In pt, this message translates to:
  /// **'Vale para os agendamentos novos.'**
  String get rulesNewOnlyShort;

  /// No description provided for @rulesConfirmTitle.
  ///
  /// In pt, this message translates to:
  /// **'Salvar as regras novas?'**
  String get rulesConfirmTitle;

  /// No description provided for @rulesConfirmChange.
  ///
  /// In pt, this message translates to:
  /// **'{rule}: de {before} para {after}'**
  String rulesConfirmChange(String rule, String before, String after);

  /// No description provided for @rulesConfirmSave.
  ///
  /// In pt, this message translates to:
  /// **'Salvar regras'**
  String get rulesConfirmSave;

  /// No description provided for @rulesConfirmBack.
  ///
  /// In pt, this message translates to:
  /// **'Voltar'**
  String get rulesConfirmBack;

  /// No description provided for @rulesUnsaved.
  ///
  /// In pt, this message translates to:
  /// **'Mudanças não salvas'**
  String get rulesUnsaved;

  /// No description provided for @rulesDiscard.
  ///
  /// In pt, this message translates to:
  /// **'Descartar mudanças'**
  String get rulesDiscard;

  /// No description provided for @rulesSave.
  ///
  /// In pt, this message translates to:
  /// **'Salvar'**
  String get rulesSave;

  /// No description provided for @rulesSaving.
  ///
  /// In pt, this message translates to:
  /// **'Salvando…'**
  String get rulesSaving;

  /// No description provided for @rulesSavedToast.
  ///
  /// In pt, this message translates to:
  /// **'Regras salvas. Valem para os agendamentos novos.'**
  String get rulesSavedToast;

  /// No description provided for @rulesInvalidRefusal.
  ///
  /// In pt, this message translates to:
  /// **'Algum valor está fora do limite. Confira as regras marcadas.'**
  String get rulesInvalidRefusal;

  /// No description provided for @identityTitle.
  ///
  /// In pt, this message translates to:
  /// **'Identidade e fotos'**
  String get identityTitle;

  /// No description provided for @identityTabIdentity.
  ///
  /// In pt, this message translates to:
  /// **'Identidade'**
  String get identityTabIdentity;

  /// No description provided for @identityTabPhotos.
  ///
  /// In pt, this message translates to:
  /// **'Fotos'**
  String get identityTabPhotos;

  /// No description provided for @identityLoading.
  ///
  /// In pt, this message translates to:
  /// **'Carregando a identidade'**
  String get identityLoading;

  /// No description provided for @identityReadOnlyHint.
  ///
  /// In pt, this message translates to:
  /// **'Só a dona muda a identidade.'**
  String get identityReadOnlyHint;

  /// No description provided for @identityBrand.
  ///
  /// In pt, this message translates to:
  /// **'Marca do salão'**
  String get identityBrand;

  /// No description provided for @identityLogo.
  ///
  /// In pt, this message translates to:
  /// **'Logo'**
  String get identityLogo;

  /// No description provided for @identityCover.
  ///
  /// In pt, this message translates to:
  /// **'Capa'**
  String get identityCover;

  /// No description provided for @identitySendLogo.
  ///
  /// In pt, this message translates to:
  /// **'Enviar logo'**
  String get identitySendLogo;

  /// No description provided for @identityChangeLogo.
  ///
  /// In pt, this message translates to:
  /// **'Trocar logo'**
  String get identityChangeLogo;

  /// No description provided for @identitySendCover.
  ///
  /// In pt, this message translates to:
  /// **'Enviar capa'**
  String get identitySendCover;

  /// No description provided for @identityChangeCover.
  ///
  /// In pt, this message translates to:
  /// **'Trocar capa'**
  String get identityChangeCover;

  /// No description provided for @identityNoLogo.
  ///
  /// In pt, this message translates to:
  /// **'Sem logo, a cliente vê as iniciais.'**
  String get identityNoLogo;

  /// No description provided for @identityCoverHint.
  ///
  /// In pt, this message translates to:
  /// **'Horizontal, até 15 MB.'**
  String get identityCoverHint;

  /// No description provided for @identityNoCover.
  ///
  /// In pt, this message translates to:
  /// **'Sem capa, a cliente vê um fundo rosado suave.'**
  String get identityNoCover;

  /// No description provided for @identityLogoSemantic.
  ///
  /// In pt, this message translates to:
  /// **'Logo do salão'**
  String get identityLogoSemantic;

  /// No description provided for @identityCoverSemantic.
  ///
  /// In pt, this message translates to:
  /// **'Capa do salão'**
  String get identityCoverSemantic;

  /// No description provided for @identityColor.
  ///
  /// In pt, this message translates to:
  /// **'Cor do salão'**
  String get identityColor;

  /// No description provided for @identityColorCode.
  ///
  /// In pt, this message translates to:
  /// **'Código da cor'**
  String get identityColorCode;

  /// No description provided for @identityColorHint.
  ///
  /// In pt, this message translates to:
  /// **'Aparece só em detalhes. Botões e seleção continuam da Horélia.'**
  String get identityColorHint;

  /// No description provided for @identityColorSwatch.
  ///
  /// In pt, this message translates to:
  /// **'Cor {hex}'**
  String identityColorSwatch(String hex);

  /// No description provided for @identityColorChecking.
  ///
  /// In pt, this message translates to:
  /// **'Conferindo a cor…'**
  String get identityColorChecking;

  /// No description provided for @identityColorSuggested.
  ///
  /// In pt, this message translates to:
  /// **'Esta cor não dá leitura. Sugerimos {hex}, um tom mais escuro.'**
  String identityColorSuggested(String hex);

  /// No description provided for @identityColorUse.
  ///
  /// In pt, this message translates to:
  /// **'Usar {hex}'**
  String identityColorUse(String hex);

  /// No description provided for @identityColorNoReading.
  ///
  /// In pt, this message translates to:
  /// **'Sem leitura'**
  String get identityColorNoReading;

  /// No description provided for @identityColorPasses.
  ///
  /// In pt, this message translates to:
  /// **'Passa'**
  String get identityColorPasses;

  /// No description provided for @identityColorFormat.
  ///
  /// In pt, this message translates to:
  /// **'Use o código no formato #RRGGBB.'**
  String get identityColorFormat;

  /// No description provided for @identityColorRefused.
  ///
  /// In pt, this message translates to:
  /// **'Esta cor não dá leitura. Use o tom sugerido.'**
  String get identityColorRefused;

  /// No description provided for @identityTagline.
  ///
  /// In pt, this message translates to:
  /// **'Frase do salão'**
  String get identityTagline;

  /// No description provided for @identityInitials.
  ///
  /// In pt, this message translates to:
  /// **'Iniciais'**
  String get identityInitials;

  /// No description provided for @identityCounter.
  ///
  /// In pt, this message translates to:
  /// **'{count}/{max}'**
  String identityCounter(int count, int max);

  /// No description provided for @identityTooLong.
  ///
  /// In pt, this message translates to:
  /// **'Passou do limite de {max} caracteres.'**
  String identityTooLong(int max);

  /// No description provided for @identityProfile.
  ///
  /// In pt, this message translates to:
  /// **'Perfil público'**
  String get identityProfile;

  /// No description provided for @identityDescription.
  ///
  /// In pt, this message translates to:
  /// **'Descrição'**
  String get identityDescription;

  /// No description provided for @identityDescriptionHint.
  ///
  /// In pt, this message translates to:
  /// **'Aparece na aba Sobre.'**
  String get identityDescriptionHint;

  /// No description provided for @identityInstagram.
  ///
  /// In pt, this message translates to:
  /// **'Instagram'**
  String get identityInstagram;

  /// No description provided for @identityInstagramHint.
  ///
  /// In pt, this message translates to:
  /// **'Só o nome do perfil, sem o link.'**
  String get identityInstagramHint;

  /// No description provided for @identityInstagramRefused.
  ///
  /// In pt, this message translates to:
  /// **'Use só letras, números, ponto e sublinhado, sem espaço.'**
  String get identityInstagramRefused;

  /// No description provided for @identityInitialsRefused.
  ///
  /// In pt, this message translates to:
  /// **'Use de 1 a 3 letras.'**
  String get identityInitialsRefused;

  /// No description provided for @identityTaglineRefused.
  ///
  /// In pt, this message translates to:
  /// **'A frase passa de 80 caracteres.'**
  String get identityTaglineRefused;

  /// No description provided for @identityDescriptionRefused.
  ///
  /// In pt, this message translates to:
  /// **'A descrição passa de 300 caracteres.'**
  String get identityDescriptionRefused;

  /// No description provided for @identityAmenities.
  ///
  /// In pt, this message translates to:
  /// **'Comodidades'**
  String get identityAmenities;

  /// No description provided for @amenityWifi.
  ///
  /// In pt, this message translates to:
  /// **'Wi-Fi'**
  String get amenityWifi;

  /// No description provided for @amenityCoffee.
  ///
  /// In pt, this message translates to:
  /// **'Café'**
  String get amenityCoffee;

  /// No description provided for @amenityParking.
  ///
  /// In pt, this message translates to:
  /// **'Estacionamento'**
  String get amenityParking;

  /// No description provided for @amenityAccessible.
  ///
  /// In pt, this message translates to:
  /// **'Acessível'**
  String get amenityAccessible;

  /// No description provided for @amenityKidsArea.
  ///
  /// In pt, this message translates to:
  /// **'Espaço para crianças'**
  String get amenityKidsArea;

  /// No description provided for @amenityPrivateRoom.
  ///
  /// In pt, this message translates to:
  /// **'Sala reservada'**
  String get amenityPrivateRoom;

  /// No description provided for @identityPayments.
  ///
  /// In pt, this message translates to:
  /// **'Pagamento no salão'**
  String get identityPayments;

  /// No description provided for @paymentPix.
  ///
  /// In pt, this message translates to:
  /// **'Pix'**
  String get paymentPix;

  /// No description provided for @paymentCard.
  ///
  /// In pt, this message translates to:
  /// **'Cartão'**
  String get paymentCard;

  /// No description provided for @paymentCash.
  ///
  /// In pt, this message translates to:
  /// **'Dinheiro'**
  String get paymentCash;

  /// No description provided for @identityPaymentsHint.
  ///
  /// In pt, this message translates to:
  /// **'A cliente paga no salão. A Horélia não cobra nada dela.'**
  String get identityPaymentsHint;

  /// No description provided for @identityPreview.
  ///
  /// In pt, this message translates to:
  /// **'Como a cliente vê'**
  String get identityPreview;

  /// No description provided for @identityPreviewTop.
  ///
  /// In pt, this message translates to:
  /// **'Topo do perfil'**
  String get identityPreviewTop;

  /// No description provided for @identityPreviewCard.
  ///
  /// In pt, this message translates to:
  /// **'Cartão do agendamento'**
  String get identityPreviewCard;

  /// No description provided for @identityPreviewCardLine.
  ///
  /// In pt, this message translates to:
  /// **'Sex, 12/12 · 10:30 · Escova modelada'**
  String get identityPreviewCardLine;

  /// No description provided for @identityPreviewAbout.
  ///
  /// In pt, this message translates to:
  /// **'Aba Sobre'**
  String get identityPreviewAbout;

  /// No description provided for @identityUnsaved.
  ///
  /// In pt, this message translates to:
  /// **'Mudanças não salvas · aparecem para a cliente assim que você salvar'**
  String get identityUnsaved;

  /// No description provided for @identityDiscard.
  ///
  /// In pt, this message translates to:
  /// **'Descartar mudanças'**
  String get identityDiscard;

  /// No description provided for @identitySave.
  ///
  /// In pt, this message translates to:
  /// **'Salvar'**
  String get identitySave;

  /// No description provided for @identitySaving.
  ///
  /// In pt, this message translates to:
  /// **'Salvando…'**
  String get identitySaving;

  /// No description provided for @identitySavedToast.
  ///
  /// In pt, this message translates to:
  /// **'Identidade salva. A cliente vê em até 1 minuto.'**
  String get identitySavedToast;

  /// No description provided for @photosLoading.
  ///
  /// In pt, this message translates to:
  /// **'Carregando as fotos'**
  String get photosLoading;

  /// No description provided for @photosGallery.
  ///
  /// In pt, this message translates to:
  /// **'Galeria'**
  String get photosGallery;

  /// No description provided for @photosServices.
  ///
  /// In pt, this message translates to:
  /// **'Serviços'**
  String get photosServices;

  /// No description provided for @photosPortfolio.
  ///
  /// In pt, this message translates to:
  /// **'Portfólio'**
  String get photosPortfolio;

  /// No description provided for @photosGalleryCount.
  ///
  /// In pt, this message translates to:
  /// **'{count}/{max}'**
  String photosGalleryCount(int count, int max);

  /// No description provided for @photosServicesCount.
  ///
  /// In pt, this message translates to:
  /// **'{withPhoto}/{total} com foto'**
  String photosServicesCount(int withPhoto, int total);

  /// No description provided for @photosPortfolioCount.
  ///
  /// In pt, this message translates to:
  /// **'{count, plural, =1{1 foto} other{{count} fotos}}'**
  String photosPortfolioCount(int count);

  /// No description provided for @photosPortfolioOf.
  ///
  /// In pt, this message translates to:
  /// **'{count}/{max}'**
  String photosPortfolioOf(int count, int max);

  /// No description provided for @photosChipLabel.
  ///
  /// In pt, this message translates to:
  /// **'{name} · {count}'**
  String photosChipLabel(String name, String count);

  /// No description provided for @photosAdd.
  ///
  /// In pt, this message translates to:
  /// **'Adicionar foto'**
  String get photosAdd;

  /// No description provided for @photosSpots.
  ///
  /// In pt, this message translates to:
  /// **'{count, plural, =0{Sem vagas} =1{1 vaga} other{{count} vagas}}'**
  String photosSpots(int count);

  /// No description provided for @photosOrderHint.
  ///
  /// In pt, this message translates to:
  /// **'Use \"Mover\" no menu de cada foto para mudar a ordem. A primeira abre a galeria do perfil.'**
  String get photosOrderHint;

  /// No description provided for @photosTakenDownTag.
  ///
  /// In pt, this message translates to:
  /// **'Tirada do ar'**
  String get photosTakenDownTag;

  /// No description provided for @photoTakenDown.
  ///
  /// In pt, this message translates to:
  /// **'Tirada do ar pela Horélia: {reason}'**
  String photoTakenDown(String reason);

  /// No description provided for @photosTakenDownClient.
  ///
  /// In pt, this message translates to:
  /// **'A cliente do app não vê esta foto.'**
  String get photosTakenDownClient;

  /// No description provided for @photosGalleryEmptyTitle.
  ///
  /// In pt, this message translates to:
  /// **'Sua galeria ainda está vazia'**
  String get photosGalleryEmptyTitle;

  /// No description provided for @photosGalleryEmptyMessage.
  ///
  /// In pt, this message translates to:
  /// **'Mostre o espaço do salão. A cliente vê as fotos na aba Sobre.'**
  String get photosGalleryEmptyMessage;

  /// No description provided for @photosServicesEmpty.
  ///
  /// In pt, this message translates to:
  /// **'Seu salão ainda não tem serviços.'**
  String get photosServicesEmpty;

  /// No description provided for @photosNoTeam.
  ///
  /// In pt, this message translates to:
  /// **'Ninguém na equipe ainda.'**
  String get photosNoTeam;

  /// No description provided for @photosPortfolioEmptyTitle.
  ///
  /// In pt, this message translates to:
  /// **'O portfólio de {name} ainda está vazio'**
  String photosPortfolioEmptyTitle(String name);

  /// No description provided for @photosPortfolioEmptyMessage.
  ///
  /// In pt, this message translates to:
  /// **'Mostre trabalhos feitos por ela. Cada foto leva o serviço.'**
  String get photosPortfolioEmptyMessage;

  /// No description provided for @photosServiceNoPhoto.
  ///
  /// In pt, this message translates to:
  /// **'Sem foto: a cliente vê a imagem da categoria'**
  String get photosServiceNoPhoto;

  /// No description provided for @photosServiceOne.
  ///
  /// In pt, this message translates to:
  /// **'1 de 1'**
  String get photosServiceOne;

  /// No description provided for @photosChange.
  ///
  /// In pt, this message translates to:
  /// **'Trocar'**
  String get photosChange;

  /// No description provided for @photosAddShort.
  ///
  /// In pt, this message translates to:
  /// **'Adicionar'**
  String get photosAddShort;

  /// No description provided for @photosStaffPhoto.
  ///
  /// In pt, this message translates to:
  /// **'Foto de {name}'**
  String photosStaffPhoto(String name);

  /// No description provided for @photosStaffPhotoNone.
  ///
  /// In pt, this message translates to:
  /// **'Sem foto: a cliente vê as iniciais'**
  String get photosStaffPhotoNone;

  /// No description provided for @photosOffline.
  ///
  /// In pt, this message translates to:
  /// **'As fotos aparecem assim que a internet voltar.'**
  String get photosOffline;

  /// No description provided for @photosMenu.
  ///
  /// In pt, this message translates to:
  /// **'Ações da foto: {description}'**
  String photosMenu(String description);

  /// No description provided for @photosNoDescription.
  ///
  /// In pt, this message translates to:
  /// **'sem descrição'**
  String get photosNoDescription;

  /// No description provided for @photosMoveForward.
  ///
  /// In pt, this message translates to:
  /// **'Mover para a frente'**
  String get photosMoveForward;

  /// No description provided for @photosMoveBack.
  ///
  /// In pt, this message translates to:
  /// **'Mover para trás'**
  String get photosMoveBack;

  /// No description provided for @photosEdit.
  ///
  /// In pt, this message translates to:
  /// **'Editar'**
  String get photosEdit;

  /// No description provided for @photosDelete.
  ///
  /// In pt, this message translates to:
  /// **'Apagar foto'**
  String get photosDelete;

  /// No description provided for @photosDeleteTitle.
  ///
  /// In pt, this message translates to:
  /// **'Apagar esta foto?'**
  String get photosDeleteTitle;

  /// No description provided for @photosDeleteMessage.
  ///
  /// In pt, this message translates to:
  /// **'Ela sai do perfil e não volta.'**
  String get photosDeleteMessage;

  /// No description provided for @photosDeleteConfirm.
  ///
  /// In pt, this message translates to:
  /// **'Apagar'**
  String get photosDeleteConfirm;

  /// No description provided for @photosKeep.
  ///
  /// In pt, this message translates to:
  /// **'Manter'**
  String get photosKeep;

  /// No description provided for @photosPublishedToast.
  ///
  /// In pt, this message translates to:
  /// **'Foto publicada. A cliente vê em até 1 minuto.'**
  String get photosPublishedToast;

  /// No description provided for @photosSavedToast.
  ///
  /// In pt, this message translates to:
  /// **'Foto salva.'**
  String get photosSavedToast;

  /// No description provided for @photosDeletedToast.
  ///
  /// In pt, this message translates to:
  /// **'Foto apagada.'**
  String get photosDeletedToast;

  /// No description provided for @photosMovedToast.
  ///
  /// In pt, this message translates to:
  /// **'Ordem salva.'**
  String get photosMovedToast;

  /// No description provided for @photosOnlyHers.
  ///
  /// In pt, this message translates to:
  /// **'Você muda só a sua foto e o seu portfólio.'**
  String get photosOnlyHers;

  /// No description provided for @photoNewGallery.
  ///
  /// In pt, this message translates to:
  /// **'Nova foto da galeria'**
  String get photoNewGallery;

  /// No description provided for @photoNewService.
  ///
  /// In pt, this message translates to:
  /// **'Foto de {service}'**
  String photoNewService(String service);

  /// No description provided for @photoNewStaff.
  ///
  /// In pt, this message translates to:
  /// **'Foto de {name}'**
  String photoNewStaff(String name);

  /// No description provided for @photoNewPortfolio.
  ///
  /// In pt, this message translates to:
  /// **'Foto do portfólio'**
  String get photoNewPortfolio;

  /// No description provided for @photoNewLogo.
  ///
  /// In pt, this message translates to:
  /// **'Logo do salão'**
  String get photoNewLogo;

  /// No description provided for @photoNewCover.
  ///
  /// In pt, this message translates to:
  /// **'Capa do salão'**
  String get photoNewCover;

  /// No description provided for @photoEditTitle.
  ///
  /// In pt, this message translates to:
  /// **'Foto'**
  String get photoEditTitle;

  /// No description provided for @photoChoose.
  ///
  /// In pt, this message translates to:
  /// **'Escolher arquivo'**
  String get photoChoose;

  /// No description provided for @photoChooseHint.
  ///
  /// In pt, this message translates to:
  /// **'JPEG, PNG ou WebP, até 15 MB.'**
  String get photoChooseHint;

  /// No description provided for @photoChangeFile.
  ///
  /// In pt, this message translates to:
  /// **'Trocar arquivo'**
  String get photoChangeFile;

  /// No description provided for @photoPreparing.
  ///
  /// In pt, this message translates to:
  /// **'Preparando a foto…'**
  String get photoPreparing;

  /// No description provided for @photoPreviewSemantic.
  ///
  /// In pt, this message translates to:
  /// **'Prévia da foto escolhida'**
  String get photoPreviewSemantic;

  /// No description provided for @photoFileInfo.
  ///
  /// In pt, this message translates to:
  /// **'{name} · {size}'**
  String photoFileInfo(String name, String size);

  /// No description provided for @photoDescription.
  ///
  /// In pt, this message translates to:
  /// **'Descrição para leitor de tela'**
  String get photoDescription;

  /// No description provided for @photoDescriptionHint.
  ///
  /// In pt, this message translates to:
  /// **'Diga o que aparece na foto.'**
  String get photoDescriptionHint;

  /// No description provided for @photoTitle.
  ///
  /// In pt, this message translates to:
  /// **'Título'**
  String get photoTitle;

  /// No description provided for @photoTag.
  ///
  /// In pt, this message translates to:
  /// **'Rótulo (opcional)'**
  String get photoTag;

  /// No description provided for @photoService.
  ///
  /// In pt, this message translates to:
  /// **'Serviço'**
  String get photoService;

  /// No description provided for @photoServiceHint.
  ///
  /// In pt, this message translates to:
  /// **'Só aparecem os serviços que {name} faz.'**
  String photoServiceHint(String name);

  /// No description provided for @photoServiceNone.
  ///
  /// In pt, this message translates to:
  /// **'Escolha o serviço'**
  String get photoServiceNone;

  /// No description provided for @photoAuthorization.
  ///
  /// In pt, this message translates to:
  /// **'Tenho autorização de quem aparece nesta foto'**
  String get photoAuthorization;

  /// No description provided for @photoAuthorizationHint.
  ///
  /// In pt, this message translates to:
  /// **'Vale também para fotos sem pessoas, como a do espaço.'**
  String get photoAuthorizationHint;

  /// No description provided for @photoAuthorizationNeeded.
  ///
  /// In pt, this message translates to:
  /// **'Marque a autorização para publicar.'**
  String get photoAuthorizationNeeded;

  /// No description provided for @photoPublish.
  ///
  /// In pt, this message translates to:
  /// **'Publicar foto'**
  String get photoPublish;

  /// No description provided for @photoSending.
  ///
  /// In pt, this message translates to:
  /// **'Enviando…'**
  String get photoSending;

  /// No description provided for @photoRetry.
  ///
  /// In pt, this message translates to:
  /// **'Tentar de novo'**
  String get photoRetry;

  /// No description provided for @photoClose.
  ///
  /// In pt, this message translates to:
  /// **'Fechar'**
  String get photoClose;

  /// No description provided for @photoFailedLead.
  ///
  /// In pt, this message translates to:
  /// **'Não deu para enviar.'**
  String get photoFailedLead;

  /// No description provided for @photoFailedMessage.
  ///
  /// In pt, this message translates to:
  /// **'A foto continua escolhida.'**
  String get photoFailedMessage;

  /// No description provided for @photoSave.
  ///
  /// In pt, this message translates to:
  /// **'Salvar'**
  String get photoSave;

  /// No description provided for @photoRefusalFormat.
  ///
  /// In pt, this message translates to:
  /// **'Este arquivo não é uma foto aceita. Use JPEG, PNG ou WebP.'**
  String get photoRefusalFormat;

  /// No description provided for @photoRefusalTooLarge.
  ///
  /// In pt, this message translates to:
  /// **'A foto passa de 15 MB, o limite.'**
  String get photoRefusalTooLarge;

  /// No description provided for @photoRefusalLimitGallery.
  ///
  /// In pt, this message translates to:
  /// **'A galeria já tem {max} fotos. Apague uma para adicionar outra.'**
  String photoRefusalLimitGallery(int max);

  /// No description provided for @photoRefusalLimitPortfolio.
  ///
  /// In pt, this message translates to:
  /// **'O portfólio já tem {max} fotos. Apague uma para adicionar outra.'**
  String photoRefusalLimitPortfolio(int max);

  /// No description provided for @photoRefusalPortfolioService.
  ///
  /// In pt, this message translates to:
  /// **'Escolha um serviço que ela faz.'**
  String get photoRefusalPortfolioService;

  /// No description provided for @photoRefusalTitle.
  ///
  /// In pt, this message translates to:
  /// **'Dê um título à foto.'**
  String get photoRefusalTitle;

  /// No description provided for @photoRefusalTakenDown.
  ///
  /// In pt, this message translates to:
  /// **'Esta foto foi tirada do ar pela Horélia e não pode ser apagada.'**
  String get photoRefusalTakenDown;

  /// No description provided for @photoRefusalMedia.
  ///
  /// In pt, this message translates to:
  /// **'Não deu para usar este arquivo. Escolha a foto de novo.'**
  String get photoRefusalMedia;

  /// Spec 008: seção do menu do salão com as fichas das clientes, para os três papéis.
  ///
  /// In pt, this message translates to:
  /// **'Clientes'**
  String get navClients;

  /// Spec 008: botão primário que abre o "Marcar" para a cliente (NGW-03 e NGW-25).
  ///
  /// In pt, this message translates to:
  /// **'Marcar'**
  String get bookAction;

  /// No description provided for @bookActionSemantic.
  ///
  /// In pt, this message translates to:
  /// **'Marcar um horário para uma cliente'**
  String get bookActionSemantic;

  /// Spec 008: marca do horário marcado pela equipe, no cartão da agenda, no detalhe e na legenda.
  ///
  /// In pt, this message translates to:
  /// **'Pelo salão'**
  String get agendaBySalon;

  /// No description provided for @agendaFitIn.
  ///
  /// In pt, this message translates to:
  /// **'Encaixe'**
  String get agendaFitIn;

  /// No description provided for @clientHasApp.
  ///
  /// In pt, this message translates to:
  /// **'Tem o app'**
  String get clientHasApp;

  /// No description provided for @clientNoApp.
  ///
  /// In pt, this message translates to:
  /// **'Sem app'**
  String get clientNoApp;

  /// No description provided for @detailReschedule.
  ///
  /// In pt, this message translates to:
  /// **'Remarcar'**
  String get detailReschedule;

  /// No description provided for @detailOpenRecordSemantic.
  ///
  /// In pt, this message translates to:
  /// **'Abrir a ficha de {name}'**
  String detailOpenRecordSemantic(String name);

  /// No description provided for @detailBookedBy.
  ///
  /// In pt, this message translates to:
  /// **'Marcado pelo salão, por {name}'**
  String detailBookedBy(String name);

  /// No description provided for @detailBookedBySalon.
  ///
  /// In pt, this message translates to:
  /// **'Marcado pelo salão'**
  String get detailBookedBySalon;

  /// No description provided for @detailStaffNote.
  ///
  /// In pt, this message translates to:
  /// **'Recado da equipe'**
  String get detailStaffNote;

  /// No description provided for @detailStaffNoteHint.
  ///
  /// In pt, this message translates to:
  /// **'Só a equipe vê'**
  String get detailStaffNoteHint;

  /// No description provided for @historyBookedByEstablishment.
  ///
  /// In pt, this message translates to:
  /// **'{name} marcou pelo salão.'**
  String historyBookedByEstablishment(String name);

  /// No description provided for @historyFitIn.
  ///
  /// In pt, this message translates to:
  /// **'{name} marcou pelo salão, como encaixe.'**
  String historyFitIn(String name);

  /// No description provided for @historyRescheduledByEstablishment.
  ///
  /// In pt, this message translates to:
  /// **'{name} remarcou pelo salão.'**
  String historyRescheduledByEstablishment(String name);

  /// No description provided for @bookRefusalOutsideHours.
  ///
  /// In pt, this message translates to:
  /// **'Este horário está fora da jornada. Confirme para marcar mesmo assim.'**
  String get bookRefusalOutsideHours;

  /// No description provided for @bookRefusalStartInPast.
  ///
  /// In pt, this message translates to:
  /// **'Este horário já passou.'**
  String get bookRefusalStartInPast;

  /// No description provided for @bookRefusalInvalidLocalTime.
  ///
  /// In pt, this message translates to:
  /// **'Este horário não existe por causa do horário de verão.'**
  String get bookRefusalInvalidLocalTime;

  /// No description provided for @bookRefusalProfessionalRequired.
  ///
  /// In pt, this message translates to:
  /// **'No encaixe, escolha a profissional de cada serviço.'**
  String get bookRefusalProfessionalRequired;

  /// No description provided for @bookRefusalClientOverlap.
  ///
  /// In pt, this message translates to:
  /// **'A cliente já tem um horário neste salão nesse período.'**
  String get bookRefusalClientOverlap;

  /// No description provided for @bookRefusalClientUnavailable.
  ///
  /// In pt, this message translates to:
  /// **'Esta ficha não está mais disponível.'**
  String get bookRefusalClientUnavailable;

  /// No description provided for @bookRefusalPhoneInUse.
  ///
  /// In pt, this message translates to:
  /// **'Este celular já está em outra ficha do salão.'**
  String get bookRefusalPhoneInUse;

  /// No description provided for @bookRefusalInvalidClientName.
  ///
  /// In pt, this message translates to:
  /// **'Escreva o nome da cliente, com até 80 letras.'**
  String get bookRefusalInvalidClientName;

  /// No description provided for @bookRefusalInvalidPhone.
  ///
  /// In pt, this message translates to:
  /// **'Confira o celular, com o DDD. Para outro país, comece com + e o código do país.'**
  String get bookRefusalInvalidPhone;

  /// No description provided for @bookRefusalNoteTooLong.
  ///
  /// In pt, this message translates to:
  /// **'O texto passou do limite de letras.'**
  String get bookRefusalNoteTooLong;

  /// No description provided for @bookRefusalNoteChanged.
  ///
  /// In pt, this message translates to:
  /// **'Alguém mudou esta observação enquanto você escrevia.'**
  String get bookRefusalNoteChanged;

  /// No description provided for @bookRefusalClientHasAccount.
  ///
  /// In pt, this message translates to:
  /// **'Esta cliente usa o app: o nome e o celular são dela.'**
  String get bookRefusalClientHasAccount;

  /// No description provided for @bookRefusalMergeNotSuggested.
  ///
  /// In pt, this message translates to:
  /// **'Estas duas fichas não podem ser juntadas.'**
  String get bookRefusalMergeNotSuggested;

  /// No description provided for @bookRefusalMergeRequestOpen.
  ///
  /// In pt, this message translates to:
  /// **'Já existe um pedido esperando a resposta da cliente.'**
  String get bookRefusalMergeRequestOpen;

  /// No description provided for @bookRefusalMergeRequestTooSoon.
  ///
  /// In pt, this message translates to:
  /// **'A cliente não aceitou há pouco tempo. Espere para pedir de novo.'**
  String get bookRefusalMergeRequestTooSoon;

  /// No description provided for @bookRefusalSlotUnavailable.
  ///
  /// In pt, this message translates to:
  /// **'Este horário acabou de ser ocupado. Escolha outro.'**
  String get bookRefusalSlotUnavailable;

  /// No description provided for @bookRefusalServiceUnavailable.
  ///
  /// In pt, this message translates to:
  /// **'Um dos serviços saiu do ar. Escolha de novo.'**
  String get bookRefusalServiceUnavailable;

  /// No description provided for @bookRefusalInvalidServiceChoice.
  ///
  /// In pt, this message translates to:
  /// **'Confira a opção e os adicionais do serviço.'**
  String get bookRefusalInvalidServiceChoice;

  /// No description provided for @bookRefusalProfessionalUnavailable.
  ///
  /// In pt, this message translates to:
  /// **'Esta profissional não está disponível. Escolha outra.'**
  String get bookRefusalProfessionalUnavailable;

  /// No description provided for @bookRefusalInvalidPeriod.
  ///
  /// In pt, this message translates to:
  /// **'Confira o dia e a hora.'**
  String get bookRefusalInvalidPeriod;

  /// No description provided for @bookRefusalInvalidAppointmentStatus.
  ///
  /// In pt, this message translates to:
  /// **'Este horário mudou de situação. Veja o detalhe.'**
  String get bookRefusalInvalidAppointmentStatus;

  /// No description provided for @bookRefusalAgendaConflict.
  ///
  /// In pt, this message translates to:
  /// **'Este horário cruza com outro compromisso.'**
  String get bookRefusalAgendaConflict;

  /// No description provided for @bookTitle.
  ///
  /// In pt, this message translates to:
  /// **'Marcar horário'**
  String get bookTitle;

  /// No description provided for @bookStepClient.
  ///
  /// In pt, this message translates to:
  /// **'Cliente'**
  String get bookStepClient;

  /// No description provided for @bookStepServices.
  ///
  /// In pt, this message translates to:
  /// **'Serviços'**
  String get bookStepServices;

  /// No description provided for @bookStepTime.
  ///
  /// In pt, this message translates to:
  /// **'Dia e horário'**
  String get bookStepTime;

  /// No description provided for @bookStepReview.
  ///
  /// In pt, this message translates to:
  /// **'Revisão'**
  String get bookStepReview;

  /// No description provided for @bookBackToAgenda.
  ///
  /// In pt, this message translates to:
  /// **'Voltar para a agenda'**
  String get bookBackToAgenda;

  /// No description provided for @bookBack.
  ///
  /// In pt, this message translates to:
  /// **'Voltar'**
  String get bookBack;

  /// No description provided for @bookContinue.
  ///
  /// In pt, this message translates to:
  /// **'Continuar'**
  String get bookContinue;

  /// No description provided for @bookSummaryTitle.
  ///
  /// In pt, this message translates to:
  /// **'Resumo'**
  String get bookSummaryTitle;

  /// No description provided for @bookSummaryClient.
  ///
  /// In pt, this message translates to:
  /// **'Cliente'**
  String get bookSummaryClient;

  /// No description provided for @bookSummaryServices.
  ///
  /// In pt, this message translates to:
  /// **'Serviços'**
  String get bookSummaryServices;

  /// No description provided for @bookSummaryStaff.
  ///
  /// In pt, this message translates to:
  /// **'Profissional'**
  String get bookSummaryStaff;

  /// No description provided for @bookSummaryTime.
  ///
  /// In pt, this message translates to:
  /// **'Dia e horário'**
  String get bookSummaryTime;

  /// No description provided for @bookSummaryNone.
  ///
  /// In pt, this message translates to:
  /// **'Ainda não escolhido'**
  String get bookSummaryNone;

  /// No description provided for @bookClientTitle.
  ///
  /// In pt, this message translates to:
  /// **'Para quem é o horário?'**
  String get bookClientTitle;

  /// No description provided for @bookClientHint.
  ///
  /// In pt, this message translates to:
  /// **'Busque pelo nome ou por um pedaço do celular. Aparecem só as clientes do seu salão.'**
  String get bookClientHint;

  /// No description provided for @bookClientSearch.
  ///
  /// In pt, this message translates to:
  /// **'Buscar cliente'**
  String get bookClientSearch;

  /// No description provided for @bookClientSearchClear.
  ///
  /// In pt, this message translates to:
  /// **'Limpar a busca'**
  String get bookClientSearchClear;

  /// No description provided for @bookClientLastVisit.
  ///
  /// In pt, this message translates to:
  /// **'Última visita'**
  String get bookClientLastVisit;

  /// No description provided for @bookClientNeverCame.
  ///
  /// In pt, this message translates to:
  /// **'Ainda não veio'**
  String get bookClientNeverCame;

  /// No description provided for @bookClientNotFound.
  ///
  /// In pt, this message translates to:
  /// **'Não achou?'**
  String get bookClientNotFound;

  /// No description provided for @bookClientNoResult.
  ///
  /// In pt, this message translates to:
  /// **'Nenhuma cliente encontrada com esta busca.'**
  String get bookClientNoResult;

  /// No description provided for @bookClientNone.
  ///
  /// In pt, this message translates to:
  /// **'O salão ainda não tem clientes. Comece com uma cliente nova.'**
  String get bookClientNone;

  /// No description provided for @bookClientSearching.
  ///
  /// In pt, this message translates to:
  /// **'Buscando clientes'**
  String get bookClientSearching;

  /// No description provided for @bookNewClientBackToSearch.
  ///
  /// In pt, this message translates to:
  /// **'Buscar nas fichas'**
  String get bookNewClientBackToSearch;

  /// No description provided for @bookNewClientIntro.
  ///
  /// In pt, this message translates to:
  /// **'A ficha nasce no seu salão, marcada \"Sem app\". A Horélia não manda mensagem para ela.'**
  String get bookNewClientIntro;

  /// No description provided for @bookNewClientName.
  ///
  /// In pt, this message translates to:
  /// **'Nome'**
  String get bookNewClientName;

  /// No description provided for @bookNewClientPhone.
  ///
  /// In pt, this message translates to:
  /// **'Celular com WhatsApp'**
  String get bookNewClientPhone;

  /// No description provided for @bookNewClientForeign.
  ///
  /// In pt, this message translates to:
  /// **'Celular de outro país'**
  String get bookNewClientForeign;

  /// No description provided for @bookNewClientForeignHint.
  ///
  /// In pt, this message translates to:
  /// **'Comece com + e o código do país, como +351.'**
  String get bookNewClientForeignHint;

  /// No description provided for @bookNewClientResponsibility.
  ///
  /// In pt, this message translates to:
  /// **'O salão é responsável pelos dados que registra. Use nome e celular só para atender a cliente.'**
  String get bookNewClientResponsibility;

  /// No description provided for @bookNewClientCreate.
  ///
  /// In pt, this message translates to:
  /// **'Criar ficha'**
  String get bookNewClientCreate;

  /// No description provided for @bookNameRequired.
  ///
  /// In pt, this message translates to:
  /// **'Escreva o nome da cliente.'**
  String get bookNameRequired;

  /// No description provided for @bookNameTooLong.
  ///
  /// In pt, this message translates to:
  /// **'Use até 80 letras.'**
  String get bookNameTooLong;

  /// No description provided for @bookPhoneInvalid.
  ///
  /// In pt, this message translates to:
  /// **'Confira o celular, com o DDD.'**
  String get bookPhoneInvalid;

  /// No description provided for @bookPhoneForeignInvalid.
  ///
  /// In pt, this message translates to:
  /// **'Use + e o código do país, com até 15 números.'**
  String get bookPhoneForeignInvalid;

  /// No description provided for @bookServicesTitle.
  ///
  /// In pt, this message translates to:
  /// **'Serviços'**
  String get bookServicesTitle;

  /// No description provided for @bookServicesHint.
  ///
  /// In pt, this message translates to:
  /// **'Até 5 serviços no mesmo horário, um depois do outro.'**
  String get bookServicesHint;

  /// No description provided for @bookServicesSearch.
  ///
  /// In pt, this message translates to:
  /// **'Buscar serviço'**
  String get bookServicesSearch;

  /// No description provided for @bookServicesSearchClear.
  ///
  /// In pt, this message translates to:
  /// **'Limpar a busca'**
  String get bookServicesSearchClear;

  /// No description provided for @bookServicesPick.
  ///
  /// In pt, this message translates to:
  /// **'Escolha um serviço na lista.'**
  String get bookServicesPick;

  /// No description provided for @bookServicesMax.
  ///
  /// In pt, this message translates to:
  /// **'Já são 5 serviços: tire um para pôr outro.'**
  String get bookServicesMax;

  /// No description provided for @bookWho.
  ///
  /// In pt, this message translates to:
  /// **'Quem atende'**
  String get bookWho;

  /// No description provided for @bookNoPreference.
  ///
  /// In pt, this message translates to:
  /// **'Sem preferência'**
  String get bookNoPreference;

  /// No description provided for @bookOptionRequired.
  ///
  /// In pt, this message translates to:
  /// **'Escolha uma opção.'**
  String get bookOptionRequired;

  /// No description provided for @bookOnlyYou.
  ///
  /// In pt, this message translates to:
  /// **'Você marca na sua própria agenda.'**
  String get bookOnlyYou;

  /// No description provided for @bookStaffInactive.
  ///
  /// In pt, this message translates to:
  /// **'O cadastro de {name} está desativado. Escolha outra profissional.'**
  String bookStaffInactive(Object name);

  /// No description provided for @bookEmptyTitle.
  ///
  /// In pt, this message translates to:
  /// **'Nenhum serviço no ar'**
  String get bookEmptyTitle;

  /// No description provided for @bookEmptyMessage.
  ///
  /// In pt, this message translates to:
  /// **'Coloque um serviço no ar, com quem atende, para marcar horários.'**
  String get bookEmptyMessage;

  /// No description provided for @bookInvalidClientTitle.
  ///
  /// In pt, this message translates to:
  /// **'Não encontramos esta cliente'**
  String get bookInvalidClientTitle;

  /// No description provided for @bookInvalidStaffTitle.
  ///
  /// In pt, this message translates to:
  /// **'Esta profissional não está disponível'**
  String get bookInvalidStaffTitle;

  /// No description provided for @bookInvalidMessage.
  ///
  /// In pt, this message translates to:
  /// **'Volte para a agenda e comece de novo.'**
  String get bookInvalidMessage;

  /// No description provided for @bookTimeTitle.
  ///
  /// In pt, this message translates to:
  /// **'Dia e horário'**
  String get bookTimeTitle;

  /// No description provided for @bookFreeSlots.
  ///
  /// In pt, this message translates to:
  /// **'Horários livres'**
  String get bookFreeSlots;

  /// No description provided for @bookSameAsApp.
  ///
  /// In pt, this message translates to:
  /// **'os mesmos horários que a cliente vê no app'**
  String get bookSameAsApp;

  /// No description provided for @bookMorning.
  ///
  /// In pt, this message translates to:
  /// **'Manhã'**
  String get bookMorning;

  /// No description provided for @bookAfternoon.
  ///
  /// In pt, this message translates to:
  /// **'Tarde'**
  String get bookAfternoon;

  /// No description provided for @bookEvening.
  ///
  /// In pt, this message translates to:
  /// **'Noite'**
  String get bookEvening;

  /// No description provided for @bookNoSlots.
  ///
  /// In pt, this message translates to:
  /// **'Nenhum horário livre neste dia.'**
  String get bookNoSlots;

  /// No description provided for @bookUseFitIn.
  ///
  /// In pt, this message translates to:
  /// **'Usar o encaixe'**
  String get bookUseFitIn;

  /// No description provided for @bookFitInTip.
  ///
  /// In pt, this message translates to:
  /// **'Precisa de outro horário? Use o encaixe: qualquer minuto livre, mesmo fora das regras do app.'**
  String get bookFitInTip;

  /// No description provided for @bookFitInStart.
  ///
  /// In pt, this message translates to:
  /// **'Começa'**
  String get bookFitInStart;

  /// No description provided for @bookFitInEnd.
  ///
  /// In pt, this message translates to:
  /// **'Termina'**
  String get bookFitInEnd;

  /// No description provided for @bookFitInInvalid.
  ///
  /// In pt, this message translates to:
  /// **'Use a hora no formato 08:30.'**
  String get bookFitInInvalid;

  /// No description provided for @bookFitInStaffRequired.
  ///
  /// In pt, this message translates to:
  /// **'No encaixe, escolha quem atende cada serviço.'**
  String get bookFitInStaffRequired;

  /// No description provided for @bookSlotsLoading.
  ///
  /// In pt, this message translates to:
  /// **'Buscando horários'**
  String get bookSlotsLoading;

  /// No description provided for @bookPreviousMonth.
  ///
  /// In pt, this message translates to:
  /// **'Mês anterior'**
  String get bookPreviousMonth;

  /// No description provided for @bookNextMonth.
  ///
  /// In pt, this message translates to:
  /// **'Próximo mês'**
  String get bookNextMonth;

  /// No description provided for @bookDayAvailable.
  ///
  /// In pt, this message translates to:
  /// **'com horários'**
  String get bookDayAvailable;

  /// No description provided for @bookDayFew.
  ///
  /// In pt, this message translates to:
  /// **'poucos horários'**
  String get bookDayFew;

  /// No description provided for @bookDayFull.
  ///
  /// In pt, this message translates to:
  /// **'lotado'**
  String get bookDayFull;

  /// No description provided for @bookDayClosed.
  ///
  /// In pt, this message translates to:
  /// **'fechado'**
  String get bookDayClosed;

  /// No description provided for @bookLegendAvailable.
  ///
  /// In pt, this message translates to:
  /// **'Com horários'**
  String get bookLegendAvailable;

  /// No description provided for @bookLegendFew.
  ///
  /// In pt, this message translates to:
  /// **'Poucos'**
  String get bookLegendFew;

  /// No description provided for @bookLegendFull.
  ///
  /// In pt, this message translates to:
  /// **'Lotado'**
  String get bookLegendFull;

  /// No description provided for @bookNearest.
  ///
  /// In pt, this message translates to:
  /// **'Esse horário acabou de ser marcado. Os mais próximos:'**
  String get bookNearest;

  /// No description provided for @bookConflictBusy.
  ///
  /// In pt, this message translates to:
  /// **'em outro lugar'**
  String get bookConflictBusy;

  /// No description provided for @bookConflictBlock.
  ///
  /// In pt, this message translates to:
  /// **'Bloqueado'**
  String get bookConflictBlock;

  /// No description provided for @bookConflictTimeOff.
  ///
  /// In pt, this message translates to:
  /// **'Folga'**
  String get bookConflictTimeOff;

  /// No description provided for @bookConflictFoot.
  ///
  /// In pt, this message translates to:
  /// **'Encaixe por cima não existe. Escolha outra hora ou outra profissional.'**
  String get bookConflictFoot;

  /// No description provided for @bookReviewTitle.
  ///
  /// In pt, this message translates to:
  /// **'Confira e marque'**
  String get bookReviewTitle;

  /// No description provided for @bookReviewSide.
  ///
  /// In pt, this message translates to:
  /// **'Marcar'**
  String get bookReviewSide;

  /// No description provided for @bookReviewDuration.
  ///
  /// In pt, this message translates to:
  /// **'Duração'**
  String get bookReviewDuration;

  /// No description provided for @bookReviewPrice.
  ///
  /// In pt, this message translates to:
  /// **'Valor no salão'**
  String get bookReviewPrice;

  /// No description provided for @bookReviewPricePaid.
  ///
  /// In pt, this message translates to:
  /// **'pago no salão, como sempre'**
  String get bookReviewPricePaid;

  /// No description provided for @bookReviewPriceUnknown.
  ///
  /// In pt, this message translates to:
  /// **'A combinar no salão'**
  String get bookReviewPriceUnknown;

  /// No description provided for @bookReviewNoApp.
  ///
  /// In pt, this message translates to:
  /// **'Ela não recebe aviso: está sem o app. Combine pelo WhatsApp do salão.'**
  String get bookReviewNoApp;

  /// No description provided for @bookStaffNoteOptional.
  ///
  /// In pt, this message translates to:
  /// **'(opcional)'**
  String get bookStaffNoteOptional;

  /// No description provided for @bookChange.
  ///
  /// In pt, this message translates to:
  /// **'Voltar e mudar'**
  String get bookChange;

  /// No description provided for @bookSubmitting.
  ///
  /// In pt, this message translates to:
  /// **'Marcando…'**
  String get bookSubmitting;

  /// No description provided for @bookOutsideMark.
  ///
  /// In pt, this message translates to:
  /// **'Fora da jornada'**
  String get bookOutsideMark;

  /// No description provided for @bookConfirmYes.
  ///
  /// In pt, this message translates to:
  /// **'Marcar mesmo assim'**
  String get bookConfirmYes;

  /// No description provided for @bookConfirmNo.
  ///
  /// In pt, this message translates to:
  /// **'Escolher outro horário'**
  String get bookConfirmNo;

  /// No description provided for @bookConfirmClose.
  ///
  /// In pt, this message translates to:
  /// **'Fechar'**
  String get bookConfirmClose;

  /// No description provided for @bookConfirmBody.
  ///
  /// In pt, this message translates to:
  /// **'O horário entra na agenda com a marca \"Fora da jornada\".'**
  String get bookConfirmBody;

  /// No description provided for @bookStepSemantic.
  ///
  /// In pt, this message translates to:
  /// **'Passo {current} de 4: {name}'**
  String bookStepSemantic(int current, String name);

  /// No description provided for @bookClientCount.
  ///
  /// In pt, this message translates to:
  /// **'{count, plural, =1{1 cliente} other{{count} clientes}}'**
  String bookClientCount(int count);

  /// No description provided for @bookServicesCount.
  ///
  /// In pt, this message translates to:
  /// **'{count} de 5'**
  String bookServicesCount(int count);

  /// No description provided for @bookRemoveService.
  ///
  /// In pt, this message translates to:
  /// **'Tirar {name}'**
  String bookRemoveService(String name);

  /// No description provided for @bookPriceFrom.
  ///
  /// In pt, this message translates to:
  /// **'a partir de {price}'**
  String bookPriceFrom(String price);

  /// No description provided for @bookTimeRange.
  ///
  /// In pt, this message translates to:
  /// **'{start} às {end}'**
  String bookTimeRange(String start, String end);

  /// No description provided for @bookConflictLine.
  ///
  /// In pt, this message translates to:
  /// **'{start} às {end} · {what}'**
  String bookConflictLine(String start, String end, String what);

  /// No description provided for @bookDone.
  ///
  /// In pt, this message translates to:
  /// **'Horário marcado para {name}.'**
  String bookDone(String name);

  /// No description provided for @bookServiceWith.
  ///
  /// In pt, this message translates to:
  /// **'com {name} · {start} às {end}'**
  String bookServiceWith(String name, String start, String end);

  /// No description provided for @bookDaySemantic.
  ///
  /// In pt, this message translates to:
  /// **'{day}, {state}'**
  String bookDaySemantic(String day, String state);

  /// No description provided for @bookStaffNoteCount.
  ///
  /// In pt, this message translates to:
  /// **'{count}/300'**
  String bookStaffNoteCount(int count);

  /// No description provided for @bookNameCount.
  ///
  /// In pt, this message translates to:
  /// **'{count}/80'**
  String bookNameCount(int count);

  /// No description provided for @bookFitInLength.
  ///
  /// In pt, this message translates to:
  /// **'{duration}, a duração dos serviços'**
  String bookFitInLength(String duration);

  /// No description provided for @bookNewClient.
  ///
  /// In pt, this message translates to:
  /// **'Cliente nova'**
  String get bookNewClient;

  /// No description provided for @bookUseExisting.
  ///
  /// In pt, this message translates to:
  /// **'Usar esta ficha'**
  String get bookUseExisting;

  /// No description provided for @bookFitIn.
  ///
  /// In pt, this message translates to:
  /// **'Encaixe'**
  String get bookFitIn;

  /// No description provided for @bookFitInHint.
  ///
  /// In pt, this message translates to:
  /// **'Escolha qualquer hora livre. As regras do app não valem para o encaixe.'**
  String get bookFitInHint;

  /// No description provided for @bookConflict.
  ///
  /// In pt, this message translates to:
  /// **'Este horário cruza com:'**
  String get bookConflict;

  /// No description provided for @bookBusyElsewhere.
  ///
  /// In pt, this message translates to:
  /// **'Ocupado'**
  String get bookBusyElsewhere;

  /// No description provided for @bookStartInPast.
  ///
  /// In pt, this message translates to:
  /// **'Este horário já passou.'**
  String get bookStartInPast;

  /// No description provided for @bookInvalidLocalTime.
  ///
  /// In pt, this message translates to:
  /// **'Este horário não existe por causa do horário de verão.'**
  String get bookInvalidLocalTime;

  /// No description provided for @bookStaffNote.
  ///
  /// In pt, this message translates to:
  /// **'Recado para a equipe'**
  String get bookStaffNote;

  /// No description provided for @bookStaffNoteHint.
  ///
  /// In pt, this message translates to:
  /// **'Só a equipe vê. Não vai para a cliente.'**
  String get bookStaffNoteHint;

  /// No description provided for @bookTimezone.
  ///
  /// In pt, this message translates to:
  /// **'horário de Brasília'**
  String get bookTimezone;

  /// No description provided for @bookPhoneExists.
  ///
  /// In pt, this message translates to:
  /// **'Já existe uma ficha com este celular: {name}'**
  String bookPhoneExists(String name);

  /// No description provided for @bookOutsideHours.
  ///
  /// In pt, this message translates to:
  /// **'Fora da jornada de {names}. Marcar mesmo assim?'**
  String bookOutsideHours(String names);

  /// No description provided for @bookClosedDay.
  ///
  /// In pt, this message translates to:
  /// **'O salão não abre neste dia. Marcar mesmo assim?'**
  String get bookClosedDay;

  /// No description provided for @bookClientOverlap.
  ///
  /// In pt, this message translates to:
  /// **'{name} já tem um horário neste salão às {time}.'**
  String bookClientOverlap(String name, String time);

  /// No description provided for @bookWeekdayInitial.
  ///
  /// In pt, this message translates to:
  /// **'{day, select, d1{S} d2{T} d3{Q} d4{Q} d5{S} d6{S} d7{D} other{}}'**
  String bookWeekdayInitial(String day);

  /// No description provided for @bookMonthYear.
  ///
  /// In pt, this message translates to:
  /// **'{month} de {year}'**
  String bookMonthYear(String month, String year);

  /// No description provided for @bookDayToday.
  ///
  /// In pt, this message translates to:
  /// **'hoje'**
  String get bookDayToday;

  /// No description provided for @bookDaySelected.
  ///
  /// In pt, this message translates to:
  /// **'escolhido'**
  String get bookDaySelected;

  /// No description provided for @clientsTitle.
  ///
  /// In pt, this message translates to:
  /// **'Clientes'**
  String get clientsTitle;

  /// No description provided for @clientsSubtitle.
  ///
  /// In pt, this message translates to:
  /// **'As fichas do salão, com e sem o app'**
  String get clientsSubtitle;

  /// No description provided for @clientsSearch.
  ///
  /// In pt, this message translates to:
  /// **'Buscar por nome ou celular'**
  String get clientsSearch;

  /// No description provided for @clientsSearchClear.
  ///
  /// In pt, this message translates to:
  /// **'Limpar a busca'**
  String get clientsSearchClear;

  /// No description provided for @clientsColName.
  ///
  /// In pt, this message translates to:
  /// **'Nome'**
  String get clientsColName;

  /// No description provided for @clientsColPhone.
  ///
  /// In pt, this message translates to:
  /// **'Celular'**
  String get clientsColPhone;

  /// No description provided for @clientsColApp.
  ///
  /// In pt, this message translates to:
  /// **'App'**
  String get clientsColApp;

  /// No description provided for @clientsColLastVisit.
  ///
  /// In pt, this message translates to:
  /// **'Última visita'**
  String get clientsColLastVisit;

  /// No description provided for @clientsEmptyTitle.
  ///
  /// In pt, this message translates to:
  /// **'Nenhuma cliente ainda'**
  String get clientsEmptyTitle;

  /// No description provided for @clientsEmptyMessage.
  ///
  /// In pt, this message translates to:
  /// **'As clientes chegam aqui quando marcam pelo app no seu salão, ou quando você marca para uma cliente nova.'**
  String get clientsEmptyMessage;

  /// No description provided for @clientsEmptyAction.
  ///
  /// In pt, this message translates to:
  /// **'Marcar para uma cliente'**
  String get clientsEmptyAction;

  /// No description provided for @clientsNoResultTitle.
  ///
  /// In pt, this message translates to:
  /// **'Nenhuma cliente encontrada'**
  String get clientsNoResultTitle;

  /// No description provided for @clientsNoResultMessage.
  ///
  /// In pt, this message translates to:
  /// **'Confira o nome ou o pedaço do celular.'**
  String get clientsNoResultMessage;

  /// No description provided for @clientsEndOfList.
  ///
  /// In pt, this message translates to:
  /// **'Fim da lista'**
  String get clientsEndOfList;

  /// No description provided for @clientsLoadMore.
  ///
  /// In pt, this message translates to:
  /// **'Ver mais'**
  String get clientsLoadMore;

  /// No description provided for @clientsLoading.
  ///
  /// In pt, this message translates to:
  /// **'Carregando as clientes'**
  String get clientsLoading;

  /// No description provided for @clientsHowTitle.
  ///
  /// In pt, this message translates to:
  /// **'Como as clientes chegam aqui'**
  String get clientsHowTitle;

  /// No description provided for @clientsHow1.
  ///
  /// In pt, this message translates to:
  /// **'Quando marcam pelo app no seu salão.'**
  String get clientsHow1;

  /// No description provided for @clientsHow2.
  ///
  /// In pt, this message translates to:
  /// **'Quando você marca para uma cliente nova.'**
  String get clientsHow2;

  /// No description provided for @clientsHow3.
  ///
  /// In pt, this message translates to:
  /// **'A Horélia nunca mostra quem tem conta e nunca marcou aqui.'**
  String get clientsHow3;

  /// No description provided for @clientPossibleDuplicate.
  ///
  /// In pt, this message translates to:
  /// **'Pode ser a mesma cliente'**
  String get clientPossibleDuplicate;

  /// No description provided for @clientBackToList.
  ///
  /// In pt, this message translates to:
  /// **'Clientes'**
  String get clientBackToList;

  /// No description provided for @clientMenu.
  ///
  /// In pt, this message translates to:
  /// **'Mais ações'**
  String get clientMenu;

  /// No description provided for @clientHistoryTitle.
  ///
  /// In pt, this message translates to:
  /// **'Histórico no salão'**
  String get clientHistoryTitle;

  /// No description provided for @clientHistoryEmpty.
  ///
  /// In pt, this message translates to:
  /// **'Ainda não há horários com esta cliente.'**
  String get clientHistoryEmpty;

  /// No description provided for @clientHistoryMore.
  ///
  /// In pt, this message translates to:
  /// **'Ver mais'**
  String get clientHistoryMore;

  /// No description provided for @clientNoteTitle.
  ///
  /// In pt, this message translates to:
  /// **'Observação do salão'**
  String get clientNoteTitle;

  /// No description provided for @clientNoteHint.
  ///
  /// In pt, this message translates to:
  /// **'Só a equipe com acesso à ficha vê.'**
  String get clientNoteHint;

  /// No description provided for @clientNoteNotice.
  ///
  /// In pt, this message translates to:
  /// **'A cliente pode pedir uma cópia do que você escrever aqui. Não escreva dado de saúde: a ficha de saúde não é aqui.'**
  String get clientNoteNotice;

  /// No description provided for @clientNoteSave.
  ///
  /// In pt, this message translates to:
  /// **'Salvar'**
  String get clientNoteSave;

  /// No description provided for @clientNoteUndo.
  ///
  /// In pt, this message translates to:
  /// **'Desfazer'**
  String get clientNoteUndo;

  /// No description provided for @clientNoteSaving.
  ///
  /// In pt, this message translates to:
  /// **'Salvando'**
  String get clientNoteSaving;

  /// No description provided for @clientNoteSaved.
  ///
  /// In pt, this message translates to:
  /// **'Observação salva.'**
  String get clientNoteSaved;

  /// No description provided for @clientNoteTheirs.
  ///
  /// In pt, this message translates to:
  /// **'A versão dela'**
  String get clientNoteTheirs;

  /// No description provided for @clientNoteMine.
  ///
  /// In pt, this message translates to:
  /// **'O seu texto'**
  String get clientNoteMine;

  /// No description provided for @clientNoteKeepMine.
  ///
  /// In pt, this message translates to:
  /// **'Salvar o meu'**
  String get clientNoteKeepMine;

  /// No description provided for @clientNoteKeepTheirs.
  ///
  /// In pt, this message translates to:
  /// **'Ficar com o dela'**
  String get clientNoteKeepTheirs;

  /// No description provided for @clientNoteFailed.
  ///
  /// In pt, this message translates to:
  /// **'Não deu para salvar. O seu texto continua no campo.'**
  String get clientNoteFailed;

  /// No description provided for @clientNoteEmpty.
  ///
  /// In pt, this message translates to:
  /// **'Sem observação.'**
  String get clientNoteEmpty;

  /// No description provided for @clientEditContact.
  ///
  /// In pt, this message translates to:
  /// **'Corrigir nome e celular'**
  String get clientEditContact;

  /// No description provided for @clientEditSave.
  ///
  /// In pt, this message translates to:
  /// **'Salvar'**
  String get clientEditSave;

  /// No description provided for @clientEditCancel.
  ///
  /// In pt, this message translates to:
  /// **'Cancelar'**
  String get clientEditCancel;

  /// No description provided for @clientHasAppNotice.
  ///
  /// In pt, this message translates to:
  /// **'Nome e celular vêm da conta dela. Só ela muda, pelo app.'**
  String get clientHasAppNotice;

  /// No description provided for @clientAccountClosed.
  ///
  /// In pt, this message translates to:
  /// **'Cliente que excluiu a conta'**
  String get clientAccountClosed;

  /// No description provided for @clientAccountClosedNoContact.
  ///
  /// In pt, this message translates to:
  /// **'Sem contato'**
  String get clientAccountClosedNoContact;

  /// No description provided for @clientAccountClosedMessage.
  ///
  /// In pt, this message translates to:
  /// **'Os atendimentos feitos continuam nos números do salão, sem nome. Não dá para marcar nem escrever observação.'**
  String get clientAccountClosedMessage;

  /// No description provided for @clientNotFoundTitle.
  ///
  /// In pt, this message translates to:
  /// **'Não encontramos esta cliente'**
  String get clientNotFoundTitle;

  /// No description provided for @clientNotFoundMessage.
  ///
  /// In pt, this message translates to:
  /// **'Ela pode ter sido apagada, ou o link é de outro salão.'**
  String get clientNotFoundMessage;

  /// No description provided for @clientNotFoundAction.
  ///
  /// In pt, this message translates to:
  /// **'Ver a lista de clientes'**
  String get clientNotFoundAction;

  /// No description provided for @clientMergeAction.
  ///
  /// In pt, this message translates to:
  /// **'Juntar'**
  String get clientMergeAction;

  /// No description provided for @clientMergeDeadline.
  ///
  /// In pt, this message translates to:
  /// **'Ela tem 7 dias para responder. Se aceitar, o histórico vira um só e a observação do salão continua.'**
  String get clientMergeDeadline;

  /// No description provided for @clientMergeSubmit.
  ///
  /// In pt, this message translates to:
  /// **'Pedir para juntar'**
  String get clientMergeSubmit;

  /// No description provided for @clientMergeNotNow.
  ///
  /// In pt, this message translates to:
  /// **'Agora não'**
  String get clientMergeNotNow;

  /// No description provided for @clientMergeUnlinked.
  ///
  /// In pt, this message translates to:
  /// **'Ficha sem app'**
  String get clientMergeUnlinked;

  /// No description provided for @clientMergeLinked.
  ///
  /// In pt, this message translates to:
  /// **'Ficha com o app'**
  String get clientMergeLinked;

  /// No description provided for @clientErase.
  ///
  /// In pt, this message translates to:
  /// **'Apagar dados da cliente'**
  String get clientErase;

  /// No description provided for @clientEraseNote.
  ///
  /// In pt, this message translates to:
  /// **'Apagar a observação'**
  String get clientEraseNote;

  /// No description provided for @clientEraseGone.
  ///
  /// In pt, this message translates to:
  /// **'Somem agora: nome, celular e observação.'**
  String get clientEraseGone;

  /// No description provided for @clientEraseKept.
  ///
  /// In pt, this message translates to:
  /// **'Os atendimentos feitos continuam nos números do salão, sem nome.'**
  String get clientEraseKept;

  /// No description provided for @clientEraseIrreversible.
  ///
  /// In pt, this message translates to:
  /// **'Não dá para desfazer.'**
  String get clientEraseIrreversible;

  /// No description provided for @clientEraseKeep.
  ///
  /// In pt, this message translates to:
  /// **'Manter a ficha'**
  String get clientEraseKeep;

  /// No description provided for @clientErased.
  ///
  /// In pt, this message translates to:
  /// **'Dados apagados.'**
  String get clientErased;

  /// No description provided for @clientDialogClose.
  ///
  /// In pt, this message translates to:
  /// **'Fechar'**
  String get clientDialogClose;

  /// No description provided for @clientStatusTag.
  ///
  /// In pt, this message translates to:
  /// **'Situação'**
  String get clientStatusTag;

  /// No description provided for @clientsOpenSemantic.
  ///
  /// In pt, this message translates to:
  /// **'Abrir a ficha de {name}'**
  String clientsOpenSemantic(String name);

  /// No description provided for @clientSince.
  ///
  /// In pt, this message translates to:
  /// **'Cliente desde {date}'**
  String clientSince(String date);

  /// No description provided for @clientStatCompleted.
  ///
  /// In pt, this message translates to:
  /// **'{count, plural, =1{atendimento concluído} other{atendimentos concluídos}}'**
  String clientStatCompleted(int count);

  /// No description provided for @clientStatNoShow.
  ///
  /// In pt, this message translates to:
  /// **'{count, plural, =1{falta} other{faltas}}'**
  String clientStatNoShow(int count);

  /// No description provided for @clientStatCancelledByClient.
  ///
  /// In pt, this message translates to:
  /// **'{count, plural, =1{cancelou} other{cancelou}}'**
  String clientStatCancelledByClient(int count);

  /// No description provided for @clientStatCancelledBySalon.
  ///
  /// In pt, this message translates to:
  /// **'{count, plural, =1{cancelado pelo salão} other{cancelados pelo salão}}'**
  String clientStatCancelledBySalon(int count);

  /// No description provided for @clientNoteCount.
  ///
  /// In pt, this message translates to:
  /// **'{count}/500'**
  String clientNoteCount(int count);

  /// No description provided for @clientNoteTooLong.
  ///
  /// In pt, this message translates to:
  /// **'Passou de 500 letras. Tire {extra}.'**
  String clientNoteTooLong(int extra);

  /// No description provided for @clientNoteChanged.
  ///
  /// In pt, this message translates to:
  /// **'{name} mudou esta observação enquanto você escrevia.'**
  String clientNoteChanged(String name);

  /// No description provided for @clientNoteLastChange.
  ///
  /// In pt, this message translates to:
  /// **'Mudou por último: {name}, {when}'**
  String clientNoteLastChange(String name, String when);

  /// No description provided for @clientPhoneInUse.
  ///
  /// In pt, this message translates to:
  /// **'Este celular já está na ficha de {name}.'**
  String clientPhoneInUse(String name);

  /// No description provided for @clientMergeBanner.
  ///
  /// In pt, this message translates to:
  /// **'{name} tem o app e o mesmo celular. Se ela aceitar, o histórico vira um só.'**
  String clientMergeBanner(String name);

  /// No description provided for @clientMergePending.
  ///
  /// In pt, this message translates to:
  /// **'Aguardando a cliente até {date}'**
  String clientMergePending(String date);

  /// No description provided for @clientMergeDeclined.
  ///
  /// In pt, this message translates to:
  /// **'A cliente não aceitou. Você pode pedir de novo a partir de {date}.'**
  String clientMergeDeclined(String date);

  /// No description provided for @clientMergeTitle.
  ///
  /// In pt, this message translates to:
  /// **'Juntar as fichas de {name}?'**
  String clientMergeTitle(String name);

  /// No description provided for @clientMergeConfirm.
  ///
  /// In pt, this message translates to:
  /// **'{name} vai receber no app um pedido para juntar {visits} e {upcoming}. Nada muda até ela aceitar.'**
  String clientMergeConfirm(String name, String visits, String upcoming);

  /// No description provided for @clientMergeVisits.
  ///
  /// In pt, this message translates to:
  /// **'{count, plural, =1{1 atendimento} other{{count} atendimentos}}'**
  String clientMergeVisits(int count);

  /// No description provided for @clientMergeUpcoming.
  ///
  /// In pt, this message translates to:
  /// **'{count, plural, =0{nenhum horário marcado} =1{1 horário marcado} other{{count} horários marcados}}'**
  String clientMergeUpcoming(int count);

  /// No description provided for @clientEraseTitle.
  ///
  /// In pt, this message translates to:
  /// **'Apagar os dados de {name}?'**
  String clientEraseTitle(String name);

  /// No description provided for @clientEraseUpcoming.
  ///
  /// In pt, this message translates to:
  /// **'{count, plural, =0{Nenhum horário marcado será cancelado.} =1{1 horário marcado será cancelado pelo salão.} other{{count} horários marcados serão cancelados pelo salão.}}'**
  String clientEraseUpcoming(int count);

  /// No description provided for @clientEraseSubmit.
  ///
  /// In pt, this message translates to:
  /// **'{count, plural, =0{Apagar dados} =1{Apagar dados e cancelar 1 horário} other{Apagar dados e cancelar {count} horários}}'**
  String clientEraseSubmit(int count);

  /// No description provided for @clientHistoryLine.
  ///
  /// In pt, this message translates to:
  /// **'{services} · com {staff}'**
  String clientHistoryLine(String services, String staff);

  /// No description provided for @rescheduleTitle.
  ///
  /// In pt, this message translates to:
  /// **'Remarcar horário'**
  String get rescheduleTitle;

  /// No description provided for @rescheduleServiceUnavailable.
  ///
  /// In pt, this message translates to:
  /// **'Ninguém da equipe faz este serviço agora. Escolha outro serviço ou ative uma profissional em Equipe.'**
  String get rescheduleServiceUnavailable;

  /// No description provided for @rescheduleServicesFixed.
  ///
  /// In pt, this message translates to:
  /// **'Para trocar o serviço, cancele e marque de novo.'**
  String get rescheduleServicesFixed;

  /// No description provided for @rescheduleDayAndTime.
  ///
  /// In pt, this message translates to:
  /// **'Dia e hora'**
  String get rescheduleDayAndTime;

  /// No description provided for @rescheduleBefore.
  ///
  /// In pt, this message translates to:
  /// **'Antes'**
  String get rescheduleBefore;

  /// No description provided for @rescheduleAfter.
  ///
  /// In pt, this message translates to:
  /// **'Agora'**
  String get rescheduleAfter;

  /// No description provided for @rescheduleStarted.
  ///
  /// In pt, this message translates to:
  /// **'Este horário já começou'**
  String get rescheduleStarted;

  /// No description provided for @rescheduleCancelled.
  ///
  /// In pt, this message translates to:
  /// **'Este horário foi cancelado'**
  String get rescheduleCancelled;

  /// No description provided for @rescheduleClosed.
  ///
  /// In pt, this message translates to:
  /// **'Este horário já foi fechado'**
  String get rescheduleClosed;

  /// No description provided for @rescheduleNotAllowed.
  ///
  /// In pt, this message translates to:
  /// **'Você não pode remarcar este horário'**
  String get rescheduleNotAllowed;

  /// No description provided for @rescheduleUnavailableMessage.
  ///
  /// In pt, this message translates to:
  /// **'Veja o detalhe para saber o que aconteceu.'**
  String get rescheduleUnavailableMessage;

  /// No description provided for @rescheduleSeeDetail.
  ///
  /// In pt, this message translates to:
  /// **'Ver o detalhe'**
  String get rescheduleSeeDetail;

  /// No description provided for @rescheduleDone.
  ///
  /// In pt, this message translates to:
  /// **'Horário remarcado.'**
  String get rescheduleDone;

  /// No description provided for @rescheduleConfirmYes.
  ///
  /// In pt, this message translates to:
  /// **'Remarcar mesmo assim'**
  String get rescheduleConfirmYes;

  /// No description provided for @rescheduleBackToDetail.
  ///
  /// In pt, this message translates to:
  /// **'Voltar ao detalhe'**
  String get rescheduleBackToDetail;

  /// No description provided for @rescheduleLoading.
  ///
  /// In pt, this message translates to:
  /// **'Carregando o horário'**
  String get rescheduleLoading;

  /// No description provided for @rescheduleServiceLocked.
  ///
  /// In pt, this message translates to:
  /// **'O serviço fica o mesmo'**
  String get rescheduleServiceLocked;

  /// No description provided for @rescheduleNotice.
  ///
  /// In pt, this message translates to:
  /// **'{name} recebe o aviso \"Seu horário mudou\".'**
  String rescheduleNotice(String name);

  /// No description provided for @rescheduleMoment.
  ///
  /// In pt, this message translates to:
  /// **'{day}, {start} · {staff}'**
  String rescheduleMoment(String day, String start, String staff);

  /// Hidden link, first stop of the keyboard, that takes the focus past the menus (FR-041).
  ///
  /// In pt, this message translates to:
  /// **'Pular para o conteúdo'**
  String get skipToContent;

  /// Spec 010 block. NGW-38: the open build is older than the minimum (client_outdated, FR-040).
  ///
  /// In pt, this message translates to:
  /// **'Atualizando antes de continuar'**
  String get panelUpdatingTitle;

  /// No description provided for @panelUpdatingMessage.
  ///
  /// In pt, this message translates to:
  /// **'Esta versão não funciona mais. O que você digitou fica guardado e volta depois.'**
  String get panelUpdatingMessage;

  /// No description provided for @panelUpdatingProgress.
  ///
  /// In pt, this message translates to:
  /// **'Atualizando'**
  String get panelUpdatingProgress;

  /// No description provided for @panelUpdateNow.
  ///
  /// In pt, this message translates to:
  /// **'Atualizar agora'**
  String get panelUpdateNow;

  /// No description provided for @bannerOfflineLead.
  ///
  /// In pt, this message translates to:
  /// **'Sem internet.'**
  String get bannerOfflineLead;

  /// No description provided for @bannerOfflineMessage.
  ///
  /// In pt, this message translates to:
  /// **'A agenda volta quando a conexão voltar.'**
  String get bannerOfflineMessage;

  /// No description provided for @bannerRetry.
  ///
  /// In pt, this message translates to:
  /// **'Tentar de novo'**
  String get bannerRetry;

  /// No description provided for @bannerVersionLead.
  ///
  /// In pt, this message translates to:
  /// **'Nova versão do Horélia Negócios.'**
  String get bannerVersionLead;

  /// No description provided for @bannerVersionMessage.
  ///
  /// In pt, this message translates to:
  /// **'Atualize quando terminar o que está fazendo.'**
  String get bannerVersionMessage;

  /// No description provided for @bannerVersionAction.
  ///
  /// In pt, this message translates to:
  /// **'Atualizar'**
  String get bannerVersionAction;

  /// No description provided for @bannerUpdatingLead.
  ///
  /// In pt, this message translates to:
  /// **'Atualizando.'**
  String get bannerUpdatingLead;

  /// No description provided for @bannerUpdatingMessage.
  ///
  /// In pt, this message translates to:
  /// **'Volta em instantes, no mesmo lugar.'**
  String get bannerUpdatingMessage;

  /// No description provided for @bannerSuspendedLead.
  ///
  /// In pt, this message translates to:
  /// **'O salão está suspenso pela Horélia.'**
  String get bannerSuspendedLead;

  /// No description provided for @bannerSuspendedReason.
  ///
  /// In pt, this message translates to:
  /// **'Motivo: {reason}.'**
  String bannerSuspendedReason(String reason);

  /// No description provided for @bannerSuspendedMessage.
  ///
  /// In pt, this message translates to:
  /// **'A agenda e os horários marcados seguem.'**
  String get bannerSuspendedMessage;

  /// No description provided for @bannerClosedLead.
  ///
  /// In pt, this message translates to:
  /// **'Salão encerrado: só consulta.'**
  String get bannerClosedLead;

  /// No description provided for @bannerClosedMessage.
  ///
  /// In pt, this message translates to:
  /// **'Nada daqui pode ser mudado.'**
  String get bannerClosedMessage;

  /// No description provided for @bannerTrialEndingLead.
  ///
  /// In pt, this message translates to:
  /// **'{days, plural, =1{Falta 1 dia do teste grátis} other{Faltam {days} dias do teste grátis}}'**
  String bannerTrialEndingLead(int days);

  /// No description provided for @bannerTrialEndingMessage.
  ///
  /// In pt, this message translates to:
  /// **'(até {date}). A Horélia vai combinar o plano com você.'**
  String bannerTrialEndingMessage(String date);

  /// No description provided for @bannerTrialSummary.
  ///
  /// In pt, this message translates to:
  /// **'Ver o resumo'**
  String get bannerTrialSummary;

  /// No description provided for @bannerTrialEndedLead.
  ///
  /// In pt, this message translates to:
  /// **'O seu teste acabou.'**
  String get bannerTrialEndedLead;

  /// No description provided for @bannerTrialEndedMessage.
  ///
  /// In pt, this message translates to:
  /// **'A Horélia vai falar com você para ativar o plano. Tudo segue funcionando.'**
  String get bannerTrialEndedMessage;

  /// No description provided for @bannerSharedLead.
  ///
  /// In pt, this message translates to:
  /// **'Computador do salão.'**
  String get bannerSharedLead;

  /// No description provided for @bannerSharedMessage.
  ///
  /// In pt, this message translates to:
  /// **'A sessão termina ao fechar esta aba ou em 8 horas.'**
  String get bannerSharedMessage;

  /// No description provided for @bannerSwitchPerson.
  ///
  /// In pt, this message translates to:
  /// **'Trocar de pessoa'**
  String get bannerSwitchPerson;

  /// No description provided for @bannersLabel.
  ///
  /// In pt, this message translates to:
  /// **'Avisos do painel'**
  String get bannersLabel;

  /// No description provided for @offlineTitle.
  ///
  /// In pt, this message translates to:
  /// **'Você está sem internet'**
  String get offlineTitle;

  /// No description provided for @offlineMessage.
  ///
  /// In pt, this message translates to:
  /// **'Não mostramos uma agenda velha como se fosse a de agora.'**
  String get offlineMessage;

  /// No description provided for @sessionEndedTitle.
  ///
  /// In pt, this message translates to:
  /// **'A sua sessão terminou'**
  String get sessionEndedTitle;

  /// No description provided for @sessionEndedMessage.
  ///
  /// In pt, this message translates to:
  /// **'Computador do salão: passaram 8 horas, ou alguém usou \"Sair de todos os lugares\". Entre de novo.'**
  String get sessionEndedMessage;

  /// No description provided for @contactHorelia.
  ///
  /// In pt, this message translates to:
  /// **'Falar com a Horélia'**
  String get contactHorelia;

  /// No description provided for @contactHoreliaWhatsapp.
  ///
  /// In pt, this message translates to:
  /// **'WhatsApp da Horélia'**
  String get contactHoreliaWhatsapp;

  /// No description provided for @contactHoreliaEmail.
  ///
  /// In pt, this message translates to:
  /// **'E-mail da Horélia'**
  String get contactHoreliaEmail;

  /// No description provided for @signInFromInvite.
  ///
  /// In pt, this message translates to:
  /// **'Entre com o e-mail do convite. Depois do código, você volta para o convite.'**
  String get signInFromInvite;

  /// No description provided for @signInSharedDevice.
  ///
  /// In pt, this message translates to:
  /// **'Este é o computador do salão'**
  String get signInSharedDevice;

  /// No description provided for @signInSharedDeviceHint.
  ///
  /// In pt, this message translates to:
  /// **'A sessão termina ao fechar a aba ou em 8 horas, e nada fica guardado.'**
  String get signInSharedDeviceHint;

  /// No description provided for @humanCheckLabel.
  ///
  /// In pt, this message translates to:
  /// **'Verificação de segurança'**
  String get humanCheckLabel;

  /// No description provided for @humanCheckRunning.
  ///
  /// In pt, this message translates to:
  /// **'Conferindo que é uma pessoa'**
  String get humanCheckRunning;

  /// No description provided for @humanCheckDone.
  ///
  /// In pt, this message translates to:
  /// **'Pronto, conferido'**
  String get humanCheckDone;

  /// No description provided for @humanCheckChallenge.
  ///
  /// In pt, this message translates to:
  /// **'Depois da verificação, o código sai sozinho.'**
  String get humanCheckChallenge;

  /// No description provided for @humanCheckFailedLead.
  ///
  /// In pt, this message translates to:
  /// **'Não conseguimos confirmar agora.'**
  String get humanCheckFailedLead;

  /// No description provided for @humanCheckFailedMessage.
  ///
  /// In pt, this message translates to:
  /// **'Tente de novo em instantes.'**
  String get humanCheckFailedMessage;

  /// No description provided for @signInBeta.
  ///
  /// In pt, this message translates to:
  /// **'O Horélia Negócios é só para convidados no beta. Quer o seu salão aqui?'**
  String get signInBeta;

  /// No description provided for @establishmentsTagDraft.
  ///
  /// In pt, this message translates to:
  /// **'Rascunho'**
  String get establishmentsTagDraft;

  /// No description provided for @establishmentsTagReview.
  ///
  /// In pt, this message translates to:
  /// **'Em análise'**
  String get establishmentsTagReview;

  /// No description provided for @establishmentsTagSuspended.
  ///
  /// In pt, this message translates to:
  /// **'Suspenso'**
  String get establishmentsTagSuspended;

  /// No description provided for @establishmentsTagClosed.
  ///
  /// In pt, this message translates to:
  /// **'Encerrado'**
  String get establishmentsTagClosed;

  /// No description provided for @establishmentsTagSecondStep.
  ///
  /// In pt, this message translates to:
  /// **'Pede o segundo passo'**
  String get establishmentsTagSecondStep;

  /// No description provided for @establishmentsOwnerInvitation.
  ///
  /// In pt, this message translates to:
  /// **'A Horélia convidou você para ser a dona. Vale até {date}.'**
  String establishmentsOwnerInvitation(String date);

  /// No description provided for @establishmentsInvitationsTitle.
  ///
  /// In pt, this message translates to:
  /// **'Convite para você'**
  String get establishmentsInvitationsTitle;

  /// No description provided for @establishmentsOpenInvitation.
  ///
  /// In pt, this message translates to:
  /// **'Abrir'**
  String get establishmentsOpenInvitation;

  /// No description provided for @establishmentsBetaTitle.
  ///
  /// In pt, this message translates to:
  /// **'O Horélia Negócios é só para convidados'**
  String get establishmentsBetaTitle;

  /// No description provided for @establishmentsBetaMessage.
  ///
  /// In pt, this message translates to:
  /// **'No beta, os salões entram a convite da Horélia. Este e-mail ainda não tem convite nem salão.'**
  String get establishmentsBetaMessage;

  /// No description provided for @establishmentsOtherEmail.
  ///
  /// In pt, this message translates to:
  /// **'Entrar com outro e-mail'**
  String get establishmentsOtherEmail;

  /// No description provided for @inviteOverline.
  ///
  /// In pt, this message translates to:
  /// **'Convite'**
  String get inviteOverline;

  /// No description provided for @inviteOwnerLead.
  ///
  /// In pt, this message translates to:
  /// **'A Horélia convidou você para ser a dona de {salon}.'**
  String inviteOwnerLead(String salon);

  /// No description provided for @inviteTeamLead.
  ///
  /// In pt, this message translates to:
  /// **'{name} convidou você para a equipe de {salon} como {role}.'**
  String inviteTeamLead(String name, String salon, String role);

  /// No description provided for @inviteTeamLeadAnonymous.
  ///
  /// In pt, this message translates to:
  /// **'Você foi convidada para a equipe de {salon} como {role}.'**
  String inviteTeamLeadAnonymous(String salon, String role);

  /// No description provided for @roleWordOwner.
  ///
  /// In pt, this message translates to:
  /// **'dona'**
  String get roleWordOwner;

  /// No description provided for @roleWordManager.
  ///
  /// In pt, this message translates to:
  /// **'gerência e recepção'**
  String get roleWordManager;

  /// No description provided for @roleWordProfessional.
  ///
  /// In pt, this message translates to:
  /// **'profissional'**
  String get roleWordProfessional;

  /// No description provided for @inviteOwnerDoes1.
  ///
  /// In pt, this message translates to:
  /// **'Você cuida do cadastro do salão e envia para a Horélia analisar.'**
  String get inviteOwnerDoes1;

  /// No description provided for @inviteOwnerDoes2.
  ///
  /// In pt, this message translates to:
  /// **'Você convida a equipe e decide o que cada pessoa vê.'**
  String get inviteOwnerDoes2;

  /// No description provided for @inviteOwnerDoes3.
  ///
  /// In pt, this message translates to:
  /// **'Você vê os dados de todas as clientes do salão.'**
  String get inviteOwnerDoes3;

  /// No description provided for @inviteManagerDoes1.
  ///
  /// In pt, this message translates to:
  /// **'Você vê a agenda de todas as profissionais e marca para as clientes.'**
  String get inviteManagerDoes1;

  /// No description provided for @inviteManagerDoes2.
  ///
  /// In pt, this message translates to:
  /// **'Você cuida das clientes e da recepção do salão.'**
  String get inviteManagerDoes2;

  /// No description provided for @inviteProDoes1.
  ///
  /// In pt, this message translates to:
  /// **'Você vê a sua agenda e os horários marcados com você.'**
  String get inviteProDoes1;

  /// No description provided for @inviteProDoes2.
  ///
  /// In pt, this message translates to:
  /// **'Você edita o seu perfil e lança as suas folgas.'**
  String get inviteProDoes2;

  /// No description provided for @inviteValidUntil.
  ///
  /// In pt, this message translates to:
  /// **'Vale até {date}'**
  String inviteValidUntil(String date);

  /// No description provided for @inviteOnlyFor.
  ///
  /// In pt, this message translates to:
  /// **'Só para {email}'**
  String inviteOnlyFor(String email);

  /// No description provided for @inviteAccept.
  ///
  /// In pt, this message translates to:
  /// **'Aceitar convite'**
  String get inviteAccept;

  /// No description provided for @inviteAccepting.
  ///
  /// In pt, this message translates to:
  /// **'Aceitando'**
  String get inviteAccepting;

  /// No description provided for @inviteNotNow.
  ///
  /// In pt, this message translates to:
  /// **'Agora não'**
  String get inviteNotNow;

  /// No description provided for @inviteNotYou.
  ///
  /// In pt, this message translates to:
  /// **'Não é você?'**
  String get inviteNotYou;

  /// No description provided for @inviteSwitchEmail.
  ///
  /// In pt, this message translates to:
  /// **'Sair e entrar com outro e-mail'**
  String get inviteSwitchEmail;

  /// No description provided for @inviteExpiredTitle.
  ///
  /// In pt, this message translates to:
  /// **'Este convite não vale mais'**
  String get inviteExpiredTitle;

  /// No description provided for @inviteExpiredMessage.
  ///
  /// In pt, this message translates to:
  /// **'O convite de {salon} venceu. Peça um novo a quem convidou.'**
  String inviteExpiredMessage(String salon);

  /// No description provided for @inviteCancelledTitle.
  ///
  /// In pt, this message translates to:
  /// **'Este convite foi cancelado'**
  String get inviteCancelledTitle;

  /// No description provided for @inviteCancelledMessage.
  ///
  /// In pt, this message translates to:
  /// **'Quem convidou cancelou este convite. Se foi engano, peça um novo.'**
  String get inviteCancelledMessage;

  /// No description provided for @inviteUsedTitle.
  ///
  /// In pt, this message translates to:
  /// **'Este convite já foi usado'**
  String get inviteUsedTitle;

  /// No description provided for @inviteUsedMemberMessage.
  ///
  /// In pt, this message translates to:
  /// **'Você já faz parte de {salon}.'**
  String inviteUsedMemberMessage(String salon);

  /// No description provided for @inviteUsedMessage.
  ///
  /// In pt, this message translates to:
  /// **'O convite de {salon} já foi aceito.'**
  String inviteUsedMessage(String salon);

  /// No description provided for @inviteGoToSalon.
  ///
  /// In pt, this message translates to:
  /// **'Ir para o salão'**
  String get inviteGoToSalon;

  /// No description provided for @inviteOtherEmailTitle.
  ///
  /// In pt, this message translates to:
  /// **'Este convite é para outro e-mail'**
  String get inviteOtherEmailTitle;

  /// No description provided for @inviteOtherEmailMessage.
  ///
  /// In pt, this message translates to:
  /// **'Ele foi enviado para {email}.'**
  String inviteOtherEmailMessage(String email);

  /// No description provided for @inviteSwitchEmailButton.
  ///
  /// In pt, this message translates to:
  /// **'Trocar de e-mail'**
  String get inviteSwitchEmailButton;

  /// No description provided for @inviteClosedTitle.
  ///
  /// In pt, this message translates to:
  /// **'Este salão foi encerrado'**
  String get inviteClosedTitle;

  /// No description provided for @inviteClosedMessage.
  ///
  /// In pt, this message translates to:
  /// **'{salon} não usa mais o Horélia Negócios. O convite não vale mais.'**
  String inviteClosedMessage(String salon);

  /// No description provided for @inviteWaitingTitle.
  ///
  /// In pt, this message translates to:
  /// **'Aguardando a dona confirmar'**
  String get inviteWaitingTitle;

  /// No description provided for @inviteWaitingMessage.
  ///
  /// In pt, this message translates to:
  /// **'Você aceitou pelo link. Quando a dona confirmar, {salon} aparece na sua escolha de salão. Avisamos por e-mail.'**
  String inviteWaitingMessage(String salon);

  /// No description provided for @inviteNotFoundTitle.
  ///
  /// In pt, this message translates to:
  /// **'Não encontramos este convite'**
  String get inviteNotFoundTitle;

  /// No description provided for @inviteNotFoundMessage.
  ///
  /// In pt, this message translates to:
  /// **'O link pode estar incompleto. Abra de novo pelo e-mail ou peça outro.'**
  String get inviteNotFoundMessage;

  /// No description provided for @inviteChooseSalon.
  ///
  /// In pt, this message translates to:
  /// **'Escolher o salão'**
  String get inviteChooseSalon;

  /// No description provided for @inviteOfflineTitle.
  ///
  /// In pt, this message translates to:
  /// **'Você está sem conexão'**
  String get inviteOfflineTitle;

  /// No description provided for @inviteOfflineMessage.
  ///
  /// In pt, this message translates to:
  /// **'O convite continua valendo. Abra de novo quando a internet voltar.'**
  String get inviteOfflineMessage;

  /// No description provided for @inviteLoading.
  ///
  /// In pt, this message translates to:
  /// **'Carregando o convite'**
  String get inviteLoading;

  /// No description provided for @termsTitleFirst.
  ///
  /// In pt, this message translates to:
  /// **'Antes de começar'**
  String get termsTitleFirst;

  /// No description provided for @termsMessageOwner.
  ///
  /// In pt, this message translates to:
  /// **'Como dona de {salon}, você aceita os termos do estabelecimento e a política de privacidade.'**
  String termsMessageOwner(String salon);

  /// No description provided for @termsTitleNew.
  ///
  /// In pt, this message translates to:
  /// **'Os termos mudaram'**
  String get termsTitleNew;

  /// No description provided for @termsMessageNew.
  ///
  /// In pt, this message translates to:
  /// **'Leia o que mudou e aceite para continuar.'**
  String get termsMessageNew;

  /// No description provided for @termsChangedTitle.
  ///
  /// In pt, this message translates to:
  /// **'O que mudou'**
  String get termsChangedTitle;

  /// No description provided for @termsEstablishmentDoc.
  ///
  /// In pt, this message translates to:
  /// **'Termos de uso do estabelecimento'**
  String get termsEstablishmentDoc;

  /// No description provided for @termsVersion.
  ///
  /// In pt, this message translates to:
  /// **'Versão {version}'**
  String termsVersion(String version);

  /// No description provided for @termsPrivacyDoc.
  ///
  /// In pt, this message translates to:
  /// **'Política de privacidade'**
  String get termsPrivacyDoc;

  /// No description provided for @termsPrivacyHint.
  ///
  /// In pt, this message translates to:
  /// **'O que a Horélia faz com os dados do salão e das clientes'**
  String get termsPrivacyHint;

  /// No description provided for @termsOwnerCheck.
  ///
  /// In pt, this message translates to:
  /// **'Li e aceito os termos do estabelecimento e a política de privacidade em nome de {salon}.'**
  String termsOwnerCheck(String salon);

  /// No description provided for @termsAccept.
  ///
  /// In pt, this message translates to:
  /// **'Aceitar e continuar'**
  String get termsAccept;

  /// No description provided for @termsAccepting.
  ///
  /// In pt, this message translates to:
  /// **'Aceitando'**
  String get termsAccepting;

  /// No description provided for @termsRecord.
  ///
  /// In pt, this message translates to:
  /// **'Guardamos a versão, o dia e quem aceitou.'**
  String get termsRecord;

  /// No description provided for @termsOutdated.
  ///
  /// In pt, this message translates to:
  /// **'Os termos mudaram enquanto você lia. Mostramos a versão nova; leia e aceite de novo.'**
  String get termsOutdated;

  /// No description provided for @termsFailed.
  ///
  /// In pt, this message translates to:
  /// **'Não deu para registrar o aceite. Nada mudou. Tente de novo.'**
  String get termsFailed;

  /// No description provided for @termsTeamOverline.
  ///
  /// In pt, this message translates to:
  /// **'Equipe'**
  String get termsTeamOverline;

  /// No description provided for @termsTeamTitle.
  ///
  /// In pt, this message translates to:
  /// **'Termos da sua conta'**
  String get termsTeamTitle;

  /// No description provided for @termsTeamMessage.
  ///
  /// In pt, this message translates to:
  /// **'São os mesmos do app da Horélia. Você aceita uma vez por versão.'**
  String get termsTeamMessage;

  /// No description provided for @termsTeamCheck.
  ///
  /// In pt, this message translates to:
  /// **'Li e aceito os termos de uso e a política de privacidade.'**
  String get termsTeamCheck;

  /// No description provided for @termsTeamTerms.
  ///
  /// In pt, this message translates to:
  /// **'Termos de uso'**
  String get termsTeamTerms;

  /// No description provided for @termsContinue.
  ///
  /// In pt, this message translates to:
  /// **'Continuar'**
  String get termsContinue;

  /// No description provided for @termsOpensOutside.
  ///
  /// In pt, this message translates to:
  /// **'{document}, abre em outra aba'**
  String termsOpensOutside(String document);

  /// No description provided for @secondStepEnrollOverline.
  ///
  /// In pt, this message translates to:
  /// **'Segundo passo · 1 de 2'**
  String get secondStepEnrollOverline;

  /// No description provided for @secondStepCodesOverline.
  ///
  /// In pt, this message translates to:
  /// **'Segundo passo · 2 de 2'**
  String get secondStepCodesOverline;

  /// No description provided for @secondStepEnrollTitle.
  ///
  /// In pt, this message translates to:
  /// **'Proteja a entrada no salão'**
  String get secondStepEnrollTitle;

  /// No description provided for @secondStepWhy.
  ///
  /// In pt, this message translates to:
  /// **'Você vê os dados de todas as suas clientes. Um segundo passo na entrada protege esses dados.'**
  String get secondStepWhy;

  /// No description provided for @secondStepWhyPro.
  ///
  /// In pt, this message translates to:
  /// **'Um código do celular na entrada protege a sua conta.'**
  String get secondStepWhyPro;

  /// No description provided for @secondStepStep1Title.
  ///
  /// In pt, this message translates to:
  /// **'Abra um app autenticador no celular'**
  String get secondStepStep1Title;

  /// No description provided for @secondStepStep1Hint.
  ///
  /// In pt, this message translates to:
  /// **'Qualquer um serve: o do Google, o da Microsoft ou o que você já usa.'**
  String get secondStepStep1Hint;

  /// No description provided for @secondStepStep2Title.
  ///
  /// In pt, this message translates to:
  /// **'Leia o código QR com o app'**
  String get secondStepStep2Title;

  /// No description provided for @secondStepStep2Hint.
  ///
  /// In pt, this message translates to:
  /// **'Sem câmera? Digite a chave no app.'**
  String get secondStepStep2Hint;

  /// No description provided for @secondStepStep3Title.
  ///
  /// In pt, this message translates to:
  /// **'Digite o código de 6 números que aparece no app'**
  String get secondStepStep3Title;

  /// No description provided for @secondStepStep3Hint.
  ///
  /// In pt, this message translates to:
  /// **'Ele muda a cada 30 segundos.'**
  String get secondStepStep3Hint;

  /// No description provided for @secondStepKeyLabel.
  ///
  /// In pt, this message translates to:
  /// **'Chave para digitar no app'**
  String get secondStepKeyLabel;

  /// No description provided for @secondStepQrLabel.
  ///
  /// In pt, this message translates to:
  /// **'Código QR para o app autenticador'**
  String get secondStepQrLabel;

  /// No description provided for @secondStepCopy.
  ///
  /// In pt, this message translates to:
  /// **'Copiar'**
  String get secondStepCopy;

  /// No description provided for @secondStepCopied.
  ///
  /// In pt, this message translates to:
  /// **'Copiado'**
  String get secondStepCopied;

  /// No description provided for @secondStepConfirm.
  ///
  /// In pt, this message translates to:
  /// **'Confirmar'**
  String get secondStepConfirm;

  /// No description provided for @secondStepConfirming.
  ///
  /// In pt, this message translates to:
  /// **'Conferindo'**
  String get secondStepConfirming;

  /// No description provided for @secondStepRequiredNote.
  ///
  /// In pt, this message translates to:
  /// **'Sem o segundo passo, o salão não abre para dona e gerência.'**
  String get secondStepRequiredNote;

  /// No description provided for @secondStepCodeLabel.
  ///
  /// In pt, this message translates to:
  /// **'Código de 6 números'**
  String get secondStepCodeLabel;

  /// No description provided for @secondStepCodesTitle.
  ///
  /// In pt, this message translates to:
  /// **'Guarde os códigos de recuperação'**
  String get secondStepCodesTitle;

  /// No description provided for @secondStepCodesMessage.
  ///
  /// In pt, this message translates to:
  /// **'Se perder o celular, cada código abre a entrada uma vez. Eles aparecem só agora.'**
  String get secondStepCodesMessage;

  /// No description provided for @secondStepCodesLabel.
  ///
  /// In pt, this message translates to:
  /// **'10 códigos de recuperação'**
  String get secondStepCodesLabel;

  /// No description provided for @secondStepDownload.
  ///
  /// In pt, this message translates to:
  /// **'Baixar'**
  String get secondStepDownload;

  /// No description provided for @secondStepCodesWarning.
  ///
  /// In pt, this message translates to:
  /// **'Guarde num lugar só seu, fora deste computador. A Horélia não consegue ver estes códigos depois.'**
  String get secondStepCodesWarning;

  /// No description provided for @secondStepCodesSaved.
  ///
  /// In pt, this message translates to:
  /// **'Guardei os códigos'**
  String get secondStepCodesSaved;

  /// No description provided for @secondStepCodesDone.
  ///
  /// In pt, this message translates to:
  /// **'Abrir o salão'**
  String get secondStepCodesDone;

  /// No description provided for @secondStepVerifyTitle.
  ///
  /// In pt, this message translates to:
  /// **'Segundo passo'**
  String get secondStepVerifyTitle;

  /// No description provided for @secondStepVerifyMessage.
  ///
  /// In pt, this message translates to:
  /// **'Digite o código de 6 números do app autenticador.'**
  String get secondStepVerifyMessage;

  /// No description provided for @secondStepVerifyAgain.
  ///
  /// In pt, this message translates to:
  /// **'Pedimos de novo em cada navegador novo e a cada 30 dias.'**
  String get secondStepVerifyAgain;

  /// No description provided for @secondStepUseRecovery.
  ///
  /// In pt, this message translates to:
  /// **'Usar um código de recuperação'**
  String get secondStepUseRecovery;

  /// No description provided for @secondStepUseApp.
  ///
  /// In pt, this message translates to:
  /// **'Usar o código do app'**
  String get secondStepUseApp;

  /// No description provided for @secondStepLostAll.
  ///
  /// In pt, this message translates to:
  /// **'Perdi o celular e os códigos'**
  String get secondStepLostAll;

  /// No description provided for @secondStepWrongCode.
  ///
  /// In pt, this message translates to:
  /// **'Código errado. Confira o app e digite de novo.'**
  String get secondStepWrongCode;

  /// No description provided for @secondStepLockedTitle.
  ///
  /// In pt, this message translates to:
  /// **'Muitas tentativas'**
  String get secondStepLockedTitle;

  /// No description provided for @secondStepLockedMessage.
  ///
  /// In pt, this message translates to:
  /// **'Por segurança, novas tentativas voltam às {time}.'**
  String secondStepLockedMessage(String time);

  /// No description provided for @secondStepRecoveryTitle.
  ///
  /// In pt, this message translates to:
  /// **'Código de recuperação'**
  String get secondStepRecoveryTitle;

  /// No description provided for @secondStepRecoveryLabel.
  ///
  /// In pt, this message translates to:
  /// **'Um dos 10 códigos'**
  String get secondStepRecoveryLabel;

  /// No description provided for @secondStepRecoveryEnter.
  ///
  /// In pt, this message translates to:
  /// **'Entrar'**
  String get secondStepRecoveryEnter;

  /// No description provided for @secondStepRecoveryWrong.
  ///
  /// In pt, this message translates to:
  /// **'Este código de recuperação não confere ou já foi usado.'**
  String get secondStepRecoveryWrong;

  /// No description provided for @secondStepRecoveryUsedTitle.
  ///
  /// In pt, this message translates to:
  /// **'Você entrou com um código de recuperação'**
  String get secondStepRecoveryUsedTitle;

  /// No description provided for @secondStepRecoveryUsedMessage.
  ///
  /// In pt, this message translates to:
  /// **'Esse código não vale mais. Se trocou de celular, crie o segundo passo de novo.'**
  String get secondStepRecoveryUsedMessage;

  /// No description provided for @secondStepRecoveryUsedProMessage.
  ///
  /// In pt, this message translates to:
  /// **'Esse código não vale mais. Quando quiser, ligue o segundo passo de novo em Conta e segurança.'**
  String get secondStepRecoveryUsedProMessage;

  /// No description provided for @secondStepCreateAgain.
  ///
  /// In pt, this message translates to:
  /// **'Criar de novo'**
  String get secondStepCreateAgain;

  /// No description provided for @secondStepGoToAgenda.
  ///
  /// In pt, this message translates to:
  /// **'Ir para a agenda'**
  String get secondStepGoToAgenda;

  /// No description provided for @secondStepLostTitle.
  ///
  /// In pt, this message translates to:
  /// **'Sem o celular e sem códigos'**
  String get secondStepLostTitle;

  /// No description provided for @secondStepLostMessage.
  ///
  /// In pt, this message translates to:
  /// **'Fale com a Horélia. Conferimos que é você pelo WhatsApp e pelo e-mail do salão e zeramos o segundo passo. Você recebe um e-mail quando acontecer.'**
  String get secondStepLostMessage;

  /// No description provided for @secondStepOfflineTitle.
  ///
  /// In pt, this message translates to:
  /// **'Você está sem conexão'**
  String get secondStepOfflineTitle;

  /// No description provided for @secondStepOfflineMessage.
  ///
  /// In pt, this message translates to:
  /// **'O código não foi conferido. Tente de novo quando a internet voltar.'**
  String get secondStepOfflineMessage;

  /// No description provided for @secondStepEnrolled.
  ///
  /// In pt, this message translates to:
  /// **'Segundo passo criado.'**
  String get secondStepEnrolled;

  /// No description provided for @secondStepCodesFile.
  ///
  /// In pt, this message translates to:
  /// **'Códigos de recuperação do Horélia Negócios. Cada um vale uma vez.'**
  String get secondStepCodesFile;

  /// No description provided for @accountSecurityTitle.
  ///
  /// In pt, this message translates to:
  /// **'Conta e segurança'**
  String get accountSecurityTitle;

  /// No description provided for @accountSecurityTag.
  ///
  /// In pt, this message translates to:
  /// **'Ligado'**
  String get accountSecurityTag;

  /// No description provided for @accountSecurityTagOff.
  ///
  /// In pt, this message translates to:
  /// **'Desligado'**
  String get accountSecurityTagOff;

  /// No description provided for @accountSecuritySecondStep.
  ///
  /// In pt, this message translates to:
  /// **'Segundo passo'**
  String get accountSecuritySecondStep;

  /// No description provided for @accountSecurityOnSince.
  ///
  /// In pt, this message translates to:
  /// **'Com o app autenticador desde {date}.'**
  String accountSecurityOnSince(String date);

  /// No description provided for @accountSecurityRequired.
  ///
  /// In pt, this message translates to:
  /// **'Obrigatório para dona e gerência e recepção.'**
  String get accountSecurityRequired;

  /// No description provided for @accountSecurityOptional.
  ///
  /// In pt, this message translates to:
  /// **'Opcional para a profissional. Protege a sua conta com um código do celular na entrada.'**
  String get accountSecurityOptional;

  /// No description provided for @accountSecurityTurnOn.
  ///
  /// In pt, this message translates to:
  /// **'Ligar o segundo passo'**
  String get accountSecurityTurnOn;

  /// No description provided for @accountSecurityNewCodes.
  ///
  /// In pt, this message translates to:
  /// **'Gerar códigos novos'**
  String get accountSecurityNewCodes;

  /// No description provided for @accountSecurityNewCodesTitle.
  ///
  /// In pt, this message translates to:
  /// **'Gerar códigos novos?'**
  String get accountSecurityNewCodesTitle;

  /// No description provided for @accountSecurityNewCodesMessage.
  ///
  /// In pt, this message translates to:
  /// **'Os códigos de hoje deixam de valer. Os novos aparecem uma vez, para guardar.'**
  String get accountSecurityNewCodesMessage;

  /// No description provided for @accountSecurityCancel.
  ///
  /// In pt, this message translates to:
  /// **'Cancelar'**
  String get accountSecurityCancel;

  /// No description provided for @accountSecurityEverywhereTitle.
  ///
  /// In pt, this message translates to:
  /// **'Onde você está conectada'**
  String get accountSecurityEverywhereTitle;

  /// No description provided for @accountSecurityEverywhereMessage.
  ///
  /// In pt, this message translates to:
  /// **'Termina as sessões no Horélia Negócios e no app da Horélia, em todos os aparelhos.'**
  String get accountSecurityEverywhereMessage;

  /// No description provided for @accountSecurityEverywhere.
  ///
  /// In pt, this message translates to:
  /// **'Sair de todos os lugares'**
  String get accountSecurityEverywhere;

  /// No description provided for @accountSecurityEverywhereConfirmTitle.
  ///
  /// In pt, this message translates to:
  /// **'Sair de todos os lugares?'**
  String get accountSecurityEverywhereConfirmTitle;

  /// No description provided for @accountSecurityEverywhereConfirmMessage.
  ///
  /// In pt, this message translates to:
  /// **'As sessões no Horélia Negócios terminam agora em todos os aparelhos, e no app da Horélia na próxima vez que ele conversar com a Horélia. Esta também.'**
  String get accountSecurityEverywhereConfirmMessage;

  /// No description provided for @accountSecurityEverywhereConfirm.
  ///
  /// In pt, this message translates to:
  /// **'Sair de todos'**
  String get accountSecurityEverywhereConfirm;

  /// No description provided for @accountSecurityLeaving.
  ///
  /// In pt, this message translates to:
  /// **'Saindo'**
  String get accountSecurityLeaving;

  /// No description provided for @accountSecurityEverywhereFailed.
  ///
  /// In pt, this message translates to:
  /// **'Não deu para sair de todos os lugares. Nada mudou. Tente de novo.'**
  String get accountSecurityEverywhereFailed;

  /// No description provided for @accountSecurityEverywherePartial.
  ///
  /// In pt, this message translates to:
  /// **'Você saiu deste aparelho, mas não conseguimos encerrar os outros. Entre e tente de novo.'**
  String get accountSecurityEverywherePartial;

  /// No description provided for @accountSecuritySharedTitle.
  ///
  /// In pt, this message translates to:
  /// **'Computador do salão'**
  String get accountSecuritySharedTitle;

  /// No description provided for @accountSecuritySharedOn.
  ///
  /// In pt, this message translates to:
  /// **'Nesta aba, a sessão termina ao fechar ou em 8 horas, e nada fica guardado. Outra aba pede para entrar de novo.'**
  String get accountSecuritySharedOn;

  /// No description provided for @accountSecuritySharedOff.
  ///
  /// In pt, this message translates to:
  /// **'Neste navegador, a sessão fica guardada. No computador do salão, marque \"Este é o computador do salão\" ao entrar.'**
  String get accountSecuritySharedOff;

  /// No description provided for @accountSecurityLoadFailed.
  ///
  /// In pt, this message translates to:
  /// **'Não deu para carregar a sua conta. Tente de novo.'**
  String get accountSecurityLoadFailed;

  /// No description provided for @accountMenuSecurity.
  ///
  /// In pt, this message translates to:
  /// **'Conta e segurança'**
  String get accountMenuSecurity;

  /// No description provided for @accountMenuSwitchPerson.
  ///
  /// In pt, this message translates to:
  /// **'Trocar de pessoa'**
  String get accountMenuSwitchPerson;

  /// No description provided for @salonYoursTitle.
  ///
  /// In pt, this message translates to:
  /// **'Seu salão'**
  String get salonYoursTitle;

  /// No description provided for @salonAreaStart.
  ///
  /// In pt, this message translates to:
  /// **'Primeiros passos'**
  String get salonAreaStart;

  /// No description provided for @salonAreaRegistration.
  ///
  /// In pt, this message translates to:
  /// **'Dados do salão'**
  String get salonAreaRegistration;

  /// No description provided for @salonAreaTeamAccess.
  ///
  /// In pt, this message translates to:
  /// **'Acesso da equipe'**
  String get salonAreaTeamAccess;

  /// No description provided for @startTitle.
  ///
  /// In pt, this message translates to:
  /// **'Primeiros passos'**
  String get startTitle;

  /// No description provided for @startProgress.
  ///
  /// In pt, this message translates to:
  /// **'{done} de {total} prontos'**
  String startProgress(int done, int total);

  /// No description provided for @startProgressLabel.
  ///
  /// In pt, this message translates to:
  /// **'Progresso dos itens obrigatórios'**
  String get startProgressLabel;

  /// No description provided for @startRequiredTitle.
  ///
  /// In pt, this message translates to:
  /// **'O que falta para {salon} aparecer para as clientes'**
  String startRequiredTitle(String salon);

  /// No description provided for @startRequiredTitleNoName.
  ///
  /// In pt, this message translates to:
  /// **'O que falta para o salão aparecer para as clientes'**
  String get startRequiredTitleNoName;

  /// No description provided for @startRecommendedTitle.
  ///
  /// In pt, this message translates to:
  /// **'Recomendados'**
  String get startRecommendedTitle;

  /// No description provided for @startRecommendedHint.
  ///
  /// In pt, this message translates to:
  /// **'Não travam o envio.'**
  String get startRecommendedHint;

  /// No description provided for @startDone.
  ///
  /// In pt, this message translates to:
  /// **'Pronto'**
  String get startDone;

  /// No description provided for @startMissing.
  ///
  /// In pt, this message translates to:
  /// **'Falta'**
  String get startMissing;

  /// No description provided for @startHoreliaFills.
  ///
  /// In pt, this message translates to:
  /// **'A Horélia preenche para você'**
  String get startHoreliaFills;

  /// No description provided for @startItemRegistration.
  ///
  /// In pt, this message translates to:
  /// **'Nome, documento, WhatsApp, e-mail e fuso'**
  String get startItemRegistration;

  /// No description provided for @startItemAddress.
  ///
  /// In pt, this message translates to:
  /// **'Endereço e ponto no mapa'**
  String get startItemAddress;

  /// No description provided for @startItemAddressPoint.
  ///
  /// In pt, this message translates to:
  /// **'A Horélia confere o ponto no mapa para você'**
  String get startItemAddressPoint;

  /// No description provided for @startItemService.
  ///
  /// In pt, this message translates to:
  /// **'Serviços e equipe'**
  String get startItemService;

  /// No description provided for @startItemServiceHint.
  ///
  /// In pt, this message translates to:
  /// **'Pelo menos um serviço com uma profissional'**
  String get startItemServiceHint;

  /// No description provided for @startItemHours.
  ///
  /// In pt, this message translates to:
  /// **'Horário de funcionamento'**
  String get startItemHours;

  /// No description provided for @startItemCover.
  ///
  /// In pt, this message translates to:
  /// **'Capa do salão'**
  String get startItemCover;

  /// No description provided for @startItemCoverHint.
  ///
  /// In pt, this message translates to:
  /// **'A foto grande do alto do perfil'**
  String get startItemCoverHint;

  /// No description provided for @startItemAccent.
  ///
  /// In pt, this message translates to:
  /// **'Cor do salão'**
  String get startItemAccent;

  /// No description provided for @startItemAccentHint.
  ///
  /// In pt, this message translates to:
  /// **'Aparece só em detalhes'**
  String get startItemAccentHint;

  /// No description provided for @startRecInviteTeam.
  ///
  /// In pt, this message translates to:
  /// **'Convidar a equipe'**
  String get startRecInviteTeam;

  /// No description provided for @startRecInviteTeamHint.
  ///
  /// In pt, this message translates to:
  /// **'Cada uma vê a própria agenda'**
  String get startRecInviteTeamHint;

  /// No description provided for @startRecNotifications.
  ///
  /// In pt, this message translates to:
  /// **'Ligar os avisos neste navegador'**
  String get startRecNotifications;

  /// No description provided for @startRecNotificationsHint.
  ///
  /// In pt, this message translates to:
  /// **'Saiba na hora quando uma cliente marcar'**
  String get startRecNotificationsHint;

  /// No description provided for @startRecInstall.
  ///
  /// In pt, this message translates to:
  /// **'Instalar na tela inicial'**
  String get startRecInstall;

  /// No description provided for @startRecInstallHint.
  ///
  /// In pt, this message translates to:
  /// **'Abre como um app, sem a barra do navegador'**
  String get startRecInstallHint;

  /// No description provided for @startRecRules.
  ///
  /// In pt, this message translates to:
  /// **'Conferir as regras da agenda'**
  String get startRecRules;

  /// No description provided for @startRecRulesHint.
  ///
  /// In pt, this message translates to:
  /// **'Antecedência e prazo de cancelamento'**
  String get startRecRulesHint;

  /// No description provided for @startSkip.
  ///
  /// In pt, this message translates to:
  /// **'Pular por enquanto'**
  String get startSkip;

  /// No description provided for @startSkipped.
  ///
  /// In pt, this message translates to:
  /// **'Você pulou. Dá para fazer quando quiser.'**
  String get startSkipped;

  /// No description provided for @startUnskip.
  ///
  /// In pt, this message translates to:
  /// **'Fazer agora'**
  String get startUnskip;

  /// No description provided for @startSubmit.
  ///
  /// In pt, this message translates to:
  /// **'Enviar para a Horélia analisar'**
  String get startSubmit;

  /// No description provided for @startSubmitting.
  ///
  /// In pt, this message translates to:
  /// **'Enviando'**
  String get startSubmitting;

  /// No description provided for @startSubmitHint.
  ///
  /// In pt, this message translates to:
  /// **'A Horélia analisa em até 2 dias úteis e avisa por e-mail.'**
  String get startSubmitHint;

  /// No description provided for @startSubmitBlocked.
  ///
  /// In pt, this message translates to:
  /// **'{count, plural, =1{Falta 1 item obrigatório.} other{Faltam {count} itens obrigatórios.}}'**
  String startSubmitBlocked(int count);

  /// No description provided for @startRefusedMissing.
  ///
  /// In pt, this message translates to:
  /// **'O banco disse que ainda falta: {items}.'**
  String startRefusedMissing(String items);

  /// No description provided for @startRefused.
  ///
  /// In pt, this message translates to:
  /// **'Não deu para enviar. Nada mudou. Tente de novo.'**
  String get startRefused;

  /// No description provided for @startReviewTitle.
  ///
  /// In pt, this message translates to:
  /// **'A Horélia está analisando o seu salão'**
  String get startReviewTitle;

  /// No description provided for @startReviewMessage.
  ///
  /// In pt, this message translates to:
  /// **'A análise leva até 2 dias úteis. Você recebe um e-mail quando terminar.'**
  String get startReviewMessage;

  /// No description provided for @startReviewSince.
  ///
  /// In pt, this message translates to:
  /// **'Enviado em {date}.'**
  String startReviewSince(String date);

  /// No description provided for @startReturnedLead.
  ///
  /// In pt, this message translates to:
  /// **'A Horélia devolveu o salão.'**
  String get startReturnedLead;

  /// No description provided for @startReturnedReason.
  ///
  /// In pt, this message translates to:
  /// **'Motivo: \"{reason}\"'**
  String startReturnedReason(String reason);

  /// No description provided for @startLiveTitle.
  ///
  /// In pt, this message translates to:
  /// **'{salon} está no ar'**
  String startLiveTitle(String salon);

  /// No description provided for @startLiveTitleNoName.
  ///
  /// In pt, this message translates to:
  /// **'O seu salão está no ar'**
  String get startLiveTitleNoName;

  /// No description provided for @startLiveMessage.
  ///
  /// In pt, this message translates to:
  /// **'As clientes já podem encontrar e agendar. O teste grátis de 30 dias começou hoje, sem cartão.'**
  String get startLiveMessage;

  /// No description provided for @startListed.
  ///
  /// In pt, this message translates to:
  /// **'Aparecer na busca'**
  String get startListed;

  /// No description provided for @startListedHint.
  ///
  /// In pt, this message translates to:
  /// **'Desligado, o salão só aparece pelo link.'**
  String get startListedHint;

  /// No description provided for @startGoToAgenda.
  ///
  /// In pt, this message translates to:
  /// **'Ir para a agenda'**
  String get startGoToAgenda;

  /// No description provided for @startTeamTitle.
  ///
  /// In pt, this message translates to:
  /// **'A dona está terminando o cadastro'**
  String get startTeamTitle;

  /// No description provided for @startTeamMessage.
  ///
  /// In pt, this message translates to:
  /// **'Quando a Horélia aprovar, o salão aparece para as clientes. Enquanto isso, a agenda já funciona.'**
  String get startTeamMessage;

  /// No description provided for @startLoadFailed.
  ///
  /// In pt, this message translates to:
  /// **'Não deu para carregar o que falta. Tente de novo em instantes.'**
  String get startLoadFailed;

  /// No description provided for @missingName.
  ///
  /// In pt, this message translates to:
  /// **'nome'**
  String get missingName;

  /// No description provided for @missingDocument.
  ///
  /// In pt, this message translates to:
  /// **'documento'**
  String get missingDocument;

  /// No description provided for @missingAddress.
  ///
  /// In pt, this message translates to:
  /// **'endereço'**
  String get missingAddress;

  /// No description provided for @missingLocation.
  ///
  /// In pt, this message translates to:
  /// **'ponto no mapa'**
  String get missingLocation;

  /// No description provided for @missingWhatsapp.
  ///
  /// In pt, this message translates to:
  /// **'WhatsApp'**
  String get missingWhatsapp;

  /// No description provided for @missingContactEmail.
  ///
  /// In pt, this message translates to:
  /// **'e-mail'**
  String get missingContactEmail;

  /// No description provided for @missingTimezone.
  ///
  /// In pt, this message translates to:
  /// **'fuso'**
  String get missingTimezone;

  /// No description provided for @missingService.
  ///
  /// In pt, this message translates to:
  /// **'serviços'**
  String get missingService;

  /// No description provided for @missingBusinessHours.
  ///
  /// In pt, this message translates to:
  /// **'horário de funcionamento'**
  String get missingBusinessHours;

  /// No description provided for @missingCover.
  ///
  /// In pt, this message translates to:
  /// **'capa'**
  String get missingCover;

  /// No description provided for @missingAccentColor.
  ///
  /// In pt, this message translates to:
  /// **'cor'**
  String get missingAccentColor;

  /// No description provided for @registrationTitle.
  ///
  /// In pt, this message translates to:
  /// **'Dados do salão'**
  String get registrationTitle;

  /// No description provided for @registrationIntro.
  ///
  /// In pt, this message translates to:
  /// **'O que as clientes veem e o que só a Horélia vê.'**
  String get registrationIntro;

  /// No description provided for @registrationName.
  ///
  /// In pt, this message translates to:
  /// **'Nome do salão'**
  String get registrationName;

  /// No description provided for @registrationKind.
  ///
  /// In pt, this message translates to:
  /// **'Tipo'**
  String get registrationKind;

  /// No description provided for @kindSalon.
  ///
  /// In pt, this message translates to:
  /// **'Salão de beleza'**
  String get kindSalon;

  /// No description provided for @kindStudio.
  ///
  /// In pt, this message translates to:
  /// **'Studio'**
  String get kindStudio;

  /// No description provided for @kindClinic.
  ///
  /// In pt, this message translates to:
  /// **'Clínica de estética'**
  String get kindClinic;

  /// No description provided for @kindSolo.
  ///
  /// In pt, this message translates to:
  /// **'Profissional autônoma'**
  String get kindSolo;

  /// No description provided for @kindHomeService.
  ///
  /// In pt, this message translates to:
  /// **'Atendimento em domicílio'**
  String get kindHomeService;

  /// No description provided for @registrationDocument.
  ///
  /// In pt, this message translates to:
  /// **'CPF ou CNPJ'**
  String get registrationDocument;

  /// No description provided for @registrationDocumentHint.
  ///
  /// In pt, this message translates to:
  /// **'Sem CNPJ, o seu CPF. Só você vê.'**
  String get registrationDocumentHint;

  /// No description provided for @registrationWhatsapp.
  ///
  /// In pt, this message translates to:
  /// **'WhatsApp de atendimento'**
  String get registrationWhatsapp;

  /// No description provided for @registrationEmail.
  ///
  /// In pt, this message translates to:
  /// **'E-mail para a Horélia'**
  String get registrationEmail;

  /// No description provided for @registrationEmailHint.
  ///
  /// In pt, this message translates to:
  /// **'Só você e a Horélia veem.'**
  String get registrationEmailHint;

  /// No description provided for @registrationTimezone.
  ///
  /// In pt, this message translates to:
  /// **'Fuso'**
  String get registrationTimezone;

  /// No description provided for @timezoneBrasilia.
  ///
  /// In pt, this message translates to:
  /// **'Horário de Brasília'**
  String get timezoneBrasilia;

  /// No description provided for @timezoneManaus.
  ///
  /// In pt, this message translates to:
  /// **'Horário do Amazonas'**
  String get timezoneManaus;

  /// No description provided for @timezoneCuiaba.
  ///
  /// In pt, this message translates to:
  /// **'Horário de Mato Grosso'**
  String get timezoneCuiaba;

  /// No description provided for @timezoneNoronha.
  ///
  /// In pt, this message translates to:
  /// **'Horário de Fernando de Noronha'**
  String get timezoneNoronha;

  /// No description provided for @timezoneRioBranco.
  ///
  /// In pt, this message translates to:
  /// **'Horário do Acre'**
  String get timezoneRioBranco;

  /// No description provided for @registrationAddressTitle.
  ///
  /// In pt, this message translates to:
  /// **'Endereço'**
  String get registrationAddressTitle;

  /// No description provided for @registrationPostalCode.
  ///
  /// In pt, this message translates to:
  /// **'CEP'**
  String get registrationPostalCode;

  /// No description provided for @registrationStreet.
  ///
  /// In pt, this message translates to:
  /// **'Rua'**
  String get registrationStreet;

  /// No description provided for @registrationNumber.
  ///
  /// In pt, this message translates to:
  /// **'Número'**
  String get registrationNumber;

  /// No description provided for @registrationComplement.
  ///
  /// In pt, this message translates to:
  /// **'Complemento'**
  String get registrationComplement;

  /// No description provided for @registrationDistrict.
  ///
  /// In pt, this message translates to:
  /// **'Bairro'**
  String get registrationDistrict;

  /// No description provided for @registrationCity.
  ///
  /// In pt, this message translates to:
  /// **'Cidade'**
  String get registrationCity;

  /// No description provided for @registrationState.
  ///
  /// In pt, this message translates to:
  /// **'UF'**
  String get registrationState;

  /// No description provided for @registrationPointHorelia.
  ///
  /// In pt, this message translates to:
  /// **'A Horélia confere o ponto no mapa para você.'**
  String get registrationPointHorelia;

  /// No description provided for @registrationPointDone.
  ///
  /// In pt, this message translates to:
  /// **'Ponto no mapa conferido pela Horélia.'**
  String get registrationPointDone;

  /// No description provided for @registrationHomeService.
  ///
  /// In pt, this message translates to:
  /// **'Atendimento em domicílio: antes de agendar, a cliente vê só o bairro e a cidade. O endereço completo aparece depois que ela marca.'**
  String get registrationHomeService;

  /// No description provided for @registrationSlug.
  ///
  /// In pt, this message translates to:
  /// **'Final do link do salão'**
  String get registrationSlug;

  /// No description provided for @registrationSlugHint.
  ///
  /// In pt, this message translates to:
  /// **'Só letras, números e hífen. Dá para trocar.'**
  String get registrationSlugHint;

  /// No description provided for @registrationSave.
  ///
  /// In pt, this message translates to:
  /// **'Salvar'**
  String get registrationSave;

  /// No description provided for @registrationSaving.
  ///
  /// In pt, this message translates to:
  /// **'Salvando'**
  String get registrationSaving;

  /// No description provided for @registrationSaved.
  ///
  /// In pt, this message translates to:
  /// **'Dados salvos.'**
  String get registrationSaved;

  /// No description provided for @registrationSavedLive.
  ///
  /// In pt, this message translates to:
  /// **'Salão no ar: cada mudança vale para as clientes assim que você salva.'**
  String get registrationSavedLive;

  /// No description provided for @registrationSaveFailed.
  ///
  /// In pt, this message translates to:
  /// **'Não deu para salvar. O que você digitou continua aqui. Tente de novo.'**
  String get registrationSaveFailed;

  /// No description provided for @registrationOwnerOnlyNote.
  ///
  /// In pt, this message translates to:
  /// **'O documento e o e-mail de contato com a Horélia são só da dona.'**
  String get registrationOwnerOnlyNote;

  /// No description provided for @registrationReadOnly.
  ///
  /// In pt, this message translates to:
  /// **'Só a dona muda estes dados.'**
  String get registrationReadOnly;

  /// No description provided for @registrationOwnerOnlyTitle.
  ///
  /// In pt, this message translates to:
  /// **'Os dados do salão são da dona'**
  String get registrationOwnerOnlyTitle;

  /// No description provided for @registrationOwnerOnlyMessage.
  ///
  /// In pt, this message translates to:
  /// **'Fale com a dona se algo estiver diferente.'**
  String get registrationOwnerOnlyMessage;

  /// No description provided for @registrationListedLabel.
  ///
  /// In pt, this message translates to:
  /// **'Aparecer na busca'**
  String get registrationListedLabel;

  /// No description provided for @registrationListedHint.
  ///
  /// In pt, this message translates to:
  /// **'Com o salão no ar, as clientes encontram o salão na busca da Horélia.'**
  String get registrationListedHint;

  /// No description provided for @registrationRequired.
  ///
  /// In pt, this message translates to:
  /// **'Preencha este campo.'**
  String get registrationRequired;

  /// No description provided for @refusalInvalidDocument.
  ///
  /// In pt, this message translates to:
  /// **'Este CPF ou CNPJ não é válido. Confira os números.'**
  String get refusalInvalidDocument;

  /// No description provided for @refusalInvalidPhone.
  ///
  /// In pt, this message translates to:
  /// **'Este WhatsApp não é válido. Use o DDD e o número.'**
  String get refusalInvalidPhone;

  /// No description provided for @refusalInvalidEmail.
  ///
  /// In pt, this message translates to:
  /// **'Este e-mail não é válido.'**
  String get refusalInvalidEmail;

  /// No description provided for @refusalInvalidAddress.
  ///
  /// In pt, this message translates to:
  /// **'Confira o endereço: rua, número, bairro, cidade e UF.'**
  String get refusalInvalidAddress;

  /// No description provided for @refusalInvalidTimezone.
  ///
  /// In pt, this message translates to:
  /// **'Escolha um fuso da lista.'**
  String get refusalInvalidTimezone;

  /// No description provided for @refusalSlugInvalid.
  ///
  /// In pt, this message translates to:
  /// **'Use só letras minúsculas, números e hífen.'**
  String get refusalSlugInvalid;

  /// No description provided for @refusalSlugReserved.
  ///
  /// In pt, this message translates to:
  /// **'Esta palavra é reservada da Horélia. Escolha outra.'**
  String get refusalSlugReserved;

  /// No description provided for @refusalSlugUnavailable.
  ///
  /// In pt, this message translates to:
  /// **'Este endereço já é de outro salão.'**
  String get refusalSlugUnavailable;

  /// No description provided for @refusalInvalidName.
  ///
  /// In pt, this message translates to:
  /// **'Escreva o nome do salão.'**
  String get refusalInvalidName;

  /// No description provided for @refusalNotApproved.
  ///
  /// In pt, this message translates to:
  /// **'\"Aparecer na busca\" liga depois que a Horélia aprovar o salão.'**
  String get refusalNotApproved;

  /// No description provided for @teamAccessTitle.
  ///
  /// In pt, this message translates to:
  /// **'Acesso da equipe'**
  String get teamAccessTitle;

  /// No description provided for @teamAccessIntro.
  ///
  /// In pt, this message translates to:
  /// **'Quem entra no Horélia Negócios do salão e o que cada uma vê.'**
  String get teamAccessIntro;

  /// No description provided for @teamAccessInvite.
  ///
  /// In pt, this message translates to:
  /// **'Convidar'**
  String get teamAccessInvite;

  /// No description provided for @teamAccessYou.
  ///
  /// In pt, this message translates to:
  /// **'você'**
  String get teamAccessYou;

  /// No description provided for @teamAccessWithAccess.
  ///
  /// In pt, this message translates to:
  /// **'Com acesso'**
  String get teamAccessWithAccess;

  /// No description provided for @teamAccessInvited.
  ///
  /// In pt, this message translates to:
  /// **'Convite enviado · vale até {date}'**
  String teamAccessInvited(String date);

  /// No description provided for @teamAccessAwaiting.
  ///
  /// In pt, this message translates to:
  /// **'Aguardando a sua confirmação'**
  String get teamAccessAwaiting;

  /// No description provided for @teamAccessAwaitingFrom.
  ///
  /// In pt, this message translates to:
  /// **'Aceitou pelo link: {who}'**
  String teamAccessAwaitingFrom(String who);

  /// Who accepted an invitation by the link: the name and the whole e-mail of the account.
  ///
  /// In pt, this message translates to:
  /// **'{name} ({email})'**
  String teamAccessAcceptor(String name, String email);

  /// No description provided for @teamAccessNone.
  ///
  /// In pt, this message translates to:
  /// **'Sem acesso'**
  String get teamAccessNone;

  /// No description provided for @teamAccessNoneHint.
  ///
  /// In pt, this message translates to:
  /// **'Não usa o Negócios. A agenda dela continua normal.'**
  String get teamAccessNoneHint;

  /// No description provided for @teamAccessInactive.
  ///
  /// In pt, this message translates to:
  /// **'Acesso retirado'**
  String get teamAccessInactive;

  /// No description provided for @teamAccessEmailFailed.
  ///
  /// In pt, this message translates to:
  /// **'E-mail não enviado'**
  String get teamAccessEmailFailed;

  /// No description provided for @teamAccessGiveAccess.
  ///
  /// In pt, this message translates to:
  /// **'Dar acesso'**
  String get teamAccessGiveAccess;

  /// No description provided for @teamAccessConfirm.
  ///
  /// In pt, this message translates to:
  /// **'Confirmar'**
  String get teamAccessConfirm;

  /// No description provided for @teamAccessResend.
  ///
  /// In pt, this message translates to:
  /// **'Mandar de novo'**
  String get teamAccessResend;

  /// No description provided for @teamAccessCancel.
  ///
  /// In pt, this message translates to:
  /// **'Cancelar convite'**
  String get teamAccessCancel;

  /// No description provided for @teamAccessChangeRole.
  ///
  /// In pt, this message translates to:
  /// **'Mudar o papel'**
  String get teamAccessChangeRole;

  /// No description provided for @teamAccessRemove.
  ///
  /// In pt, this message translates to:
  /// **'Tirar acesso'**
  String get teamAccessRemove;

  /// No description provided for @teamAccessRestore.
  ///
  /// In pt, this message translates to:
  /// **'Devolver acesso'**
  String get teamAccessRestore;

  /// No description provided for @teamAccessOpenRecord.
  ///
  /// In pt, this message translates to:
  /// **'Abrir o cadastro'**
  String get teamAccessOpenRecord;

  /// No description provided for @teamAccessActions.
  ///
  /// In pt, this message translates to:
  /// **'Ações de {name}'**
  String teamAccessActions(String name);

  /// No description provided for @teamAccessEmpty.
  ///
  /// In pt, this message translates to:
  /// **'Ainda não há ninguém além de você. Convide a gerência ou uma profissional.'**
  String get teamAccessEmpty;

  /// No description provided for @teamAccessLoadFailed.
  ///
  /// In pt, this message translates to:
  /// **'Não deu para carregar a equipe. Tente de novo em instantes.'**
  String get teamAccessLoadFailed;

  /// No description provided for @teamAccessOwnerOnlyTitle.
  ///
  /// In pt, this message translates to:
  /// **'A equipe é da dona'**
  String get teamAccessOwnerOnlyTitle;

  /// No description provided for @teamAccessOwnerOnlyMessage.
  ///
  /// In pt, this message translates to:
  /// **'Só a dona convida, muda o papel e tira o acesso.'**
  String get teamAccessOwnerOnlyMessage;

  /// No description provided for @teamAccessSuspended.
  ///
  /// In pt, this message translates to:
  /// **'Salão suspenso pela Horélia. Novos convites ficam fechados até ele voltar. Quem já tem acesso continua entrando.'**
  String get teamAccessSuspended;

  /// No description provided for @inviteDialogTitle.
  ///
  /// In pt, this message translates to:
  /// **'Convidar para {salon}'**
  String inviteDialogTitle(String salon);

  /// No description provided for @inviteDialogTitleNoName.
  ///
  /// In pt, this message translates to:
  /// **'Convidar para o salão'**
  String get inviteDialogTitleNoName;

  /// No description provided for @inviteDialogRole.
  ///
  /// In pt, this message translates to:
  /// **'Papel'**
  String get inviteDialogRole;

  /// No description provided for @inviteDialogRoleManager.
  ///
  /// In pt, this message translates to:
  /// **'Gerência e recepção'**
  String get inviteDialogRoleManager;

  /// No description provided for @inviteDialogRoleManagerHint.
  ///
  /// In pt, this message translates to:
  /// **'Vê a agenda de todas e cuida das clientes.'**
  String get inviteDialogRoleManagerHint;

  /// No description provided for @inviteDialogRoleProfessional.
  ///
  /// In pt, this message translates to:
  /// **'Profissional'**
  String get inviteDialogRoleProfessional;

  /// No description provided for @inviteDialogRoleProfessionalHint.
  ///
  /// In pt, this message translates to:
  /// **'Vê a própria agenda e as próprias clientes.'**
  String get inviteDialogRoleProfessionalHint;

  /// No description provided for @inviteDialogHow.
  ///
  /// In pt, this message translates to:
  /// **'Como'**
  String get inviteDialogHow;

  /// No description provided for @inviteDialogByEmail.
  ///
  /// In pt, this message translates to:
  /// **'Por e-mail'**
  String get inviteDialogByEmail;

  /// No description provided for @inviteDialogByLink.
  ///
  /// In pt, this message translates to:
  /// **'Por link'**
  String get inviteDialogByLink;

  /// No description provided for @inviteDialogEmail.
  ///
  /// In pt, this message translates to:
  /// **'E-mail'**
  String get inviteDialogEmail;

  /// No description provided for @inviteDialogRecord.
  ///
  /// In pt, this message translates to:
  /// **'Cadastro de profissional'**
  String get inviteDialogRecord;

  /// No description provided for @inviteDialogRecordHint.
  ///
  /// In pt, this message translates to:
  /// **'O convite fica ligado à agenda deste cadastro.'**
  String get inviteDialogRecordHint;

  /// No description provided for @inviteDialogNewRecord.
  ///
  /// In pt, this message translates to:
  /// **'Profissional nova'**
  String get inviteDialogNewRecord;

  /// No description provided for @inviteDialogNewRecordName.
  ///
  /// In pt, this message translates to:
  /// **'Nome da profissional'**
  String get inviteDialogNewRecordName;

  /// No description provided for @inviteDialogSend.
  ///
  /// In pt, this message translates to:
  /// **'Mandar convite'**
  String get inviteDialogSend;

  /// No description provided for @inviteDialogCreateLink.
  ///
  /// In pt, this message translates to:
  /// **'Criar link'**
  String get inviteDialogCreateLink;

  /// No description provided for @inviteDialogSending.
  ///
  /// In pt, this message translates to:
  /// **'Convidando'**
  String get inviteDialogSending;

  /// No description provided for @inviteDialogCancel.
  ///
  /// In pt, this message translates to:
  /// **'Cancelar'**
  String get inviteDialogCancel;

  /// No description provided for @inviteSentEmail.
  ///
  /// In pt, this message translates to:
  /// **'Convite enviado.'**
  String get inviteSentEmail;

  /// No description provided for @inviteLinkTitle.
  ///
  /// In pt, this message translates to:
  /// **'Link do convite'**
  String get inviteLinkTitle;

  /// No description provided for @inviteLinkMessage.
  ///
  /// In pt, this message translates to:
  /// **'Mande este link para a pessoa. Ele vale por 7 dias, uma vez só, e você confirma quem aceitou.'**
  String get inviteLinkMessage;

  /// No description provided for @inviteLinkCopy.
  ///
  /// In pt, this message translates to:
  /// **'Copiar link'**
  String get inviteLinkCopy;

  /// No description provided for @inviteLinkCopied.
  ///
  /// In pt, this message translates to:
  /// **'Link copiado.'**
  String get inviteLinkCopied;

  /// No description provided for @inviteEmailNotSent.
  ///
  /// In pt, this message translates to:
  /// **'Convite criado, mas o e-mail não saiu. Mande o link você mesma, pelo WhatsApp.'**
  String get inviteEmailNotSent;

  /// No description provided for @confirmDialogTitle.
  ///
  /// In pt, this message translates to:
  /// **'Confirmar o acesso de {name}?'**
  String confirmDialogTitle(String name);

  /// No description provided for @confirmDialogMessage.
  ///
  /// In pt, this message translates to:
  /// **'{who} aceitou pelo link. Se não for ela, recuse: o link não vale mais e ninguém ganha acesso.'**
  String confirmDialogMessage(String who);

  /// No description provided for @confirmDialogConfirm.
  ///
  /// In pt, this message translates to:
  /// **'Confirmar acesso'**
  String get confirmDialogConfirm;

  /// No description provided for @confirmDialogDecline.
  ///
  /// In pt, this message translates to:
  /// **'Não é ela, recusar'**
  String get confirmDialogDecline;

  /// No description provided for @removeDialogTitle.
  ///
  /// In pt, this message translates to:
  /// **'Tirar o acesso de {name}?'**
  String removeDialogTitle(String name);

  /// No description provided for @removeDialogMessage.
  ///
  /// In pt, this message translates to:
  /// **'Ela deixa de entrar no Negócios agora. O cadastro, a agenda e os horários continuam. Dá para devolver depois.'**
  String get removeDialogMessage;

  /// No description provided for @roleDialogTitle.
  ///
  /// In pt, this message translates to:
  /// **'Mudar o papel de {name}'**
  String roleDialogTitle(String name);

  /// No description provided for @roleOwnerHint.
  ///
  /// In pt, this message translates to:
  /// **'Como dona, ela passa a ver o resumo e a equipe e precisa do segundo passo.'**
  String get roleOwnerHint;

  /// No description provided for @roleDialogSave.
  ///
  /// In pt, this message translates to:
  /// **'Mudar o papel'**
  String get roleDialogSave;

  /// No description provided for @teamAccessRemoved.
  ///
  /// In pt, this message translates to:
  /// **'Acesso de {name} retirado.'**
  String teamAccessRemoved(String name);

  /// No description provided for @teamAccessRestored.
  ///
  /// In pt, this message translates to:
  /// **'Acesso de {name} devolvido.'**
  String teamAccessRestored(String name);

  /// No description provided for @teamAccessRoleChanged.
  ///
  /// In pt, this message translates to:
  /// **'Papel de {name} mudado.'**
  String teamAccessRoleChanged(String name);

  /// No description provided for @teamAccessConfirmed.
  ///
  /// In pt, this message translates to:
  /// **'Acesso de {name} confirmado.'**
  String teamAccessConfirmed(String name);

  /// No description provided for @teamAccessDeclined.
  ///
  /// In pt, this message translates to:
  /// **'Convite recusado.'**
  String get teamAccessDeclined;

  /// No description provided for @teamAccessCancelled.
  ///
  /// In pt, this message translates to:
  /// **'Convite cancelado.'**
  String get teamAccessCancelled;

  /// No description provided for @teamAccessResent.
  ///
  /// In pt, this message translates to:
  /// **'Convite enviado de novo.'**
  String get teamAccessResent;

  /// No description provided for @refusalStaffLimit.
  ///
  /// In pt, this message translates to:
  /// **'O plano permite até {limit} profissionais ativas e o salão já tem {limit}. Para mais uma, fale com a Horélia sobre o plano seguinte.'**
  String refusalStaffLimit(int limit);

  /// No description provided for @refusalStaffLimitNoNumber.
  ///
  /// In pt, this message translates to:
  /// **'O salão chegou ao limite de profissionais ativas do plano. Para mais uma, fale com a Horélia sobre o plano seguinte.'**
  String get refusalStaffLimitNoNumber;

  /// No description provided for @refusalLastOwner.
  ///
  /// In pt, this message translates to:
  /// **'Você é a única dona. Para sair ou mudar o seu papel, convide outra pessoa e mude o papel dela para dona antes, ou peça à Horélia para encerrar o salão.'**
  String get refusalLastOwner;

  /// No description provided for @refusalAlreadyInvited.
  ///
  /// In pt, this message translates to:
  /// **'Já existe um convite valendo para este e-mail.'**
  String get refusalAlreadyInvited;

  /// No description provided for @refusalAlreadyMember.
  ///
  /// In pt, this message translates to:
  /// **'Esta pessoa já é da equipe.'**
  String get refusalAlreadyMember;

  /// No description provided for @refusalInvitationSentRecently.
  ///
  /// In pt, this message translates to:
  /// **'Você acabou de mandar este convite. Espere uns minutos para mandar de novo.'**
  String get refusalInvitationSentRecently;

  /// No description provided for @refusalInvitationDailyLimit.
  ///
  /// In pt, this message translates to:
  /// **'Você chegou ao limite de convites de hoje. Tente de novo amanhã.'**
  String get refusalInvitationDailyLimit;

  /// No description provided for @refusalSuspended.
  ///
  /// In pt, this message translates to:
  /// **'Salão suspenso: novos convites ficam fechados até ele voltar.'**
  String get refusalSuspended;

  /// No description provided for @refusalStaffLinked.
  ///
  /// In pt, this message translates to:
  /// **'Este cadastro já está ligado a outra conta.'**
  String get refusalStaffLinked;

  /// No description provided for @refusalStaffRequired.
  ///
  /// In pt, this message translates to:
  /// **'Escolha o cadastro da profissional.'**
  String get refusalStaffRequired;

  /// No description provided for @staffAccessTitle.
  ///
  /// In pt, this message translates to:
  /// **'Acesso ao Negócios'**
  String get staffAccessTitle;

  /// No description provided for @staffAccessNoneMessage.
  ///
  /// In pt, this message translates to:
  /// **'Ela não entra no Negócios. A agenda dela funciona do mesmo jeito.'**
  String get staffAccessNoneMessage;

  /// No description provided for @staffAccessInvitedMessage.
  ///
  /// In pt, this message translates to:
  /// **'Convite enviado para {email}. Vale até {date}.'**
  String staffAccessInvitedMessage(String email, String date);

  /// No description provided for @staffAccessActiveMessage.
  ///
  /// In pt, this message translates to:
  /// **'Ela vê a própria agenda e as próprias clientes.'**
  String get staffAccessActiveMessage;

  /// No description provided for @staffAccessAwaitingMessage.
  ///
  /// In pt, this message translates to:
  /// **'Alguém aceitou pelo link. Confira em Acesso da equipe.'**
  String get staffAccessAwaitingMessage;

  /// No description provided for @staffAccessInactiveMessage.
  ///
  /// In pt, this message translates to:
  /// **'O acesso foi retirado. A agenda continua.'**
  String get staffAccessInactiveMessage;

  /// No description provided for @staffAccessEmailHint.
  ///
  /// In pt, this message translates to:
  /// **'O e-mail que ela usa para entrar'**
  String get staffAccessEmailHint;

  /// No description provided for @leaveSalonTitle.
  ///
  /// In pt, this message translates to:
  /// **'Sair do salão'**
  String get leaveSalonTitle;

  /// No description provided for @leaveSalonMessage.
  ///
  /// In pt, this message translates to:
  /// **'Você deixa de ver a agenda do salão. A dona vê que você saiu.'**
  String get leaveSalonMessage;

  /// No description provided for @leaveSalonButton.
  ///
  /// In pt, this message translates to:
  /// **'Sair deste salão'**
  String get leaveSalonButton;

  /// No description provided for @leaveSalonConfirmTitle.
  ///
  /// In pt, this message translates to:
  /// **'Sair do salão?'**
  String get leaveSalonConfirmTitle;

  /// No description provided for @leaveSalonConfirmMessage.
  ///
  /// In pt, this message translates to:
  /// **'Você perde o acesso agora. Para voltar, a dona precisa convidar de novo.'**
  String get leaveSalonConfirmMessage;

  /// No description provided for @leaveSalonStay.
  ///
  /// In pt, this message translates to:
  /// **'Ficar'**
  String get leaveSalonStay;

  /// No description provided for @leaveSalonDone.
  ///
  /// In pt, this message translates to:
  /// **'Você saiu do salão.'**
  String get leaveSalonDone;

  /// No description provided for @salonAreaSummary.
  ///
  /// In pt, this message translates to:
  /// **'Resumo'**
  String get salonAreaSummary;

  /// No description provided for @summaryTitle.
  ///
  /// In pt, this message translates to:
  /// **'Resumo'**
  String get summaryTitle;

  /// No description provided for @summaryTrialTitle.
  ///
  /// In pt, this message translates to:
  /// **'Teste grátis'**
  String get summaryTrialTitle;

  /// No description provided for @summaryTrialLeft.
  ///
  /// In pt, this message translates to:
  /// **'{days, plural, =0{acaba hoje} =1{falta 1 dia} other{faltam {days} dias}}'**
  String summaryTrialLeft(int days);

  /// No description provided for @summaryTrialUntil.
  ///
  /// In pt, this message translates to:
  /// **'Até {date}. Nenhum cartão foi pedido.'**
  String summaryTrialUntil(String date);

  /// No description provided for @summaryTrialEnding.
  ///
  /// In pt, this message translates to:
  /// **'Até {date}. A Horélia vai combinar o plano com você.'**
  String summaryTrialEnding(String date);

  /// No description provided for @summaryTrialEnded.
  ///
  /// In pt, this message translates to:
  /// **'O teste acabou. A Horélia vai falar com você para ativar o plano. Tudo segue funcionando.'**
  String get summaryTrialEnded;

  /// No description provided for @summaryPlanTitle.
  ///
  /// In pt, this message translates to:
  /// **'Plano {name}'**
  String summaryPlanTitle(String name);

  /// No description provided for @summaryPlanActivated.
  ///
  /// In pt, this message translates to:
  /// **'Ativado pela Horélia em {date}.'**
  String summaryPlanActivated(String date);

  /// No description provided for @summaryStaffTitle.
  ///
  /// In pt, this message translates to:
  /// **'Profissionais ativas'**
  String get summaryStaffTitle;

  /// No description provided for @summaryStaffCount.
  ///
  /// In pt, this message translates to:
  /// **'{count, plural, =1{1 profissional ativa} other{{count} profissionais ativas}}'**
  String summaryStaffCount(int count);

  /// No description provided for @summaryStaffLimit.
  ///
  /// In pt, this message translates to:
  /// **'{count} de {limit} profissionais ativas'**
  String summaryStaffLimit(int count, int limit);

  /// No description provided for @summaryNoLimit.
  ///
  /// In pt, this message translates to:
  /// **'Sem limite de profissionais.'**
  String get summaryNoLimit;

  /// No description provided for @summaryOverLimit.
  ///
  /// In pt, this message translates to:
  /// **'O salão está acima do limite do plano. A Horélia vai falar com você.'**
  String get summaryOverLimit;

  /// No description provided for @summaryMonthTitle.
  ///
  /// In pt, this message translates to:
  /// **'Números do mês'**
  String get summaryMonthTitle;

  /// No description provided for @summaryMonthName.
  ///
  /// In pt, this message translates to:
  /// **'{month} de {year}'**
  String summaryMonthName(String month, int year);

  /// No description provided for @summaryPrevMonth.
  ///
  /// In pt, this message translates to:
  /// **'Mês anterior'**
  String get summaryPrevMonth;

  /// No description provided for @summaryNextMonth.
  ///
  /// In pt, this message translates to:
  /// **'Mês seguinte'**
  String get summaryNextMonth;

  /// No description provided for @summaryBooked.
  ///
  /// In pt, this message translates to:
  /// **'agendados'**
  String get summaryBooked;

  /// No description provided for @summaryCompleted.
  ///
  /// In pt, this message translates to:
  /// **'concluídos'**
  String get summaryCompleted;

  /// No description provided for @summaryNoShow.
  ///
  /// In pt, this message translates to:
  /// **'faltas'**
  String get summaryNoShow;

  /// No description provided for @summaryCancelledClient.
  ///
  /// In pt, this message translates to:
  /// **'cancelados pela cliente'**
  String get summaryCancelledClient;

  /// No description provided for @summaryCancelledLate.
  ///
  /// In pt, this message translates to:
  /// **'{count} em cima da hora'**
  String summaryCancelledLate(int count);

  /// No description provided for @summaryCancelledSalon.
  ///
  /// In pt, this message translates to:
  /// **'cancelados pelo salão'**
  String get summaryCancelledSalon;

  /// No description provided for @summaryNoShowRate.
  ///
  /// In pt, this message translates to:
  /// **'taxa de faltas'**
  String get summaryNoShowRate;

  /// No description provided for @summaryNoShowRateDetail.
  ///
  /// In pt, this message translates to:
  /// **'{noShow} faltas em {finished} atendimentos que terminaram'**
  String summaryNoShowRateDetail(int noShow, int finished);

  /// No description provided for @summaryLateRate.
  ///
  /// In pt, this message translates to:
  /// **'cancelados em cima da hora'**
  String get summaryLateRate;

  /// No description provided for @summaryLateRateDetail.
  ///
  /// In pt, this message translates to:
  /// **'{late} de {booked} agendados'**
  String summaryLateRateDetail(int late, int booked);

  /// No description provided for @summaryNoAppointments.
  ///
  /// In pt, this message translates to:
  /// **'ainda sem atendimentos'**
  String get summaryNoAppointments;

  /// No description provided for @summaryPercent.
  ///
  /// In pt, this message translates to:
  /// **'{value}%'**
  String summaryPercent(String value);

  /// No description provided for @summaryLoadFailed.
  ///
  /// In pt, this message translates to:
  /// **'Não deu para carregar o resumo. Tente de novo em instantes.'**
  String get summaryLoadFailed;

  /// No description provided for @summaryOwnerOnlyTitle.
  ///
  /// In pt, this message translates to:
  /// **'O resumo é da dona'**
  String get summaryOwnerOnlyTitle;

  /// No description provided for @summaryOwnerOnlyMessage.
  ///
  /// In pt, this message translates to:
  /// **'Só a dona vê o teste, o plano e os números do salão.'**
  String get summaryOwnerOnlyMessage;

  /// No description provided for @bannerTrialDismiss.
  ///
  /// In pt, this message translates to:
  /// **'Fechar por hoje'**
  String get bannerTrialDismiss;

  /// NGW-38: the suggestion to install, in Chrome and Edge.
  ///
  /// In pt, this message translates to:
  /// **'Instalar na tela inicial'**
  String get installTitle;

  /// NGW-38: what installing does.
  ///
  /// In pt, this message translates to:
  /// **'O Horélia Negócios abre como um app, em tela própria, sem a barra do navegador.'**
  String get installMessage;

  /// NGW-38: closes the suggestion for good on this device.
  ///
  /// In pt, this message translates to:
  /// **'Agora não'**
  String get installNotNow;

  /// NGW-38: opens the browser's question.
  ///
  /// In pt, this message translates to:
  /// **'Instalar'**
  String get installAction;

  /// NGW-38: the suggestion on the iPhone.
  ///
  /// In pt, this message translates to:
  /// **'Adicionar à Tela de Início'**
  String get installAppleTitle;

  /// NGW-38: what adding does, on the iPhone.
  ///
  /// In pt, this message translates to:
  /// **'Abre como um app, com o ícone da Horélia.'**
  String get installAppleMessage;

  /// NGW-38: opens the steps of Safari.
  ///
  /// In pt, this message translates to:
  /// **'Ver como'**
  String get installAppleSee;

  /// NGW-38: before the steps.
  ///
  /// In pt, this message translates to:
  /// **'No iPhone, pelo Safari:'**
  String get installAppleIntro;

  /// NGW-38: step 1.
  ///
  /// In pt, this message translates to:
  /// **'Toque em Compartilhar'**
  String get installStep1Title;

  /// NGW-38: step 1, where.
  ///
  /// In pt, this message translates to:
  /// **'O quadrado com a seta, na barra do Safari.'**
  String get installStep1Hint;

  /// NGW-38: step 2.
  ///
  /// In pt, this message translates to:
  /// **'Escolha \"Adicionar à Tela de Início\"'**
  String get installStep2Title;

  /// NGW-38: step 2, when it is not there.
  ///
  /// In pt, this message translates to:
  /// **'Role a lista para baixo se não aparecer.'**
  String get installStep2Hint;

  /// NGW-38: step 3.
  ///
  /// In pt, this message translates to:
  /// **'Toque em Adicionar'**
  String get installStep3Title;

  /// NGW-38: step 3, what happens.
  ///
  /// In pt, this message translates to:
  /// **'O Horélia Negócios aparece na tela, com o ícone da Horélia.'**
  String get installStep3Hint;

  /// NGW-38: closes the steps and does not show them again.
  ///
  /// In pt, this message translates to:
  /// **'Entendi'**
  String get installUnderstood;

  /// NGW-38: the notices of this browser in the menu.
  ///
  /// In pt, this message translates to:
  /// **'Avisos'**
  String get salonAreaNotifications;

  /// NGW-37 and push-sw.js: the title of a new appointment. Must match push-sw.js.
  ///
  /// In pt, this message translates to:
  /// **'Novo horário'**
  String get webPushNewTitle;

  /// NGW-37 and push-sw.js: the title of a cancellation. Must match push-sw.js.
  ///
  /// In pt, this message translates to:
  /// **'Horário cancelado pela cliente'**
  String get webPushCancelledTitle;

  /// NGW-37: title.
  ///
  /// In pt, this message translates to:
  /// **'Avisos neste navegador'**
  String get noticesTitle;

  /// NGW-37: under the title.
  ///
  /// In pt, this message translates to:
  /// **'Vale só para este navegador. Cada aparelho liga o seu.'**
  String get noticesLead;

  /// NGW-37: the switch.
  ///
  /// In pt, this message translates to:
  /// **'Novo horário e cancelamento pela cliente'**
  String get noticesSwitch;

  /// NGW-37: under the switch, for the owner and the management.
  ///
  /// In pt, this message translates to:
  /// **'Você recebe os do salão todo. A profissional recebe só os dela.'**
  String get noticesWho;

  /// NGW-37: under the switch, for a professional.
  ///
  /// In pt, this message translates to:
  /// **'Você recebe só os seus horários.'**
  String get noticesWhoProfessional;

  /// NGW-37: the example of the notice.
  ///
  /// In pt, this message translates to:
  /// **'Como chega'**
  String get noticesExampleTitle;

  /// NGW-37: the app in the example.
  ///
  /// In pt, this message translates to:
  /// **'Horélia Negócios'**
  String get noticesExampleApp;

  /// NGW-37: the time of the first example.
  ///
  /// In pt, this message translates to:
  /// **'agora'**
  String get noticesExampleNow;

  /// NGW-37: the time of the second example.
  ///
  /// In pt, this message translates to:
  /// **'há 2 min'**
  String get noticesExampleBefore;

  /// NGW-37: the body of the example of a new appointment.
  ///
  /// In pt, this message translates to:
  /// **'Terça 10/12, 14:30 · Escova'**
  String get noticesExampleNewBody;

  /// NGW-37: the body of the example of a cancellation.
  ///
  /// In pt, this message translates to:
  /// **'Terça 10/12, 14:30'**
  String get noticesExampleCancelledBody;

  /// NGW-37: where the notices work.
  ///
  /// In pt, this message translates to:
  /// **'Onde funciona'**
  String get noticesWhereTitle;

  /// NGW-37: where 1.
  ///
  /// In pt, this message translates to:
  /// **'Chrome e Edge no computador e no Android'**
  String get noticesWhereChrome;

  /// NGW-37: where 1, detail.
  ///
  /// In pt, this message translates to:
  /// **'Com o navegador aberto, mesmo com o Negócios fechado.'**
  String get noticesWhereChromeHint;

  /// NGW-37: where 2.
  ///
  /// In pt, this message translates to:
  /// **'iPhone'**
  String get noticesWhereIphone;

  /// NGW-37: where 2, detail.
  ///
  /// In pt, this message translates to:
  /// **'Só com o Negócios na tela de início, no iOS 16.4 ou mais novo.'**
  String get noticesWhereIphoneHint;

  /// NGW-37: where 3.
  ///
  /// In pt, this message translates to:
  /// **'Com o navegador fechado'**
  String get noticesWhereClosed;

  /// NGW-37: where 3, detail.
  ///
  /// In pt, this message translates to:
  /// **'O aviso chega quando ele abrir. O e-mail ao salão continua.'**
  String get noticesWhereClosedHint;

  /// NGW-37: the invitation before the browser asks.
  ///
  /// In pt, this message translates to:
  /// **'Saiba na hora quando uma cliente marcar ou cancelar'**
  String get noticesInviteTitle;

  /// NGW-37: the invitation, what shows.
  ///
  /// In pt, this message translates to:
  /// **'O aviso mostra o dia, a hora e o serviço. O nome da cliente não aparece, porque o aviso fica à vista na tela.'**
  String get noticesInviteMessage;

  /// NGW-37: turns the notices on (then the browser asks).
  ///
  /// In pt, this message translates to:
  /// **'Ligar'**
  String get noticesTurnOn;

  /// NGW-37: closes the invitation.
  ///
  /// In pt, this message translates to:
  /// **'Agora não'**
  String get noticesNotNow;

  /// NGW-37: refused.
  ///
  /// In pt, this message translates to:
  /// **'Os avisos estão bloqueados'**
  String get noticesDeniedTitle;

  /// NGW-37: refused, how to turn it back on.
  ///
  /// In pt, this message translates to:
  /// **'Você negou o pedido neste navegador. Para ligar: clique no cadeado ao lado do endereço, em Notificações, e escolha Permitir. Não pedimos de novo sozinhos.'**
  String get noticesDeniedMessage;

  /// NGW-37: no support.
  ///
  /// In pt, this message translates to:
  /// **'Este navegador não manda avisos'**
  String get noticesUnsupportedTitle;

  /// NGW-37: no support, what to do.
  ///
  /// In pt, this message translates to:
  /// **'Use o Chrome ou o Edge. O e-mail ao salão continua chegando.'**
  String get noticesUnsupportedMessage;

  /// NGW-37: iPhone in Safari.
  ///
  /// In pt, this message translates to:
  /// **'No iPhone, instale primeiro'**
  String get noticesAppleTitle;

  /// NGW-37: iPhone in Safari, why.
  ///
  /// In pt, this message translates to:
  /// **'Os avisos só funcionam com o Negócios na tela de início (iOS 16.4 ou mais novo).'**
  String get noticesAppleMessage;

  /// NGW-37: opens the steps to add to the home screen.
  ///
  /// In pt, this message translates to:
  /// **'Ver o passo a passo'**
  String get noticesAppleSteps;

  /// NGW-37: while the browser answers.
  ///
  /// In pt, this message translates to:
  /// **'Esperando a resposta do navegador. O interruptor fica travado.'**
  String get noticesBusy;

  /// NGW-37: turned off.
  ///
  /// In pt, this message translates to:
  /// **'Avisos desligados'**
  String get noticesOffTitle;

  /// NGW-37: turned off, what it means.
  ///
  /// In pt, this message translates to:
  /// **'Este navegador não recebe mais nada do salão.'**
  String get noticesOffMessage;

  /// NGW-37: turned on.
  ///
  /// In pt, this message translates to:
  /// **'Este navegador recebe os avisos.'**
  String get noticesOnMessage;

  /// NGW-37: failure.
  ///
  /// In pt, this message translates to:
  /// **'Não deu para ligar os avisos.'**
  String get noticesFailedTitle;

  /// NGW-37: failure, what to do.
  ///
  /// In pt, this message translates to:
  /// **'Tente de novo em instantes.'**
  String get noticesFailedMessage;

  /// NGW-37: try again.
  ///
  /// In pt, this message translates to:
  /// **'Tentar de novo'**
  String get noticesRetry;

  /// NGW-36 opened by a link before the approval: the trial starts there.
  ///
  /// In pt, this message translates to:
  /// **'O resumo aparece quando a Horélia aprovar o salão'**
  String get summaryBeforeApproval;

  /// NGW-36 before the approval: the way to the first steps.
  ///
  /// In pt, this message translates to:
  /// **'Ver os primeiros passos'**
  String get summaryBeforeApprovalAction;

  /// NGW-36 before the approval: why there is nothing yet.
  ///
  /// In pt, this message translates to:
  /// **'O teste grátis de 30 dias começa no dia da aprovação.'**
  String get summaryBeforeApprovalMessage;

  /// NGW-31: the second step locked, when the answer brings no time.
  ///
  /// In pt, this message translates to:
  /// **'Muitas tentativas. Por segurança, espere alguns minutos e tente de novo.'**
  String get secondStepLockedNoTime;

  /// NGW-31 and NGW-30: the code of the authenticator app already opened a session; she waits for the next one.
  ///
  /// In pt, this message translates to:
  /// **'Este código já foi usado. Espere o próximo aparecer no aplicativo.'**
  String get secondStepCodeAlreadyUsed;

  /// NGW-31: the authenticator app used is not the one of record of the account; a recovery code or Horélia resets it.
  ///
  /// In pt, this message translates to:
  /// **'Este aplicativo autenticador não é o cadastrado na sua conta. Use um código de recuperação ou fale com a Horélia.'**
  String get secondStepFactorNotRegistered;

  /// NGW-17: what the list is, on a wide screen.
  ///
  /// In pt, this message translates to:
  /// **'Horários marcados que ficaram com uma marca depois de uma mudança no salão. Eles continuam valendo até você decidir.'**
  String get toDecideIntro;

  /// NGW-17: what the list is, on a phone.
  ///
  /// In pt, this message translates to:
  /// **'Continuam valendo até você decidir.'**
  String get toDecideIntroShort;

  /// NGW-17: loading, for the screen reader.
  ///
  /// In pt, this message translates to:
  /// **'Carregando os horários para decidir'**
  String get toDecideLoading;

  /// NGW-17: empty.
  ///
  /// In pt, this message translates to:
  /// **'Nada para decidir'**
  String get toDecideEmptyTitle;

  /// NGW-17: empty, what shows here.
  ///
  /// In pt, this message translates to:
  /// **'Quando uma mudança deixar horários marcados com uma marca, eles aparecem aqui.'**
  String get toDecideEmptyMessage;

  /// NGW-17: offline.
  ///
  /// In pt, this message translates to:
  /// **'A lista aparece assim que a internet voltar.'**
  String get toDecideOfflineMessage;

  /// NGW-17: the group of filters, for the screen reader.
  ///
  /// In pt, this message translates to:
  /// **'Filtrar por motivo'**
  String get toDecideFilterLabel;

  /// NGW-17: the filter with every time.
  ///
  /// In pt, this message translates to:
  /// **'Todos'**
  String get toDecideFilterAll;

  /// NGW-17: a filter with its number ("Fora da jornada 2").
  ///
  /// In pt, this message translates to:
  /// **'{label} {count}'**
  String toDecideFilterChip(String label, int count);

  /// NGW-17: a filter, for the screen reader.
  ///
  /// In pt, this message translates to:
  /// **'{label}, {count, plural, =1{1 horário} other{{count} horários}}'**
  String toDecideFilterSemantic(String label, int count);

  /// NGW-17: the mark of a time whose professional was deactivated.
  ///
  /// In pt, this message translates to:
  /// **'Profissional desativada'**
  String get toDecideFlagStaffInactive;

  /// NGW-17: the mark of a time outside the professional's schedule.
  ///
  /// In pt, this message translates to:
  /// **'Fora da jornada'**
  String get toDecideFlagOutsideSchedule;

  /// NGW-17: the mark of a time whose service was paused or deleted.
  ///
  /// In pt, this message translates to:
  /// **'Serviço indisponível'**
  String get toDecideFlagServiceUnavailable;

  /// NGW-17: the mark of a time whose professional stopped doing the service.
  ///
  /// In pt, this message translates to:
  /// **'Não faz mais este serviço'**
  String get toDecideFlagStaffServiceRemoved;

  /// NGW-17: the short name of that mark in the filter.
  ///
  /// In pt, this message translates to:
  /// **'Não faz mais'**
  String get toDecideFilterStaffServiceRemoved;

  /// NGW-17: keeps the time; it leaves the list.
  ///
  /// In pt, this message translates to:
  /// **'Manter'**
  String get toDecideKeep;

  /// NGW-17: "Manter", for the screen reader.
  ///
  /// In pt, this message translates to:
  /// **'Manter o horário de {client}'**
  String toDecideKeepSemantic(String client);

  /// NGW-17: keeping, on the button.
  ///
  /// In pt, this message translates to:
  /// **'Mantendo…'**
  String get toDecideKeeping;

  /// NGW-17: cancelling, on the button.
  ///
  /// In pt, this message translates to:
  /// **'Cancelando…'**
  String get toDecideCancelling;

  /// NGW-17: quick notice after "Manter".
  ///
  /// In pt, this message translates to:
  /// **'Horário mantido. Ele sai desta lista, e a marca continua na agenda.'**
  String get toDecideKept;

  /// NGW-17: quick notice after cancelling.
  ///
  /// In pt, this message translates to:
  /// **'Horário cancelado. A cliente recebe o aviso e o horário fica livre.'**
  String get toDecideCancelled;

  /// NGW-17: someone else of the salon acted first (bold part).
  ///
  /// In pt, this message translates to:
  /// **'Este horário já foi resolvido.'**
  String get toDecideResolvedLead;

  /// NGW-17: someone else of the salon acted first.
  ///
  /// In pt, this message translates to:
  /// **'Outra pessoa do salão cancelou ou manteve. A lista foi atualizada.'**
  String get toDecideResolvedMessage;

  /// NGW-17: a time of the list, for the screen reader.
  ///
  /// In pt, this message translates to:
  /// **'{day}, {time}, {client}, {services}. {marks}'**
  String toDecideRowSemantic(
    String day,
    String time,
    String client,
    String services,
    String marks,
  );

  /// Spec 010 (FR-028, T114): depois do código, o computador do salão não foi marcado nem na segunda tentativa; ela saiu da conta e volta a entrar.
  ///
  /// In pt, this message translates to:
  /// **'Não conseguimos preparar este computador agora. Entre de novo em instantes.'**
  String get signInSharedDeviceFailed;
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
