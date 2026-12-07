import 'package:horelia_data/src/session/tab_store_base.dart';

/// Off the web there are no tabs: the store lives in memory.
TabStore currentTabStore() => MemoryTabStore();
