import 'package:flutter/material.dart';
import 'package:horelia_negocios/features/identity/domain/entities/catalog_photo.dart';
import 'package:horelia_ui/horelia_ui.dart';

/// A photo of the catalog by its small version, or the neutral drawing
/// when there is none or it does not load. Taken down, it shows in grey.
class CatalogImage extends StatelessWidget {
  const CatalogImage({
    required this.photo,
    this.width,
    this.height,
    this.radius = HoreliaRadii.thumbRadius,
    this.large = false,
    super.key,
  });

  final CatalogPhoto? photo;
  final double? width;
  final double? height;
  final BorderRadius radius;

  /// The large version (the cover).
  final bool large;

  @override
  Widget build(BuildContext context) {
    final colors = HoreliaColors.of(context);
    final takenDown = photo?.takenDown != null;
    final placeholder = Container(
      width: width,
      height: height,
      color: takenDown ? colors.line : colors.babyPink,
      alignment: Alignment.center,
      child: Icon(
        takenDown ? HoreliaIcons.imageRemoved : HoreliaIcons.image,
        size: HoreliaSizes.iconMd,
        color: takenDown ? colors.muted : colors.plum,
      ),
    );
    final url = large ? photo?.url : photo?.smallUrl;
    final image = url == null
        ? placeholder
        : Image.network(
            url,
            width: width,
            height: height,
            fit: BoxFit.cover,
            color: takenDown ? colors.line : null,
            colorBlendMode: takenDown ? BlendMode.saturation : null,
            errorBuilder: (_, _, _) => placeholder,
          );
    return ClipRRect(borderRadius: radius, child: image);
  }
}
