/// The words of the sheet and the values of the database they stand for.
/// Keys are folded (lower case, no accents): `readChoice` folds the cell.
library;

/// `dia` of the "Horários" sheet: 1 (Monday) to 7 (Sunday), ISO.
const Map<String, int> weekdays = {
  'segunda': 1,
  'segunda-feira': 1,
  'seg': 1,
  'terca': 2,
  'terca-feira': 2,
  'ter': 2,
  'quarta': 3,
  'quarta-feira': 3,
  'qua': 3,
  'quinta': 4,
  'quinta-feira': 4,
  'qui': 4,
  'sexta': 5,
  'sexta-feira': 5,
  'sex': 5,
  'sabado': 6,
  'sab': 6,
  'domingo': 7,
  'dom': 7,
};

/// The names of the days in the lists of the template.
const List<String> weekdayNames = [
  'segunda',
  'terça',
  'quarta',
  'quinta',
  'sexta',
  'sábado',
  'domingo',
];

/// `tipo` of the "Salão" sheet: `establishment_kind`.
const Map<String, String> establishmentKinds = {
  'salao': 'salon',
  'salao de beleza': 'salon',
  'studio': 'studio',
  'estudio': 'studio',
  'clinica': 'clinic',
  'autonoma': 'solo',
  'profissional autonoma': 'solo',
  'atende em casa': 'home_service',
};

/// `plano`: the code of `plans` (Q4).
const Map<String, String> plans = {
  'botao': 'botao',
  'flor': 'flor',
  'buque': 'buque',
  'jardim': 'jardim',
};

/// `documento_tipo`.
const Map<String, String> documentTypes = {'cpf': 'cpf', 'cnpj': 'cnpj'};

/// `comodidades`: `amenity`.
const Map<String, String> amenities = {
  'wi-fi': 'wifi',
  'wifi': 'wifi',
  'cafe': 'coffee',
  'estacionamento': 'parking',
  'acessivel': 'accessible',
  'acessibilidade': 'accessible',
  'espaco para criancas': 'kids_area',
  'espaco kids': 'kids_area',
  'sala reservada': 'private_room',
};

/// `pagamentos`: `payment_method`.
const Map<String, String> paymentMethods = {
  'pix': 'pix',
  'cartao': 'card',
  'dinheiro': 'cash',
};

/// `modo_preco`: `price_mode`.
const Map<String, String> priceModes = {
  'fixo': 'fixed',
  'a partir de': 'from',
  'sob avaliacao': 'on_evaluation',
};

/// `situacao` of a service: `service_status`.
const Map<String, String> serviceStatuses = {
  'ativo': 'active',
  'ativa': 'active',
  'pausado': 'paused',
  'pausada': 'paused',
};

/// `situacao` of a professional: active or not.
const Map<String, bool> staffStatuses = {
  'ativa': true,
  'ativo': true,
  'desativada': false,
  'desativado': false,
  'inativa': false,
  'inativo': false,
};

/// `papel` of the "Equipe" sheet: `membership_role` of the invitation.
const Map<String, String> staffRoles = {
  'profissional': 'professional',
  'gerencia e recepcao': 'manager',
  'gerencia': 'manager',
  'recepcao': 'manager',
};

/// `tipo` of the "Fotos" sheet: `photo_kind`.
const Map<String, String> photoKinds = {
  'galeria': 'gallery',
  'portfolio': 'portfolio',
};

/// The text the owner declares on a photo of a person (Q8a, FR-035).
const String authorizationStatement =
    'Declaro que tenho a autorização de quem aparece nesta foto para '
    'publicá-la na Horélia.';

/// The version of [authorizationStatement] saved with each declaration.
const String authorizationStatementVersion = '2026-11';
