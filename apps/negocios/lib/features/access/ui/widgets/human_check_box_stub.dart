import 'package:flutter/widgets.dart';

/// Off the web there is no check to render.
class HumanCheckFrame extends StatelessWidget {
  const HumanCheckFrame({
    required this.siteKey,
    required this.round,
    required this.onToken,
    required this.onChallenge,
    required this.onError,
    required this.onExpired,
    this.visible = false,
    super.key,
  });

  final String siteKey;
  final int round;
  final ValueChanged<String> onToken;
  final VoidCallback onChallenge;
  final VoidCallback onError;
  final VoidCallback onExpired;

  /// Whether the challenge is shown (it needs her).
  final bool visible;

  @override
  Widget build(BuildContext context) => const SizedBox.shrink();
}
