// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Portuguese (`pt`).
class AppLocalizationsPt extends AppLocalizations {
  AppLocalizationsPt([String locale = 'pt']) : super(locale);

  @override
  String get appTitle => 'Horélia';

  @override
  String get brandTagline => 'Beleza no seu tempo';

  @override
  String get splashSemanticLabel => 'Horélia. Beleza no seu tempo';

  @override
  String get loading => 'Carregando';

  @override
  String get tabHome => 'Início';

  @override
  String get tabAppointments => 'Agendamentos';

  @override
  String get tabDiscover => 'Descobrir';

  @override
  String get tabFavorites => 'Favoritos';

  @override
  String get tabProfile => 'Perfil';

  @override
  String get comingSoonTitle => 'Em breve';

  @override
  String get comingSoonHome =>
      'Aqui você vai ver os seus próximos horários e os lugares perto de você.';

  @override
  String get comingSoonAppointments =>
      'Aqui vão ficar os horários que você marcar, com lembrete e histórico.';

  @override
  String get comingSoonDiscover =>
      'Aqui você vai buscar serviços e lugares, na lista ou no mapa.';

  @override
  String get comingSoonFavorites =>
      'Os lugares e as profissionais que você salvar vão aparecer aqui.';

  @override
  String get comingSoonProfile =>
      'Aqui você vai cuidar da sua conta e das suas preferências.';

  @override
  String get errorOfflineTitle => 'Você está sem conexão';

  @override
  String get errorOfflineMessage =>
      'Confira o Wi-Fi ou os dados móveis. Quando a internet voltar, é só tentar de novo.';

  @override
  String get errorGenericTitle => 'Algo deu errado do nosso lado';

  @override
  String get errorGenericMessage =>
      'Não foi nada que você fez. Tente de novo em instantes.';

  @override
  String get tryAgain => 'Tentar de novo';

  @override
  String get demoPanelButton => 'Painel de demonstração';

  @override
  String get demoPanelTitle => 'Demonstração';

  @override
  String get demoPanelMessage =>
      'Só aparece nos builds de teste. Os dados são fictícios e nada é gravado.';

  @override
  String get demoScenarioTitle => 'O que as telas recebem';

  @override
  String get demoScenarioNormal => 'Normal';

  @override
  String get demoScenarioLoading => 'Carregando';

  @override
  String get demoScenarioEmpty => 'Vazio';

  @override
  String get demoScenarioOffline => 'Sem internet';

  @override
  String get demoScenarioError => 'Erro';

  @override
  String get demoScenarioSlotUnavailable => 'Horário indisponível';

  @override
  String get demoSessionTitle => 'Quem está usando';

  @override
  String get demoSessionGuest => 'Convidada';

  @override
  String get demoSessionSignedIn => 'Com conta';

  @override
  String get demoRestart => 'Recomeçar do início';
}
