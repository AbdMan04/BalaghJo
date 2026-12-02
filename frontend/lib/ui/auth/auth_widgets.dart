// Shared building blocks for the Sign In and Create Account screens.
//
// [AuthScaffold] is the one layout both screens use: an asphalt header that
// ends in a yellow lane marking, a paper form underneath, and the language
// picker in its own bar at the bottom. The field, error and button widgets
// below keep the two forms identical in look and behaviour, so a change to
// one is a change to both.
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../core/strings.dart';
import '../../core/theme.dart';
import '../widgets/language_picker.dart';
import '../widgets/password_visibility_toggle.dart';

/// Secondary text on asphalt (white at 65%).
const onAsphaltMuted = Color(0xA6FFFFFF);

/// Light status-bar icons for screens whose top edge is asphalt.
const asphaltStatusBar = SystemUiOverlayStyle(
  statusBarColor: Colors.transparent,
  statusBarIconBrightness: Brightness.light,
  statusBarBrightness: Brightness.dark,
);

/// Widest the auth content gets, so the web build doesn't stretch fields
/// across a desktop screen.
const authMaxWidth = 440.0;

/// Letter spacing for Latin text only. Spacing out Arabic letters breaks
/// their joins, so right-to-left text always gets 0.
double latinTracking(BuildContext context, double value) =>
    Directionality.of(context) == TextDirection.rtl ? 0 : value;

/// Button label style that keeps the app font. ButtonStyle.textStyle
/// replaces the inherited style outright, so it must name the family.
TextStyle? authButtonText(BuildContext context) => Theme.of(context)
    .textTheme
    .titleSmall
    ?.copyWith(fontSize: 16, fontWeight: FontWeight.w800);

class AuthScaffold extends StatelessWidget {
  final String title;
  final String subtitle;
  final Widget form;
  final Widget footer;

  const AuthScaffold({
    super.key,
    required this.title,
    required this.subtitle,
    required this.form,
    required this.footer,
  });

  @override
  Widget build(BuildContext context) {
    final topInset = MediaQuery.paddingOf(context).top;
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: asphaltStatusBar,
      child: Scaffold(
        backgroundColor: AppColors.paper,
        // The screen keeps its size when the keyboard opens; the scroll
        // padding grows by the keyboard height instead, so the language bar
        // stays put and every field can still be scrolled into view.
        resizeToAvoidBottomInset: false,
        body: Column(
          children: [
            Expanded(
              child: Stack(
                fit: StackFit.expand,
                children: [
                  SingleChildScrollView(
                    padding: EdgeInsets.only(
                        bottom: 24 + MediaQuery.viewInsetsOf(context).bottom),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        _AuthHeader(
                            title: title,
                            subtitle: subtitle,
                            topInset: topInset),
                        _AuthColumn(
                          padding: const EdgeInsets.fromLTRB(24, 8, 24, 0),
                          child: form,
                        ),
                        const SizedBox(height: 12),
                        footer,
                      ],
                    ),
                  ),
                  // Keeps the status bar on asphalt while the form scrolls
                  // under it.
                  Positioned(
                    top: 0,
                    left: 0,
                    right: 0,
                    height: topInset,
                    child: const ColoredBox(color: AppColors.ink),
                  ),
                ],
              ),
            ),
            const _LanguageBar(),
          ],
        ),
      ),
    );
  }
}

/// The language picker in its own bar under the form, so it never covers
/// a field or the submit button.
class _LanguageBar extends StatelessWidget {
  const _LanguageBar();

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: const BoxDecoration(
        color: AppColors.paper,
        border: Border(top: BorderSide(color: AppColors.line)),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 10),
          child: Center(
            child: LanguagePickerButton(
              title: context.t('login.choose_language'),
              enLabel: context.t('login.language_english'),
              arLabel: context.t('login.language_arabic'),
            ),
          ),
        ),
      ),
    );
  }
}

