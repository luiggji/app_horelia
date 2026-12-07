part of 'commands.dart';

// The commands of spec 010 (contracts/app.md, "Ferramenta do admin").

class _LoginCommand extends _Base {
  _LoginCommand(super.runner_);

  @override
  String get name => 'login';

  @override
  String get description =>
      'Confere a entrada do admin: o token da verificação (quando o projeto '
      'pede), o código do e-mail e o código do app autenticador. A sessão '
      'não fica guardada: todo comando entra do mesmo jeito.';

  @override
  Future<int> run() => withAdmin((gateway) async {
    out.say('Entrada conferida.');
    return 0;
  });
}
