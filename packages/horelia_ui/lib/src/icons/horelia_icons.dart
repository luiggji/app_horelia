import 'package:flutter/widgets.dart';
import 'package:horelia_ui/src/fonts/horelia_fonts.dart';

/// The icons of the DS-00 sheet, from the Phosphor family.
///
/// The regular weight draws a 1.5 stroke at 24, with round ends and no fill,
/// as the design asks. The rating star is the only filled icon. An icon
/// without text always needs a name for screen readers.
///
/// The official Phosphor fonts (MIT, `@phosphor-icons/web` 2.1.2) are bundled
/// in `assets/icons/`. To add an icon, find its code in the stylesheet of that
/// version (`src/regular/style.css`) and add a constant here; the comment
/// keeps the Phosphor name. Release builds keep only the glyphs in use.
abstract final class HoreliaIcons {
  static const String _regular = HoreliaFonts.phosphorRegular;
  static const String _fill = HoreliaFonts.phosphorFill;
  static const String _package = HoreliaFonts.package;

  /// Início (home tab).
  static const IconData home = IconData(
    0xe2c2,
    fontFamily: _regular,
    fontPackage: _package,
  ); // house

  /// Agenda (appointments tab and dates).
  static const IconData calendar = IconData(
    0xe10a,
    fontFamily: _regular,
    fontPackage: _package,
  ); // calendar-blank

  /// Descobrir (discover tab).
  static const IconData discover = IconData(
    0xe1c8,
    fontFamily: _regular,
    fontPackage: _package,
  ); // compass

  /// Favorito (favorites tab and the favorite button).
  static const IconData favorite = IconData(
    0xe2a8,
    fontFamily: _regular,
    fontPackage: _package,
  ); // heart

  /// Perfil (profile tab).
  static const IconData profile = IconData(
    0xe4c2,
    fontFamily: _regular,
    fontPackage: _package,
  ); // user

  /// Buscar.
  static const IconData search = IconData(
    0xe30c,
    fontFamily: _regular,
    fontPackage: _package,
  ); // magnifying-glass

  /// Filtros.
  static const IconData filters = IconData(
    0xe434,
    fontFamily: _regular,
    fontPackage: _package,
  ); // sliders-horizontal

  /// Lugar (address and distance).
  static const IconData place = IconData(
    0xe316,
    fontFamily: _regular,
    fontPackage: _package,
  ); // map-pin

  /// Horário.
  static const IconData time = IconData(
    0xe19a,
    fontFamily: _regular,
    fontPackage: _package,
  ); // clock

  /// Aviso (notifications).
  static const IconData notification = IconData(
    0xe0ce,
    fontFamily: _regular,
    fontPackage: _package,
  ); // bell

  /// Nota: the filled rating star.
  static const IconData rating = IconData(
    0xe46a,
    fontFamily: _fill,
    fontPackage: _package,
  ); // star

  /// Conversa.
  static const IconData chat = IconData(
    0xe15c,
    fontFamily: _regular,
    fontPackage: _package,
  ); // chat

  /// Ajuda (profile). The icons from here to [userRemoved] came with the
  /// favorites, notifications and profile screens and are outside [all].
  static const IconData help = IconData(
    0xe3e8,
    fontFamily: _regular,
    fontPackage: _package,
  ); // question

  /// Sobre, informação.
  static const IconData info = IconData(
    0xe2ce,
    fontFamily: _regular,
    fontPackage: _package,
  ); // info

  /// Documento (terms, records).
  static const IconData document = IconData(
    0xe23a,
    fontFamily: _regular,
    fontPackage: _package,
  ); // file-text

  /// Sair da conta.
  static const IconData signOut = IconData(
    0xe42a,
    fontFamily: _regular,
    fontPackage: _package,
  ); // sign-out

  /// Lista de espera (a slot that opened).
  static const IconData waitlist = IconData(
    0xe2ba,
    fontFamily: _regular,
    fontPackage: _package,
  ); // hourglass-simple

  /// Avaliar: the star in outline. The filled one is [rating].
  static const IconData review = IconData(
    0xe46a,
    fontFamily: _regular,
    fontPackage: _package,
  ); // star

  /// Privacidade (what the app keeps).
  static const IconData privacy = IconData(
    0xe40c,
    fontFamily: _regular,
    fontPackage: _package,
  ); // shield-check

  /// Horário de silêncio.
  static const IconData quietHours = IconData(
    0xe330,
    fontFamily: _regular,
    fontPackage: _package,
  ); // moon

  /// Dados da pessoa apagados (delete account).
  static const IconData userRemoved = IconData(
    0xe4ce,
    fontFamily: _regular,
    fontPackage: _package,
  ); // user-minus

