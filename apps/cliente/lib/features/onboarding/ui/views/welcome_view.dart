import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:horelia_cliente/app/di/injector.dart';
import 'package:horelia_cliente/app/router/app_router.dart';
import 'package:horelia_cliente/features/auth/ui/widgets/form_message.dart';
import 'package:horelia_cliente/features/onboarding/ui/view_models/welcome_state.dart';
import 'package:horelia_cliente/features/onboarding/ui/view_models/welcome_view_model.dart';
import 'package:horelia_cliente/l10n/gen/app_localizations.dart';
import 'package:horelia_ui/horelia_ui.dart';

/// Boas-vindas (CLI-02): three photos with a sentence each, and the two ways
/// in. The current photo is local state of the View.
class WelcomeView extends StatelessWidget {
  const WelcomeView({this.initialPage = 0, super.key});

  /// The photo shown first (the page goldens show each one).
  final int initialPage;

  @override
  Widget build(BuildContext context) => BlocProvider(
    create: (_) => getIt<WelcomeViewModel>(),
    child: WelcomeContent(initialPage: initialPage),
  );
}

/// One of the three welcome screens.
typedef _Slide = ({
  String photo,
  Alignment focus,
  String Function(AppLocalizations) title,
  String Function(AppLocalizations) body,
  String Function(AppLocalizations) photoLabel,
});

final List<_Slide> _slides = [
  (
    photo: 'assets/demo/foto-onboarding-1.jpg',
    focus: const Alignment(0, -0.6),
    title: (l10n) => l10n.welcomeTitle1,
    body: (l10n) => l10n.welcomeBody1,
    photoLabel: (l10n) => l10n.welcomePhoto1,
  ),
  (
    photo: 'assets/demo/foto-onboarding-2.jpg',
    focus: const Alignment(0, -0.7),
    title: (l10n) => l10n.welcomeTitle2,
    body: (l10n) => l10n.welcomeBody2,
    photoLabel: (l10n) => l10n.welcomePhoto2,
  ),
  (
    photo: 'assets/demo/foto-onboarding-3.jpg',
    focus: const Alignment(0, -0.7),
    title: (l10n) => l10n.welcomeTitle3,
    body: (l10n) => l10n.welcomeBody3,
    photoLabel: (l10n) => l10n.welcomePhoto3,
  ),
];

class WelcomeContent extends StatefulWidget {
  const WelcomeContent({this.initialPage = 0, super.key});

  final int initialPage;

  @override
  State<WelcomeContent> createState() => _WelcomeContentState();
}

class _WelcomeContentState extends State<WelcomeContent> {
  late final PageController _pages = PageController(
    initialPage: widget.initialPage,
  );
  late int _current = widget.initialPage;

  @override
  void dispose() {
    _pages.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final bottomInset = math.max(
      MediaQuery.paddingOf(context).bottom,
      HoreliaSpacing.s16,
    );
    return BlocConsumer<WelcomeViewModel, WelcomeState>(
      listener: (context, state) {
        if (state is WelcomeSuccess) const HomeRoute().go(context);
      },
      builder: (context, state) => Scaffold(
        body: HGlowBackground(
          corner: HGlowCorner.bottomEnd,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(
                child: PageView.builder(
                  controller: _pages,
                  itemCount: _slides.length,
                  onPageChanged: (page) => setState(() => _current = page),
                  itemBuilder: (context, index) =>
                      _SlideView(slide: _slides[index]),
                ),
              ),
              Padding(
                padding: EdgeInsets.fromLTRB(
                  HoreliaSpacing.readingMargin,
                  HoreliaSpacing.s8,
                  HoreliaSpacing.readingMargin,
                  bottomInset,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Center(
                      child: HStepDots(
                        count: _slides.length,
                        current: _current,
                        semanticLabel: l10n.welcomeStep(
                          _current + 1,
                          _slides.length,
                        ),
                      ),
                    ),
                    const SizedBox(height: HoreliaSpacing.s16),
                    if (state case WelcomeFailure(:final failure)) ...[
                      FormMessage.failure(l10n, failure),
                      const SizedBox(height: HoreliaSpacing.s12),
                    ],
                    HButton.primary(
                      label: l10n.signInOrCreate,
                      onPressed: state is WelcomeLoading
                          ? null
                          : () => unawaited(
                              const SignInRoute().push<void>(context),
                            ),
                    ),
                    HButton.text(
                      label: l10n.continueAsGuest,
                      loading: state is WelcomeLoading,
                      onPressed: state is WelcomeLoading
                          ? null
                          : context.read<WelcomeViewModel>().continueAsGuest,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SlideView extends StatelessWidget {
  const _SlideView({required this.slide});

  final _Slide slide;

  /// The photo is 482 of the 844 of the screen (CLI-02), leaving at least a
  /// quarter of the page to the text on short screens.
  static const double _photoShare = 482 / 844;
  static const double _maxPhotoShareOfPage = 0.75;

  /// With larger text the photo shrinks, up to this much, so the sentence
  /// still fits beside it.
  static const double _maxPhotoShrink = 1.6;

  static const BorderRadius _photoRadius = BorderRadius.vertical(
    bottom: Radius.circular(36),
  );

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = HoreliaColors.of(context);
    final textScale = MediaQuery.textScalerOf(context).scale(1);
    final screenHeight =
        MediaQuery.sizeOf(context).height / textScale.clamp(1, _maxPhotoShrink);
    return LayoutBuilder(
      builder: (context, constraints) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ClipRRect(
            borderRadius: _photoRadius,
            child: Image.asset(
              slide.photo,
              height: math.min(
                screenHeight * _photoShare,
                constraints.maxHeight * _maxPhotoShareOfPage,
              ),
              fit: BoxFit.cover,
              alignment: slide.focus,
              semanticLabel: slide.photoLabel(l10n),
            ),
          ),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(
                HoreliaSpacing.readingMargin,
                HoreliaSpacing.s24,
                HoreliaSpacing.readingMargin,
                HoreliaSpacing.s8,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: HoreliaSpacing.s10,
                children: [
                  Semantics(
                    header: true,
                    child: Text(
                      slide.title(l10n),
                      style: HoreliaTextStyles.displayMd.copyWith(
                        color: colors.plum,
                      ),
                    ),
                  ),
                  Text(
                    slide.body(l10n),
                    style: HoreliaTextStyles.bodyLg.copyWith(color: colors.ink),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
