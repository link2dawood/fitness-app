import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:provider/provider.dart';

import '../../core/design/design_config.dart';
import '../../core/ads/ad_consent.dart';
import '../../core/ads/ad_helper.dart';
import '../settings/privacy_choices.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import '../../core/design/design_runtime.dart';
import '../../generated/design/design_tokens.dart';
import '../../viewmodels/splash_viewmodel.dart';
import '../../data/repositories/onboarding_repository.dart';
import '../../core/widgets/storage_recovery_view.dart';

class SplashView extends StatefulWidget {
  const SplashView({super.key});

  @override
  State<SplashView> createState() => _SplashViewState();
}

class _SplashViewState extends State<SplashView>
    with SingleTickerProviderStateMixin {
  String? _navigationError;
  bool _navigating = false;
  late final AnimationController _controller;
  late final Animation<double> _logoScale;
  late final Animation<double> _logoFade;
  late final Animation<double> _textFade;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1600),
    )..forward();

    _logoScale = Tween<double>(begin: 0.7, end: 1.0).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0, 0.6, curve: Curves.easeOutBack),
      ),
    );
    _logoFade = CurvedAnimation(
      parent: _controller,
      curve: const Interval(0, 0.5, curve: Curves.easeOut),
    );
    _textFade = CurvedAnimation(
      parent: _controller,
      curve: const Interval(0.4, 1, curve: Curves.easeOut),
    );

    WidgetsBinding.instance.addPostFrameCallback((_) => _navigate());
  }

  Future<void> _navigate() async {
    if (!mounted || _navigating) return;
    _navigating = true;
    setState(() => _navigationError = null);
    try {
      final route = await context.read<SplashViewModel>().resolveNextRoute();
      if (!mounted) return;
      final consent = context.read<AdConsent?>();
      if (consent != null && (AdHelper.isSupportedPlatform || kIsWeb)) {
        try {
          await chooseAnalytics(context, firstRun: true);
        } catch (_) {
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('Could not apply analytics preferences. Retry in General Settings.')),
            );
          }
        }
        if (mounted) consent.refresh();
      }
      if (mounted) Navigator.of(context).pushReplacementNamed(route);
    } catch (_) {
      if (mounted) {
        setState(
          () => _navigationError =
              'Your saved profile or onboarding status could not be read. Nothing has been deleted.',
        );
      }
    } finally {
      _navigating = false;
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    context.watch<DesignRuntimeController>();
    final design = DesignConfig.current;
    if (_navigationError != null) {
      return StorageRecoveryView(
        title: 'Could not open your profile',
        message: _navigationError!,
        onRetry: _navigate,
        resetLabel: 'Reset profile',
        resetDescription:
            'Remove your saved profile and onboarding status to start again? Saved workouts, workout history, weight logs and reminders will be kept.',
        onReset: () async {
          await context.read<OnboardingRepository>().clear();
          if (mounted) await _navigate();
        },
      );
    }
    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        fit: StackFit.expand,
        children: [
          // ── Background: bodybuilder image, aligned to show upper body ──
          Positioned.fill(
            child: Image.asset(
              'assets/images/ui/splash_bg.webp',
              fit: BoxFit.cover,
              alignment: const Alignment(
                0.0,
                -0.3,
              ), // shift up to show torso/chest
              errorBuilder: (context, error, stackTrace) {
                return Container(
                  decoration: const BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [Color(0xFF0D1117), Color(0xFF1A212D)],
                    ),
                  ),
                );
              },
            ),
          ),

          // Light shading reveals the photo; the bottom retains text contrast.
          Positioned.fill(
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Colors.black.withValues(alpha: 0.35),
                    Colors.black.withValues(alpha: 0.15),
                    Colors.black.withValues(alpha: 0.25),
                    Colors.black.withValues(alpha: 0.50),
                    Colors.black.withValues(alpha: 0.70),
                  ],
                  stops: const [0.0, 0.25, 0.55, 0.78, 1.0],
                ),
              ),
            ),
          ),

          // ── Foreground Content ──
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: 24.0,
                vertical: 28.0,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Spacer(flex: 6),

                  // Managed logo artwork + text row.
                  FadeTransition(
                    opacity: _logoFade,
                    child: ScaleTransition(
                      scale: _logoScale,
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          SizedBox(
                            width: 64,
                            height: 64,
                            child: SvgPicture.asset(
                              design.logoUrl,
                              fit: BoxFit.contain,
                            ),
                          ),
                          const SizedBox(width: 16),

                          // Title + tagline stacked next to icon
                          Expanded(
                            child: FadeTransition(
                              opacity: _textFade,
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Text(
                                    design.appName,
                                    style: TextStyle(
                                      fontSize: 18,
                                      fontWeight: FontWeight.w900,
                                      color: design.textPrimary,
                                      letterSpacing: 0.8,
                                      height: 1.1,
                                    ),
                                    overflow: TextOverflow.ellipsis,
                                    maxLines: 2,
                                  ),
                                  SizedBox(height: 5),
                                  if (design.showSplashTagline)
                                    Text(
                                      design.tagline,
                                      style: const TextStyle(
                                        fontSize: 12,
                                        fontWeight: FontWeight.w600,
                                        color: DesignDarkColors.textSecondary,
                                        letterSpacing: 2.0,
                                      ),
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),

                  const SizedBox(height: 28),

                  // ── Animated progress bar ──
                  FadeTransition(
                    opacity: _textFade,
                    child: Center(
                      child: SizedBox(
                        width: 180,
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(10),
                          child: AnimatedBuilder(
                            animation: _controller,
                            builder: (_, _) => LinearProgressIndicator(
                              value: _controller.value,
                              minHeight: 3,
                              backgroundColor: Colors.white.withValues(
                                alpha: 0.15,
                              ),
                              valueColor: const AlwaysStoppedAnimation<Color>(
                                Colors.white,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
