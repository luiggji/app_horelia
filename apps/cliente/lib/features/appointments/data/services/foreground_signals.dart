import 'dart:async';

import 'package:flutter/widgets.dart';

/// Emits every time the app comes back to the foreground, so the screens
/// that show the agenda fetch again (spec 005, FR-031). Each listen has its
/// own lifecycle listener, released when the listen is cancelled.
Stream<void> appResumes() {
  AppLifecycleListener? listener;
  late final StreamController<void> controller;
  controller = StreamController<void>(
    onListen: () {
      listener = AppLifecycleListener(onResume: () => controller.add(null));
    },
    onCancel: () {
      listener?.dispose();
      listener = null;
    },
  );
  return controller.stream;
}
