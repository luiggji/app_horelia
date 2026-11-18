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

  @override
  String get welcomeTitle1 => 'Agende. Cuide. Viva a sua melhor versão.';

  @override
  String get welcomeBody1 =>
      'Encontre profissionais de confiança perto de você e agende em poucos toques.';

  @override
  String get welcomePhoto1 =>
      'Mulher de cabelos cacheados sorrindo num salão claro';

  @override
  String get welcomeTitle2 => 'Seu tempo também é beleza.';

  @override
  String get welcomeBody2 =>
      'Veja os horários livres e marque na hora, sem ligar e sem esperar resposta.';

  @override
  String get welcomePhoto2 =>
      'Mulher de roupão, sorrindo e cuidando da pele num ambiente claro';

  @override
  String get welcomeTitle3 => 'Mãos de confiança, pertinho de você.';

  @override
  String get welcomeBody3 =>
      'Conheça o trabalho, os preços e as avaliações de quem já foi antes de escolher.';

  @override
  String get welcomePhoto3 =>
      'Profissional de cabelos cacheados sorrindo no salão';

  @override
  String welcomeStep(int current, int total) {
    return 'Foto $current de $total';
  }

  @override
  String get signInOrCreate => 'Entrar ou criar conta';

  @override
  String get continueAsGuest => 'Continuar como convidada';

  @override
  String get signInTitle => 'Bem-vinda à Horélia';

  @override
  String get signInSubtitle =>
      'Entre em segundos. Se for a sua primeira vez, a conta é criada na hora.';

  @override
  String get signInGoogle => 'Continuar com Google';

  @override
  String get signInApple => 'Continuar com Apple';

  @override
  String get signInLastUsed => 'Último acesso';

  @override
  String get signInOrEmail => 'ou com o seu e-mail';

  @override
  String get emailLabel => 'E-mail';

  @override
  String get emailHint => 'voce@email.com';

  @override
  String get emailErrorRequired => 'Digite o seu e-mail.';

  @override
  String get emailErrorInvalid =>
      'Confira o e-mail: parece que falta alguma coisa.';

  @override
  String get signInSendCode => 'Receber código';

  @override
  String get signInNoPassword => 'Sem senha: enviamos um código de 6 dígitos.';

  @override
  String get legalContinue => 'Ao continuar, você aceita os';

  @override
  String get legalTerms => 'Termos de Uso';

  @override
  String get legalAnd => 'e a';

  @override
  String get legalPrivacy => 'Política de Privacidade';

  @override
  String get codeTitle => 'Digite o código';

  @override
  String get codeSentTo => 'Enviamos um código de 6 dígitos para';

  @override
  String get codeChangeEmail => 'Trocar e-mail';

  @override
  String get codeFieldLabel => 'Código de 6 dígitos';

  @override
  String get codeResendIn => 'Reenviar código em';

  @override
  String get codeResend => 'Enviar um código novo';

  @override
  String get codeSpamHint =>
      'Não achou? Confira a caixa de spam. O código é conferido assim que você digitar o último número.';

  @override
  String get codeError => 'Código incorreto. Confira e tente de novo.';

  @override
  String get codeTooManyAttempts =>
      'Muitas tentativas. Espere um pouco e tente de novo.';

  @override
  String get signUpTitle => 'Vamos nos conhecer';

  @override
  String get signUpSubtitle =>
      'Com esses dados, o salão sabe quem vai atender.';

  @override
  String get nameLabel => 'Nome completo';

  @override
  String get nameErrorRequired => 'Digite o seu nome.';

  @override
  String get nameErrorFull => 'Digite nome e sobrenome.';

  @override
  String get nameErrorInvalid => 'Use só letras no nome.';

  @override
  String get nameErrorTooLong => 'Esse nome está comprido demais.';

  @override
  String get phoneLabel => 'Celular com WhatsApp';

  @override
  String get phoneHint => '(43) 99999-0000';

  @override
  String get phoneHelp =>
      'É por aqui que chegam a confirmação e o lembrete do seu horário.';

  @override
  String get phoneErrorRequired => 'Digite o seu celular.';

  @override
  String get phoneErrorInvalid => 'Confira o número: DDD e 9 dígitos.';

  @override
  String get signUpAdult => 'Tenho 18 anos ou mais e aceito os';

  @override
  String get signUpAdultLabel =>
      'Tenho 18 anos ou mais e aceito os Termos de Uso e a Política de Privacidade';

  @override
  String get signUpAdultRequired =>
      'Para criar a conta, confirme que tem 18 anos ou mais e aceite os termos.';

  @override
  String get signUpMarketing => 'Quero receber novidades e ofertas.';

  @override
  String get signUpPrivacy =>
      'Só pedimos o seu nome e o seu celular. Seus dados não são vendidos nem compartilhados.';

  @override
  String get signUpSubmit => 'Concluir';

  @override
  String permissionStep(int current, int total) {
    return 'Passo $current de $total';
  }

  @override
  String get notNow => 'Agora não';

  @override
  String get locationTitle => 'Veja o que está perto de você';

  @override
  String get locationBody =>
      'Usamos a sua localização só para mostrar salões e profissionais próximos. Você pode desligar quando quiser.';

  @override
  String get locationAllow => 'Ativar localização';

  @override
  String get locationIllustration =>
      'Mapa com três lugares marcados perto de você';

  @override
  String get locationSamplePlace => 'Studio Bela Flor';

  @override
  String get locationSampleDetail => 'Cabelo · Unhas';

  @override
  String get locationSampleDistance => '450 m';

  @override
  String get notificationsTitle => 'Nunca perca um horário';

  @override
  String get notificationsBody =>
      'Avisamos quando o salão confirmar, antes do atendimento e quando abrir uma vaga para você.';

  @override
  String get notificationsAllow => 'Ativar notificações';

  @override
  String get notificationsIllustration =>
      'Exemplo de avisos: um lembrete de horário e uma vaga que abriu';

  @override
  String get notificationsSampleReminderTitle => 'Lembrete: amanhã às 14:30';

  @override
  String get notificationsSampleReminderBody =>
      'Manicure em gel no Studio Bela Flor';

  @override
  String get notificationsSampleReminderTime => 'agora';

  @override
  String get notificationsSampleSlotTitle => 'Abriu uma vaga';

  @override
  String get notificationsSampleSlotBody => 'Sábado às 10:00 com Ana Paula';

  @override
  String get notificationsSampleSlotTime => 'há 2 h';

  @override
  String get back => 'Voltar';

  @override
  String get codeChecking => 'Conferindo o código…';
}
