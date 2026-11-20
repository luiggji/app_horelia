import 'package:flutter/widgets.dart';

/// The image a reference from the data points to: a web address, or an
/// asset of the app (the demonstration photos, until the real ones come).
ImageProvider imageFromRef(String ref) =>
    ref.startsWith('http') ? NetworkImage(ref) : AssetImage(ref);