  /// Recarregar, enviar de novo (CLI-04). Fora do catálogo [all], que é o da
  /// folha DS-00.
  static const IconData refresh = IconData(
    0xe036,
    fontFamily: _regular,
    fontPackage: _package,
  ); // arrow-clockwise

  /// Ver em lista (the list and map toggle of Descobrir). Outside [all].
  static const IconData list = IconData(
    0xe2f2,
    fontFamily: _regular,
    fontPackage: _package,
  ); // list-bullets

  /// Ver no mapa. Outside [all].
  static const IconData map = IconData(
    0xe31a,
    fontFamily: _regular,
    fontPackage: _package,
  ); // map-trifold

  /// Abrir opções (the city picker of Descobrir). Outside [all].
  static const IconData expand = IconData(
    0xe136,
    fontFamily: _regular,
    fontPackage: _package,
  ); // caret-down

  /// Seguir (links such as "Agendar agora"). Outside [all].
  static const IconData forward = IconData(
    0xe06c,
    fontFamily: _regular,
    fontPackage: _package,
  ); // arrow-right

  /// Sem preferência: whoever of the team is free (CLI-30). Outside [all].
  static const IconData team = IconData(
    0xe4d6,
    fontFamily: _regular,
    fontPackage: _package,
  ); // users

  /// Sem horários (the empty state of a search for today). Outside [all].
  static const IconData noSlots = IconData(
    0xe10c,
    fontFamily: _regular,
    fontPackage: _package,
  ); // calendar-x

  /// Mês anterior (calendar). Outside [all].
  static const IconData previous = IconData(
    0xe138,
    fontFamily: _regular,
    fontPackage: _package,
  ); // caret-left

  /// Manhã (time slots). Outside [all].
  static const IconData morning = IconData(
    0xe472,
    fontFamily: _regular,
    fontPackage: _package,
  ); // sun

  /// Tarde (time slots). Outside [all].
  static const IconData afternoon = IconData(
    0xe5b6,
    fontFamily: _regular,
    fontPackage: _package,
  ); // sun-horizon

  /// Noite (time slots). Outside [all].
  static const IconData evening = IconData(
    0xe330,
    fontFamily: _regular,
    fontPackage: _package,
  ); // moon

  /// Pôr no calendário do celular (CLI-41). Outside [all].
  static const IconData calendarAdd = IconData(
    0xe714,
    fontFamily: _regular,
    fontPackage: _package,
  ); // calendar-plus

  /// Ordenar (filters). Outside [all].
  static const IconData sort = IconData(
    0xe098,
    fontFamily: _regular,
    fontPackage: _package,
  ); // arrows-down-up

  /// Preço (filters). Outside [all].
  static const IconData price = IconData(
    0xe478,
    fontFamily: _regular,
    fontPackage: _package,
  ); // tag

  /// Centralizar em mim (map). Outside [all].
  static const IconData locate = IconData(
    0xe1d6,
    fontFamily: _regular,
    fontPackage: _package,
  ); // crosshair

  /// Favorito marcado: the filled heart. Outside [all].
  static const IconData favoriteOn = IconData(
    0xe2a8,
    fontFamily: _fill,
    fontPackage: _package,
  ); // heart (fill)

  /// Voltar.
  static const IconData back = IconData(
    0xe058,
    fontFamily: _regular,
    fontPackage: _package,
  ); // arrow-left

  /// Abrir (row chevron).
  static const IconData open = IconData(
    0xe13a,
    fontFamily: _regular,
    fontPackage: _package,
  ); // caret-right

  /// Fechar.
  static const IconData close = IconData(
    0xe4f6,
    fontFamily: _regular,
    fontPackage: _package,
  ); // x

  /// Adicionar.
  static const IconData add = IconData(
    0xe3d4,
    fontFamily: _regular,
    fontPackage: _package,
  ); // plus

  /// Escolhido.
  static const IconData selected = IconData(
    0xe182,
    fontFamily: _regular,
    fontPackage: _package,
  ); // check

  /// Enviar (share).
  static const IconData share = IconData(
    0xeaf0,
    fontFamily: _regular,
    fontPackage: _package,
  ); // export

  /// Sai do app (opens outside the app, such as WhatsApp or maps).
  static const IconData external = IconData(
    0xe092,
    fontFamily: _regular,
    fontPackage: _package,
  ); // arrow-up-right

  /// Travado.
  static const IconData locked = IconData(
    0xe308,
    fontFamily: _regular,
    fontPackage: _package,
  ); // lock-simple

  /// E-mail.
  static const IconData email = IconData(
    0xe218,
    fontFamily: _regular,
    fontPackage: _package,
  ); // envelope-simple

  /// Foto.
  static const IconData photo = IconData(
    0xe10e,
    fontFamily: _regular,
    fontPackage: _package,
  ); // camera

