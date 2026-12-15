// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Portuguese (`pt`).
class AppLocalizationsPt extends AppLocalizations {
  AppLocalizationsPt([String locale = 'pt']) : super(locale);

  @override
  String get appTitle => 'Horélia Negócios';

  @override
  String get brandTag => 'Negócios';

  @override
  String get brandSemantic => 'Horélia Negócios';

  @override
  String get privacyLink => 'Privacidade';

  @override
  String get termsLink => 'Termos de uso';

  @override
  String get linkSoon => 'Esta página fica pronta em breve.';

  @override
  String get signInPhotoTitle => 'Sua agenda, ao vivo\ne no seu tempo.';

  @override
  String get signInPhotoMessage =>
      'Cada horário que a cliente marca no app aparece aqui na hora, para toda a equipe.';

  @override
  String get signInTitle => 'Entrar';

  @override
  String get signInMessage =>
      'Use o e-mail com que você foi convidada para o salão. Enviamos um código de 6 dígitos, sem senha.';

  @override
  String get signInEmailLabel => 'E-mail';

  @override
  String get signInEmailHint => 'seu@email.com.br';

  @override
  String get signInEmailInvalid =>
      'Confira o e-mail. Ele precisa ter um @ e o endereço completo.';

  @override
  String get signInSubmit => 'Receber código';

  @override
  String get signInNoAccess =>
      'Ainda não tem acesso? Peça o convite à dona do salão.';

  @override
  String get sessionEndedNotice =>
      'A sua sessão terminou. Entre de novo para continuar.';

  @override
  String get codeTitle => 'Digite o código';

  @override
  String codeMessage(String email) {
    return 'Enviamos um código de 6 dígitos para $email. Ele vale por alguns minutos.';
  }

  @override
  String get codeFieldLabel => 'Código de 6 dígitos';

  @override
  String get codeWrong =>
      'Código errado ou vencido. Confira o e-mail ou peça um código novo.';

  @override
  String codeResendIn(int seconds) {
    return 'Enviar um código novo em $seconds s';
  }

  @override
  String get codeResend => 'Enviar um código novo';

  @override
  String get codeChangeEmail => 'Usar outro e-mail';

  @override
  String get codeChecking => 'Conferindo o código';

  @override
  String get back => 'Voltar';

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
  String get errorRateLimited =>
      'Muitas tentativas seguidas. Espere um minuto e tente de novo.';

  @override
  String get retry => 'Tentar de novo';

  @override
  String get loading => 'Carregando';

  @override
  String get signOut => 'Sair';

  @override
  String accountMenu(String name) {
    return 'Conta: $name';
  }

  @override
  String get accountFallbackName => 'Minha conta';

  @override
  String get roleOwner => 'Dona';

  @override
  String get roleManager => 'Gerência';

  @override
  String get roleProfessional => 'Profissional';

  @override
  String get establishmentsTitle => 'Escolha o salão';

