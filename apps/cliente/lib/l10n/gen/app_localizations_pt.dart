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

  @override
  String homeGreeting(String name) {
    return 'Olá, $name!';
  }

  @override
  String get homeGreetingGuest => 'Bem-vinda!';

  @override
  String get homeSubtitle => 'O que vamos cuidar hoje?';

  @override
  String get searchHint => 'Buscar serviços ou lugares';

  @override
  String get searchClear => 'Limpar busca';

  @override
  String get nichesLabel => 'Tipos de serviço';

  @override
  String get homeBannerTitle => 'Seu tempo também é beleza';

  @override
  String get homeBannerAction => 'Agendar agora';

  @override
  String get homeNextAppointment => 'Seu próximo horário';

  @override
  String get seeAll => 'Ver todos';

  @override
  String get homeBookAgain => 'Agendar de novo';

  @override
  String get repeat => 'Repetir';

  @override
  String repeatLabel(String service, String place) {
    return 'Repetir $service em $place';
  }

  @override
  String get homeNearby => 'Perto de você';

  @override
  String get seeOnMap => 'Ver no mapa';

  @override
  String get homeGuestTitle => 'Entre para agendar';

  @override
  String get homeGuestMessage =>
      'Crie sua conta em segundos e acompanhe seus horários.';

  @override
  String get signInShort => 'Entrar';

  @override
  String get notificationsLabel => 'Notificações';

  @override
  String notificationsUnread(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Notificações, $count não lidas',
      one: 'Notificações, 1 não lida',
    );
    return '$_temp0';
  }

  @override
  String get myProfile => 'Meu perfil';

  @override
  String get homeNoPlacesTitle => 'Ainda não há lugares por perto';

  @override
  String get homeNoPlacesMessage =>
      'Estamos chegando à sua região. Volte em breve para ver os primeiros lugares.';

  @override
  String appointmentWith(String place, String professional) {
    return '$place · com $professional';
  }

  @override
  String get statusConfirmed => 'Confirmado';

  @override
  String get statusPending => 'Aguardando confirmação';

  @override
  String get dayToday => 'hoje';

  @override
  String get dayTomorrow => 'amanhã';

  @override
  String weekdayName(String day) {
    String _temp0 = intl.Intl.selectLogic(day, {
      'd1': 'segunda',
      'd2': 'terça',
      'd3': 'quarta',
      'd4': 'quinta',
      'd5': 'sexta',
      'd6': 'sábado',
      'other': 'domingo',
    });
    return '$_temp0';
  }

  @override
  String slotAt(String day, String time) {
    return '$day às $time';
  }

  @override
  String dayCommaTime(String day, String time) {
    return '$day, às $time';
  }

  @override
  String get placeNextSlot => 'Próximo horário:';

  @override
  String placeRatingLabel(String rating, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Nota $rating de 5, $count avaliações',
      one: 'Nota $rating de 5, 1 avaliação',
    );
    return '$_temp0';
  }

  @override
  String favoriteAdd(String name) {
    return 'Favoritar $name';
  }

  @override
  String favoriteRemove(String name) {
    return 'Tirar $name dos favoritos';
  }

  @override
  String distanceInMeters(int meters) {
    return '$meters m';
  }

  @override
  String distanceInKm(String km) {
    return '$km km';
  }

  @override
  String get discoverViewToggle => 'Ver em lista ou em mapa';

  @override
  String get viewList => 'Lista';

  @override
  String get viewMap => 'Mapa';

  @override
  String get filtersLabel => 'Filtros';

  @override
  String filtersActive(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Filtros, $count em uso',
      one: 'Filtros, 1 em uso',
    );
    return '$_temp0';
  }

  @override
  String get quickFiltersLabel => 'Filtros rápidos';

  @override
  String get quickToday => 'Horário hoje';

  @override
  String get quickNearest => 'Mais perto';

  @override
  String get quickBestRated => 'Melhor avaliados';

  @override
  String get quickOpenNow => 'Aberto agora';

  @override
  String placesCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count lugares',
      one: '1 lugar',
    );
    return '$_temp0';
  }

  @override
  String get discoverSearching => 'Buscando lugares';

  @override
  String get emptyTodayTitle => 'Nenhum horário livre hoje';

  @override
  String emptyTodayMessage(String query, String city) {
    return 'Os lugares com $query em $city já estão com a agenda de hoje cheia.';
  }

  @override
  String emptyTodayMessageNoQuery(String city) {
    return 'Os lugares em $city já estão com a agenda de hoje cheia.';
  }

  @override
  String get emptyTodayAction => 'Ver os próximos dias';

  @override
  String get emptySearchTitle => 'Nada encontrado por aqui';

  @override
  String emptySearchMessage(String query, String city) {
    return 'Não achamos lugares com “$query” em $city. Confira o nome ou tire algum filtro.';
  }

  @override
  String emptySearchMessageNoQuery(String city) {
    return 'Não achamos lugares em $city com esses filtros.';
  }

  @override
  String get clearFilters => 'Limpar filtros';

  @override
  String get emptyAlternatives => 'Com horário hoje por aqui';

  @override
  String get backToHome => 'Voltar para o Início';

  @override
  String mapLabel(String city, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Mapa de $city com $count lugares marcados',
      one: 'Mapa de $city com 1 lugar marcado',
    );
    return '$_temp0';
  }

  @override
  String get mapSearchArea => 'Buscar nesta área';

  @override
  String get mapLocate => 'Centralizar em mim';

  @override
  String get mapYouAreHere => 'Você está aqui';

  @override
  String mapSelected(String name) {
    return '$name, selecionado';
  }

  @override
  String get filtersClose => 'Fechar filtros';

  @override
  String get filterSort => 'Ordenar por';

  @override
  String get sortRelevance => 'Relevância';

  @override
  String get sortLowestPrice => 'Menor preço';

  @override
  String get filterWhen => 'Quando';

  @override
  String get whenToday => 'Hoje';

  @override
  String get whenTomorrow => 'Amanhã';

  @override
  String get filterDistance => 'Distância de você';

  @override
  String get filterPrice => 'Faixa de preço';

  @override
  String priceRange(String min, String max) {
    return '$min a $max';
  }

  @override
  String get filterHomeService => 'Atende a domicílio';

  @override
  String get filterWheelchair => 'Acessível para cadeira de rodas';

  @override
  String get filtersClear => 'Limpar';

  @override
  String get filtersApply => 'Ver lugares';

  @override
  String filtersApplyCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Ver $count lugares',
      one: 'Ver 1 lugar',
    );
    return '$_temp0';
  }

  @override
  String get filtersApplyNone => 'Nenhum lugar com esses filtros';

  @override
  String get searchServices => 'Serviços';

  @override
  String get searchPlaces => 'Lugares';

  @override
  String get searchRecent => 'Buscas recentes';

  @override
  String get searchClearRecent => 'Limpar';

  @override
  String serviceSuggestionInfo(String niche, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$niche · $count lugares',
      one: '$niche · 1 lugar',
    );
    return '$_temp0';
  }

  @override
  String searchNothing(String query) {
    return 'Nada com “$query” por enquanto. Confira se o nome está certo ou busque assim mesmo.';
  }

  @override
  String searchFor(String query) {
    return 'Buscar por “$query”';
  }

  @override
  String get comingSoonScreen => 'Esta parte do app chega em breve.';

  @override
  String get homeReminderAction => 'Ver horários';

  @override
  String get placeSoonTitle => 'Perfil do lugar';

  @override
  String get undo => 'Desfazer';

  @override
  String get save => 'Salvar';

  @override
  String get saving => 'Salvando…';

  @override
  String get favoritesEmptyTitle => 'Seus lugares preferidos ficam aqui';

  @override
  String get favoritesEmptyMessage =>
      'Toque no coração de um lugar para guardar e agendar de novo em dois toques.';

  @override
  String get favoritesEmptyAction => 'Descobrir lugares';

  @override
  String get favoritesGuestTitle => 'Entre para guardar seus lugares';

  @override
  String get favoritesGuestMessage =>
      'Com a sua conta, os lugares que você favoritar ficam aqui, prontos para agendar de novo.';

  @override
  String get favoriteRemoved => 'Tirado dos seus favoritos';

  @override
  String get favoriteRemoveFailed =>
      'Não deu para tirar dos favoritos. Tente de novo.';

  @override
  String get notificationsMarkAllRead => 'Marcar como lidas';

  @override
  String get notificationsToday => 'Hoje';

  @override
  String get notificationsThisWeek => 'Esta semana';

  @override
  String get notificationsEarlier => 'Antes';

  @override
  String get notificationsEmptyTitle => 'Tudo em dia por aqui';

  @override
  String get notificationsEmptyMessage =>
      'Confirmações, lembretes e vagas da lista de espera aparecem aqui quando chegarem.';

  @override
  String get notificationsEmptyAction => 'Escolher o que quero receber';

  @override
  String get notificationsGuestTitle => 'Entre para receber avisos';

  @override
  String get notificationsGuestMessage =>
      'Com a sua conta, as confirmações, os lembretes e as vagas da lista de espera chegam aqui.';

  @override
  String get notificationUnread => 'Não lida';

  @override
  String get notificationWaitlistAction => 'Quero a vaga';

  @override
  String get timeNow => 'Agora';

  @override
  String timeMinutesAgo(int minutes) {
    return 'Há $minutes min';
  }

  @override
  String timeHoursAgo(int hours) {
    return 'Há $hours h';
  }

  @override
  String dayAndTime(String day, String time) {
    return '$day, $time';
  }

  @override
  String get preferencesSectionAppointments => 'Sobre os seus horários';

  @override
  String get preferencesAlwaysOnTitle => 'Confirmações e lembretes';

  @override
  String get preferencesAlwaysOnMessage =>
      'Sempre ligados: fazem parte do agendamento';

  @override
  String get preferencesReminderLeadTitle => 'Antecedência do lembrete';

  @override
  String reminderLead(String lead) {
    String _temp0 = intl.Intl.selectLogic(lead, {
      'minutes30': '30 minutos antes',
      'hours2': '2 horas antes',
      'hours6': '6 horas antes',
      'other': '24 horas antes',
    });
    return '$_temp0';
  }

  @override
  String get preferencesSectionMore => 'O que mais você quer receber';

  @override
  String get preferencesWaitlistTitle => 'Vagas da lista de espera';

  @override
  String get preferencesWaitlistMessage =>
      'Quando abrir um horário que serve para você';

  @override
  String get preferencesCareTitle => 'Hora de voltar';

  @override
  String get preferencesCareMessage =>
      'Lembrete de manutenção dos seus serviços';

  @override
  String get preferencesMarketingTitle => 'Novidades e ofertas';

  @override
  String get preferencesMarketingMessage => 'Só enviamos se você deixar';

  @override
  String get preferencesSectionChannels => 'Por onde avisar';

  @override
  String get channelPush => 'Notificação do app';

  @override
  String get channelWhatsapp => 'WhatsApp';

  @override
  String get preferencesQuietHours =>
      'Das 21h às 8h a Horélia não envia avisos, só o que for do mesmo dia.';

  @override
  String get preferencesSaveFailedLead => 'Não deu para guardar a sua escolha.';

  @override
  String get preferencesSaveFailedMessage =>
      'Ela voltou ao que era. Tente de novo.';

  @override
  String get profileMyData => 'Meus dados';

  @override
  String profileOpenAccount(String name) {
    return 'Meus dados, $name';
  }

  @override
  String get profilePrivacy => 'Privacidade';

  @override
  String get profileHelp => 'Ajuda';

  @override
  String get profileTerms => 'Termos e privacidade';

  @override
  String get profileAbout => 'Sobre a Horélia';

  @override
  String profileVersion(String version) {
    return 'Versão $version';
  }

  @override
  String get profileBusinessTitle => 'Tem um salão ou atende por conta?';

  @override
  String get profileBusinessMessage => 'Conheça a Horélia Negócios';

  @override
  String get profileBusinessName => 'Horélia Negócios';

  @override
  String get profileSignOut => 'Sair da conta';

  @override
  String get profileSigningOut => 'Saindo…';

  @override
  String get profileSignOutFailed => 'Não deu para sair agora. Tente de novo.';

  @override
  String get profileGuestTitle => 'Você está como convidada';

  @override
  String get profileGuestMessage =>
      'Entre para agendar, guardar seus lugares preferidos e receber lembretes.';

  @override
  String get accountChangePhoto => 'Trocar foto';

  @override
  String get accountPhoneHelp =>
      'É por aqui que o salão fala com você e chegam os lembretes.';

  @override
  String get accountEmailHelp =>
      'É o e-mail da sua conta. Para trocar, fale com a ajuda.';

  @override
  String get accountSignInMethods => 'Formas de entrar';

  @override
  String signInMethodName(String method) {
    String _temp0 = intl.Intl.selectLogic(method, {
      'google': 'Google',
      'apple': 'Apple',
      'other': 'Código por e-mail',
    });
    return '$_temp0';
  }

  @override
  String get accountLinked => 'Ligado';

  @override
  String get accountSaved => 'Dados salvos';

  @override
  String get accountSaveFailedLead => 'Não deu para salvar os seus dados.';

  @override
  String get accountSaveFailedMessage => 'Nada mudou. Tente de novo.';

  @override
  String get privacyNotice =>
      'A Horélia guarda o seu nome, o seu celular e o seu e-mail para o salão atender você.';

  @override
  String get privacyNoticeStrong => 'Não vendemos nem repassamos esses dados.';

  @override
  String get privacySectionDevice => 'Permissões do aparelho';

  @override
  String get privacyLocationTitle => 'Localização';

  @override
  String get privacyLocationMessage => 'Só enquanto você usa o app';

  @override
  String get privacyPhotosTitle => 'Fotos';

  @override
  String get privacyPhotosMessage =>
      'Só quando você envia uma foto na avaliação';

  @override
  String get privacySectionData => 'Seus dados';

  @override
  String privacyMarketing(String state) {
    String _temp0 = intl.Intl.selectLogic(state, {
      'on': 'Ligadas · você escolhe por onde receber',
      'off': 'Desligadas · você escolhe por onde receber',
      'other': 'Você escolhe por onde receber',
    });
    return '$_temp0';
  }

  @override
  String get privacyExportTitle => 'Baixar uma cópia dos meus dados';

  @override
  String get privacyExportMessage => 'Enviamos para o seu e-mail';

  @override
  String get privacySectionAccount => 'Conta';

  @override
  String get deleteAccountAction => 'Excluir minha conta';

  @override
  String get privacyDeleteMessage => 'Apaga os seus dados da Horélia';

  @override
  String get deleteAccountTitle => 'Excluir a sua conta';

  @override
  String deleteAccountIntro(String name) {
    return 'Vamos sentir a sua falta, $name. Antes de confirmar, veja o que acontece.';
  }

  @override
  String deleteAccountAppointments(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'Os seus *$count horários marcados* são cancelados, e os salões são avisados.',
      one: 'O seu *horário marcado* é cancelado, e o salão é avisado.',
      zero: 'Você não tem horários marcados para cancelar.',
    );
    return '$_temp0';
  }

  @override
  String get deleteAccountData =>
      'O seu nome, o seu celular, o seu e-mail e a sua foto são apagados.';

  @override
  String get deleteAccountReviews =>
      'As suas avaliações continuam no ar, sem o seu nome.';

  @override
  String get deleteAccountRecords =>
      'O registro dos atendimentos já feitos fica guardado pelo prazo que a lei pede, sem os seus dados de contato.';

  @override
  String get deleteAccountUnderstand => 'Entendo que não dá para desfazer.';

  @override
  String get deleteAccountDeleting => 'Excluindo…';

  @override
  String get deleteAccountKeep => 'Manter minha conta';

  @override
  String get deleteAccountDemoLead => 'Esta é uma demonstração.';

  @override
  String get deleteAccountDemoMessage =>
      'Nada foi excluído: a sua conta continua aqui.';

  @override
  String get deleteAccountFailedLead => 'Não deu para excluir a sua conta.';

  @override
  String get deleteAccountFailedMessage => 'Nada foi apagado. Tente de novo.';
}