  /// Deu certo.
  static const IconData success = IconData(
    0xe184,
    fontFamily: _regular,
    fontPackage: _package,
  ); // check-circle

  /// Atenção.
  static const IconData warning = IconData(
    0xe4e0,
    fontFamily: _regular,
    fontPackage: _package,
  ); // warning

  /// Sem conexão (screen state when the device is offline).
  static const IconData offline = IconData(
    0xe4f2,
    fontFamily: _regular,
    fontPackage: _package,
  ); // wifi-slash

  /// Erro: the error notice (DS-06). Field errors use [warning].
  static const IconData error = IconData(
    0xe4e2,
    fontFamily: _regular,
    fontPackage: _package,
  ); // warning-circle

  // The icons of the place profile (CLI-20 to CLI-25), outside [all]. The
  // note of a service uses [info] and the empty reviews use [review].

  /// Fotos (the counter over a cover).
  static const IconData image = IconData(
    0xe2ca,
    fontFamily: _regular,
    fontPackage: _package,
  ); // image

  /// Recolher (the opening hours of CLI-25).
  static const IconData collapse = IconData(
    0xe13c,
    fontFamily: _regular,
    fontPackage: _package,
  ); // caret-up

  /// Instagram do salão.
  static const IconData instagram = IconData(
    0xe2d0,
    fontFamily: _regular,
    fontPackage: _package,
  ); // instagram-logo

  /// Wi-Fi (comodidade).
  static const IconData wifi = IconData(
    0xe4ea,
    fontFamily: _regular,
    fontPackage: _package,
  ); // wifi-high

  /// Café (comodidade).
  static const IconData coffee = IconData(
    0xe1c2,
    fontFamily: _regular,
    fontPackage: _package,
  ); // coffee

  /// Estacionamento (comodidade).
  static const IconData parking = IconData(
    0xec08,
    fontFamily: _regular,
    fontPackage: _package,
  ); // letter-circle-p

  /// Acessível (comodidade).
  static const IconData accessible = IconData(
    0xe4e8,
    fontFamily: _regular,
    fontPackage: _package,
  ); // wheelchair

  /// Espaço para crianças (comodidade).
  static const IconData kidsArea = IconData(
    0xe774,
    fontFamily: _regular,
    fontPackage: _package,
  ); // baby

  /// Sala reservada (comodidade).
  static const IconData privateRoom = IconData(
    0xe61c,
    fontFamily: _regular,
    fontPackage: _package,
  ); // door

  /// Pagamento (how the salon is paid).
  static const IconData card = IconData(
    0xe1d2,
    fontFamily: _regular,
    fontPackage: _package,
  ); // credit-card

  /// Sem acesso: no permission for what was opened (salon agenda).
  static const IconData noAccess = IconData(
    0xe412,
    fontFamily: _regular,
    fontPackage: _package,
  ); // shield-warning

  /// Responder: the salon answers a review (NGW-05).
  static const IconData reply = IconData(
    0xe024,
    fontFamily: _regular,
    fontPackage: _package,
  ); // arrow-bend-up-left

  /// Editar: change something already written, such as a reply (NGW-05).
  static const IconData edit = IconData(
    0xe3b4,
    fontFamily: _regular,
    fontPackage: _package,
  ); // pencil-simple

  /// Apagar: remove something for good, such as a reply (NGW-05).
  static const IconData delete = IconData(
    0xe4a6,
    fontFamily: _regular,
    fontPackage: _package,
  ); // trash

  /// Pedir análise: ask Horélia to look at a review (NGW-05).
  static const IconData report = IconData(
    0xe244,
    fontFamily: _regular,
    fontPackage: _package,
  ); // flag

  /// Mantida: Horélia looked and kept it within the rules (NGW-05).
  static const IconData kept = IconData(
    0xe40c,
    fontFamily: _regular,
    fontPackage: _package,
  ); // shield-check

  /// Foto tirada do ar: a photo that is no longer shown (NGW-05).
  static const IconData imageRemoved = IconData(
    0xe7a8,
    fontFamily: _regular,
    fontPackage: _package,
  ); // image-broken

  /// Every icon with its name on the DS-00 sheet, in the order of the sheet.
  static const Map<String, IconData> all = {
    'Início': home,
    'Agenda': calendar,
    'Descobrir': discover,
    'Favorito': favorite,
    'Perfil': profile,
    'Buscar': search,
    'Filtros': filters,
    'Lugar': place,
    'Horário': time,
    'Aviso': notification,
    'Nota': rating,
    'Conversa': chat,
    'Voltar': back,
    'Abrir': open,
    'Fechar': close,
    'Adicionar': add,
    'Escolhido': selected,
    'Enviar': share,
    'Sai do app': external,
    'Travado': locked,
    'E-mail': email,
    'Foto': photo,
    'Deu certo': success,
    'Atenção': warning,
  };
}
