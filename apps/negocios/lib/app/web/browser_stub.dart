import 'package:horelia_negocios/app/web/browser_base.dart';

/// Off the web there is no browser: an online one in memory.
Browser currentBrowser() => _browser;

final Browser _browser = MemoryBrowser();
