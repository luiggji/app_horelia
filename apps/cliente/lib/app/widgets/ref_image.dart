import 'package:flutter/widgets.dart';
import 'package:horelia_ui/horelia_ui.dart';

/// The image a reference from the data points to: a web address, or an
/// asset of the app (the demonstration photos, until the real ones come).
/// An empty reference is a photo the salon does not have: a calm neutral
/// surface of the design system takes its place (spec 004, FR-012).
ImageProvider imageFromRef(String ref) {
  if (ref.isEmpty) return HNeutralImage.surface;
  return ref.startsWith('http') ? NetworkImage(ref) : AssetImage(ref);
}
