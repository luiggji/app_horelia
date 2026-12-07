import 'package:horelia_negocios/app/web/install_base.dart';

/// Off the web nothing installs.
InstallBridge currentInstallBridge() => _bridge;

final InstallBridge _bridge = FakeInstallBridge();