/// Centers a full-width column, no wider than [authMaxWidth], holding
/// [child]. The column always takes the full width (up to the cap), so
/// start-aligned content sits at the start edge however short it is,
/// instead of shrinking to its text and being centered.
class _AuthColumn extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry padding;
  const _AuthColumn({required this.child, required this.padding});

  @override
  Widget build(BuildContext context) => Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: authMaxWidth),
          child: SizedBox(
            width: double.infinity,
            child: Padding(padding: padding, child: child),
          ),
        ),
      );
}

class _AuthHeader extends StatelessWidget {
  final String title;
  final String subtitle;
  final double topInset;
  const _AuthHeader({
    required this.title,
    required this.subtitle,
    required this.topInset,
  });

  @override
  Widget build(BuildContext context) {
    final canPop = Navigator.canPop(context);
    return ColoredBox(
      color: AppColors.ink,
      child: Padding(
        padding: EdgeInsets.only(top: topInset),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _AuthColumn(
              padding: const EdgeInsetsDirectional.fromSTEB(12, 4, 24, 28),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(
                    height: 48,
                    child:
                        canPop ? const BackButton(color: Colors.white) : null,
                  ),
                  Padding(
                    padding: const EdgeInsetsDirectional.only(start: 12),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const SizedBox(height: 8),
                        Text(
                          title,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 30,
                            fontWeight: FontWeight.w900,
                            height: 1.2,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          subtitle,
                          style: const TextStyle(
                            color: onAsphaltMuted,
                            fontSize: 15,
                            height: 1.5,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const LaneMarking(),
            const SizedBox(height: 10),
          ],
        ),
      ),
    );
  }
}

/// A dashed road-lane line, drawn edge to edge.
class LaneMarking extends StatelessWidget {
  final Color color;
  final double thickness;
  const LaneMarking({
    super.key,
    this.color = AppColors.safety,
    this.thickness = 4,
  });

  @override
  Widget build(BuildContext context) => SizedBox(
        height: thickness,
        width: double.infinity,
        child: CustomPaint(painter: _LanePainter(color)),
      );
}

class _LanePainter extends CustomPainter {
  static const _dash = 26.0;
  static const _gap = 16.0;
  final Color color;
  const _LanePainter(this.color);

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = color;
    for (var x = 0.0; x < size.width; x += _dash + _gap) {
      canvas.drawRect(Rect.fromLTWH(x, 0, _dash, size.height), paint);
    }
  }

  @override
  bool shouldRepaint(_LanePainter old) => old.color != color;
}

/// A small uppercase label above its field.
class AuthField extends StatelessWidget {
  final String label;
  final Widget child;
  const AuthField({super.key, required this.label, required this.child});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(top: 18, bottom: 6),
          child: Text(
            label,
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w800,
              color: AppColors.muted,
              letterSpacing: latinTracking(context, 1.2),
            ),
          ),
        ),
        child,
      ],
    );
  }
}

/// Jordanian mobile number: digits only, at most 10.
class PhoneField extends StatelessWidget {
  final TextEditingController controller;
  final String hint;
  final FormFieldValidator<String> validator;

  const PhoneField({
    super.key,
    required this.controller,
    required this.hint,
    required this.validator,
  });

  @override
  Widget build(BuildContext context) {
    // The hint is deliberately small; cap system text scaling so it doesn't
    // balloon the field.
    return MediaQuery.withClampedTextScaling(
      maxScaleFactor: 1.3,
      child: TextFormField(
        controller: controller,
        keyboardType: TextInputType.number,
        textInputAction: TextInputAction.next,
        autofillHints: const [AutofillHints.telephoneNumber],
        inputFormatters: [
          FilteringTextInputFormatter.digitsOnly,
          LengthLimitingTextInputFormatter(10),
        ],
        decoration: InputDecoration(
          hintText: hint,
          hintStyle: const TextStyle(fontSize: 13),
          prefixIcon: const Icon(Icons.phone_android, color: AppColors.muted),
        ),
        validator: validator,
      ),
    );
  }
}

