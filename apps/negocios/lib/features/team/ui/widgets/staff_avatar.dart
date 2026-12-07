import 'package:flutter/material.dart';
import 'package:horelia_negocios/features/team/ui/team_texts.dart';
import 'package:horelia_ui/horelia_ui.dart';

/// The circle of a professional: her photo when there is one ([url], the
/// small version), else her initials on baby pink, with the white border of
/// the brand. Decorative: her name is always written beside it.
class StaffAvatar extends StatelessWidget {
  const StaffAvatar({required this.name, this.url, this.size = 56, super.key});

  final String name;
  final String? url;
  final double size;

  @override
  Widget build(BuildContext context) {
    final colors = HoreliaColors.of(context);
    final initials = FittedBox(
      child: Padding(
        padding: const EdgeInsets.all(HoreliaSpacing.s8),
        child: Text(
          staffInitials(name),
          style: HoreliaTextStyles.label.copyWith(color: colors.plum),
        ),
      ),
    );
    final photo = url;
    return ExcludeSemantics(
      child: Container(
        width: size,
        height: size,
        alignment: Alignment.center,
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: colors.babyPink,
          border: Border.all(
            color: colors.surface,
            width: HoreliaSizes.strokeRing,
          ),
        ),
        child: photo == null
            ? initials
            : Image.network(
                photo,
                width: size,
                height: size,
                fit: BoxFit.cover,
                // Not loaded (offline, removed): her initials.
                errorBuilder: (_, _, _) => initials,
              ),
      ),
    );
  }
}

/// A state of a whole screen (empty, error, offline), in the middle.
class TeamCentered extends StatelessWidget {
  const TeamCentered({required this.child, super.key});

  final Widget child;

  @override
  Widget build(BuildContext context) => Center(
    child: SingleChildScrollView(
      padding: const EdgeInsets.all(HoreliaSpacing.s20),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 420),
        child: child,
      ),
    ),
  );
}
