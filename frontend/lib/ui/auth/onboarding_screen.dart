// Welcome screen for signed-out users.
//
// The app's three verbs — بلِّغ · سجِّل · غيِّر (report, record, change) —
// are shown on a bilingual road sign, Arabic over English like Jordan's
// street signs. The sign steps through them once on its own (unless the
// system asks for reduced motion) and can be swiped; the lane dashes under
// its posts mark the current step. Both ways in stay on screen throughout.
import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../core/strings.dart';
import '../../core/theme.dart';
import '../widgets/animations.dart';
import '../widgets/app_logo.dart';
import '../widgets/language_picker.dart';
import 'auth_widgets.dart';
import 'login_screen.dart';
import 'register_screen.dart';

class _Step {
  final String arabic;
  final String english;
  final String captionKey;
  const _Step(this.arabic, this.english, this.captionKey);
}

const _steps = [
  _Step('بلِّغ', 'REPORT', 'onb.report'),
  _Step('سجِّل', 'RECORD', 'onb.record'),
  _Step('غيِّر', 'CHANGE', 'onb.change'),
];

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  static const _stepDuration = Duration(milliseconds: 3600);

  final _pages = PageController();
  Timer? _autoAdvance;
  bool _autoAdvanceChecked = false;
  int _index = 0;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_autoAdvanceChecked) return;
    _autoAdvanceChecked = true;
    if (!MediaQuery.disableAnimationsOf(context)) {
      _autoAdvance = Timer.periodic(_stepDuration, (_) => _advance());
    }
  }

  void _advance() {
    if (!_pages.hasClients) return;
    final next = _index + 1;
    _pages.animateToPage(next,
        duration: const Duration(milliseconds: 520),
        curve: Curves.easeInOutCubic);
    // Stop on the last verb so the sign ends on "change".
    if (next >= _steps.length - 1) _stopAutoAdvance();
  }

  void _stopAutoAdvance() {
    _autoAdvance?.cancel();
    _autoAdvance = null;
  }

  void _open(Widget screen) {
    _stopAutoAdvance();
    Navigator.of(context).push(subtleRoute(screen));
  }

  @override
  void dispose() {
    _stopAutoAdvance();
    _pages.dispose();
    super.dispose();
  }

  /// The sign, its lane dashes and the caption, centred in the space
  /// between the top bar and the buttons. The sign takes whatever height
  /// the caption leaves (within limits); on very short screens, such as a
  /// phone in landscape, the block scrolls instead of overflowing.
  Widget _buildStage(BuildContext context, BoxConstraints constraints) {
    const laneAndGap = _LaneProgress.height + 28.0;
    final signHeight =
        (constraints.maxHeight - laneAndGap - _Caption.reservedHeight(context))
            .clamp(_RoadSign.minHeight, _RoadSign.maxHeight);
    return SingleChildScrollView(
      child: ConstrainedBox(
        constraints: BoxConstraints(minHeight: constraints.maxHeight),
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              SizedBox(
                height: signHeight,
                child: NotificationListener<ScrollStartNotification>(
                  // A swipe means the reader has taken over.
                  onNotification: (n) {
                    if (n.dragDetails != null) _stopAutoAdvance();
                    return false;
                  },
                  child: PageView.builder(
                    controller: _pages,
                    itemCount: _steps.length,
                    onPageChanged: (i) => setState(() => _index = i),
                    itemBuilder: (_, i) => _RoadSign(step: _steps[i]),
                  ),
                ),
              ),
              _LaneProgress(count: _steps.length, index: _index),
              const SizedBox(height: 28),
              _Caption(text: context.t(_steps[_index].captionKey)),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: asphaltStatusBar,
      child: Scaffold(
        backgroundColor: AppColors.ink,
        body: SafeArea(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: authMaxWidth),
              child: Column(
                children: [
                  const _TopBar(),
                  Expanded(child: LayoutBuilder(builder: _buildStage)),
                  const SizedBox(height: 24),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 24),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        FilledButton.icon(
                          onPressed: () => _open(const RegisterScreen()),
                          style: FilledButton.styleFrom(
                            backgroundColor: AppColors.safety,
                            foregroundColor: AppColors.ink,
                            minimumSize: const Size.fromHeight(56),
                            shape: RoundedRectangleBorder(
                                borderRadius:
                                    BorderRadius.circular(AppRadius.md)),
                            textStyle: authButtonText(context),
                          ),
                          iconAlignment: IconAlignment.end,
                          icon: const Icon(Icons.arrow_forward, size: 20),
                          label: Text(context.t('register.create_account')),
                        ),
                        const SizedBox(height: 12),
                        OutlinedButton(
                          onPressed: () => _open(const LoginScreen()),
                          style: OutlinedButton.styleFrom(
                            foregroundColor: Colors.white,
                            side: const BorderSide(color: Color(0x4DFFFFFF)),
                            minimumSize: const Size.fromHeight(56),
                            shape: RoundedRectangleBorder(
                                borderRadius:
                                    BorderRadius.circular(AppRadius.md)),
                            textStyle: authButtonText(context),
                          ),
                          child: Text(context.t('login.sign_in')),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _TopBar extends StatelessWidget {
  const _TopBar();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsetsDirectional.fromSTEB(20, 12, 16, 0),
      child: Row(
        children: [
          const Hero(
            tag: 'app-logo',
            child: AppLogoMark(size: 36, iconSize: 20),
          ),
          const SizedBox(width: 10),
          // The wordmark is part of the logo: Latin in both languages (so it
          // keeps its spacing), not scaled with system text, and shrunk if
          // the language button needs the room.
          Expanded(
            child: Align(
              alignment: AlignmentDirectional.centerStart,
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: MediaQuery.withNoTextScaling(
                  child: const Text(
                    'BALAGHJO',
                    textDirection: TextDirection.ltr,
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 15,
                      fontWeight: FontWeight.w900,
                      letterSpacing: 3,
                    ),
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(width: 12),
          LanguagePickerButton(
            onDark: true,
            title: context.t('login.choose_language'),
            enLabel: context.t('login.language_english'),
            arLabel: context.t('login.language_arabic'),
          ),
        ],
      ),
    );
  }
}

/// One verb on a yellow sign plate standing on two posts. The whole sign
/// scales to the space it is given, with its posts on the lane dashes.
class _RoadSign extends StatelessWidget {
  static const minHeight = 120.0;
  static const maxHeight = 260.0;
  static const _plateWidth = 280.0;
  static const _postColor = Color(0xFF4A4F57); // galvanised steel
  final _Step step;
  const _RoadSign({required this.step});

  @override
  Widget build(BuildContext context) {
    Widget post() => Container(width: 8, height: 46, color: _postColor);
    return Padding(
      padding: const EdgeInsets.fromLTRB(40, 12, 40, 0),
      child: Align(
        alignment: Alignment.bottomCenter,
        child: FittedBox(
          fit: BoxFit.contain,
          alignment: Alignment.bottomCenter,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              _SignPlate(step: step, width: _plateWidth),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [post(), const SizedBox(width: 112), post()],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SignPlate extends StatelessWidget {
  static const _englishTracking = 7.0;
  final _Step step;
  final double width;
  const _SignPlate({required this.step, required this.width});

  @override
  Widget build(BuildContext context) {
    // A sign is a fixed graphic: its lettering is sized to the plate, not to
    // the system text scale.
    return MediaQuery.withNoTextScaling(
      child: Container(
        width: width,
        padding: const EdgeInsets.all(7),
        decoration: BoxDecoration(
          color: AppColors.safety,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Container(
          padding: const EdgeInsets.fromLTRB(16, 6, 16, 20),
          decoration: BoxDecoration(
            border: Border.all(color: AppColors.ink, width: 3),
            borderRadius: BorderRadius.circular(14),
          ),
          child: Column(
            children: [
              Text(
                step.arabic,
                textDirection: TextDirection.rtl,
                style: const TextStyle(
                  color: AppColors.ink,
                  fontSize: 76,
                  fontWeight: FontWeight.w900,
                  height: 1.35,
                ),
              ),
              // Letter spacing trails the last letter too; the matching
              // left inset keeps the word optically centred.
              Padding(
                padding: const EdgeInsets.only(left: _englishTracking),
                child: Text(
                  step.english,
                  textDirection: TextDirection.ltr,
                  style: const TextStyle(
                    color: AppColors.ink,
                    fontSize: 17,
                    fontWeight: FontWeight.w800,
                    letterSpacing: _englishTracking,
                    height: 1,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Three lane dashes under the sign; the current step's dash is yellow.
class _LaneProgress extends StatelessWidget {
  static const height = 5.0;
  final int count;
  final int index;
  const _LaneProgress({required this.count, required this.index});

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: '${index + 1} / $count',
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (var i = 0; i < count; i++)
            AnimatedContainer(
              duration: const Duration(milliseconds: 300),
              curve: Curves.easeOutCubic,
              margin: const EdgeInsets.symmetric(horizontal: 7),
              width: 36,
              height: height,
              color: i == index ? AppColors.safety : const Color(0x33FFFFFF),
            ),
        ],
      ),
    );
  }
}

/// What the current verb means in the app. Reserves three lines so the
/// buttons below don't jump between steps.
class _Caption extends StatelessWidget {
  static const _style = TextStyle(
    color: onAsphaltMuted,
    fontSize: 16,
    fontWeight: FontWeight.w500,
    height: 1.6,
  );
  final String text;
  const _Caption({required this.text});

  /// Height of three lines at the current text scale.
  static double reservedHeight(BuildContext context) =>
      MediaQuery.textScalerOf(context).scale(_style.fontSize!) *
      _style.height! *
      3;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 32),
      child: ConstrainedBox(
        constraints: BoxConstraints(minHeight: reservedHeight(context)),
        child: AnimatedSwitcher(
          duration: const Duration(milliseconds: 260),
          child: Text(
            text,
            key: ValueKey(text),
            textAlign: TextAlign.center,
            style: _style,
          ),
        ),
      ),
    );
  }
}