/// Password input with its own show/hide toggle.
class PasswordField extends StatefulWidget {
  final TextEditingController controller;
  final String hint;
  final FormFieldValidator<String> validator;
  final Iterable<String> autofillHints;
  final VoidCallback? onSubmitted;

  const PasswordField({
    super.key,
    required this.controller,
    required this.hint,
    required this.validator,
    this.autofillHints = const [AutofillHints.password],
    this.onSubmitted,
  });

  @override
  State<PasswordField> createState() => _PasswordFieldState();
}

class _PasswordFieldState extends State<PasswordField> {
  bool _obscure = true;

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: widget.controller,
      obscureText: _obscure,
      textInputAction: TextInputAction.done,
      autofillHints: widget.autofillHints,
      onFieldSubmitted: (_) => widget.onSubmitted?.call(),
      decoration: InputDecoration(
        hintText: widget.hint,
        prefixIcon: const Icon(Icons.lock_outline, color: AppColors.muted),
        suffixIcon: PasswordVisibilityToggle(
          obscure: _obscure,
          onPressed: () => setState(() => _obscure = !_obscure),
        ),
      ),
      validator: widget.validator,
    );
  }
}

/// The server's reason a sign-in or sign-up failed, or nothing.
class AuthErrorBanner extends StatelessWidget {
  final String? message;
  const AuthErrorBanner({super.key, required this.message});

  @override
  Widget build(BuildContext context) {
    final text = message;
    return AnimatedSize(
      duration: const Duration(milliseconds: 200),
      curve: Curves.easeOutCubic,
      alignment: Alignment.topCenter,
      child: text == null
          ? const SizedBox(width: double.infinity)
          : Padding(
              padding: const EdgeInsets.only(top: 16),
              child: Semantics(
                liveRegion: true,
                child: Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: AppColors.danger.withValues(alpha: 0.08),
                    borderRadius: BorderRadius.circular(AppRadius.sm),
                    border: Border.all(
                        color: AppColors.danger.withValues(alpha: 0.3)),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.error_outline,
                          color: AppColors.danger, size: 18),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          text,
                          style: const TextStyle(
                            color: AppColors.danger,
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
    );
  }
}

/// The form's main action. Stays asphalt while [loading] and shows a
/// spinner in place of the label.
class AuthSubmitButton extends StatelessWidget {
  final String label;
  final bool loading;
  final VoidCallback onPressed;

  const AuthSubmitButton({
    super.key,
    required this.label,
    required this.loading,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    return ElevatedButton(
      onPressed: loading ? null : onPressed,
      style: ElevatedButton.styleFrom(
        minimumSize: const Size.fromHeight(54),
        disabledBackgroundColor: AppColors.ink,
        disabledForegroundColor: Colors.white,
        textStyle: authButtonText(context),
      ),
      child: AnimatedSwitcher(
        duration: const Duration(milliseconds: 200),
        child: loading
            ? const SizedBox.square(
                key: ValueKey('loading'),
                dimension: 20,
                child: CircularProgressIndicator(
                    strokeWidth: 2, color: AppColors.safety),
              )
            : Text(label, key: const ValueKey('label')),
      ),
    );
  }
}

/// "Don't have an account? Create one" style link to the other auth screen.
class AuthSwitchLink extends StatelessWidget {
  final String prompt;
  final String action;
  final VoidCallback onPressed;

  const AuthSwitchLink({
    super.key,
    required this.prompt,
    required this.action,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: TextButton(
        onPressed: onPressed,
        child: Text.rich(
          TextSpan(children: [
            TextSpan(
              text: prompt,
              style: const TextStyle(
                  color: AppColors.muted, fontWeight: FontWeight.w500),
            ),
            TextSpan(
              text: action,
              style: const TextStyle(
                  color: AppColors.link, fontWeight: FontWeight.w800),
            ),
          ]),
          style: const TextStyle(fontSize: 14),
        ),
      ),
    );
  }
}