  @override
  String establishmentsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'Você faz parte de $count salões. Troque quando quiser, no topo da agenda.',
      one: 'Você faz parte de 1 salão.',
    );
    return '$_temp0';
  }

  @override
  String get establishmentClosed => 'Encerrado';

  @override
  String get establishmentReadOnly =>
      'Somente leitura: dá para ver o histórico, sem marcar nada';

  @override
  String establishmentOpenSemantic(String name, String role) {
    return '$name, $role. Abrir a agenda';
  }

  @override
  String get invitationsTitle => 'Convite para você';

  @override
  String invitationMessage(String role) {
    return 'Convidou você para a equipe como $role.';
  }

  @override
  String invitationValidUntil(String date) {
    return 'Vale até $date';
  }

  @override
  String get invitationAccept => 'Aceitar';

  @override
  String invitationAcceptSemantic(String name) {
    return 'Aceitar o convite do $name';
  }

  @override
  String get invitationFailed =>
      'Não deu para aceitar o convite agora. Tente de novo.';

  @override
  String get invitationGone =>
      'Este convite não vale mais. Peça um novo à dona do salão.';

  @override
  String get invitationExpired =>
      'Este convite venceu. Peça à dona do salão para enviar um novo.';

  @override
  String get invitationEstablishmentClosed =>
      'Este salão foi encerrado, então o convite não vale mais.';

  @override
  String get establishmentsEmptyTitle =>
      'Você ainda não faz parte de nenhum salão';

  @override
  String get establishmentsEmptyMessage =>
      'Quando a dona do salão convidar você, o convite aparece aqui. Ele vai para o e-mail com que você entrou.';

  @override
  String get establishmentsEmptyAction => 'Ver de novo';

  @override
  String get notFoundTitle => 'Não encontramos esta página';

  @override
  String get notFoundMessage =>
      'O endereço pode estar errado ou o horário não é deste salão.';

  @override
  String get notFoundAction => 'Escolher o salão';

  @override
  String get liveLabel => 'Ao vivo';

  @override
  String get liveSemantic => 'Agenda ao vivo';

  @override
  String get switchSalon => 'Trocar de salão';

  @override
  String get todayButton => 'Hoje';

  @override
  String get previousDay => 'Dia anterior';

  @override
  String get nextDay => 'Dia seguinte';

  @override
  String get previousWeek => 'Semana anterior';

  @override
  String get nextWeek => 'Semana seguinte';

  @override
  String get viewDay => 'Dia';

  @override
  String get viewWeek => 'Semana';

  @override
  String get allProfessionals => 'Todas as profissionais';

  @override
  String get allShort => 'Todas';

  @override
  String get chooseProfessional => 'Escolher a profissional';

  @override
  String get blockTimeButton => 'Bloquear horário';

  @override
  String weekRange(String start, String end) {
    return '$start a $end';
  }

  @override
  String unclosedChip(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count sem fechar',
      one: '1 sem fechar',
    );
    return '$_temp0';
  }

  @override
  String columnAppointments(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count horários',
      one: '1 horário',
      zero: 'Nenhum horário',
    );
    return '$_temp0';
  }

  @override
  String get columnDayOff => 'Folga hoje';

  @override
  String dayOffWholeDay(String label) {
    return '$label · dia todo';
  }

  @override
  String get timeOffDayOff => 'Folga';

  @override
  String get timeOffVacation => 'Férias';

  @override
  String get timeOffAbsence => 'Ausência';

  @override
  String get entryBuffer => 'Limpeza';

  @override
  String entryBufferWithMinutes(int minutes) {
    return 'Limpeza · $minutes min';
  }

  @override
  String get entryBlocked => 'Bloqueado';

  @override
  String get entryBusy => 'Ocupado';

  @override
  String entryBusyDetail(String time) {
    return '$time · em outro lugar';
  }

  @override
  String entryDetail(String time, String service) {
    return '$time · $service';
  }

  @override
  String get clientDeleted => 'Conta excluída';

  @override
  String hour(String time) {
    return '$time';
  }

  @override
  String nowSemantic(String time) {
    return 'Agora, $time';
  }

  @override
  String get markUnclosed => 'Sem fechar';

  @override
  String get markOutsideSchedule => 'Fora da jornada';

  @override
  String get markStaffInactive => 'Profissional desativada';

  @override
  String get markServiceUnavailable => 'Serviço fora do ar';

  @override
  String get markLateCancel => 'Cancelou fora do prazo';

  @override
  String get markLateReschedule => 'Remarcou fora do prazo';

  @override
  String get markNoShow => 'Faltou';

  @override
  String get markAutoClosed => 'Fechado sozinho';

  @override
  String get markAccountDeleted => 'Conta excluída';

  @override
  String get attendanceConfirmed => 'Presença confirmada';

  @override
  String get attendanceNoAnswer => 'Presença sem resposta';

  @override
  String get statusConfirmed => 'Confirmado';

  @override
  String get statusCompleted => 'Concluído';

  @override
  String get statusNoShow => 'Faltou';

  @override
  String get statusCancelledByClient => 'Cancelado pela cliente';

  @override
  String get statusCancelledByEstablishment => 'Cancelado pelo salão';

  @override
  String entrySemantic(
    String start,
    String end,
    String client,
    String service,
    String professional,
    String extra,
  ) {
    return '$start a $end, $client, $service com $professional$extra';
  }

  @override
  String bufferSemantic(String start, String end) {
    return '$start a $end, limpeza';
  }

  @override
  String blockSemantic(String start, String end, String note) {
    return '$start a $end, bloqueado$note. Abrir para liberar';
  }

  @override
  String busySemantic(String start, String end) {
    return '$start a $end, ocupado em outro lugar';
  }

  @override
  String timeOffSemantic(String start, String end, String label) {
    return '$start a $end, $label';
  }

  @override
  String weekCellSemantic(
    String professional,
    String day,
    int count,
    String occupancy,
  ) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count horários',
      one: '1 horário',
      zero: 'nenhum horário',
    );
    return '$professional, $day, $_temp0, $occupancy. Abrir o dia';
  }

  @override
  String weekCellClosedSemantic(String professional, String day, String label) {
    return '$professional, $day, $label';
  }

  @override
  String weekMore(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '+$count horários',
      one: '+1 horário',
    );
    return '$_temp0';
  }

  @override
  String weekOccupancy(String booked, String total) {
    return '$booked de $total h ocupadas';
  }

  @override
  String get weekClosed => 'Fechado';

  @override
  String get weekDayOff => 'Folga';

  @override
  String weekStaffAppointments(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count horários',
      one: '1 horário',
      zero: 'Nenhum horário',
    );
    return '$_temp0';
  }

  @override
  String dayHeaderSemantic(String day, String today) {
    String _temp0 = intl.Intl.selectLogic(today, {
      'true': ', hoje',
      'other': '',
    });
    return '$day$_temp0';
  }

  @override
  String get unclosedTitle => 'Ficou sem fechar';

  @override
  String get unclosedMessage =>
      'Marque como concluído ou falta. O que ficar aberto vira concluído no fim do dia seguinte.';

  @override
  String get unclosedToday => 'Hoje';

  @override
  String get unclosedYesterday => 'Ontem';

  @override
  String unclosedBanner(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ficaram sem fechar.',
      one: '1 ficou sem fechar.',
    );
    return '$_temp0';
  }

  @override
  String get unclosedBannerAction => 'Marque como concluído ou falta.';

  @override
  String unclosedItemSemantic(
    String day,
    String time,
    String client,
    String service,
  ) {
    return '$day, $time, $client, $service. Abrir';
  }

  @override
  String get legendTitle => 'Como ler a agenda';

  @override
  String get legendOpen => 'Como ler';

  @override
  String get legendClose => 'Fechar a legenda';

  @override
  String get legendBooked => 'Marcado';

  @override
  String get legendAttended => 'Já atendido';

  @override
  String get legendBuffer => 'Limpeza';

  @override
  String get legendBlocked => 'Bloqueado';

  @override
  String get legendBusy => 'Ocupado em outro lugar';

  @override
  String get legendMarks => 'Marcas';

  @override
  String get agendaLoading => 'Carregando a agenda';

  @override
  String get agendaEmptyTitle => 'Nenhum horário neste dia';

  @override
  String get agendaEmptyMessage =>
      'Quando uma cliente marcar pelo app, o horário aparece aqui na hora.';

  @override
  String get agendaEmptyWeekTitle => 'Nenhum horário nesta semana';

  @override
  String get agendaEmptyAction => 'Ver a semana';

  @override
  String get agendaNoPermissionTitle => 'Sem acesso a este salão';

  @override
  String get agendaNoPermissionMessage =>
      'A dona pode ter retirado o seu acesso. Fale com ela ou escolha outro salão.';

  @override
  String get agendaChooseOther => 'Escolher outro salão';

  @override
  String get agendaAccessLost =>
      'Seu acesso a este salão foi retirado. Escolha outro salão.';

  @override
  String get agendaOfflineTitle => 'Você está sem conexão';

  @override
  String get agendaOfflineMessage =>
      'Confira o Wi-Fi ou os dados móveis. A agenda aparece assim que a internet voltar.';

  @override
  String agendaOfflineSince(String time) {
    return 'Sem conexão desde $time.';
  }

  @override
  String get agendaOfflineExplain =>
      'A agenda é a daquele momento; bloquear, cancelar e fechar voltam com a internet.';

  @override
  String get agendaReadOnly => 'Salão encerrado: a agenda é só para consulta.';

  @override
  String get agendaSuspended =>
      'Salão suspenso: nada novo é marcado até a Horélia liberar.';

  @override
  String get detailTitle => 'Detalhe do horário';

  @override
  String get detailClose => 'Fechar o detalhe';

  @override
  String get detailLoading => 'Carregando o horário';

  @override
  String get detailNotFoundTitle => 'Horário não encontrado';

  @override
  String get detailNotFoundMessage =>
      'Ele pode ser de outro salão ou estar fora do seu alcance.';

  @override
  String get detailWhatsapp => 'Conversar no WhatsApp';

  @override
  String detailWhatsappSemantic(String name) {
    return 'Conversar no WhatsApp com $name. Abre fora do app';
  }

  @override
  String detailTimeRange(String start, String end) {
    return '$start às $end';
  }

  @override
  String detailServiceWith(String professional, String start, String end) {
    return 'com $professional · $start às $end';
  }

  @override
  String detailBuffer(int minutes) {
    return 'Limpeza de $minutes min depois de cada uma';
  }

  @override
  String get detailNote => 'Recado da cliente';

  @override
  String get detailClientReason => 'Motivo da cliente';

  @override
  String get detailHistory => 'Histórico';

  @override
  String detailHistoryCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count registros',
      one: '1 registro',
    );
    return '$_temp0';
  }

  @override
  String get detailEnded => 'Esse horário já terminou.';

  @override
  String get detailEndedExplain =>
      'Marque se a cliente veio. Se ninguém marcar, ele vira concluído no fim de amanhã.';

  @override
  String get detailActionsLater =>
      'Concluir e Marcar falta aparecem no início do horário.';

  @override
  String get detailCancel => 'Cancelar horário';

  @override
  String get detailComplete => 'Concluir';

  @override
  String get detailNoShow => 'Marcar falta';

  @override
  String get detailCorrectNoShow => 'Corrigir para falta';

  @override
  String get detailCorrectCompleted => 'Corrigir para concluído';

  @override
  String get detailOfflineActions =>
      'Sem conexão: as ações voltam com a internet.';

  @override
  String historyBooked(String name) {
    return '$name marcou pelo app.';
  }

  @override
  String historyRescheduled(String name, String late) {
    String _temp0 = intl.Intl.selectLogic(late, {
      'true': ', fora do prazo',
      'other': '',
    });
    return '$name remarcou$_temp0.';
  }

  @override
  String historyAttendance(String name) {
    return '$name confirmou presença pelo app.';
  }

  @override
  String historyCancelledByClient(String name, String late) {
    String _temp0 = intl.Intl.selectLogic(late, {
      'true': ', fora do prazo',
      'other': '',
    });
    return '$name cancelou$_temp0.';
  }

  @override
  String historyCancelledByEstablishment(String name) {
    return '$name cancelou pelo salão.';
  }

  @override
  String historyCancelReason(String reason) {
    return 'Motivo: $reason';
  }

  @override
  String historyCompleted(String name) {
    return '$name marcou como concluído.';
  }

  @override
  String historyNoShow(String name) {
    return '$name marcou falta.';
  }

  @override
  String historyCorrected(String name) {
    return '$name corrigiu o fechamento.';
  }

  @override
  String historyOther(String name) {
    return '$name mudou o horário.';
  }

  @override
  String get historySystem => 'A Horélia';

  @override
  String get historyClient => 'A cliente';

  @override
  String historyWhen(String day, String time) {
    return '$day, $time';
  }

  @override
  String get cancelTitle => 'Cancelar horário';

  @override
  String get cancelReasonLabel => 'Motivo';

  @override
  String get cancelReasonHelp => 'Obrigatório. Fica só no histórico do salão.';

  @override
  String get cancelReasonRequired => 'Escreva o motivo para cancelar.';

  @override
  String get cancelReasonTooLong => 'O motivo pode ter até 300 caracteres.';

  @override
  String get cancelNotice =>
      'A cliente recebe um aviso neutro de que o salão cancelou, sem o motivo. O horário volta a ficar livre.';

  @override
  String get cancelConfirm => 'Cancelar horário';

  @override
  String get cancelKeep => 'Manter horário';

  @override
  String get cancelAlreadyStarted =>
      'Esse horário já começou e não pode mais ser cancelado. Use Concluir ou Marcar falta.';

  @override
  String get cancelAlreadyCancelledByClient =>
      'A cliente já tinha cancelado este horário.';

  @override
  String get cancelAlreadyCancelledBySalon =>
      'Este horário já foi cancelado por outra pessoa da equipe.';

  @override
  String get cancelAlreadyCompleted =>
      'Este horário já foi concluído por outra pessoa da equipe.';

  @override
  String get cancelAlreadyNoShow =>
      'Outra pessoa da equipe já marcou falta neste horário.';

  @override
  String get cancelDone => 'Horário cancelado. A cliente recebeu o aviso.';

  @override
  String textCounter(int count, int max) {
    return '$count/$max';
  }

  @override
  String get noShowTitle => 'A cliente faltou?';

  @override
  String get noShowMessage =>
      'A falta fica no histórico do horário. A dona ou a gerência pode corrigir em até 7 dias.';

  @override
  String get noShowConfirm => 'Marcar falta';

  @override
  String get completeTitle => 'Concluir o atendimento?';

  @override
  String get completeMessage =>
      'O horário fica como concluído no histórico. A dona ou a gerência pode corrigir em até 7 dias.';

  @override
  String get completeConfirm => 'Concluir';

  @override
  String get closeTooEarly =>
      'Ainda não dá para marcar falta: espere passar a tolerância depois do início do horário.';

  @override
  String get closeNotStarted => 'O horário ainda não começou.';

  @override
  String get closeWindowPassed =>
      'Passaram 7 dias: o fechamento não pode mais ser corrigido.';

  @override
  String get closeInvalid =>
      'A situação deste horário mudou. Veja o detalhe de novo.';

  @override
  String get closeDone => 'Horário fechado.';

  @override
  String get blockTitle => 'Bloquear horário';

  @override
  String get blockMessage =>
      'O intervalo some dos horários livres na hora. A cliente não vê o recado.';

  @override
  String get blockProfessional => 'Profissional';

  @override
  String get blockDay => 'Dia';

  @override
  String get blockStart => 'Começa';

  @override
  String get blockEnd => 'Termina';

  @override
  String get blockNote => 'Recado (opcional)';

  @override
  String get blockNoteHelp => 'Só a equipe vê.';

  @override
  String get blockSubmit => 'Bloquear';

  @override
  String get blockConflictTitle => 'Já tem horário marcado aí.';

  @override
  String blockConflictWithClient(String start, String end, String client) {
    return '$start às $end, $client.';
  }

  @override
  String blockConflictBusy(String start, String end) {
    return '$start às $end, ocupado em outro lugar.';
  }

  @override
  String get blockConflictHelp =>
      'Escolha outro intervalo ou cancele o horário antes.';

  @override
  String get blockInPast =>
      'Esse intervalo já começou. Escolha um horário a partir de agora.';

  @override
  String get blockInvalidPeriod =>
      'O fim precisa ser depois do início, num intervalo de até 24 horas.';

  @override
  String get blockEndBeforeStart => 'O fim precisa ser depois do início.';

  @override
  String get blockNoteTooLong => 'O recado pode ter até 300 caracteres.';

  @override
  String get blockDone => 'Horário bloqueado.';

  @override
  String get blockRelease => 'Liberar horário';

  @override
  String get blockReleaseMessage =>
      'O intervalo volta a ficar livre para as clientes na hora.';

  @override
  String get blockReleaseDone => 'Horário liberado.';

  @override
  String get blockDetailTitle => 'Horário bloqueado';

  @override
  String get blockGone => 'Esse bloqueio não existe mais.';

  @override
  String blockDayTomorrow(String day) {
    return 'Amanhã, $day';
  }

  @override
  String get forbiddenAction =>
      'Seu acesso a este salão não permite essa ação.';

  @override
  String get readOnlyAction =>
      'Este salão está encerrado: a agenda é só para consulta.';

  @override
  String get establishmentClosedAction =>
      'Este salão foi encerrado e a agenda não aceita mais mudanças. Atualize a página para ver como ela ficou.';

  @override
  String weekdayName(String day) {
    String _temp0 = intl.Intl.selectLogic(day, {
      'd1': 'segunda',
      'd2': 'terça',
      'd3': 'quarta',
      'd4': 'quinta',
      'd5': 'sexta',
      'd6': 'sábado',
      'd7': 'domingo',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String weekdayShort(String day) {
    String _temp0 = intl.Intl.selectLogic(day, {
      'd1': 'SEG',
      'd2': 'TER',
      'd3': 'QUA',
      'd4': 'QUI',
      'd5': 'SEX',
      'd6': 'SÁB',
      'd7': 'DOM',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String weekdayLetter(String day) {
    String _temp0 = intl.Intl.selectLogic(day, {
      'd1': 'S',
      'd2': 'T',
      'd3': 'Q',
      'd4': 'Q',
      'd5': 'S',
      'd6': 'S',
      'd7': 'D',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String monthName(String month) {
    String _temp0 = intl.Intl.selectLogic(month, {
      'm1': 'janeiro',
      'm2': 'fevereiro',
      'm3': 'março',
      'm4': 'abril',
      'm5': 'maio',
      'm6': 'junho',
      'm7': 'julho',
      'm8': 'agosto',
      'm9': 'setembro',
      'm10': 'outubro',
      'm11': 'novembro',
      'm12': 'dezembro',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String monthShort(String month) {
    String _temp0 = intl.Intl.selectLogic(month, {
      'm1': 'jan',
      'm2': 'fev',
      'm3': 'mar',
      'm4': 'abr',
      'm5': 'mai',
      'm6': 'jun',
      'm7': 'jul',
      'm8': 'ago',
      'm9': 'set',
      'm10': 'out',
      'm11': 'nov',
      'm12': 'dez',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String dateLong(int day, String month) {
    return '$day de $month';
  }

  @override
  String dateWeekdayLong(String weekday, int day, String month) {
    return '$weekday, $day de $month';
  }

  @override
  String dateShort(int day, String month) {
    return '$day $month';
  }

  @override
  String get todayLower => 'hoje';

  @override
  String get yesterdayLower => 'ontem';

  @override
  String get blockConflictOccupiedTitle => 'Esse intervalo já está ocupado.';

  @override
  String blockConflictBlocked(String start, String end) {
    return '$start às $end, bloqueado.';
  }

  @override
  String blockConflictTimeOff(String start, String end) {
    return '$start às $end, folga ou ausência.';
  }

  @override
  String get blockConflictOccupiedHelp => 'Escolha outro intervalo.';

  @override
  String listAnd(String first, String last) {
    return '$first e $last';
  }

  @override
  String blockConflictBuffer(String start, String end) {
    return '$start às $end, limpeza depois de um horário.';
  }

  @override
  String get navAgenda => 'Agenda';

  @override
  String get navReviews => 'Avaliações';

  @override
  String navReviewsUnanswered(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count sem resposta',
      one: '1 sem resposta',
    );
    return 'Avaliações, $_temp0';
  }

  @override
  String get navMenu => 'Menu do salão';

  @override
  String get reviewsTitle => 'Avaliações';

  @override
  String get reviewsFilterLabel => 'Filtrar avaliações';

  @override
  String get reviewsFilterAll => 'Todas';

  @override
  String get reviewsFilterUnanswered => 'Sem resposta';

  @override
  String reviewsFilterCount(String label, int count) {
    return '$label $count';
  }

  @override
  String reviewsFilterCountPhone(String label, int count) {
    return '$label · $count';
  }

  @override
  String get reviewsUnansweredTag => 'Sem resposta';

  @override
  String get reviewsReply => 'Responder';

  @override
  String get reviewsEditReply => 'Editar resposta';

  @override
  String get reviewsDeleteReply => 'Apagar resposta';

  @override
  String get reviewsRequestAnalysis => 'Pedir análise';

  @override
  String reviewsActionFor(String action, String author) {
    return '$action: avaliação de $author';
  }

  @override
  String reviewsReplyFrom(String salon) {
    return 'Resposta do $salon';
  }

  @override
  String get reviewsReplyFromSalon => 'Resposta do salão';

  @override
  String get reviewsReplyEdited => 'editada';

  @override
  String get reviewsReplyNotPublicDeleted =>
      'A cliente excluiu a conta: esta resposta não aparece mais no app.';

  @override
  String get reviewsReplyNotPublic => 'Esta resposta não aparece no app.';

  @override
  String reviewsMeta(String date, String services) {
    return '$date · $services';
  }

  @override
  String reviewsMetaStars(String date, String services, String stars) {
    return '$date · $services · $stars';
  }

  @override
  String reviewsStars(int rating) {
    String _temp0 = intl.Intl.pluralLogic(
      rating,
      locale: localeName,
      other: '$rating estrelas',
      one: '1 estrela',
    );
    return '$_temp0';
  }

  @override
  String reviewsStarsLabel(int rating) {
    return '$rating de 5 estrelas';
  }

  @override
  String reviewsDate(int day, String month) {
    return '$day de $month.';
  }

  @override
  String reviewsHighlight(String highlight) {
    String _temp0 = intl.Intl.selectLogic(highlight, {
      'service': 'Atendimento',
      'punctuality': 'Pontualidade',
      'result': 'Resultado',
      'ambience': 'Ambiente',
      'fairPrice': 'Preço justo',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String get reviewsSummaryTitle => 'Nota do salão';

  @override
  String reviewsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count avaliações',
      one: '1 avaliação',
      zero: 'Nenhuma avaliação',
    );
    return '$_temp0';
  }

  @override
  String reviewsThreshold(int threshold) {
    return 'As clientes veem a nota a partir de $threshold avaliações.';
  }

  @override
  String reviewsAverageSemantic(String average, String count) {
    return 'Nota do salão $average de 5, com $count';
  }

  @override
  String get reviewsHowTitle => 'Como funciona';

  @override
  String get reviewsHowAppears =>
      'A avaliação aparece na hora, com o primeiro nome e a inicial do sobrenome da cliente.';

  @override
  String get reviewsHowReply =>
      'O salão responde uma vez por avaliação e não muda nem apaga o que a cliente escreveu.';

  @override
  String get reviewsHowAnalysis =>
      'Avaliação com ofensa, dado pessoal, propaganda ou foto imprópria: peça análise. A equipe da Horélia decide se ela sai do ar.';

  @override
  String get reviewsProfessionalNotice =>
      'Só a dona e a gerência respondem às avaliações.';

  @override
  String get reviewsReportOpenTag => 'Análise pedida';

  @override
  String reviewsReportOpenNotice(String reason) {
    return 'Pedido de análise: $reason. A avaliação segue no ar até a decisão.';
  }

  @override
  String reviewsReportOpenNoticeDated(String date, String reason) {
    return 'Pedido de $date: $reason. A avaliação segue no ar até a decisão.';
  }

  @override
  String get reviewsReportDismissedTag => 'Análise: mantida';

  @override
  String get reviewsReportDismissedNotice =>
      'A Horélia analisou e manteve: a avaliação não fere as regras. Responder costuma ajudar.';

  @override
  String reviewsReportDismissedNoticeDated(String date) {
    return 'A Horélia analisou em $date e manteve: a avaliação não fere as regras. Responder costuma ajudar.';
  }

  @override
  String get reviewsTakenDownTag => 'Tirada do ar';

  @override
  String get reviewsTakenDownLead => 'Tirada do ar:';

  @override
  String reviewsTakenDownLeadDated(String date) {
    return 'Tirada do ar em $date:';
  }

  @override
  String reviewsTakenDownMessage(String reason) {
    return '$reason. Não aparece no app nem conta na nota.';
  }

  @override
  String get reviewsTakenDownMessagePlain =>
      'Não aparece no app nem conta na nota.';

  @override
  String get reviewsPhotoTakenDownLead => 'Uma foto foi tirada do ar:';

  @override
  String get reviewsPhotoTakenDownLeadPlain => 'Uma foto foi tirada do ar.';

  @override
  String reviewsPhotoTakenDownMessage(String reason) {
    return '$reason. O resto da avaliação segue no ar.';
  }

  @override
  String get reviewsPhotoTakenDownMessagePlain =>
      'O resto da avaliação segue no ar.';

  @override
  String reviewsPhotoLabel(int index, String author) {
    return 'Foto $index da avaliação de $author';
  }

  @override
  String get reviewsPhotoTakenDownLabel => 'Foto tirada do ar';

  @override
  String reviewsReason(String reason) {
    String _temp0 = intl.Intl.selectLogic(reason, {
      'offensive': 'Ofensa ou xingamento',
      'personalData': 'Dado pessoal (telefone, endereço, nome completo)',
      'advertising': 'Propaganda ou link',
      'inappropriatePhoto': 'Foto imprópria',
      'wrongPlace': 'Não é deste salão',
      'other': 'Outro motivo',
    });
    return '$_temp0';
  }

  @override
  String reviewsReasonShort(String reason) {
    String _temp0 = intl.Intl.selectLogic(reason, {
      'offensive': 'ofensa',
      'personalData': 'dado pessoal',
      'advertising': 'propaganda',
      'inappropriatePhoto': 'foto imprópria',
      'wrongPlace': 'não é deste salão',
      'other': 'outro motivo',
    });
    return '$_temp0';
  }

  @override
  String get reviewsReplyPanelTitle => 'Responder avaliação';

  @override
  String get reviewsEditPanelTitle => 'Editar resposta';

  @override
  String get reviewsReplySheetTitle => 'Responder';

  @override
  String get reviewsReplyField => 'Sua resposta';

  @override
  String get reviewsReplyHelper =>
      'Aparece no app embaixo da avaliação, com o nome do salão.';

  @override
  String reviewsReplyNotice(String name) {
    return 'A $name recebe um aviso no app. Você pode editar ou apagar depois; a avaliação dela nunca muda.';
  }

  @override
  String get reviewsEditNotice =>
      'A edição aparece no app sem um aviso novo para a cliente. A avaliação dela nunca muda.';

  @override
  String get reviewsPublishReply => 'Publicar resposta';

  @override
  String get reviewsPublishing => 'Publicando…';

  @override
  String get reviewsCancel => 'Cancelar';

  @override
  String get reviewsClose => 'Fechar';

  @override
  String get reviewsReplyFailedLead => 'Não deu para publicar.';

  @override
  String get reviewsReplyFailedMessage =>
      'O texto continua aqui. Tente de novo.';

  @override
  String get reviewsNotPublished =>
      'Esta avaliação saiu do ar e não aceita mais resposta nem pedido.';

  @override
  String reviewsReplyPublished(String name) {
    return 'Resposta publicada. A $name já vê no app.';
  }

  @override
  String get reviewsReplyUpdated => 'Resposta atualizada.';

  @override
  String get reviewsReplySavedNotPublic =>
      'Resposta salva. Ela não aparece no app: a conta da cliente foi excluída.';

  @override
  String get reviewsReplyRemoved => 'Resposta apagada.';

  @override
  String get reviewsDeleteTitle => 'Apagar a resposta?';

  @override
  String get reviewsDeleteMessage =>
      'A resposta sai do app da cliente. A avaliação continua no ar, e você pode responder de novo depois.';

  @override
  String get reviewsDeleteConfirm => 'Apagar resposta';

  @override
  String get reviewsDeleteKeep => 'Manter resposta';

  @override
  String get reviewsDeleting => 'Apagando…';

  @override
  String get reviewsDeleteFailed => 'Não deu para apagar. Tente de novo.';

  @override
  String get reviewsReportTitle => 'Pedir análise';

  @override
  String get reviewsReportReasonLabel => 'Motivo';

  @override
  String get reviewsReportNotice =>
      'A avaliação continua no ar até a Horélia decidir. A cliente não fica sabendo do pedido.';

  @override
  String get reviewsReportNoteLabel => 'Conte o motivo';

  @override
  String get reviewsReportNoteMissing =>
      'Obrigatório quando o motivo é “Outro”.';

  @override
  String reviewsReportNoteTooShort(int min) {
    return 'Escreva pelo menos $min caracteres.';
  }

  @override
  String get reviewsReportSend => 'Enviar pedido';

  @override
  String get reviewsReportSending => 'Enviando…';

  @override
  String get reviewsReportSent =>
      'Pedido enviado. A avaliação segue no ar até a Horélia decidir.';

  @override
  String get reviewsReportAlreadyDecided =>
      'A Horélia já analisou esta avaliação e a manteve. Não dá para pedir de novo.';

  @override
  String get reviewsReportFailed =>
      'Não deu para enviar o pedido. Tente de novo.';

  @override
  String get reviewsEmptyTitle => 'Ainda sem avaliações';

  @override
  String get reviewsEmptyMessage =>
      'Elas aparecem aqui depois dos atendimentos concluídos.';

  @override
  String get reviewsAllAnsweredTitle => 'Tudo respondido';

  @override
  String get reviewsAllAnsweredMessage =>
      'Nenhuma avaliação esperando a sua resposta.';

  @override
  String get reviewsSeeAll => 'Ver todas';

  @override
  String get reviewsOfflineMessage =>
      'As avaliações aparecem assim que a internet voltar.';

  @override
  String get reviewsLoading => 'Carregando as avaliações';

  @override
  String get reviewsLoadingMore => 'Carregando mais avaliações';

  @override
  String get reviewsMoreFailed => 'Não deu para carregar mais avaliações.';

  @override
  String get reviewsChooseSalon => 'Escolher outro salão';

  @override
  String get reviewsTopHighlights => 'As clientes destacam:';

  @override
  String reviewsHighlightCount(String highlight, int count) {
    return '$highlight ($count)';
  }

  @override
  String reviewsFilterCountLabel(String label, int count) {
    return '$label, $count';
  }

  @override
  String get reviewsNotFoundMessage =>
      'O endereço pode estar errado ou o salão não existe mais.';

  @override
  String get navToDecide => 'Para decidir';

  @override
  String navToDecideCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count horários',
      one: '1 horário',
    );
    return 'Para decidir, $_temp0';
  }

  @override
  String get navSalon => 'Salão';

  @override
  String get salonMenuTitle => 'Salão';

  @override
  String get salonMenuLabel => 'Partes do salão';

  @override
  String get salonPartServices => 'Serviços';

  @override
  String get salonPartTeam => 'Equipe';

  @override
  String get salonPartHours => 'Horários';

  @override
  String get salonPartTimeOff => 'Folgas';

  @override
  String get salonPartRules => 'Regras';

  @override
  String get salonPartIdentity => 'Identidade e fotos';

  @override
  String get salonHubIntro => 'O que a cliente vê e as regras da sua agenda.';

  @override
  String get salonHubServices => 'Nomes, preços, duração e quem faz';

  @override
  String get salonHubTeam => 'Quem atende, perfis e serviços de cada uma';

  @override
  String get salonHubHours => 'Horário do salão, fechamentos e feriados';

  @override
  String get salonHubTimeOff => 'Folgas e ausências da equipe';

  @override
  String get salonHubRules => 'Antecedência, cancelamento e tolerância';

  @override
  String get salonHubIdentity => 'Logo, capa, cor, frase e fotos';

  @override
  String get salonSuspendedLead => 'Seu salão está suspenso.';

  @override
  String get salonSuspendedBanner => 'As mudanças aparecem quando ele voltar.';

  @override
  String get salonReviewLead => 'Seu salão está em análise.';

  @override
  String get salonDraftLead => 'Seu salão está em rascunho.';

  @override
  String get salonNotPublicBanner =>
      'Pode mudar tudo à vontade: nada aparece para as clientes até a Horélia aprovar.';

  @override
  String get salonClosedLead => 'Salão encerrado: só consulta.';

  @override
  String get salonClosedBanner => 'Nada daqui pode ser mudado.';

  @override
  String get readOnlyBadge => 'Só consulta';

  @override
  String get readOnlyBadgeSemantic => 'Só consulta: você vê, mas não muda';

  @override
  String get salonPartComingTitle => 'Esta parte ainda está chegando';

  @override
  String get salonPartComingMessage =>
      'Ela entra numa próxima versão do Horélia Negócios.';

  @override
  String get unsavedChanges =>
      'Você tem mudanças não salvas. Sair mesmo assim?';

  @override
  String get unsavedChangesTitle => 'Sair sem salvar?';

  @override
  String get unsavedChangesLeave => 'Sair sem salvar';

  @override
  String get unsavedChangesStay => 'Continuar editando';

  @override
  String get refusalEstablishmentClosed =>
      'Este salão está encerrado. Nada pode ser mudado.';

  @override
  String get refusalAccountDeleted => 'Esta conta foi excluída.';

  @override
  String get refusalInvalidChange =>
      'Não conseguimos conferir esta mudança. Tente de novo.';

  @override
  String get refusalStaffMemberInactive =>
      'Esta profissional está desativada. Reative antes de marcar serviços.';

  @override
  String get refusalStaffMemberActive =>
      'Desative a profissional antes de apagar os dados.';

  @override
  String get refusalInvalidServiceName =>
      'Confira o nome do serviço: ele não pode ficar vazio nem passar do tamanho.';

  @override
  String get refusalServiceNameTaken =>
      'Já existe um serviço com este nome no salão.';

  @override
  String get refusalPriceRequired => 'Escreva o preço.';

  @override
  String get refusalPriceNotAllowed => 'Serviço sob avaliação não leva preço.';

  @override
  String get refusalInvalidPrice => 'Confira o preço.';

  @override
  String get refusalInvalidDuration => 'Confira a duração.';

  @override
  String get refusalVariantsTooFew => 'Com opções, são pelo menos duas.';

  @override
  String get refusalVariantsNotAllowed => 'Este modo de preço não leva opções.';

  @override
  String get refusalVariantIncomplete =>
      'Cada opção precisa de nome, preço e duração.';

  @override
  String get refusalAddonsNotAllowed =>
      'Este modo de preço não leva adicionais.';

  @override
  String get refusalTooManyItems =>
      'São muitas opções ou adicionais. Tire alguns.';

  @override
  String get refusalTextTooLong => 'Este texto passou do tamanho.';

  @override
  String get refusalVetoedTerm =>
      'Este texto tem uma palavra que a Horélia não aceita.';

  @override
  String get refusalServiceTypeInactive =>
      'Este tipo de serviço saiu da Horélia. Escolha outro.';

  @override
  String get refusalInvalidBuffer => 'Confira o intervalo de limpeza.';

  @override
  String get refusalInvalidMaintenanceCycle => 'Confira o ciclo de manutenção.';

  @override
  String get refusalServiceDeleted => 'Este serviço foi excluído.';

  @override
  String get refusalTakenDown =>
      'A Horélia tirou isto do ar. Só ela pode pôr de volta.';

  @override
  String get refusalInvalidStatusTransition =>
      'A situação mudou enquanto você olhava. Confira de novo.';

  @override
  String get refusalInvalidOrder =>
      'A lista mudou enquanto você ordenava. Confira de novo.';

  @override
  String get refusalStaffServiceMismatch =>
      'Uma das profissionais não é deste salão.';

  @override
  String get agendaConflictRefusal =>
      'Há horários marcados nesse período. Remarque ou cancele antes.';

  @override
  String get agendaConflictChanged => 'Um horário acabou de ser marcado.';

  @override
  String get agendaConflictChangedHint => 'Confira a lista de novo.';

  @override
  String get previewLoading => 'Conferindo o que muda';

  @override
  String get previewFailureTitle => 'Não deu para conferir o que muda';

  @override
  String get previewFailureMessage => 'Sem isso, nada é mudado. Tente de novo.';

  @override
  String get previewRetry => 'Tentar de novo';

  @override
  String get previewBack => 'Voltar';

  @override
  String get previewClose => 'Fechar';

  @override
  String get previewCloseSemantic => 'Fechar sem mudar nada';

  @override
  String get previewUnderstood => 'Entendi';

  @override
  String get previewSeeAgenda => 'Ver na agenda';

  @override
  String get previewSeeToDecide => 'Ver em Para decidir';

  @override
  String previewKeptAppointments(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'horários já marcados continuam valendo',
      one: 'horário já marcado continua valendo',
    );
    return '$_temp0';
  }

  @override
  String servicePriceChangePreview(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count horários já marcados continuam com o preço de quando foram marcados',
      one: '1 horário já marcado continua com o preço de quando foi marcado',
    );
    return '$_temp0';
  }

  @override
  String previewBlockingAppointments(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'horários marcados atrapalham esta mudança',
      one: 'horário marcado atrapalha esta mudança',
    );
    return '$_temp0';
  }

  @override
  String previewReleased(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count folgas e bloqueios deixam de valer e não voltam',
      one: '1 folga ou bloqueio deixa de valer e não volta',
    );
    return '$_temp0';
  }

  @override
  String previewTrimmed(String names) {
    return 'A jornada de $names muda para caber no horário do salão';
  }

  @override
  String staffNobodyElse(String service) {
    return 'Ninguém mais faz $service: a cliente deixa de ver este serviço';
  }

  @override
  String get previewKeptNote =>
      'Eles ficam marcados na agenda e você decide em cada um: manter ou cancelar com aviso à cliente.';

  @override
  String previewMore(int count) {
    return 'e mais $count';
  }

  @override
  String previewDay(String weekday, String day, String month) {
    return '$weekday, $day/$month';
  }

  @override
  String previewServiceWith(String services, String staff) {
    return '$services · com $staff';
  }

  @override
  String previewAppointmentSemantic(
    String day,
    String time,
    String client,
    String services,
    String staff,
  ) {
    return '$day, $time, $client, $services, com $staff';
  }

  @override
  String get previewScheduleBefore => 'Antes';

  @override
  String get previewScheduleAfter => 'Depois';

  @override
  String get previewDoneIntro =>
      'Decida agora ou depois, em Para decidir. Ao cancelar, a cliente recebe o aviso do salão e o horário fica livre.';

  @override
  String get previewCancelWithNotice => 'Cancelar com aviso';

  @override
  String get previewCancelled => 'Cancelado · cliente avisada';

  @override
  String previewCancelSemantic(String client) {
    return 'Cancelar com aviso o horário de $client';
  }

  @override
  String previewRescheduleSemantic(String client) {
    return 'Remarcar o horário de $client';
  }

  @override
  String get previewNothingReached => 'Nenhum horário marcado foi atingido.';

  @override
  String get servicesTitle => 'Serviços';

  @override
  String get servicesLoading => 'Carregando os serviços';

  @override
  String get servicesCreate => 'Criar serviço';

  @override
  String get servicesReorder => 'Mudar ordem';

  @override
  String get servicesReorderDone => 'Pronto';

  @override
  String servicesCategoryCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count serviços',
      one: '1 serviço',
    );
    return '$_temp0';
  }

  @override
  String get servicesNoStaffWarning =>
      'Ninguém faz este serviço: a cliente não vê';

  @override
  String get servicesNoScheduleWarning => 'Sem horário para agendar';

  @override
  String get servicesPaused => 'Pausado';

  @override
  String get servicesTakenDown => 'Tirado do ar pela Horélia';

  @override
  String servicesTakenDownReason(String reason) {
    return '$reason. Você pode editar o serviço, mas não reativar.';
  }

  @override
  String get servicesTakenDownLead => 'Motivo:';

  @override
  String servicesPriceFrom(String price) {
    return 'a partir de $price';
  }

  @override
  String get servicesPriceOnEvaluation => 'Sob avaliação';

  @override
  String servicesActions(String name) {
    return 'Ações de $name';
  }

  @override
  String get servicesEdit => 'Editar';

  @override
  String get servicesPause => 'Pausar';

  @override
  String get servicesReactivate => 'Reativar';

  @override
  String get servicesMoveUp => 'Mover para cima';

  @override
  String get servicesMoveDown => 'Mover para baixo';

  @override
  String servicesMoveUpOf(String name) {
    return 'Mover $name para cima';
  }

  @override
  String servicesMoveDownOf(String name) {
    return 'Mover $name para baixo';
  }

  @override
  String get servicesDelete => 'Excluir';

  @override
  String servicesMoved(String name, int position, String category) {
    return '$name agora é a $positionª de $category';
  }

  @override
  String servicesCategoryUp(String category) {
    return 'Subir a categoria $category';
  }

  @override
  String servicesCategoryDown(String category) {
    return 'Descer a categoria $category';
  }

  @override
  String get servicesEmptyTitle => 'Seu salão ainda não tem serviços';

  @override
  String get servicesEmptyMessage =>
      'Crie o primeiro: a cliente vê assim que você salvar.';

  @override
  String get servicesEmptyReadOnly =>
      'Quando a dona criar os serviços, eles aparecem aqui.';

  @override
  String get servicesOfflineMessage =>
      'Os serviços aparecem assim que a internet voltar.';

  @override
  String get servicesReadOnlyHint => 'Só a dona muda os serviços.';

  @override
  String get servicesHowClientSees => 'Como a cliente vê';

  @override
  String get servicesHowOrder => 'Na mesma ordem desta lista, por categoria.';

  @override
  String get servicesHowMinute =>
      'Cada mudança aparece no perfil do salão em até 1 minuto.';

  @override
  String get servicesHowPaused =>
      'Pausado some para a cliente e volta no mesmo lugar quando você reativa.';

  @override
  String get servicesHowBooked =>
      'Horário já marcado nunca muda de preço nem de duração.';

  @override
  String servicesCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'serviços no salão',
      one: 'serviço no salão',
    );
    return '$_temp0';
  }

  @override
  String servicesVisible(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count aparecem para as clientes',
      one: '1 aparece para as clientes',
      zero: 'nenhum aparece para as clientes',
    );
    return '$_temp0';
  }

  @override
  String servicePauseTitle(String name) {
    return 'Pausar $name?';
  }

  @override
  String get servicePauseIntro =>
      'O serviço some do perfil do salão para as clientes e volta no mesmo lugar quando você reativar.';

  @override
  String get servicePauseConfirm => 'Pausar serviço';

  @override
  String servicePausedTitle(String name) {
    return 'O serviço $name está pausado';
  }

  @override
  String servicePausedToast(String name) {
    return 'Serviço $name pausado. Ele some para as clientes em até 1 minuto.';
  }

  @override
  String serviceDeleteTitle(String name) {
    return 'Excluir $name?';
  }

  @override
  String get serviceDeleteIntro =>
      'Excluído não volta. Os horários já marcados continuam valendo.';

  @override
  String get serviceDeleteConfirm => 'Excluir serviço';

  @override
  String serviceDeletedTitle(String name) {
    return 'O serviço $name foi excluído';
  }

  @override
  String serviceDeletedToast(String name) {
    return 'Serviço $name excluído.';
  }

  @override
  String serviceReactivatedToast(String name) {
    return '$name voltou a aparecer para as clientes.';
  }

  @override
  String get servicePriceSaveTitle => 'Salvar o preço novo?';

  @override
  String get servicePriceSaveConfirm => 'Salvar';

  @override
  String get servicePriceSavedTitle => 'Serviço salvo';

  @override
  String get servicePriceSavedToast =>
      'Serviço salvo. Nenhum horário marcado foi atingido.';

  @override
  String get serviceNewTitle => 'Novo serviço';

  @override
  String get serviceBack => 'Serviços';

  @override
  String get serviceBackSemantic => 'Voltar para os serviços';

  @override
  String get serviceStatusActive => 'Ativo';

  @override
  String get serviceSectionMain => 'O serviço';

  @override
  String get serviceNiche => 'Categoria';

  @override
  String get serviceType => 'Tipo de serviço';

  @override
  String get serviceTypeLoading => 'Carregando os tipos';

  @override
  String get serviceTypeChooseNiche => 'Escolha a categoria primeiro';

  @override
  String get serviceChoose => 'Escolher';

  @override
  String get serviceName => 'Nome';

  @override
  String get serviceSectionPrice => 'Preço e duração';

  @override
  String get servicePriceMode => 'Como a cliente vê o preço';

  @override
  String get priceModeFixed => 'Fixo';

  @override
  String get priceModeFrom => 'A partir de';

  @override
  String get priceModeOnEvaluation => 'Sob avaliação';

  @override
  String get servicePrice => 'Preço';

  @override
  String get serviceDuration => 'Duração';

  @override
  String get serviceMinutes => 'min';

  @override
  String get serviceSamePriceNote =>
      'O preço e a duração são os mesmos para qualquer profissional que faça o serviço.';

  @override
  String get serviceWithOptionsNote =>
      'Com opções, valem o preço e a duração de cada opção.';

  @override
  String get serviceOptions => 'Opções';

  @override
  String get serviceOptionsHint =>
      'A cliente escolhe uma. Com opções, valem o preço e a duração da opção escolhida.';

  @override
  String get serviceOptional => 'opcional';

  @override
  String get serviceOptionsTitle => 'Pergunta que apresenta as opções';

  @override
  String get serviceOptionName => 'Nome da opção';

  @override
  String get serviceAddOption => 'Adicionar opção';

  @override
  String serviceRemoveItem(String name) {
    return 'Tirar $name';
  }

  @override
  String get serviceItemUnnamed => 'este item';

  @override
  String get serviceAddons => 'Adicionais';

  @override
  String get serviceAddonsHint => 'A cliente pode somar quantos quiser.';

  @override
  String get serviceAddonName => 'Nome do adicional';

  @override
  String get serviceAddAddon => 'Adicionar adicional';

  @override
  String get serviceSectionAbout => 'Para a cliente';

  @override
  String get serviceDescription => 'Descrição';

  @override
  String get servicePreparation => 'Antes de vir';

  @override
  String get servicePreparationHint =>
      'Aparece para a cliente antes de confirmar.';

  @override
  String get serviceSectionCare => 'Agenda e retorno';

  @override
  String get serviceBuffer => 'Intervalo de limpeza';

  @override
  String get serviceBufferHint =>
      'Tempo livre depois do atendimento, em minutos.';

  @override
  String get serviceCycle => 'Ciclo de manutenção';

  @override
  String get serviceCycleHint => 'Em quantos dias a cliente costuma voltar.';

  @override
  String get serviceCycleDays => 'dias';

  @override
  String get servicePhoto => 'Foto';

  @override
  String get servicePhotoNote =>
      'Sem foto, a cliente vê a imagem da categoria.';

  @override
  String get serviceStaff => 'Quem faz';

  @override
  String get serviceStaffHint =>
      'Só quem está marcada aparece para a cliente neste serviço.';

  @override
  String get serviceStaffEmpty => 'Ninguém na equipe ainda.';

  @override
  String get servicePhotoSection => 'Foto do serviço';

  @override
  String get servicePhotoHint =>
      'A foto aparece para a cliente no serviço. Você escolhe e troca na tela de fotos.';

  @override
  String get servicePhotoOpen => 'Ver a foto do serviço';

  @override
  String get serviceStatusSection => 'Tirar do ar';

  @override
  String get servicePauseHint =>
      'Pausado, o serviço some para a cliente e volta no mesmo lugar quando você reativar.';

  @override
  String get servicePausedHint => 'Pausado: a cliente não vê este serviço.';

  @override
  String get servicePauseButton => 'Pausar serviço';

  @override
  String get serviceReactivateButton => 'Reativar serviço';

  @override
  String get serviceDeleteHint =>
      'Excluído não volta. Os horários já marcados continuam valendo.';

  @override
  String get serviceDeleteButton => 'Excluir serviço';

  @override
  String get serviceUnsaved => 'Mudanças não salvas';

  @override
  String get serviceDiscard => 'Descartar mudanças';

  @override
  String get serviceSave => 'Salvar';

  @override
  String get serviceSavedToast =>
      'Serviço salvo. A cliente vê em até 1 minuto.';

  @override
  String serviceCreatedToast(String name) {
    return 'Serviço $name criado. A cliente vê em até 1 minuto.';
  }

  @override
  String get serviceOnlyOwner => 'Só a dona muda os serviços';

  @override
  String get serviceNotFoundTitle => 'Este serviço não existe mais';

  @override
  String get serviceNotFoundMessage =>
      'Ele pode ter sido excluído, ou o endereço está errado.';

  @override
  String get serviceBackToList => 'Ver os serviços';

  @override
  String get serviceLoading => 'Carregando o serviço';

  @override
  String get markStaffServiceRemoved => 'Não faz mais este serviço';

  @override
  String get teamTitle => 'Equipe';

  @override
  String get teamLoading => 'Carregando a equipe';

  @override
  String get teamOfflineMessage =>
      'A equipe aparece assim que a internet voltar.';

  @override
  String get teamEmptyTitle => 'Ninguém na equipe ainda';

  @override
  String get teamEmptyMessage =>
      'Adicione quem atende no salão. Se você também atende, comece por você.';

  @override
  String get teamEmptyReadOnly =>
      'Quando a dona adicionar a equipe, ela aparece aqui.';

  @override
  String get teamAdd => 'Adicionar profissional';

  @override
  String get teamAddMe => 'Eu também atendo';

  @override
  String get teamAddMeTitle => 'Você também atende?';

  @override
  String get teamAddMeMessage =>
      'Crie o seu cadastro de profissional numa ação só. Ele conta para o limite do plano.';

  @override
  String get teamReorder => 'Mudar ordem';

  @override
  String get teamReorderDone => 'Pronto';

  @override
  String staffPlanUsage(int active, int max, String plan) {
    return '$active de $max ativas no plano $plan';
  }

  @override
  String teamLimitLead(String plan, int max) {
    return 'Seu plano $plan permite $max profissionais ativas.';
  }

  @override
  String teamLimitMessage(String next, int nextMax) {
    return 'Para ativar mais uma, o plano $next permite $nextMax. Fale com a Horélia para mudar de plano.';
  }

  @override
  String get teamLimitNoNext => 'Fale com a Horélia para mudar de plano.';

  @override
  String get teamLimitDismiss => 'Entendi';

  @override
  String get teamOverPlanLead => 'O plano do salão mudou.';

  @override
  String get teamOverPlanMessage =>
      'Ninguém foi desativado. Para ativar outra profissional, desative uma antes ou fale com a Horélia para mudar o plano.';

  @override
  String teamPlanTitle(String plan) {
    return 'Plano $plan';
  }

  @override
  String teamPlanCount(int active, int max) {
    return '$active de $max';
  }

  @override
  String get teamPlanActive => 'profissionais ativas';

  @override
  String get teamHowTitle => 'Como funciona';

  @override
  String get teamHowOrder => 'A cliente vê a equipe nesta ordem.';

  @override
  String get teamHowDeactivate =>
      'Desativar tira a profissional do perfil e guarda o cadastro.';

  @override
  String get teamHowBooked =>
      'Horário já marcado com ela continua valendo até você decidir.';

  @override
  String get teamStatusActive => 'Ativa';

  @override
  String get teamStatusInactive => 'Desativada';

  @override
  String get teamNoAccess => 'Sem acesso';

  @override
  String get teamNoAccessHint =>
      'Ela não entra mais no Horélia Negócios. O cadastro continua na equipe.';

  @override
  String teamServicesCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count serviços',
      one: '1 serviço',
      zero: 'Nenhum serviço',
    );
    return '$_temp0';
  }

  @override
  String get teamMeBadge => 'Você';

  @override
  String get teamInactiveTitle => 'Desativadas';

  @override
  String get teamInactiveHint => 'não aparecem para as clientes';

  @override
  String get teamReactivate => 'Reativar';

  @override
  String get teamDeactivate => 'Desativar';

  @override
  String get teamEdit => 'Editar';

  @override
  String get teamMoveUp => 'Mover para cima';

  @override
  String get teamMoveDown => 'Mover para baixo';

  @override
  String teamActions(String name) {
    return 'Ações de $name';
  }

  @override
  String teamMoveUpOf(String name) {
    return 'Mover $name para cima';
  }

  @override
  String teamMoveDownOf(String name) {
    return 'Mover $name para baixo';
  }

  @override
  String teamMoved(String name, int position) {
    return '$name agora é a $positionª da equipe';
  }

  @override
  String get teamReadOnlyHint => 'Só a dona muda a equipe.';

  @override
  String teamDataErased(String date) {
    return 'Dados apagados em $date';
  }

  @override
  String teamReactivatedToast(String name) {
    return '$name voltou para a equipe.';
  }

  @override
  String teamDeactivateTitle(String name) {
    return 'Desativar $name?';
  }

  @override
  String get staffDeactivatePreview =>
      'Os horários marcados continuam valendo e ficam marcados na agenda para você decidir. As folgas e os bloqueios futuros deixam de valer e não voltam se ela for reativada.';

  @override
  String teamDeactivatedTitle(String name) {
    return 'O cadastro de $name está desativado';
  }

  @override
  String teamDeactivatedToast(String name) {
    return 'O cadastro de $name foi desativado e não aparece mais para as clientes.';
  }

  @override
  String get teamRefusalLimit =>
      'O plano do salão não tem vaga para mais uma profissional ativa.';

  @override
  String get teamRefusalDisplayName => 'O nome precisa ter de 2 a 40 letras.';

  @override
  String get teamRefusalAlreadyLinked =>
      'Você já tem um cadastro de profissional neste salão.';

  @override
  String get teamRefusalStillActive =>
      'Desative a profissional antes de apagar os dados dela.';

  @override
  String get staffInactiveRefusal => 'Esta profissional está desativada';

  @override
  String get staffBack => 'Equipe';

  @override
  String get staffBackSemantic => 'Voltar para a equipe';

  @override
  String get staffNewTitle => 'Nova profissional';

  @override
  String get staffMyProfile => 'Meu perfil';

  @override
  String get staffLoading => 'Carregando o cadastro';

  @override
  String get staffNotFoundTitle => 'Não encontramos esta profissional';

  @override
  String get staffNotFoundMessage =>
      'Ela pode ser de outro salão ou o endereço está incompleto.';

  @override
  String get staffBackToTeam => 'Ver a equipe';

  @override
  String get staffOfflineMessage =>
      'O cadastro aparece assim que a internet voltar.';

  @override
  String get staffOnlyOwner => 'Só a dona muda a equipe';

  @override
  String get staffTabsSemantic => 'Partes do cadastro';

  @override
  String get staffTabProfile => 'Perfil';

  @override
  String get staffTabServices => 'Serviços';

  @override
  String get staffTabSchedule => 'Jornada';

  @override
  String get staffTabPortfolio => 'Portfólio';

  @override
  String get staffSeeTimeOff => 'Ver folgas';

  @override
  String get staffMyTimeOff => 'Minhas folgas';

  @override
  String get staffErase => 'Apagar dados pessoais';

  @override
  String staffInactiveLead(String name) {
    return 'O cadastro de $name está desativado.';
  }

  @override
  String get staffInactiveMessage =>
      'Não aparece para as clientes e fica guardado. Folgas e bloqueios que ela tinha não voltam ao reativar.';

  @override
  String get staffDataErasedMessage =>
      'Sem foto, especialidades, apresentação e portfólio. Pode ser reativada, e volta assim.';

  @override
  String get staffProfileSection => 'Perfil público';

  @override
  String get staffPhoto => 'Foto';

  @override
  String get staffPhotoHint =>
      'Rosto bem visível, luz natural. A foto se troca em Identidade e fotos.';

  @override
  String get staffPhotoChange => 'Trocar foto';

  @override
  String get staffDisplayName => 'Nome de exibição';

  @override
  String get staffRoleShort => 'Especialidade curta';

  @override
  String get staffRoleLong => 'Especialidades';

  @override
  String get staffRoleLongHint => 'Aparece no perfil dela.';

  @override
  String get staffBio => 'Apresentação';

  @override
  String get staffBioHint => 'Escreva como ela se apresentaria.';

  @override
  String staffCounter(int count, int max) {
    return '$count/$max';
  }

  @override
  String get staffHowClientSees => 'Como a cliente vê';

  @override
  String get staffHiddenWhileInactive =>
      'Ela não aparece para as clientes enquanto estiver desativada.';

  @override
  String get staffPortfolioTitle => 'Portfólio';

  @override
  String staffPortfolioCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count fotos, cada uma ligada a um serviço que ela faz.',
      one: '1 foto, ligada a um serviço que ela faz.',
      zero:
          'Nenhuma foto ainda. Cada foto fica ligada a um serviço que ela faz.',
    );
    return '$_temp0';
  }

  @override
  String get staffPortfolioOpen => 'Abrir o portfólio';

  @override
  String get staffServicesSection => 'Serviços que ela faz';

  @override
  String get staffServicesHint =>
      'Preço e duração são os mesmos para qualquer profissional.';

  @override
  String get staffServicesEmpty => 'O salão ainda não tem serviços.';

  @override
  String get staffServicesUnavailable =>
      'Não deu para ler os serviços agora. Tente de novo em instantes.';

  @override
  String get staffBeforeSaveTitle => 'Antes de salvar';

  @override
  String get staffBeforeSaveBody =>
      'Desmarcar um serviço não muda nenhum horário já marcado. Ao salvar, a folha \"O que muda\" mostra a lista para você confirmar.';

  @override
  String get staffScheduleSection => 'Jornada da semana';

  @override
  String staffScheduleTimeZone(String zoneName) {
    return 'Horários no $zoneName';
  }

  @override
  String get staffZoneBrasilia => 'horário de Brasília';

  @override
  String get staffSameAsSalon => 'Igual ao horário do salão';

  @override
  String staffDayOffOf(String weekday) {
    return '$weekday: não atende';
  }

  @override
  String staffRange(String start, String end) {
    return '$start às $end';
  }

  @override
  String get staffRangeTo => 'às';

  @override
  String staffStartOf(String weekday, String time) {
    return 'Início em $weekday: $time';
  }

  @override
  String staffEndOf(String weekday, String time) {
    return 'Fim em $weekday: $time';
  }

  @override
  String staffAddRange(String weekday) {
    return 'Mais uma faixa em $weekday';
  }

  @override
  String staffRemoveRange(String weekday, String range) {
    return 'Tirar a faixa $range de $weekday';
  }

  @override
  String get staffScheduleUnavailable => 'Não deu para ler a jornada agora.';

  @override
  String get staffScheduleInverted =>
      'O fim de cada faixa precisa ser depois do início.';

  @override
  String get staffScheduleOverlap =>
      'As faixas de um dia não podem se sobrepor.';

  @override
  String get staffScheduleOutside =>
      'A jornada precisa caber no horário do salão.';

  @override
  String get staffScheduleNone => 'Sem jornada';

  @override
  String get staffSalonHoursTitle => 'Horário do salão';

  @override
  String get staffSalonHoursHint => 'A jornada precisa caber nele.';

  @override
  String get staffSalonClosed => 'Fechado';

  @override
  String get staffChangeSalonHours => 'Mudar o horário do salão';

  @override
  String get staffSetByOwner => 'Definidos pela dona';

  @override
  String get staffSetByOwnerLock => 'Só a dona muda';

  @override
  String get staffMyServices => 'Serviços que faço';

  @override
  String get staffMySchedule => 'Minha jornada';

  @override
  String get staffServicesNoneSelected => 'Nenhum serviço marcado';

  @override
  String get staffUnsaved => 'Mudanças não salvas';

  @override
  String get staffDiscard => 'Descartar mudanças';

  @override
  String get staffSave => 'Salvar';

  @override
  String get staffSavedToast => 'Cadastro salvo. A cliente vê em até 1 minuto.';

  @override
  String staffCreatedToast(String name) {
    return '$name entrou na equipe.';
  }

  @override
  String staffSavePreviewTitle(String name) {
    return 'Salvar as mudanças de $name?';
  }

  @override
  String get staffSavePreviewIntro =>
      'Os horários já marcados continuam valendo e ficam marcados na agenda para você decidir.';

  @override
  String staffSavedDoneTitle(String name) {
    return 'As mudanças de $name estão salvas';
  }

  @override
  String staffEraseTitle(String name) {
    return 'Apagar os dados pessoais de $name?';
  }

  @override
  String get staffErasePhoto => 'A foto';

  @override
  String get staffEraseTexts => 'As especialidades e a apresentação';

  @override
  String staffErasePortfolio(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'As $count fotos do portfólio',
      one: 'A foto do portfólio',
      zero: 'O portfólio',
    );
    return '$_temp0';
  }

  @override
  String get staffEraseWarnLead => 'Isso não dá para desfazer.';

  @override
  String get staffEraseWarnMessage =>
      'Os arquivos saem do armazenamento em até 24 horas. O nome continua só nos horários passados e no histórico do salão.';

  @override
  String get staffEraseButton => 'Apagar dados';

  @override
  String get staffEraseBack => 'Voltar';

  @override
  String staffErasedToast(String name) {
    return 'Os dados pessoais de $name foram apagados.';
  }

  @override
  String get staffLimitTitle => 'Seu plano está no limite';

  @override
  String scheduleZoneName(String zone, String name) {
    String _temp0 = intl.Intl.selectLogic(zone, {
      'brasilia': 'horário de Brasília',
      'amazonas': 'horário do Amazonas',
      'acre': 'horário do Acre',
      'noronha': 'horário de Fernando de Noronha',
      'other': 'fuso $name',
    });
    return '$_temp0';
  }

  @override
  String hoursTimeZone(String zoneName) {
    return 'Horários no $zoneName';
  }

  @override
  String get hoursTitle => 'Horários do salão';

  @override
  String get hoursLoading => 'Carregando os horários';

  @override
  String get hoursOfflineMessage =>
      'Os horários aparecem assim que a internet voltar.';

  @override
  String get hoursWeek => 'Semana';

  @override
  String get hoursClientSees => 'A cliente vê na aba Sobre';

  @override
  String get hoursClosed => 'Fechado';

  @override
  String get hoursOpen => 'Aberto';

  @override
  String get hoursRangeTo => 'às';

  @override
  String hoursRangeStart(String weekday, int number) {
    return '$weekday, faixa $number: abre às';
  }

  @override
  String hoursRangeEnd(String weekday, int number) {
    return '$weekday, faixa $number: fecha às';
  }

  @override
  String hoursAddRange(String weekday) {
    return 'Somar uma faixa na $weekday';
  }

  @override
  String hoursRemoveRange(String weekday, int number) {
    return 'Tirar a faixa $number da $weekday';
  }

  @override
  String hoursDayClosedSemantic(String weekday) {
    return '$weekday: fechado';
  }

  @override
  String get hoursIssueInvalidTime => 'Escreva a hora como 09:00.';

  @override
  String get hoursIssueInverted => 'A faixa termina antes de começar.';

  @override
  String get hoursIssuePastMidnight =>
      'A faixa passa da meia-noite. Termine até as 23:59.';

  @override
  String hoursIssueOverlaps(String weekday, String time) {
    return 'As faixas da $weekday se sobrepõem: uma começa às $time, antes da anterior terminar.';
  }

  @override
  String hoursIssuesCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Confira as $count faixas marcadas.',
      one: 'Confira a faixa marcada.',
    );
    return '$_temp0';
  }

  @override
  String get hoursUnsaved => 'Mudanças não salvas';

  @override
  String get hoursDiscard => 'Descartar mudanças';

  @override
  String get hoursSave => 'Salvar';

  @override
  String get hoursSaveTitle => 'Salvar o horário do salão?';

  @override
  String hoursSaveIntro(String zoneName) {
    return 'Tudo no $zoneName.';
  }

  @override
  String get hoursSaveConfirm => 'Salvar horário e jornadas';

  @override
  String get hoursSavedTitle => 'Horário salvo';

  @override
  String get hoursSavedToast => 'Horário salvo. A cliente vê em até 1 minuto.';

  @override
  String hoursTrimmedToast(String names) {
    return 'Horário salvo. A jornada de $names foi ajustada.';
  }

  @override
  String get hoursOnlyOwner => 'Só a dona muda os horários.';

  @override
  String get hoursClosures => 'Fechamentos';

  @override
  String get hoursClosuresHint => 'Recessos e feriados da cidade.';

  @override
  String get hoursClosuresEmpty => 'Nenhum fechamento marcado.';

  @override
  String get hoursClosureAdd => 'Lançar fechamento';

  @override
  String get hoursClosureDefaultName => 'Fechamento';

  @override
  String hoursClosureRange(String start, String end) {
    return '$start a $end';
  }

  @override
  String hoursClosureRemove(String name) {
    return 'Tirar o fechamento $name';
  }

  @override
  String get hoursClosureRemovedToast =>
      'Fechamento tirado. Os horários livres voltam a aparecer.';

  @override
  String get hoursClosureAddedToast =>
      'Fechamento lançado. O salão aparece fechado nesses dias.';

  @override
  String get hoursClosureName => 'Nome';

  @override
  String get hoursClosureNameHint => 'Recesso de fim de ano';

  @override
  String get hoursClosureFrom => 'De';

  @override
  String get hoursClosureTo => 'Até';

  @override
  String get hoursDateHint => 'DD/MM/AAAA';

  @override
  String get hoursClosureFormNote =>
      'O salão aparece fechado nesses dias, e os horários livres somem.';

  @override
  String get hoursDateMissing => 'Escreva o dia como 24/12/2026.';

  @override
  String get hoursClosureEndBefore => 'O último dia vem depois do primeiro.';

  @override
  String get hoursClosureTooLong => 'Um fechamento vai até 1 ano.';

  @override
  String get hoursClosureNoteTooLong => 'Use até 120 letras.';

  @override
  String hoursClosurePreviewTitle(String start, String end) {
    return 'Fechar de $start a $end?';
  }

  @override
  String get hoursClosureRefusedTitle => 'Não dá para fechar nesses dias';

  @override
  String get hoursClosureDoneTitle => 'Fechamento lançado';

  @override
  String get hoursHolidays => 'Feriados nacionais';

  @override
  String get hoursHolidaysHint =>
      'Fechado por padrão. Ligue para abrir neste dia.';

  @override
  String get hoursHolidaysEmpty => 'Nenhum feriado nacional à frente.';

  @override
  String hoursHolidayLine(String date, String name, String state) {
    return '$date · $name · $state';
  }

  @override
  String hoursHolidayOpenedToast(String name) {
    return 'Aberto em $name. Os horários livres seguem as jornadas.';
  }

  @override
  String hoursHolidayClosedToast(String name) {
    return 'Fechado em $name.';
  }

  @override
  String hoursHolidayCloseTitle(String date) {
    return 'Fechar em $date?';
  }

  @override
  String hoursHolidayRefusedTitle(String date) {
    return 'Não dá para fechar em $date';
  }

  @override
  String get hoursHolidayCloseConfirm => 'Fechar neste dia';

  @override
  String hoursHolidayDoneTitle(String name) {
    return 'Fechado em $name';
  }

  @override
  String scheduleMustFit(String weekday, String time) {
    return 'A jornada precisa caber no horário do salão. $weekday: o salão fecha às $time.';
  }

  @override
  String scheduleMustFitClosed(String weekday) {
    return 'A jornada precisa caber no horário do salão. $weekday: o salão fica fechado.';
  }

  @override
  String get scheduleRefusalInvalidWeekday => 'Confira os dias da semana.';

  @override
  String get scheduleRefusalInvalidTimeRange =>
      'Confira as faixas: cada uma termina depois de começar, até as 23:59.';

  @override
  String get scheduleRefusalHoursOverlap =>
      'Duas faixas do mesmo dia se sobrepõem.';

  @override
  String get scheduleRefusalOutsideHours =>
      'A jornada precisa caber no horário do salão.';

  @override
  String get scheduleRefusalInvalidClosureRange =>
      'Confira os dias do fechamento: até 1 ano, e o último depois do primeiro.';

  @override
  String get scheduleRefusalInvalidTimeOffRange =>
      'Confira o começo e o fim: o fim vem depois, e a ausência vai até 366 dias.';

  @override
  String get scheduleRefusalTimeOffOverlaps =>
      'Ela já tem uma folga ou ausência nesse período.';

  @override
  String get scheduleRefusalStaffInactive =>
      'Esta profissional está desativada.';

  @override
  String get timeOffTitle => 'Folgas e ausências';

  @override
  String get timeOffLoading => 'Carregando as folgas';

  @override
  String get timeOffOfflineMessage =>
      'As folgas aparecem assim que a internet voltar.';

  @override
  String get timeOffAll => 'Todas';

  @override
  String get timeOffUnderWay => 'Em curso';

  @override
  String get timeOffAhead => 'Próximas';

  @override
  String timeOffKindName(String kind) {
    String _temp0 = intl.Intl.selectLogic(kind, {
      'dayOff': 'Folga',
      'vacation': 'Férias',
      'block': 'Bloqueio do dia',
      'other': 'Outra ausência',
    });
    return '$_temp0';
  }

  @override
  String timeOffKindWithArticle(String kind) {
    String _temp0 = intl.Intl.selectLogic(kind, {
      'dayOff': 'a folga',
      'vacation': 'as férias',
      'block': 'o bloqueio',
      'other': 'a ausência',
    });
    return '$_temp0';
  }

  @override
  String timeOffDays(String start, String end) {
    return '$start a $end · dia inteiro';
  }

  @override
  String timeOffOneDay(String day) {
    return '$day · dia inteiro';
  }

  @override
  String timeOffHours(String day, String start, String end) {
    return '$day · $start às $end';
  }

  @override
  String timeOffReasonLine(String reason) {
    return 'Motivo interno: $reason';
  }

  @override
  String get timeOffCancel => 'Cancelar';

  @override
  String get timeOffEnd => 'Encerrar';

  @override
  String timeOffCancelSemantic(String what, String name) {
    return 'Cancelar $what de $name';
  }

  @override
  String timeOffEndSemantic(String what, String name) {
    return 'Encerrar $what de $name';
  }

  @override
  String get timeOffAdd => 'Lançar folga';

  @override
  String get timeOffEmptyTitle => 'Nenhuma folga marcada';

  @override
  String get timeOffEmptyMessage =>
      'Lance folgas, férias e ausências da equipe. A cliente só vê o horário ocupado.';

  @override
  String get timeOffEmptyReadOnly => 'A cliente só vê o horário ocupado.';

  @override
  String timeOffFilterEmptyTitle(String name) {
    return 'Nenhuma folga de $name';
  }

  @override
  String get timeOffFilterEmptyMessage =>
      'Ela não tem folga nem ausência marcada.';

  @override
  String get timeOffSeeAll => 'Ver todas';

  @override
  String get timeOffStaff => 'Profissional';

  @override
  String get timeOffStaffHint => 'Escolha a profissional';

  @override
  String timeOffStaffInactiveOption(String name) {
    return '$name · cadastro desativado';
  }

  @override
  String get timeOffKindLabel => 'Tipo';

  @override
  String get timeOffAllDay => 'Dia inteiro';

  @override
  String get timeOffFrom => 'De';

  @override
  String get timeOffTo => 'Até';

  @override
  String get timeOffDay => 'Dia';

  @override
  String get timeOffStartTime => 'Das';

  @override
  String get timeOffEndTime => 'Até as';

  @override
  String get timeOffTimeHint => '14:00';

  @override
  String get timeOffReason => 'Motivo interno';

  @override
  String get timeOffReasonOptional => '(opcional)';

  @override
  String get timeOffReasonNote =>
      'Só a equipe vê. A cliente nunca vê a folga nem o motivo.';

  @override
  String get timeOffSave => 'Lançar folga';

  @override
  String get timeOffClose => 'Fechar';

  @override
  String get timeOffStaffMissing => 'Escolha a profissional.';

  @override
  String get timeOffTimeInvalid => 'Escreva a hora como 14:00.';

  @override
  String get timeOffEndBefore => 'O fim vem depois do começo.';

  @override
  String get timeOffTooLong => 'Uma ausência vai até 366 dias.';

  @override
  String get timeOffReasonTooLong => 'Use até 200 letras.';

  @override
  String timeOffPreviewTitle(String what, String name) {
    return 'Lançar $what de $name?';
  }

  @override
  String get timeOffRefusedTitle => 'Não dá para lançar nesse período';

  @override
  String get timeOffDoneTitle => 'Folga lançada';

  @override
  String get timeOffSavedToast =>
      'Folga lançada. Os horários livres somem nesses dias.';

  @override
  String timeOffCancelTitle(String what, String name) {
    return 'Cancelar $what de $name?';
  }

  @override
  String timeOffEndTitle(String what, String name) {
    return 'Encerrar $what de $name?';
  }

  @override
  String get timeOffCancelMessage =>
      'Os horários livres voltam a aparecer, e quem está na lista de espera desses dias é avisada.';

  @override
  String get timeOffEndMessage =>
      'Já começou. Só o restante deixa de valer, a partir de agora. Os horários livres voltam a aparecer, e quem está na lista de espera desses dias é avisada.';

  @override
  String get timeOffCancelConfirm => 'Cancelar';

  @override
  String get timeOffEndConfirm => 'Encerrar';

  @override
  String get timeOffBack => 'Voltar';

  @override
  String get timeOffCancelledToast =>
      'Cancelada. Os horários livres voltam a aparecer.';

  @override
  String get timeOffEndedToast => 'Encerrada. Só o restante deixou de valer.';

  @override
  String get rulesTitle => 'Regras de agendamento';

  @override
  String get rulesLoading => 'Carregando as regras';

  @override
  String get rulesReadOnlyHint => 'Só a dona muda as regras.';

  @override
  String get rulesMinAdvanceTitle => 'Antecedência para marcar';

  @override
  String get rulesHorizonTitle => 'Até quando dá para marcar';

  @override
  String get rulesSlotStepTitle => 'Passo dos horários';

  @override
  String get rulesFreeCancelTitle => 'Cancelar e remarcar sem problema';

  @override
  String get rulesLateToleranceTitle => 'Tolerância de atraso';

  @override
  String get rulesMaxFutureTitle => 'Horários futuros por cliente';

  @override
  String get rulesNoPreferenceTitle => '\"Sem preferência\" de profissional';

  @override
  String get rulesUnitMinutes => 'min';

  @override
  String get rulesUnitMinutesLong => 'minutos';

  @override
  String get rulesUnitDays => 'dias';

  @override
  String get rulesUnitHours => 'horas';

  @override
  String get rulesUnitBookings => 'horários';

  @override
  String rulesMinutes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count minutos',
      one: '1 minuto',
    );
    return '$_temp0';
  }

  @override
  String rulesHours(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count horas',
      one: '1 hora',
    );
    return '$_temp0';
  }

  @override
  String rulesDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count dias',
      one: '1 dia',
    );
    return '$_temp0';
  }

  @override
  String rulesBookings(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count horários',
      one: '1 horário',
    );
    return '$_temp0';
  }

  @override
  String rulesHoursAndMinutes(String hours, String minutes) {
    return '$hours e $minutes';
  }

  @override
  String rulesShortMinutes(int count) {
    return '$count min';
  }

  @override
  String rulesMinAdvanceSentence(String time) {
    return 'A cliente marca até $time antes do horário.';
  }

  @override
  String get rulesMinAdvanceNone =>
      'A cliente pode marcar até o horário começar.';

  @override
  String rulesHorizonSentence(String days) {
    return 'A cliente vê horários até $days à frente.';
  }

  @override
  String rulesSlotStepSentence(int minutes, String first, String second) {
    return 'Os horários aparecem de $minutes em $minutes minutos: $first, $second…';
  }

  @override
  String rulesFreeCancelSentence(String time) {
    return 'A cliente cancela ou remarca sem problema até $time antes.';
  }

  @override
  String get rulesFreeCancelNone =>
      'A cliente cancela ou remarca sem problema até o horário começar.';

  @override
  String rulesLateToleranceSentence(String time) {
    return 'O salão espera a cliente até $time depois do horário.';
  }

  @override
  String get rulesLateToleranceNone =>
      'O salão não espera: o horário vale na hora marcada.';

  @override
  String rulesMaxFutureSentence(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count horários marcados',
      one: '1 horário marcado',
    );
    return 'Cada cliente pode ter até $_temp0 no salão.';
  }

  @override
  String get rulesNoPreferenceOn =>
      'A cliente pode deixar o salão escolher quem atende: vai a profissional menos ocupada no dia.';

  @override
  String get rulesNoPreferenceOff =>
      'A cliente sempre escolhe quem vai atender.';

  @override
  String get rulesSwitchOn => 'Ligado';

  @override
  String get rulesSwitchOff => 'Desligado';

  @override
  String rulesDefault(String value) {
    return 'Padrão da Horélia: $value';
  }

  @override
  String get rulesResetDefault => 'Voltar ao padrão';

  @override
  String rulesResetDefaultSemantic(String rule) {
    return 'Voltar $rule ao padrão da Horélia';
  }

  @override
  String rulesRange(int min, int max, String unit) {
    return 'De $min a $max $unit';
  }

  @override
  String get rulesNotNumber => 'Use só números';

  @override
  String get rulesNewOnly =>
      'Vale para os agendamentos novos. Os já marcados seguem a regra de quando foram marcados.';

  @override
  String get rulesNewOnlyShort => 'Vale para os agendamentos novos.';

  @override
  String get rulesConfirmTitle => 'Salvar as regras novas?';

  @override
  String rulesConfirmChange(String rule, String before, String after) {
    return '$rule: de $before para $after';
  }

  @override
  String get rulesConfirmSave => 'Salvar regras';

  @override
  String get rulesConfirmBack => 'Voltar';

  @override
  String get rulesUnsaved => 'Mudanças não salvas';

  @override
  String get rulesDiscard => 'Descartar mudanças';

  @override
  String get rulesSave => 'Salvar';

  @override
  String get rulesSaving => 'Salvando…';

  @override
  String get rulesSavedToast =>
      'Regras salvas. Valem para os agendamentos novos.';

  @override
  String get rulesInvalidRefusal =>
      'Algum valor está fora do limite. Confira as regras marcadas.';

  @override
  String get identityTitle => 'Identidade e fotos';

  @override
  String get identityTabIdentity => 'Identidade';

  @override
  String get identityTabPhotos => 'Fotos';

  @override
  String get identityLoading => 'Carregando a identidade';

  @override
  String get identityReadOnlyHint => 'Só a dona muda a identidade.';

  @override
  String get identityBrand => 'Marca do salão';

  @override
  String get identityLogo => 'Logo';

  @override
  String get identityCover => 'Capa';

  @override
  String get identitySendLogo => 'Enviar logo';

  @override
  String get identityChangeLogo => 'Trocar logo';

  @override
  String get identitySendCover => 'Enviar capa';

  @override
  String get identityChangeCover => 'Trocar capa';

  @override
  String get identityNoLogo => 'Sem logo, a cliente vê as iniciais.';

  @override
  String get identityCoverHint => 'Horizontal, até 15 MB.';

  @override
  String get identityNoCover => 'Sem capa, a cliente vê um fundo rosado suave.';

  @override
  String get identityLogoSemantic => 'Logo do salão';

  @override
  String get identityCoverSemantic => 'Capa do salão';

  @override
  String get identityColor => 'Cor do salão';

  @override
  String get identityColorCode => 'Código da cor';

  @override
  String get identityColorHint =>
      'Aparece só em detalhes. Botões e seleção continuam da Horélia.';

  @override
  String identityColorSwatch(String hex) {
    return 'Cor $hex';
  }

  @override
  String get identityColorChecking => 'Conferindo a cor…';

  @override
  String identityColorSuggested(String hex) {
    return 'Esta cor não dá leitura. Sugerimos $hex, um tom mais escuro.';
  }

  @override
  String identityColorUse(String hex) {
    return 'Usar $hex';
  }

  @override
  String get identityColorNoReading => 'Sem leitura';

  @override
  String get identityColorPasses => 'Passa';

  @override
  String get identityColorFormat => 'Use o código no formato #RRGGBB.';

  @override
  String get identityColorRefused =>
      'Esta cor não dá leitura. Use o tom sugerido.';

  @override
  String get identityTagline => 'Frase do salão';

  @override
  String get identityInitials => 'Iniciais';

  @override
  String identityCounter(int count, int max) {
    return '$count/$max';
  }

  @override
  String identityTooLong(int max) {
    return 'Passou do limite de $max caracteres.';
  }

  @override
  String get identityProfile => 'Perfil público';

  @override
  String get identityDescription => 'Descrição';

  @override
  String get identityDescriptionHint => 'Aparece na aba Sobre.';

  @override
  String get identityInstagram => 'Instagram';

  @override
  String get identityInstagramHint => 'Só o nome do perfil, sem o link.';

  @override
  String get identityInstagramRefused =>
      'Use só letras, números, ponto e sublinhado, sem espaço.';

  @override
  String get identityInitialsRefused => 'Use de 1 a 3 letras.';

  @override
  String get identityTaglineRefused => 'A frase passa de 80 caracteres.';

  @override
  String get identityDescriptionRefused =>
      'A descrição passa de 300 caracteres.';

  @override
  String get identityAmenities => 'Comodidades';

  @override
  String get amenityWifi => 'Wi-Fi';

  @override
  String get amenityCoffee => 'Café';

  @override
  String get amenityParking => 'Estacionamento';

  @override
  String get amenityAccessible => 'Acessível';

  @override
  String get amenityKidsArea => 'Espaço para crianças';

  @override
  String get amenityPrivateRoom => 'Sala reservada';

  @override
  String get identityPayments => 'Pagamento no salão';

  @override
  String get paymentPix => 'Pix';

  @override
  String get paymentCard => 'Cartão';

  @override
  String get paymentCash => 'Dinheiro';

  @override
  String get identityPaymentsHint =>
      'A cliente paga no salão. A Horélia não cobra nada dela.';

  @override
  String get identityPreview => 'Como a cliente vê';

  @override
  String get identityPreviewTop => 'Topo do perfil';

  @override
  String get identityPreviewCard => 'Cartão do agendamento';

  @override
  String get identityPreviewCardLine => 'Sex, 12/12 · 10:30 · Escova modelada';

  @override
  String get identityPreviewAbout => 'Aba Sobre';

  @override
  String get identityUnsaved =>
      'Mudanças não salvas · aparecem para a cliente assim que você salvar';

  @override
  String get identityDiscard => 'Descartar mudanças';

  @override
  String get identitySave => 'Salvar';

  @override
  String get identitySaving => 'Salvando…';

  @override
  String get identitySavedToast =>
      'Identidade salva. A cliente vê em até 1 minuto.';

  @override
  String get photosLoading => 'Carregando as fotos';

  @override
  String get photosGallery => 'Galeria';

  @override
  String get photosServices => 'Serviços';

  @override
  String get photosPortfolio => 'Portfólio';

  @override
  String photosGalleryCount(int count, int max) {
    return '$count/$max';
  }

  @override
  String photosServicesCount(int withPhoto, int total) {
    return '$withPhoto/$total com foto';
  }

  @override
  String photosPortfolioCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count fotos',
      one: '1 foto',
    );
    return '$_temp0';
  }

  @override
  String photosPortfolioOf(int count, int max) {
    return '$count/$max';
  }

  @override
  String photosChipLabel(String name, String count) {
    return '$name · $count';
  }

  @override
  String get photosAdd => 'Adicionar foto';

  @override
  String photosSpots(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count vagas',
      one: '1 vaga',
      zero: 'Sem vagas',
    );
    return '$_temp0';
  }

  @override
  String get photosOrderHint =>
      'Use \"Mover\" no menu de cada foto para mudar a ordem. A primeira abre a galeria do perfil.';

  @override
  String get photosTakenDownTag => 'Tirada do ar';

  @override
  String photoTakenDown(String reason) {
    return 'Tirada do ar pela Horélia: $reason';
  }

  @override
  String get photosTakenDownClient => 'A cliente do app não vê esta foto.';

  @override
  String get photosGalleryEmptyTitle => 'Sua galeria ainda está vazia';

  @override
  String get photosGalleryEmptyMessage =>
      'Mostre o espaço do salão. A cliente vê as fotos na aba Sobre.';

  @override
  String get photosServicesEmpty => 'Seu salão ainda não tem serviços.';

  @override
  String get photosNoTeam => 'Ninguém na equipe ainda.';

  @override
  String photosPortfolioEmptyTitle(String name) {
    return 'O portfólio de $name ainda está vazio';
  }

  @override
  String get photosPortfolioEmptyMessage =>
      'Mostre trabalhos feitos por ela. Cada foto leva o serviço.';

  @override
  String get photosServiceNoPhoto =>
      'Sem foto: a cliente vê a imagem da categoria';

  @override
  String get photosServiceOne => '1 de 1';

  @override
  String get photosChange => 'Trocar';

  @override
  String get photosAddShort => 'Adicionar';

  @override
  String photosStaffPhoto(String name) {
    return 'Foto de $name';
  }

  @override
  String get photosStaffPhotoNone => 'Sem foto: a cliente vê as iniciais';

  @override
  String get photosOffline => 'As fotos aparecem assim que a internet voltar.';

  @override
  String photosMenu(String description) {
    return 'Ações da foto: $description';
  }

  @override
  String get photosNoDescription => 'sem descrição';

  @override
  String get photosMoveForward => 'Mover para a frente';

  @override
  String get photosMoveBack => 'Mover para trás';

  @override
  String get photosEdit => 'Editar';

  @override
  String get photosDelete => 'Apagar foto';

  @override
  String get photosDeleteTitle => 'Apagar esta foto?';

  @override
  String get photosDeleteMessage => 'Ela sai do perfil e não volta.';

  @override
  String get photosDeleteConfirm => 'Apagar';

  @override
  String get photosKeep => 'Manter';

  @override
  String get photosPublishedToast =>
      'Foto publicada. A cliente vê em até 1 minuto.';

  @override
  String get photosSavedToast => 'Foto salva.';

  @override
  String get photosDeletedToast => 'Foto apagada.';

  @override
  String get photosMovedToast => 'Ordem salva.';

  @override
  String get photosOnlyHers => 'Você muda só a sua foto e o seu portfólio.';

  @override
  String get photoNewGallery => 'Nova foto da galeria';

  @override
  String photoNewService(String service) {
    return 'Foto de $service';
  }

  @override
  String photoNewStaff(String name) {
    return 'Foto de $name';
  }

  @override
  String get photoNewPortfolio => 'Foto do portfólio';

  @override
  String get photoNewLogo => 'Logo do salão';

  @override
  String get photoNewCover => 'Capa do salão';

  @override
  String get photoEditTitle => 'Foto';

  @override
  String get photoChoose => 'Escolher arquivo';

  @override
  String get photoChooseHint => 'JPEG, PNG ou WebP, até 15 MB.';

  @override
  String get photoChangeFile => 'Trocar arquivo';

  @override
  String get photoPreparing => 'Preparando a foto…';

  @override
  String get photoPreviewSemantic => 'Prévia da foto escolhida';

  @override
  String photoFileInfo(String name, String size) {
    return '$name · $size';
  }

  @override
  String get photoDescription => 'Descrição para leitor de tela';

  @override
  String get photoDescriptionHint => 'Diga o que aparece na foto.';

  @override
  String get photoTitle => 'Título';

  @override
  String get photoTag => 'Rótulo (opcional)';

  @override
  String get photoService => 'Serviço';

  @override
  String photoServiceHint(String name) {
    return 'Só aparecem os serviços que $name faz.';
  }

  @override
  String get photoServiceNone => 'Escolha o serviço';

  @override
  String get photoAuthorization =>
      'Tenho autorização de quem aparece nesta foto';

  @override
  String get photoAuthorizationHint =>
      'Vale também para fotos sem pessoas, como a do espaço.';

  @override
  String get photoAuthorizationNeeded => 'Marque a autorização para publicar.';

  @override
  String get photoPublish => 'Publicar foto';

  @override
  String get photoSending => 'Enviando…';

  @override
  String get photoRetry => 'Tentar de novo';

  @override
  String get photoClose => 'Fechar';

  @override
  String get photoFailedLead => 'Não deu para enviar.';

  @override
  String get photoFailedMessage => 'A foto continua escolhida.';

  @override
  String get photoSave => 'Salvar';

  @override
  String get photoRefusalFormat =>
      'Este arquivo não é uma foto aceita. Use JPEG, PNG ou WebP.';

  @override
  String get photoRefusalTooLarge => 'A foto passa de 15 MB, o limite.';

  @override
  String photoRefusalLimitGallery(int max) {
    return 'A galeria já tem $max fotos. Apague uma para adicionar outra.';
  }

  @override
  String photoRefusalLimitPortfolio(int max) {
    return 'O portfólio já tem $max fotos. Apague uma para adicionar outra.';
  }

  @override
  String get photoRefusalPortfolioService => 'Escolha um serviço que ela faz.';

  @override
  String get photoRefusalTitle => 'Dê um título à foto.';

  @override
  String get photoRefusalTakenDown =>
      'Esta foto foi tirada do ar pela Horélia e não pode ser apagada.';

  @override
  String get photoRefusalMedia =>
      'Não deu para usar este arquivo. Escolha a foto de novo.';

  @override
  String get navClients => 'Clientes';

  @override
  String get bookAction => 'Marcar';

  @override
  String get bookActionSemantic => 'Marcar um horário para uma cliente';

  @override
  String get agendaBySalon => 'Pelo salão';

  @override
  String get agendaFitIn => 'Encaixe';

  @override
  String get clientHasApp => 'Tem o app';

  @override
  String get clientNoApp => 'Sem app';

  @override
  String get detailReschedule => 'Remarcar';

  @override
  String detailOpenRecordSemantic(String name) {
    return 'Abrir a ficha de $name';
  }

  @override
  String detailBookedBy(String name) {
    return 'Marcado pelo salão, por $name';
  }

  @override
  String get detailBookedBySalon => 'Marcado pelo salão';

  @override
  String get detailStaffNote => 'Recado da equipe';

  @override
  String get detailStaffNoteHint => 'Só a equipe vê';

  @override
  String historyBookedByEstablishment(String name) {
    return '$name marcou pelo salão.';
  }

  @override
  String historyFitIn(String name) {
    return '$name marcou pelo salão, como encaixe.';
  }

  @override
  String historyRescheduledByEstablishment(String name) {
    return '$name remarcou pelo salão.';
  }

  @override
  String get bookRefusalOutsideHours =>
      'Este horário está fora da jornada. Confirme para marcar mesmo assim.';

  @override
  String get bookRefusalStartInPast => 'Este horário já passou.';

  @override
  String get bookRefusalInvalidLocalTime =>
      'Este horário não existe por causa do horário de verão.';

  @override
  String get bookRefusalProfessionalRequired =>
      'No encaixe, escolha a profissional de cada serviço.';

  @override
  String get bookRefusalClientOverlap =>
      'A cliente já tem um horário neste salão nesse período.';

  @override
  String get bookRefusalClientUnavailable =>
      'Esta ficha não está mais disponível.';

  @override
  String get bookRefusalPhoneInUse =>
      'Este celular já está em outra ficha do salão.';

  @override
  String get bookRefusalInvalidClientName =>
      'Escreva o nome da cliente, com até 80 letras.';

  @override
  String get bookRefusalInvalidPhone =>
      'Confira o celular, com o DDD. Para outro país, comece com + e o código do país.';

  @override
  String get bookRefusalNoteTooLong => 'O texto passou do limite de letras.';

  @override
  String get bookRefusalNoteChanged =>
      'Alguém mudou esta observação enquanto você escrevia.';

  @override
  String get bookRefusalClientHasAccount =>
      'Esta cliente usa o app: o nome e o celular são dela.';

  @override
  String get bookRefusalMergeNotSuggested =>
      'Estas duas fichas não podem ser juntadas.';

  @override
  String get bookRefusalMergeRequestOpen =>
      'Já existe um pedido esperando a resposta da cliente.';

  @override
  String get bookRefusalMergeRequestTooSoon =>
      'A cliente não aceitou há pouco tempo. Espere para pedir de novo.';

  @override
  String get bookRefusalSlotUnavailable =>
      'Este horário acabou de ser ocupado. Escolha outro.';

  @override
  String get bookRefusalServiceUnavailable =>
      'Um dos serviços saiu do ar. Escolha de novo.';

  @override
  String get bookRefusalInvalidServiceChoice =>
      'Confira a opção e os adicionais do serviço.';

  @override
  String get bookRefusalProfessionalUnavailable =>
      'Esta profissional não está disponível. Escolha outra.';

  @override
  String get bookRefusalInvalidPeriod => 'Confira o dia e a hora.';

  @override
  String get bookRefusalInvalidAppointmentStatus =>
      'Este horário mudou de situação. Veja o detalhe.';

  @override
  String get bookRefusalAgendaConflict =>
      'Este horário cruza com outro compromisso.';

  @override
  String get bookTitle => 'Marcar horário';

  @override
  String get bookStepClient => 'Cliente';

  @override
  String get bookStepServices => 'Serviços';

  @override
  String get bookStepTime => 'Dia e horário';

  @override
  String get bookStepReview => 'Revisão';

  @override
  String get bookBackToAgenda => 'Voltar para a agenda';

  @override
  String get bookBack => 'Voltar';

  @override
  String get bookContinue => 'Continuar';

  @override
  String get bookSummaryTitle => 'Resumo';

  @override
  String get bookSummaryClient => 'Cliente';

  @override
  String get bookSummaryServices => 'Serviços';

  @override
  String get bookSummaryStaff => 'Profissional';

  @override
  String get bookSummaryTime => 'Dia e horário';

  @override
  String get bookSummaryNone => 'Ainda não escolhido';

  @override
  String get bookClientTitle => 'Para quem é o horário?';

  @override
  String get bookClientHint =>
      'Busque pelo nome ou por um pedaço do celular. Aparecem só as clientes do seu salão.';

  @override
  String get bookClientSearch => 'Buscar cliente';

  @override
  String get bookClientSearchClear => 'Limpar a busca';

  @override
  String get bookClientLastVisit => 'Última visita';

  @override
  String get bookClientNeverCame => 'Ainda não veio';

  @override
  String get bookClientNotFound => 'Não achou?';

  @override
  String get bookClientNoResult => 'Nenhuma cliente encontrada com esta busca.';

  @override
  String get bookClientNone =>
      'O salão ainda não tem clientes. Comece com uma cliente nova.';

  @override
  String get bookClientSearching => 'Buscando clientes';

  @override
  String get bookNewClientBackToSearch => 'Buscar nas fichas';

  @override
  String get bookNewClientIntro =>
      'A ficha nasce no seu salão, marcada \"Sem app\". A Horélia não manda mensagem para ela.';

  @override
  String get bookNewClientName => 'Nome';

  @override
  String get bookNewClientPhone => 'Celular com WhatsApp';

  @override
  String get bookNewClientForeign => 'Celular de outro país';

  @override
  String get bookNewClientForeignHint =>
      'Comece com + e o código do país, como +351.';

  @override
  String get bookNewClientResponsibility =>
      'O salão é responsável pelos dados que registra. Use nome e celular só para atender a cliente.';

  @override
  String get bookNewClientCreate => 'Criar ficha';

  @override
  String get bookNameRequired => 'Escreva o nome da cliente.';

  @override
  String get bookNameTooLong => 'Use até 80 letras.';

  @override
  String get bookPhoneInvalid => 'Confira o celular, com o DDD.';

  @override
  String get bookPhoneForeignInvalid =>
      'Use + e o código do país, com até 15 números.';

  @override
  String get bookServicesTitle => 'Serviços';

  @override
  String get bookServicesHint =>
      'Até 5 serviços no mesmo horário, um depois do outro.';

  @override
  String get bookServicesSearch => 'Buscar serviço';

  @override
  String get bookServicesSearchClear => 'Limpar a busca';

  @override
  String get bookServicesPick => 'Escolha um serviço na lista.';

  @override
  String get bookServicesMax => 'Já são 5 serviços: tire um para pôr outro.';

  @override
  String get bookWho => 'Quem atende';

  @override
  String get bookNoPreference => 'Sem preferência';

  @override
  String get bookOptionRequired => 'Escolha uma opção.';

  @override
  String get bookOnlyYou => 'Você marca na sua própria agenda.';

  @override
  String bookStaffInactive(Object name) {
    return 'O cadastro de $name está desativado. Escolha outra profissional.';
  }

  @override
  String get bookEmptyTitle => 'Nenhum serviço no ar';

  @override
  String get bookEmptyMessage =>
      'Coloque um serviço no ar, com quem atende, para marcar horários.';

  @override
  String get bookInvalidClientTitle => 'Não encontramos esta cliente';

  @override
  String get bookInvalidStaffTitle => 'Esta profissional não está disponível';

  @override
  String get bookInvalidMessage => 'Volte para a agenda e comece de novo.';

  @override
  String get bookTimeTitle => 'Dia e horário';

  @override
  String get bookFreeSlots => 'Horários livres';

  @override
  String get bookSameAsApp => 'os mesmos horários que a cliente vê no app';

  @override
  String get bookMorning => 'Manhã';

  @override
  String get bookAfternoon => 'Tarde';

  @override
  String get bookEvening => 'Noite';

  @override
  String get bookNoSlots => 'Nenhum horário livre neste dia.';

  @override
  String get bookUseFitIn => 'Usar o encaixe';

  @override
  String get bookFitInTip =>
      'Precisa de outro horário? Use o encaixe: qualquer minuto livre, mesmo fora das regras do app.';

  @override
  String get bookFitInStart => 'Começa';

  @override
  String get bookFitInEnd => 'Termina';

  @override
  String get bookFitInInvalid => 'Use a hora no formato 08:30.';

  @override
  String get bookFitInStaffRequired =>
      'No encaixe, escolha quem atende cada serviço.';

  @override
  String get bookSlotsLoading => 'Buscando horários';

  @override
  String get bookPreviousMonth => 'Mês anterior';

  @override
  String get bookNextMonth => 'Próximo mês';

  @override
  String get bookDayAvailable => 'com horários';

  @override
  String get bookDayFew => 'poucos horários';

  @override
  String get bookDayFull => 'lotado';

  @override
  String get bookDayClosed => 'fechado';

  @override
  String get bookLegendAvailable => 'Com horários';

  @override
  String get bookLegendFew => 'Poucos';

  @override
  String get bookLegendFull => 'Lotado';

  @override
  String get bookNearest =>
      'Esse horário acabou de ser marcado. Os mais próximos:';

  @override
  String get bookConflictBusy => 'em outro lugar';

  @override
  String get bookConflictBlock => 'Bloqueado';

  @override
  String get bookConflictTimeOff => 'Folga';

  @override
  String get bookConflictFoot =>
      'Encaixe por cima não existe. Escolha outra hora ou outra profissional.';

  @override
  String get bookReviewTitle => 'Confira e marque';

  @override
  String get bookReviewSide => 'Marcar';

  @override
  String get bookReviewDuration => 'Duração';

  @override
  String get bookReviewPrice => 'Valor no salão';

  @override
  String get bookReviewPricePaid => 'pago no salão, como sempre';

  @override
  String get bookReviewPriceUnknown => 'A combinar no salão';

  @override
  String get bookReviewNoApp =>
      'Ela não recebe aviso: está sem o app. Combine pelo WhatsApp do salão.';

  @override
  String get bookStaffNoteOptional => '(opcional)';

  @override
  String get bookChange => 'Voltar e mudar';

  @override
  String get bookSubmitting => 'Marcando…';

  @override
  String get bookOutsideMark => 'Fora da jornada';

  @override
  String get bookConfirmYes => 'Marcar mesmo assim';

  @override
  String get bookConfirmNo => 'Escolher outro horário';

  @override
  String get bookConfirmClose => 'Fechar';

  @override
  String get bookConfirmBody =>
      'O horário entra na agenda com a marca \"Fora da jornada\".';

  @override
  String bookStepSemantic(int current, String name) {
    return 'Passo $current de 4: $name';
  }

  @override
  String bookClientCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count clientes',
      one: '1 cliente',
    );
    return '$_temp0';
  }

  @override
  String bookServicesCount(int count) {
    return '$count de 5';
  }

  @override
  String bookRemoveService(String name) {
    return 'Tirar $name';
  }

  @override
  String bookPriceFrom(String price) {
    return 'a partir de $price';
  }

  @override
  String bookTimeRange(String start, String end) {
    return '$start às $end';
  }

  @override
  String bookConflictLine(String start, String end, String what) {
    return '$start às $end · $what';
  }

  @override
  String bookDone(String name) {
    return 'Horário marcado para $name.';
  }

  @override
  String bookServiceWith(String name, String start, String end) {
    return 'com $name · $start às $end';
  }

  @override
  String bookDaySemantic(String day, String state) {
    return '$day, $state';
  }

  @override
  String bookStaffNoteCount(int count) {
    return '$count/300';
  }

  @override
  String bookNameCount(int count) {
    return '$count/80';
  }

  @override
  String bookFitInLength(String duration) {
    return '$duration, a duração dos serviços';
  }

  @override
  String get bookNewClient => 'Cliente nova';

  @override
  String get bookUseExisting => 'Usar esta ficha';

  @override
  String get bookFitIn => 'Encaixe';

  @override
  String get bookFitInHint =>
      'Escolha qualquer hora livre. As regras do app não valem para o encaixe.';

  @override
  String get bookConflict => 'Este horário cruza com:';

  @override
  String get bookBusyElsewhere => 'Ocupado';

  @override
  String get bookStartInPast => 'Este horário já passou.';

  @override
  String get bookInvalidLocalTime =>
      'Este horário não existe por causa do horário de verão.';

  @override
  String get bookStaffNote => 'Recado para a equipe';

  @override
  String get bookStaffNoteHint => 'Só a equipe vê. Não vai para a cliente.';

  @override
  String get bookTimezone => 'horário de Brasília';

  @override
  String bookPhoneExists(String name) {
    return 'Já existe uma ficha com este celular: $name';
  }

  @override
  String bookOutsideHours(String names) {
    return 'Fora da jornada de $names. Marcar mesmo assim?';
  }

  @override
  String get bookClosedDay => 'O salão não abre neste dia. Marcar mesmo assim?';

  @override
  String bookClientOverlap(String name, String time) {
    return '$name já tem um horário neste salão às $time.';
  }

  @override
  String bookWeekdayInitial(String day) {
    String _temp0 = intl.Intl.selectLogic(day, {
      'd1': 'S',
      'd2': 'T',
      'd3': 'Q',
      'd4': 'Q',
      'd5': 'S',
      'd6': 'S',
      'd7': 'D',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String bookMonthYear(String month, String year) {
    return '$month de $year';
  }

  @override
  String get bookDayToday => 'hoje';

  @override
  String get bookDaySelected => 'escolhido';

  @override
  String get clientsTitle => 'Clientes';

  @override
  String get clientsSubtitle => 'As fichas do salão, com e sem o app';

  @override
  String get clientsSearch => 'Buscar por nome ou celular';

  @override
  String get clientsSearchClear => 'Limpar a busca';

  @override
  String get clientsColName => 'Nome';

  @override
  String get clientsColPhone => 'Celular';

  @override
  String get clientsColApp => 'App';

  @override
  String get clientsColLastVisit => 'Última visita';

  @override
  String get clientsEmptyTitle => 'Nenhuma cliente ainda';

  @override
  String get clientsEmptyMessage =>
      'As clientes chegam aqui quando marcam pelo app no seu salão, ou quando você marca para uma cliente nova.';

  @override
  String get clientsEmptyAction => 'Marcar para uma cliente';

  @override
  String get clientsNoResultTitle => 'Nenhuma cliente encontrada';

  @override
  String get clientsNoResultMessage => 'Confira o nome ou o pedaço do celular.';

  @override
  String get clientsEndOfList => 'Fim da lista';

  @override
  String get clientsLoadMore => 'Ver mais';

  @override
  String get clientsLoading => 'Carregando as clientes';

  @override
  String get clientsHowTitle => 'Como as clientes chegam aqui';

  @override
  String get clientsHow1 => 'Quando marcam pelo app no seu salão.';

  @override
  String get clientsHow2 => 'Quando você marca para uma cliente nova.';

  @override
  String get clientsHow3 =>
      'A Horélia nunca mostra quem tem conta e nunca marcou aqui.';

  @override
  String get clientPossibleDuplicate => 'Pode ser a mesma cliente';

  @override
  String get clientBackToList => 'Clientes';

  @override
  String get clientMenu => 'Mais ações';

  @override
  String get clientHistoryTitle => 'Histórico no salão';

  @override
  String get clientHistoryEmpty => 'Ainda não há horários com esta cliente.';

  @override
  String get clientHistoryMore => 'Ver mais';

  @override
  String get clientNoteTitle => 'Observação do salão';

  @override
  String get clientNoteHint => 'Só a equipe com acesso à ficha vê.';

  @override
  String get clientNoteNotice =>
      'A cliente pode pedir uma cópia do que você escrever aqui. Não escreva dado de saúde: a ficha de saúde não é aqui.';

  @override
  String get clientNoteSave => 'Salvar';

  @override
  String get clientNoteUndo => 'Desfazer';

  @override
  String get clientNoteSaving => 'Salvando';

  @override
  String get clientNoteSaved => 'Observação salva.';

  @override
  String get clientNoteTheirs => 'A versão dela';

  @override
  String get clientNoteMine => 'O seu texto';

  @override
  String get clientNoteKeepMine => 'Salvar o meu';

  @override
  String get clientNoteKeepTheirs => 'Ficar com o dela';

  @override
  String get clientNoteFailed =>
      'Não deu para salvar. O seu texto continua no campo.';

  @override
  String get clientNoteEmpty => 'Sem observação.';

  @override
  String get clientEditContact => 'Corrigir nome e celular';

  @override
  String get clientEditSave => 'Salvar';

  @override
  String get clientEditCancel => 'Cancelar';

  @override
  String get clientHasAppNotice =>
      'Nome e celular vêm da conta dela. Só ela muda, pelo app.';

  @override
  String get clientAccountClosed => 'Cliente que excluiu a conta';

  @override
  String get clientAccountClosedNoContact => 'Sem contato';

  @override
  String get clientAccountClosedMessage =>
      'Os atendimentos feitos continuam nos números do salão, sem nome. Não dá para marcar nem escrever observação.';

  @override
  String get clientNotFoundTitle => 'Não encontramos esta cliente';

  @override
  String get clientNotFoundMessage =>
      'Ela pode ter sido apagada, ou o link é de outro salão.';

  @override
  String get clientNotFoundAction => 'Ver a lista de clientes';

  @override
  String get clientMergeAction => 'Juntar';

  @override
  String get clientMergeDeadline =>
      'Ela tem 7 dias para responder. Se aceitar, o histórico vira um só e a observação do salão continua.';

  @override
  String get clientMergeSubmit => 'Pedir para juntar';

  @override
  String get clientMergeNotNow => 'Agora não';

  @override
  String get clientMergeUnlinked => 'Ficha sem app';

  @override
  String get clientMergeLinked => 'Ficha com o app';

  @override
  String get clientErase => 'Apagar dados da cliente';

  @override
  String get clientEraseNote => 'Apagar a observação';

  @override
  String get clientEraseGone => 'Somem agora: nome, celular e observação.';

  @override
  String get clientEraseKept =>
      'Os atendimentos feitos continuam nos números do salão, sem nome.';

  @override
  String get clientEraseIrreversible => 'Não dá para desfazer.';

  @override
  String get clientEraseKeep => 'Manter a ficha';

  @override
  String get clientErased => 'Dados apagados.';

  @override
  String get clientDialogClose => 'Fechar';

  @override
  String get clientStatusTag => 'Situação';

  @override
  String clientsOpenSemantic(String name) {
    return 'Abrir a ficha de $name';
  }

  @override
  String clientSince(String date) {
    return 'Cliente desde $date';
  }

  @override
  String clientStatCompleted(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'atendimentos concluídos',
      one: 'atendimento concluído',
    );
    return '$_temp0';
  }

  @override
  String clientStatNoShow(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'faltas',
      one: 'falta',
    );
    return '$_temp0';
  }

  @override
  String clientStatCancelledByClient(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'cancelou',
      one: 'cancelou',
    );
    return '$_temp0';
  }

  @override
  String clientStatCancelledBySalon(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'cancelados pelo salão',
      one: 'cancelado pelo salão',
    );
    return '$_temp0';
  }

  @override
  String clientNoteCount(int count) {
    return '$count/500';
  }

  @override
  String clientNoteTooLong(int extra) {
    return 'Passou de 500 letras. Tire $extra.';
  }

  @override
  String clientNoteChanged(String name) {
    return '$name mudou esta observação enquanto você escrevia.';
  }

  @override
  String clientNoteLastChange(String name, String when) {
    return 'Mudou por último: $name, $when';
  }

  @override
  String clientPhoneInUse(String name) {
    return 'Este celular já está na ficha de $name.';
  }

  @override
  String clientMergeBanner(String name) {
    return '$name tem o app e o mesmo celular. Se ela aceitar, o histórico vira um só.';
  }

  @override
  String clientMergePending(String date) {
    return 'Aguardando a cliente até $date';
  }

  @override
  String clientMergeDeclined(String date) {
    return 'A cliente não aceitou. Você pode pedir de novo a partir de $date.';
  }

  @override
  String clientMergeTitle(String name) {
    return 'Juntar as fichas de $name?';
  }

  @override
  String clientMergeConfirm(String name, String visits, String upcoming) {
    return '$name vai receber no app um pedido para juntar $visits e $upcoming. Nada muda até ela aceitar.';
  }

  @override
  String clientMergeVisits(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count atendimentos',
      one: '1 atendimento',
    );
    return '$_temp0';
  }

  @override
  String clientMergeUpcoming(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count horários marcados',
      one: '1 horário marcado',
      zero: 'nenhum horário marcado',
    );
    return '$_temp0';
  }

  @override
  String clientEraseTitle(String name) {
    return 'Apagar os dados de $name?';
  }

  @override
  String clientEraseUpcoming(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count horários marcados serão cancelados pelo salão.',
      one: '1 horário marcado será cancelado pelo salão.',
      zero: 'Nenhum horário marcado será cancelado.',
    );
    return '$_temp0';
  }

  @override
  String clientEraseSubmit(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Apagar dados e cancelar $count horários',
      one: 'Apagar dados e cancelar 1 horário',
      zero: 'Apagar dados',
    );
    return '$_temp0';
  }

  @override
  String clientHistoryLine(String services, String staff) {
    return '$services · com $staff';
  }

  @override
  String get rescheduleTitle => 'Remarcar horário';

  @override
  String get rescheduleServiceUnavailable =>
      'Ninguém da equipe faz este serviço agora. Escolha outro serviço ou ative uma profissional em Equipe.';

  @override
  String get rescheduleServicesFixed =>
      'Para trocar o serviço, cancele e marque de novo.';

  @override
  String get rescheduleDayAndTime => 'Dia e hora';

  @override
  String get rescheduleBefore => 'Antes';

  @override
  String get rescheduleAfter => 'Agora';

  @override
  String get rescheduleStarted => 'Este horário já começou';

  @override
  String get rescheduleCancelled => 'Este horário foi cancelado';

  @override
  String get rescheduleClosed => 'Este horário já foi fechado';

  @override
  String get rescheduleNotAllowed => 'Você não pode remarcar este horário';

  @override
  String get rescheduleUnavailableMessage =>
      'Veja o detalhe para saber o que aconteceu.';

  @override
  String get rescheduleSeeDetail => 'Ver o detalhe';

  @override
  String get rescheduleDone => 'Horário remarcado.';

  @override
  String get rescheduleConfirmYes => 'Remarcar mesmo assim';

  @override
  String get rescheduleBackToDetail => 'Voltar ao detalhe';

  @override
  String get rescheduleLoading => 'Carregando o horário';

  @override
  String get rescheduleServiceLocked => 'O serviço fica o mesmo';

  @override
  String rescheduleNotice(String name) {
    return '$name recebe o aviso \"Seu horário mudou\".';
  }

  @override
  String rescheduleMoment(String day, String start, String staff) {
    return '$day, $start · $staff';
  }

  @override
  String get skipToContent => 'Pular para o conteúdo';

  @override
  String get panelUpdatingTitle => 'Atualizando antes de continuar';

  @override
  String get panelUpdatingMessage =>
      'Esta versão não funciona mais. O que você digitou fica guardado e volta depois.';

  @override
  String get panelUpdatingProgress => 'Atualizando';

  @override
  String get panelUpdateNow => 'Atualizar agora';

  @override
  String get bannerOfflineLead => 'Sem internet.';

  @override
  String get bannerOfflineMessage => 'A agenda volta quando a conexão voltar.';

  @override
  String get bannerRetry => 'Tentar de novo';

  @override
  String get bannerVersionLead => 'Nova versão do Horélia Negócios.';

  @override
  String get bannerVersionMessage =>
      'Atualize quando terminar o que está fazendo.';

  @override
  String get bannerVersionAction => 'Atualizar';

  @override
  String get bannerUpdatingLead => 'Atualizando.';

  @override
  String get bannerUpdatingMessage => 'Volta em instantes, no mesmo lugar.';

  @override
  String get bannerSuspendedLead => 'O salão está suspenso pela Horélia.';

  @override
  String bannerSuspendedReason(String reason) {
    return 'Motivo: $reason.';
  }

  @override
  String get bannerSuspendedMessage =>
      'A agenda e os horários marcados seguem.';

  @override
  String get bannerClosedLead => 'Salão encerrado: só consulta.';

  @override
  String get bannerClosedMessage => 'Nada daqui pode ser mudado.';

  @override
  String bannerTrialEndingLead(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'Faltam $days dias do teste grátis',
      one: 'Falta 1 dia do teste grátis',
    );
    return '$_temp0';
  }

  @override
  String bannerTrialEndingMessage(String date) {
    return '(até $date). A Horélia vai combinar o plano com você.';
  }

  @override
  String get bannerTrialSummary => 'Ver o resumo';

  @override
  String get bannerTrialEndedLead => 'O seu teste acabou.';

  @override
  String get bannerTrialEndedMessage =>
      'A Horélia vai falar com você para ativar o plano. Tudo segue funcionando.';

  @override
  String get bannerSharedLead => 'Computador do salão.';

  @override
  String get bannerSharedMessage =>
      'A sessão termina ao fechar esta aba ou em 8 horas.';

  @override
  String get bannerSwitchPerson => 'Trocar de pessoa';

  @override
  String get bannersLabel => 'Avisos do painel';

  @override
  String get offlineTitle => 'Você está sem internet';

  @override
  String get offlineMessage =>
      'Não mostramos uma agenda velha como se fosse a de agora.';

  @override
  String get sessionEndedTitle => 'A sua sessão terminou';

  @override
  String get sessionEndedMessage =>
      'Computador do salão: passaram 8 horas, ou alguém usou \"Sair de todos os lugares\". Entre de novo.';

  @override
  String get contactHorelia => 'Falar com a Horélia';

  @override
  String get contactHoreliaWhatsapp => 'WhatsApp da Horélia';

  @override
  String get contactHoreliaEmail => 'E-mail da Horélia';

  @override
  String get signInFromInvite =>
      'Entre com o e-mail do convite. Depois do código, você volta para o convite.';

  @override
  String get signInSharedDevice => 'Este é o computador do salão';

  @override
  String get signInSharedDeviceHint =>
      'A sessão termina ao fechar a aba ou em 8 horas, e nada fica guardado.';

  @override
  String get humanCheckLabel => 'Verificação de segurança';

  @override
  String get humanCheckRunning => 'Conferindo que é uma pessoa';

  @override
  String get humanCheckDone => 'Pronto, conferido';

  @override
  String get humanCheckChallenge =>
      'Depois da verificação, o código sai sozinho.';

  @override
  String get humanCheckFailedLead => 'Não conseguimos confirmar agora.';

  @override
  String get humanCheckFailedMessage => 'Tente de novo em instantes.';

  @override
  String get signInBeta =>
      'O Horélia Negócios é só para convidados no beta. Quer o seu salão aqui?';

  @override
  String get establishmentsTagDraft => 'Rascunho';

  @override
  String get establishmentsTagReview => 'Em análise';

  @override
  String get establishmentsTagSuspended => 'Suspenso';

  @override
  String get establishmentsTagClosed => 'Encerrado';

  @override
  String get establishmentsTagSecondStep => 'Pede o segundo passo';

  @override
  String establishmentsOwnerInvitation(String date) {
    return 'A Horélia convidou você para ser a dona. Vale até $date.';
  }

  @override
  String get establishmentsInvitationsTitle => 'Convite para você';

  @override
  String get establishmentsOpenInvitation => 'Abrir';

  @override
  String get establishmentsBetaTitle =>
      'O Horélia Negócios é só para convidados';

  @override
  String get establishmentsBetaMessage =>
      'No beta, os salões entram a convite da Horélia. Este e-mail ainda não tem convite nem salão.';

  @override
  String get establishmentsOtherEmail => 'Entrar com outro e-mail';

  @override
  String get inviteOverline => 'Convite';

  @override
  String inviteOwnerLead(String salon) {
    return 'A Horélia convidou você para ser a dona de $salon.';
  }

  @override
  String inviteTeamLead(String name, String salon, String role) {
    return '$name convidou você para a equipe de $salon como $role.';
  }

  @override
  String inviteTeamLeadAnonymous(String salon, String role) {
    return 'Você foi convidada para a equipe de $salon como $role.';
  }

  @override
  String get roleWordOwner => 'dona';

  @override
  String get roleWordManager => 'gerência e recepção';

  @override
  String get roleWordProfessional => 'profissional';

  @override
  String get inviteOwnerDoes1 =>
      'Você cuida do cadastro do salão e envia para a Horélia analisar.';

  @override
  String get inviteOwnerDoes2 =>
      'Você convida a equipe e decide o que cada pessoa vê.';

  @override
  String get inviteOwnerDoes3 =>
      'Você vê os dados de todas as clientes do salão.';

  @override
  String get inviteManagerDoes1 =>
      'Você vê a agenda de todas as profissionais e marca para as clientes.';

  @override
  String get inviteManagerDoes2 =>
      'Você cuida das clientes e da recepção do salão.';

  @override
  String get inviteProDoes1 =>
      'Você vê a sua agenda e os horários marcados com você.';

  @override
  String get inviteProDoes2 =>
      'Você edita o seu perfil e lança as suas folgas.';

  @override
  String inviteValidUntil(String date) {
    return 'Vale até $date';
  }

  @override
  String inviteOnlyFor(String email) {
    return 'Só para $email';
  }

  @override
  String get inviteAccept => 'Aceitar convite';

  @override
  String get inviteAccepting => 'Aceitando';

  @override
  String get inviteNotNow => 'Agora não';

  @override
  String get inviteNotYou => 'Não é você?';

  @override
  String get inviteSwitchEmail => 'Sair e entrar com outro e-mail';

  @override
  String get inviteExpiredTitle => 'Este convite não vale mais';

  @override
  String inviteExpiredMessage(String salon) {
    return 'O convite de $salon venceu. Peça um novo a quem convidou.';
  }

  @override
  String get inviteCancelledTitle => 'Este convite foi cancelado';

  @override
  String get inviteCancelledMessage =>
      'Quem convidou cancelou este convite. Se foi engano, peça um novo.';

  @override
  String get inviteUsedTitle => 'Este convite já foi usado';

  @override
  String inviteUsedMemberMessage(String salon) {
    return 'Você já faz parte de $salon.';
  }

  @override
  String inviteUsedMessage(String salon) {
    return 'O convite de $salon já foi aceito.';
  }

  @override
  String get inviteGoToSalon => 'Ir para o salão';

  @override
  String get inviteOtherEmailTitle => 'Este convite é para outro e-mail';

  @override
  String inviteOtherEmailMessage(String email) {
    return 'Ele foi enviado para $email.';
  }

  @override
  String get inviteSwitchEmailButton => 'Trocar de e-mail';

  @override
  String get inviteClosedTitle => 'Este salão foi encerrado';

  @override
  String inviteClosedMessage(String salon) {
    return '$salon não usa mais o Horélia Negócios. O convite não vale mais.';
  }

  @override
  String get inviteWaitingTitle => 'Aguardando a dona confirmar';

  @override
  String inviteWaitingMessage(String salon) {
    return 'Você aceitou pelo link. Quando a dona confirmar, $salon aparece na sua escolha de salão. Avisamos por e-mail.';
  }

  @override
  String get inviteNotFoundTitle => 'Não encontramos este convite';

  @override
  String get inviteNotFoundMessage =>
      'O link pode estar incompleto. Abra de novo pelo e-mail ou peça outro.';

  @override
  String get inviteChooseSalon => 'Escolher o salão';

  @override
  String get inviteOfflineTitle => 'Você está sem conexão';

  @override
  String get inviteOfflineMessage =>
      'O convite continua valendo. Abra de novo quando a internet voltar.';

  @override
  String get inviteLoading => 'Carregando o convite';

  @override
  String get termsTitleFirst => 'Antes de começar';

  @override
  String termsMessageOwner(String salon) {
    return 'Como dona de $salon, você aceita os termos do estabelecimento e a política de privacidade.';
  }

  @override
  String get termsTitleNew => 'Os termos mudaram';

  @override
  String get termsMessageNew => 'Leia o que mudou e aceite para continuar.';

  @override
  String get termsChangedTitle => 'O que mudou';

  @override
  String get termsEstablishmentDoc => 'Termos de uso do estabelecimento';

  @override
  String termsVersion(String version) {
    return 'Versão $version';
  }

  @override
  String get termsPrivacyDoc => 'Política de privacidade';

  @override
  String get termsPrivacyHint =>
      'O que a Horélia faz com os dados do salão e das clientes';

  @override
  String termsOwnerCheck(String salon) {
    return 'Li e aceito os termos do estabelecimento e a política de privacidade em nome de $salon.';
  }

  @override
  String get termsAccept => 'Aceitar e continuar';

  @override
  String get termsAccepting => 'Aceitando';

  @override
  String get termsRecord => 'Guardamos a versão, o dia e quem aceitou.';

  @override
  String get termsOutdated =>
      'Os termos mudaram enquanto você lia. Mostramos a versão nova; leia e aceite de novo.';

  @override
  String get termsFailed =>
      'Não deu para registrar o aceite. Nada mudou. Tente de novo.';

  @override
  String get termsTeamOverline => 'Equipe';

  @override
  String get termsTeamTitle => 'Termos da sua conta';

  @override
  String get termsTeamMessage =>
      'São os mesmos do app da Horélia. Você aceita uma vez por versão.';

  @override
  String get termsTeamCheck =>
      'Li e aceito os termos de uso e a política de privacidade.';

  @override
  String get termsTeamTerms => 'Termos de uso';

  @override
  String get termsContinue => 'Continuar';

  @override
  String termsOpensOutside(String document) {
    return '$document, abre em outra aba';
  }

  @override
  String get secondStepEnrollOverline => 'Segundo passo · 1 de 2';

  @override
  String get secondStepCodesOverline => 'Segundo passo · 2 de 2';

  @override
  String get secondStepEnrollTitle => 'Proteja a entrada no salão';

  @override
  String get secondStepWhy =>
      'Você vê os dados de todas as suas clientes. Um segundo passo na entrada protege esses dados.';

  @override
  String get secondStepWhyPro =>
      'Um código do celular na entrada protege a sua conta.';

  @override
  String get secondStepStep1Title => 'Abra um app autenticador no celular';

  @override
  String get secondStepStep1Hint =>
      'Qualquer um serve: o do Google, o da Microsoft ou o que você já usa.';

  @override
  String get secondStepStep2Title => 'Leia o código QR com o app';

  @override
  String get secondStepStep2Hint => 'Sem câmera? Digite a chave no app.';

  @override
  String get secondStepStep3Title =>
      'Digite o código de 6 números que aparece no app';

  @override
  String get secondStepStep3Hint => 'Ele muda a cada 30 segundos.';

  @override
  String get secondStepKeyLabel => 'Chave para digitar no app';

  @override
  String get secondStepQrLabel => 'Código QR para o app autenticador';

  @override
  String get secondStepCopy => 'Copiar';

  @override
  String get secondStepCopied => 'Copiado';

  @override
  String get secondStepConfirm => 'Confirmar';

  @override
  String get secondStepConfirming => 'Conferindo';

  @override
  String get secondStepRequiredNote =>
      'Sem o segundo passo, o salão não abre para dona e gerência.';

  @override
  String get secondStepCodeLabel => 'Código de 6 números';

  @override
  String get secondStepCodesTitle => 'Guarde os códigos de recuperação';

  @override
  String get secondStepCodesMessage =>
      'Se perder o celular, cada código abre a entrada uma vez. Eles aparecem só agora.';

  @override
  String get secondStepCodesLabel => '10 códigos de recuperação';

  @override
  String get secondStepDownload => 'Baixar';

  @override
  String get secondStepCodesWarning =>
      'Guarde num lugar só seu, fora deste computador. A Horélia não consegue ver estes códigos depois.';

  @override
  String get secondStepCodesSaved => 'Guardei os códigos';

  @override
  String get secondStepCodesDone => 'Abrir o salão';

  @override
  String get secondStepVerifyTitle => 'Segundo passo';

  @override
  String get secondStepVerifyMessage =>
      'Digite o código de 6 números do app autenticador.';

  @override
  String get secondStepVerifyAgain =>
      'Pedimos de novo em cada navegador novo e a cada 30 dias.';

  @override
  String get secondStepUseRecovery => 'Usar um código de recuperação';

  @override
  String get secondStepUseApp => 'Usar o código do app';

  @override
  String get secondStepLostAll => 'Perdi o celular e os códigos';

  @override
  String get secondStepWrongCode =>
      'Código errado. Confira o app e digite de novo.';

  @override
  String get secondStepLockedTitle => 'Muitas tentativas';

  @override
  String secondStepLockedMessage(String time) {
    return 'Por segurança, novas tentativas voltam às $time.';
  }

  @override
  String get secondStepRecoveryTitle => 'Código de recuperação';

  @override
  String get secondStepRecoveryLabel => 'Um dos 10 códigos';

  @override
  String get secondStepRecoveryEnter => 'Entrar';

  @override
  String get secondStepRecoveryWrong =>
      'Este código de recuperação não confere ou já foi usado.';

  @override
  String get secondStepRecoveryUsedTitle =>
      'Você entrou com um código de recuperação';

  @override
  String get secondStepRecoveryUsedMessage =>
      'Esse código não vale mais. Se trocou de celular, crie o segundo passo de novo.';

  @override
  String get secondStepRecoveryUsedProMessage =>
      'Esse código não vale mais. Quando quiser, ligue o segundo passo de novo em Conta e segurança.';

  @override
  String get secondStepCreateAgain => 'Criar de novo';

  @override
  String get secondStepGoToAgenda => 'Ir para a agenda';

  @override
  String get secondStepLostTitle => 'Sem o celular e sem códigos';

  @override
  String get secondStepLostMessage =>
      'Fale com a Horélia. Conferimos que é você pelo WhatsApp e pelo e-mail do salão e zeramos o segundo passo. Você recebe um e-mail quando acontecer.';

  @override
  String get secondStepOfflineTitle => 'Você está sem conexão';

  @override
  String get secondStepOfflineMessage =>
      'O código não foi conferido. Tente de novo quando a internet voltar.';

  @override
  String get secondStepEnrolled => 'Segundo passo criado.';

  @override
  String get secondStepCodesFile =>
      'Códigos de recuperação do Horélia Negócios. Cada um vale uma vez.';

  @override
  String get accountSecurityTitle => 'Conta e segurança';

  @override
  String get accountSecurityTag => 'Ligado';

  @override
  String get accountSecurityTagOff => 'Desligado';

  @override
  String get accountSecuritySecondStep => 'Segundo passo';

  @override
  String accountSecurityOnSince(String date) {
    return 'Com o app autenticador desde $date.';
  }

  @override
  String get accountSecurityRequired =>
      'Obrigatório para dona e gerência e recepção.';

  @override
  String get accountSecurityOptional =>
      'Opcional para a profissional. Protege a sua conta com um código do celular na entrada.';

  @override
  String get accountSecurityTurnOn => 'Ligar o segundo passo';

  @override
  String get accountSecurityNewCodes => 'Gerar códigos novos';

  @override
  String get accountSecurityNewCodesTitle => 'Gerar códigos novos?';

  @override
  String get accountSecurityNewCodesMessage =>
      'Os códigos de hoje deixam de valer. Os novos aparecem uma vez, para guardar.';

  @override
  String get accountSecurityCancel => 'Cancelar';

  @override
  String get accountSecurityEverywhereTitle => 'Onde você está conectada';

  @override
  String get accountSecurityEverywhereMessage =>
      'Termina as sessões no Horélia Negócios e no app da Horélia, em todos os aparelhos.';

  @override
  String get accountSecurityEverywhere => 'Sair de todos os lugares';

  @override
  String get accountSecurityEverywhereConfirmTitle =>
      'Sair de todos os lugares?';

  @override
  String get accountSecurityEverywhereConfirmMessage =>
      'As sessões no Horélia Negócios terminam agora em todos os aparelhos, e no app da Horélia na próxima vez que ele conversar com a Horélia. Esta também.';

  @override
  String get accountSecurityEverywhereConfirm => 'Sair de todos';

  @override
  String get accountSecurityLeaving => 'Saindo';

  @override
  String get accountSecurityEverywhereFailed =>
      'Não deu para sair de todos os lugares. Nada mudou. Tente de novo.';

  @override
  String get accountSecurityEverywherePartial =>
      'Você saiu deste aparelho, mas não conseguimos encerrar os outros. Entre e tente de novo.';

  @override
  String get accountSecuritySharedTitle => 'Computador do salão';

  @override
  String get accountSecuritySharedOn =>
      'Nesta aba, a sessão termina ao fechar ou em 8 horas, e nada fica guardado. Outra aba pede para entrar de novo.';

  @override
  String get accountSecuritySharedOff =>
      'Neste navegador, a sessão fica guardada. No computador do salão, marque \"Este é o computador do salão\" ao entrar.';

  @override
  String get accountSecurityLoadFailed =>
      'Não deu para carregar a sua conta. Tente de novo.';

  @override
  String get accountMenuSecurity => 'Conta e segurança';

  @override
  String get accountMenuSwitchPerson => 'Trocar de pessoa';

  @override
  String get salonYoursTitle => 'Seu salão';

  @override
  String get salonAreaStart => 'Primeiros passos';

  @override
  String get salonAreaRegistration => 'Dados do salão';

  @override
  String get salonAreaTeamAccess => 'Acesso da equipe';

  @override
  String get startTitle => 'Primeiros passos';

  @override
  String startProgress(int done, int total) {
    return '$done de $total prontos';
  }

  @override
  String get startProgressLabel => 'Progresso dos itens obrigatórios';

  @override
  String startRequiredTitle(String salon) {
    return 'O que falta para $salon aparecer para as clientes';
  }

  @override
  String get startRequiredTitleNoName =>
      'O que falta para o salão aparecer para as clientes';

  @override
  String get startRecommendedTitle => 'Recomendados';

  @override
  String get startRecommendedHint => 'Não travam o envio.';

  @override
  String get startDone => 'Pronto';

  @override
  String get startMissing => 'Falta';

  @override
  String get startHoreliaFills => 'A Horélia preenche para você';

  @override
  String get startItemRegistration =>
      'Nome, documento, WhatsApp, e-mail e fuso';

  @override
  String get startItemAddress => 'Endereço e ponto no mapa';

  @override
  String get startItemAddressPoint =>
      'A Horélia confere o ponto no mapa para você';

  @override
  String get startItemService => 'Serviços e equipe';

  @override
  String get startItemServiceHint =>
      'Pelo menos um serviço com uma profissional';

  @override
  String get startItemHours => 'Horário de funcionamento';

  @override
  String get startItemCover => 'Capa do salão';

  @override
  String get startItemCoverHint => 'A foto grande do alto do perfil';

  @override
  String get startItemAccent => 'Cor do salão';

  @override
  String get startItemAccentHint => 'Aparece só em detalhes';

  @override
  String get startRecInviteTeam => 'Convidar a equipe';

  @override
  String get startRecInviteTeamHint => 'Cada uma vê a própria agenda';

  @override
  String get startRecNotifications => 'Ligar os avisos neste navegador';

  @override
  String get startRecNotificationsHint =>
      'Saiba na hora quando uma cliente marcar';

  @override
  String get startRecInstall => 'Instalar na tela inicial';

  @override
  String get startRecInstallHint =>
      'Abre como um app, sem a barra do navegador';

  @override
  String get startRecRules => 'Conferir as regras da agenda';

  @override
  String get startRecRulesHint => 'Antecedência e prazo de cancelamento';

  @override
  String get startSkip => 'Pular por enquanto';

  @override
  String get startSkipped => 'Você pulou. Dá para fazer quando quiser.';

  @override
  String get startUnskip => 'Fazer agora';

  @override
  String get startSubmit => 'Enviar para a Horélia analisar';

  @override
  String get startSubmitting => 'Enviando';

  @override
  String get startSubmitHint =>
      'A Horélia analisa em até 2 dias úteis e avisa por e-mail.';

  @override
  String startSubmitBlocked(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Faltam $count itens obrigatórios.',
      one: 'Falta 1 item obrigatório.',
    );
    return '$_temp0';
  }

  @override
  String startRefusedMissing(String items) {
    return 'O banco disse que ainda falta: $items.';
  }

  @override
  String get startRefused => 'Não deu para enviar. Nada mudou. Tente de novo.';

  @override
  String get startReviewTitle => 'A Horélia está analisando o seu salão';

  @override
  String get startReviewMessage =>
      'A análise leva até 2 dias úteis. Você recebe um e-mail quando terminar.';

  @override
  String startReviewSince(String date) {
    return 'Enviado em $date.';
  }

  @override
  String get startReturnedLead => 'A Horélia devolveu o salão.';

  @override
  String startReturnedReason(String reason) {
    return 'Motivo: \"$reason\"';
  }

  @override
  String startLiveTitle(String salon) {
    return '$salon está no ar';
  }

  @override
  String get startLiveTitleNoName => 'O seu salão está no ar';

  @override
  String get startLiveMessage =>
      'As clientes já podem encontrar e agendar. O teste grátis de 30 dias começou hoje, sem cartão.';

  @override
  String get startListed => 'Aparecer na busca';

  @override
  String get startListedHint => 'Desligado, o salão só aparece pelo link.';

  @override
  String get startGoToAgenda => 'Ir para a agenda';

  @override
  String get startTeamTitle => 'A dona está terminando o cadastro';

  @override
  String get startTeamMessage =>
      'Quando a Horélia aprovar, o salão aparece para as clientes. Enquanto isso, a agenda já funciona.';

  @override
  String get startLoadFailed =>
      'Não deu para carregar o que falta. Tente de novo em instantes.';

  @override
  String get missingName => 'nome';

  @override
  String get missingDocument => 'documento';

  @override
  String get missingAddress => 'endereço';

  @override
  String get missingLocation => 'ponto no mapa';

  @override
  String get missingWhatsapp => 'WhatsApp';

  @override
  String get missingContactEmail => 'e-mail';

  @override
  String get missingTimezone => 'fuso';

  @override
  String get missingService => 'serviços';

  @override
  String get missingBusinessHours => 'horário de funcionamento';

  @override
  String get missingCover => 'capa';

  @override
  String get missingAccentColor => 'cor';

  @override
  String get registrationTitle => 'Dados do salão';

  @override
  String get registrationIntro =>
      'O que as clientes veem e o que só a Horélia vê.';

  @override
  String get registrationName => 'Nome do salão';

  @override
  String get registrationKind => 'Tipo';

  @override
  String get kindSalon => 'Salão de beleza';

  @override
  String get kindStudio => 'Studio';

  @override
  String get kindClinic => 'Clínica de estética';

  @override
  String get kindSolo => 'Profissional autônoma';

  @override
  String get kindHomeService => 'Atendimento em domicílio';

  @override
  String get registrationDocument => 'CPF ou CNPJ';

  @override
  String get registrationDocumentHint => 'Sem CNPJ, o seu CPF. Só você vê.';

  @override
  String get registrationWhatsapp => 'WhatsApp de atendimento';

  @override
  String get registrationEmail => 'E-mail para a Horélia';

  @override
  String get registrationEmailHint => 'Só você e a Horélia veem.';

  @override
  String get registrationTimezone => 'Fuso';

  @override
  String get timezoneBrasilia => 'Horário de Brasília';

  @override
  String get timezoneManaus => 'Horário do Amazonas';

  @override
  String get timezoneCuiaba => 'Horário de Mato Grosso';

  @override
  String get timezoneNoronha => 'Horário de Fernando de Noronha';

  @override
  String get timezoneRioBranco => 'Horário do Acre';

  @override
  String get registrationAddressTitle => 'Endereço';

  @override
  String get registrationPostalCode => 'CEP';

  @override
  String get registrationStreet => 'Rua';

  @override
  String get registrationNumber => 'Número';

  @override
  String get registrationComplement => 'Complemento';

  @override
  String get registrationDistrict => 'Bairro';

  @override
  String get registrationCity => 'Cidade';

  @override
  String get registrationState => 'UF';

  @override
  String get registrationPointHorelia =>
      'A Horélia confere o ponto no mapa para você.';

  @override
  String get registrationPointDone => 'Ponto no mapa conferido pela Horélia.';

  @override
  String get registrationHomeService =>
      'Atendimento em domicílio: antes de agendar, a cliente vê só o bairro e a cidade. O endereço completo aparece depois que ela marca.';

  @override
  String get registrationSlug => 'Final do link do salão';

  @override
  String get registrationSlugHint =>
      'Só letras, números e hífen. Dá para trocar.';

  @override
  String get registrationSave => 'Salvar';

  @override
  String get registrationSaving => 'Salvando';

  @override
  String get registrationSaved => 'Dados salvos.';

  @override
  String get registrationSavedLive =>
      'Salão no ar: cada mudança vale para as clientes assim que você salva.';

  @override
  String get registrationSaveFailed =>
      'Não deu para salvar. O que você digitou continua aqui. Tente de novo.';

  @override
  String get registrationOwnerOnlyNote =>
      'O documento e o e-mail de contato com a Horélia são só da dona.';

  @override
  String get registrationReadOnly => 'Só a dona muda estes dados.';

  @override
  String get registrationOwnerOnlyTitle => 'Os dados do salão são da dona';

  @override
  String get registrationOwnerOnlyMessage =>
      'Fale com a dona se algo estiver diferente.';

  @override
  String get registrationListedLabel => 'Aparecer na busca';

  @override
  String get registrationListedHint =>
      'Com o salão no ar, as clientes encontram o salão na busca da Horélia.';

  @override
  String get registrationRequired => 'Preencha este campo.';

  @override
  String get refusalInvalidDocument =>
      'Este CPF ou CNPJ não é válido. Confira os números.';

  @override
  String get refusalInvalidPhone =>
      'Este WhatsApp não é válido. Use o DDD e o número.';

  @override
  String get refusalInvalidEmail => 'Este e-mail não é válido.';

  @override
  String get refusalInvalidAddress =>
      'Confira o endereço: rua, número, bairro, cidade e UF.';

  @override
  String get refusalInvalidTimezone => 'Escolha um fuso da lista.';

  @override
  String get refusalSlugInvalid => 'Use só letras minúsculas, números e hífen.';

  @override
  String get refusalSlugReserved =>
      'Esta palavra é reservada da Horélia. Escolha outra.';

  @override
  String get refusalSlugUnavailable => 'Este endereço já é de outro salão.';

  @override
  String get refusalInvalidName => 'Escreva o nome do salão.';

  @override
  String get refusalNotApproved =>
      '\"Aparecer na busca\" liga depois que a Horélia aprovar o salão.';

  @override
  String get teamAccessTitle => 'Acesso da equipe';

  @override
  String get teamAccessIntro =>
      'Quem entra no Horélia Negócios do salão e o que cada uma vê.';

  @override
  String get teamAccessInvite => 'Convidar';

  @override
  String get teamAccessYou => 'você';

  @override
  String get teamAccessWithAccess => 'Com acesso';

  @override
  String teamAccessInvited(String date) {
    return 'Convite enviado · vale até $date';
  }

  @override
  String get teamAccessAwaiting => 'Aguardando a sua confirmação';

  @override
  String teamAccessAwaitingFrom(String who) {
    return 'Aceitou pelo link: $who';
  }

  @override
  String teamAccessAcceptor(String name, String email) {
    return '$name ($email)';
  }

  @override
  String get teamAccessNone => 'Sem acesso';

  @override
  String get teamAccessNoneHint =>
      'Não usa o Negócios. A agenda dela continua normal.';

  @override
  String get teamAccessInactive => 'Acesso retirado';

  @override
  String get teamAccessEmailFailed => 'E-mail não enviado';

  @override
  String get teamAccessGiveAccess => 'Dar acesso';

  @override
  String get teamAccessConfirm => 'Confirmar';

  @override
  String get teamAccessResend => 'Mandar de novo';

  @override
  String get teamAccessCancel => 'Cancelar convite';

  @override
  String get teamAccessChangeRole => 'Mudar o papel';

  @override
  String get teamAccessRemove => 'Tirar acesso';

  @override
  String get teamAccessRestore => 'Devolver acesso';

  @override
  String get teamAccessOpenRecord => 'Abrir o cadastro';

  @override
  String teamAccessActions(String name) {
    return 'Ações de $name';
  }

  @override
  String get teamAccessEmpty =>
      'Ainda não há ninguém além de você. Convide a gerência ou uma profissional.';

  @override
  String get teamAccessLoadFailed =>
      'Não deu para carregar a equipe. Tente de novo em instantes.';

  @override
  String get teamAccessOwnerOnlyTitle => 'A equipe é da dona';

  @override
  String get teamAccessOwnerOnlyMessage =>
      'Só a dona convida, muda o papel e tira o acesso.';

  @override
  String get teamAccessSuspended =>
      'Salão suspenso pela Horélia. Novos convites ficam fechados até ele voltar. Quem já tem acesso continua entrando.';

  @override
  String inviteDialogTitle(String salon) {
    return 'Convidar para $salon';
  }

  @override
  String get inviteDialogTitleNoName => 'Convidar para o salão';

  @override
  String get inviteDialogRole => 'Papel';

  @override
  String get inviteDialogRoleManager => 'Gerência e recepção';

  @override
  String get inviteDialogRoleManagerHint =>
      'Vê a agenda de todas e cuida das clientes.';

  @override
  String get inviteDialogRoleProfessional => 'Profissional';

  @override
  String get inviteDialogRoleProfessionalHint =>
      'Vê a própria agenda e as próprias clientes.';

  @override
  String get inviteDialogHow => 'Como';

  @override
  String get inviteDialogByEmail => 'Por e-mail';

  @override
  String get inviteDialogByLink => 'Por link';

  @override
  String get inviteDialogEmail => 'E-mail';

  @override
  String get inviteDialogRecord => 'Cadastro de profissional';

  @override
  String get inviteDialogRecordHint =>
      'O convite fica ligado à agenda deste cadastro.';

  @override
  String get inviteDialogNewRecord => 'Profissional nova';

  @override
  String get inviteDialogNewRecordName => 'Nome da profissional';

  @override
  String get inviteDialogSend => 'Mandar convite';

  @override
  String get inviteDialogCreateLink => 'Criar link';

  @override
  String get inviteDialogSending => 'Convidando';

  @override
  String get inviteDialogCancel => 'Cancelar';

  @override
  String get inviteSentEmail => 'Convite enviado.';

  @override
  String get inviteLinkTitle => 'Link do convite';

  @override
  String get inviteLinkMessage =>
      'Mande este link para a pessoa. Ele vale por 7 dias, uma vez só, e você confirma quem aceitou.';

  @override
  String get inviteLinkCopy => 'Copiar link';

  @override
  String get inviteLinkCopied => 'Link copiado.';

  @override
  String get inviteEmailNotSent =>
      'Convite criado, mas o e-mail não saiu. Mande o link você mesma, pelo WhatsApp.';

  @override
  String confirmDialogTitle(String name) {
    return 'Confirmar o acesso de $name?';
  }

  @override
  String confirmDialogMessage(String who) {
    return '$who aceitou pelo link. Se não for ela, recuse: o link não vale mais e ninguém ganha acesso.';
  }

  @override
  String get confirmDialogConfirm => 'Confirmar acesso';

  @override
  String get confirmDialogDecline => 'Não é ela, recusar';

  @override
  String removeDialogTitle(String name) {
    return 'Tirar o acesso de $name?';
  }

  @override
  String get removeDialogMessage =>
      'Ela deixa de entrar no Negócios agora. O cadastro, a agenda e os horários continuam. Dá para devolver depois.';

  @override
  String roleDialogTitle(String name) {
    return 'Mudar o papel de $name';
  }

  @override
  String get roleOwnerHint =>
      'Como dona, ela passa a ver o resumo e a equipe e precisa do segundo passo.';

  @override
  String get roleDialogSave => 'Mudar o papel';

  @override
  String teamAccessRemoved(String name) {
    return 'Acesso de $name retirado.';
  }

  @override
  String teamAccessRestored(String name) {
    return 'Acesso de $name devolvido.';
  }

  @override
  String teamAccessRoleChanged(String name) {
    return 'Papel de $name mudado.';
  }

  @override
  String teamAccessConfirmed(String name) {
    return 'Acesso de $name confirmado.';
  }

  @override
  String get teamAccessDeclined => 'Convite recusado.';

  @override
  String get teamAccessCancelled => 'Convite cancelado.';

  @override
  String get teamAccessResent => 'Convite enviado de novo.';

  @override
  String refusalStaffLimit(int limit) {
    return 'O plano permite até $limit profissionais ativas e o salão já tem $limit. Para mais uma, fale com a Horélia sobre o plano seguinte.';
  }

  @override
  String get refusalStaffLimitNoNumber =>
      'O salão chegou ao limite de profissionais ativas do plano. Para mais uma, fale com a Horélia sobre o plano seguinte.';

  @override
  String get refusalLastOwner =>
      'Você é a única dona. Para sair ou mudar o seu papel, convide outra pessoa e mude o papel dela para dona antes, ou peça à Horélia para encerrar o salão.';

  @override
  String get refusalAlreadyInvited =>
      'Já existe um convite valendo para este e-mail.';

  @override
  String get refusalAlreadyMember => 'Esta pessoa já é da equipe.';

  @override
  String get refusalInvitationSentRecently =>
      'Você acabou de mandar este convite. Espere uns minutos para mandar de novo.';

  @override
  String get refusalInvitationDailyLimit =>
      'Você chegou ao limite de convites de hoje. Tente de novo amanhã.';

  @override
  String get refusalSuspended =>
      'Salão suspenso: novos convites ficam fechados até ele voltar.';

  @override
  String get refusalStaffLinked =>
      'Este cadastro já está ligado a outra conta.';

  @override
  String get refusalStaffRequired => 'Escolha o cadastro da profissional.';

  @override
  String get staffAccessTitle => 'Acesso ao Negócios';

  @override
  String get staffAccessNoneMessage =>
      'Ela não entra no Negócios. A agenda dela funciona do mesmo jeito.';

  @override
  String staffAccessInvitedMessage(String email, String date) {
    return 'Convite enviado para $email. Vale até $date.';
  }

  @override
  String get staffAccessActiveMessage =>
      'Ela vê a própria agenda e as próprias clientes.';

  @override
  String get staffAccessAwaitingMessage =>
      'Alguém aceitou pelo link. Confira em Acesso da equipe.';

  @override
  String get staffAccessInactiveMessage =>
      'O acesso foi retirado. A agenda continua.';

  @override
  String get staffAccessEmailHint => 'O e-mail que ela usa para entrar';

  @override
  String get leaveSalonTitle => 'Sair do salão';

  @override
  String get leaveSalonMessage =>
      'Você deixa de ver a agenda do salão. A dona vê que você saiu.';

  @override
  String get leaveSalonButton => 'Sair deste salão';

  @override
  String get leaveSalonConfirmTitle => 'Sair do salão?';

  @override
  String get leaveSalonConfirmMessage =>
      'Você perde o acesso agora. Para voltar, a dona precisa convidar de novo.';

  @override
  String get leaveSalonStay => 'Ficar';

  @override
  String get leaveSalonDone => 'Você saiu do salão.';

  @override
  String get salonAreaSummary => 'Resumo';

  @override
  String get summaryTitle => 'Resumo';

  @override
  String get summaryTrialTitle => 'Teste grátis';

  @override
  String summaryTrialLeft(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'faltam $days dias',
      one: 'falta 1 dia',
      zero: 'acaba hoje',
    );
    return '$_temp0';
  }

  @override
  String summaryTrialUntil(String date) {
    return 'Até $date. Nenhum cartão foi pedido.';
  }

  @override
  String summaryTrialEnding(String date) {
    return 'Até $date. A Horélia vai combinar o plano com você.';
  }

  @override
  String get summaryTrialEnded =>
      'O teste acabou. A Horélia vai falar com você para ativar o plano. Tudo segue funcionando.';

  @override
  String summaryPlanTitle(String name) {
    return 'Plano $name';
  }

  @override
  String summaryPlanActivated(String date) {
    return 'Ativado pela Horélia em $date.';
  }

  @override
  String get summaryStaffTitle => 'Profissionais ativas';

  @override
  String summaryStaffCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count profissionais ativas',
      one: '1 profissional ativa',
    );
    return '$_temp0';
  }

  @override
  String summaryStaffLimit(int count, int limit) {
    return '$count de $limit profissionais ativas';
  }

  @override
  String get summaryNoLimit => 'Sem limite de profissionais.';

  @override
  String get summaryOverLimit =>
      'O salão está acima do limite do plano. A Horélia vai falar com você.';

  @override
  String get summaryMonthTitle => 'Números do mês';

  @override
  String summaryMonthName(String month, int year) {
    return '$month de $year';
  }

  @override
  String get summaryPrevMonth => 'Mês anterior';

  @override
  String get summaryNextMonth => 'Mês seguinte';

  @override
  String get summaryBooked => 'agendados';

  @override
  String get summaryCompleted => 'concluídos';

  @override
  String get summaryNoShow => 'faltas';

  @override
  String get summaryCancelledClient => 'cancelados pela cliente';

  @override
  String summaryCancelledLate(int count) {
    return '$count em cima da hora';
  }

  @override
  String get summaryCancelledSalon => 'cancelados pelo salão';

  @override
  String get summaryNoShowRate => 'taxa de faltas';

  @override
  String summaryNoShowRateDetail(int noShow, int finished) {
    return '$noShow faltas em $finished atendimentos que terminaram';
  }

  @override
  String get summaryLateRate => 'cancelados em cima da hora';

  @override
  String summaryLateRateDetail(int late, int booked) {
    return '$late de $booked agendados';
  }

  @override
  String get summaryNoAppointments => 'ainda sem atendimentos';

  @override
  String summaryPercent(String value) {
    return '$value%';
  }

  @override
  String get summaryLoadFailed =>
      'Não deu para carregar o resumo. Tente de novo em instantes.';

  @override
  String get summaryOwnerOnlyTitle => 'O resumo é da dona';

  @override
  String get summaryOwnerOnlyMessage =>
      'Só a dona vê o teste, o plano e os números do salão.';

  @override
  String get bannerTrialDismiss => 'Fechar por hoje';

  @override
  String get installTitle => 'Instalar na tela inicial';

  @override
  String get installMessage =>
      'O Horélia Negócios abre como um app, em tela própria, sem a barra do navegador.';

  @override
  String get installNotNow => 'Agora não';

  @override
  String get installAction => 'Instalar';

  @override
  String get installAppleTitle => 'Adicionar à Tela de Início';

  @override
  String get installAppleMessage => 'Abre como um app, com o ícone da Horélia.';

  @override
  String get installAppleSee => 'Ver como';

  @override
  String get installAppleIntro => 'No iPhone, pelo Safari:';

  @override
  String get installStep1Title => 'Toque em Compartilhar';

  @override
  String get installStep1Hint => 'O quadrado com a seta, na barra do Safari.';

  @override
  String get installStep2Title => 'Escolha \"Adicionar à Tela de Início\"';

  @override
  String get installStep2Hint => 'Role a lista para baixo se não aparecer.';

  @override
  String get installStep3Title => 'Toque em Adicionar';

  @override
  String get installStep3Hint =>
      'O Horélia Negócios aparece na tela, com o ícone da Horélia.';

  @override
  String get installUnderstood => 'Entendi';

  @override
  String get salonAreaNotifications => 'Avisos';

  @override
  String get webPushNewTitle => 'Novo horário';

  @override
  String get webPushCancelledTitle => 'Horário cancelado pela cliente';

  @override
  String get noticesTitle => 'Avisos neste navegador';

  @override
  String get noticesLead =>
      'Vale só para este navegador. Cada aparelho liga o seu.';

  @override
  String get noticesSwitch => 'Novo horário e cancelamento pela cliente';

  @override
  String get noticesWho =>
      'Você recebe os do salão todo. A profissional recebe só os dela.';

  @override
  String get noticesWhoProfessional => 'Você recebe só os seus horários.';

  @override
  String get noticesExampleTitle => 'Como chega';

  @override
  String get noticesExampleApp => 'Horélia Negócios';

  @override
  String get noticesExampleNow => 'agora';

  @override
  String get noticesExampleBefore => 'há 2 min';

  @override
  String get noticesExampleNewBody => 'Terça 10/12, 14:30 · Escova';

  @override
  String get noticesExampleCancelledBody => 'Terça 10/12, 14:30';

  @override
  String get noticesWhereTitle => 'Onde funciona';

  @override
  String get noticesWhereChrome => 'Chrome e Edge no computador e no Android';

  @override
  String get noticesWhereChromeHint =>
      'Com o navegador aberto, mesmo com o Negócios fechado.';

  @override
  String get noticesWhereIphone => 'iPhone';

  @override
  String get noticesWhereIphoneHint =>
      'Só com o Negócios na tela de início, no iOS 16.4 ou mais novo.';

  @override
  String get noticesWhereClosed => 'Com o navegador fechado';

  @override
  String get noticesWhereClosedHint =>
      'O aviso chega quando ele abrir. O e-mail ao salão continua.';

  @override
  String get noticesInviteTitle =>
      'Saiba na hora quando uma cliente marcar ou cancelar';

  @override
  String get noticesInviteMessage =>
      'O aviso mostra o dia, a hora e o serviço. O nome da cliente não aparece, porque o aviso fica à vista na tela.';

  @override
  String get noticesTurnOn => 'Ligar';

  @override
  String get noticesNotNow => 'Agora não';

  @override
  String get noticesDeniedTitle => 'Os avisos estão bloqueados';

  @override
  String get noticesDeniedMessage =>
      'Você negou o pedido neste navegador. Para ligar: clique no cadeado ao lado do endereço, em Notificações, e escolha Permitir. Não pedimos de novo sozinhos.';

  @override
  String get noticesUnsupportedTitle => 'Este navegador não manda avisos';

  @override
  String get noticesUnsupportedMessage =>
      'Use o Chrome ou o Edge. O e-mail ao salão continua chegando.';

  @override
  String get noticesAppleTitle => 'No iPhone, instale primeiro';

  @override
  String get noticesAppleMessage =>
      'Os avisos só funcionam com o Negócios na tela de início (iOS 16.4 ou mais novo).';

  @override
  String get noticesAppleSteps => 'Ver o passo a passo';

  @override
  String get noticesBusy =>
      'Esperando a resposta do navegador. O interruptor fica travado.';

  @override
  String get noticesOffTitle => 'Avisos desligados';

  @override
  String get noticesOffMessage =>
      'Este navegador não recebe mais nada do salão.';

  @override
  String get noticesOnMessage => 'Este navegador recebe os avisos.';

  @override
  String get noticesFailedTitle => 'Não deu para ligar os avisos.';

  @override
  String get noticesFailedMessage => 'Tente de novo em instantes.';

  @override
  String get noticesRetry => 'Tentar de novo';

  @override
  String get summaryBeforeApproval =>
      'O resumo aparece quando a Horélia aprovar o salão';

  @override
  String get summaryBeforeApprovalAction => 'Ver os primeiros passos';

  @override
  String get summaryBeforeApprovalMessage =>
      'O teste grátis de 30 dias começa no dia da aprovação.';

  @override
  String get secondStepLockedNoTime =>
      'Muitas tentativas. Por segurança, espere alguns minutos e tente de novo.';

  @override
  String get secondStepCodeAlreadyUsed =>
      'Este código já foi usado. Espere o próximo aparecer no aplicativo.';

  @override
  String get secondStepFactorNotRegistered =>
      'Este aplicativo autenticador não é o cadastrado na sua conta. Use um código de recuperação ou fale com a Horélia.';

  @override
  String get toDecideIntro =>
      'Horários marcados que ficaram com uma marca depois de uma mudança no salão. Eles continuam valendo até você decidir.';

  @override
  String get toDecideIntroShort => 'Continuam valendo até você decidir.';

  @override
  String get toDecideLoading => 'Carregando os horários para decidir';

  @override
  String get toDecideEmptyTitle => 'Nada para decidir';

  @override
  String get toDecideEmptyMessage =>
      'Quando uma mudança deixar horários marcados com uma marca, eles aparecem aqui.';

  @override
  String get toDecideOfflineMessage =>
      'A lista aparece assim que a internet voltar.';

  @override
  String get toDecideFilterLabel => 'Filtrar por motivo';

  @override
  String get toDecideFilterAll => 'Todos';

  @override
  String toDecideFilterChip(String label, int count) {
    return '$label $count';
  }

  @override
  String toDecideFilterSemantic(String label, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count horários',
      one: '1 horário',
    );
    return '$label, $_temp0';
  }

  @override
  String get toDecideFlagStaffInactive => 'Profissional desativada';

  @override
  String get toDecideFlagOutsideSchedule => 'Fora da jornada';

  @override
  String get toDecideFlagServiceUnavailable => 'Serviço indisponível';

  @override
  String get toDecideFlagStaffServiceRemoved => 'Não faz mais este serviço';

  @override
  String get toDecideFilterStaffServiceRemoved => 'Não faz mais';

  @override
  String get toDecideKeep => 'Manter';

  @override
  String toDecideKeepSemantic(String client) {
    return 'Manter o horário de $client';
  }

  @override
  String get toDecideKeeping => 'Mantendo…';

  @override
  String get toDecideCancelling => 'Cancelando…';

  @override
  String get toDecideKept =>
      'Horário mantido. Ele sai desta lista, e a marca continua na agenda.';

  @override
  String get toDecideCancelled =>
      'Horário cancelado. A cliente recebe o aviso e o horário fica livre.';

  @override
  String get toDecideResolvedLead => 'Este horário já foi resolvido.';

  @override
  String get toDecideResolvedMessage =>
      'Outra pessoa do salão cancelou ou manteve. A lista foi atualizada.';

  @override
  String toDecideRowSemantic(
    String day,
    String time,
    String client,
    String services,
    String marks,
  ) {
    return '$day, $time, $client, $services. $marks';
  }

  @override
  String get signInSharedDeviceFailed =>
      'Não conseguimos preparar este computador agora. Entre de novo em instantes.';
}
