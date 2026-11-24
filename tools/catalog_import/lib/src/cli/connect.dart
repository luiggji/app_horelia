import 'dart:io';

import 'package:horelia_catalog_import/src/cli/terminal.dart';
import 'package:horelia_catalog_import/src/remote/gateway.dart';
import 'package:horelia_catalog_import/src/remote/project_config.dart';

/// Opens a session as the admin on [env].
typedef Connect = Future<CatalogGateway> Function(
  String env,
  Terminal terminal, {
  String? email,
});

/// The admin signs in with the 6-digit code that goes to her e-mail
/// (ADR-0011), with the publishable key of `apps/cliente/config/<env>.json`.
/// No secret key and no token are taken by parameter: in the cloud, only
/// whoever reads the admin's e-mail can import.
Future<CatalogGateway> connectAsAdmin(
  String env,
  Terminal terminal, {
  String? email,
}) async {
  final config = ProjectConfig.load(
    env,
    repositoryRoot: findRepositoryRoot(Directory.current.path),
    environment: Platform.environment,
  );
  final gateway = SupabaseGateway.connect(config);
  try {
    final address = (email ?? await terminal.ask('E-mail do admin:'))
        .toLowerCase();
    await gateway.sendCode(address);
    final code = await terminal.ask('Código de 6 dígitos enviado a $address:');
    await gateway.verifyCode(address, code);
    // Any function of the admin refuses whoever is not one (42501).
    await gateway.rpc('admin_get_import_state', {'p_slug': ''});
  } on RemoteError catch (e) {
    await gateway.close();
    if (e.forbidden) {
      throw const ConfigError('esta conta não tem o papel de admin');
    }
    throw ConfigError('não foi possível entrar: ${e.code}');
  }
  terminal.say('Conectado a ${config.url} como admin.');
  return gateway;
}
