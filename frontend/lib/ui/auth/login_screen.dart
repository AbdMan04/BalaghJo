import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/api_errors.dart';
import '../../core/identifier_validator.dart';
import '../../core/strings.dart';
import '../../state/auth_state.dart';
import '../home/main_shell.dart';
import '../widgets/animations.dart';
import 'auth_widgets.dart';
import 'register_screen.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _form = GlobalKey<FormState>();
  final _identifier = TextEditingController();
  final _pass = TextEditingController();
  final _shake = ValueNotifier<int>(0);
  String? _error;

  Future<void> _submit() async {
    if (context.read<AuthState>().loading) return;
    if (!_form.currentState!.validate()) {
      _shake.value++;
      return;
    }
    setState(() => _error = null);
    try {
      await context
          .read<AuthState>()
          .login(_identifier.text.trim(), _pass.text);
      if (!mounted) return;
      Navigator.of(context).pushAndRemoveUntil(
          pageRoute(resolveHomeShell(context)), (_) => false);
    } catch (e) {
      final msg = cleanErrorMessage(e);
      setState(() => _error = switch (msg) {
            'Incorrect Phone Number!' =>
              context.t('login.phone_not_registered'),
            'Incorrect password' => context.t('login.wrong_password'),
            _ => msg,
          });
      _shake.value++;
    }
  }

  @override
  void dispose() {
    _identifier.dispose();
    _pass.dispose();
    _shake.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final loading = context.watch<AuthState>().loading;
    // Looked up here, not inside the validator: validators run from the tap
    // handler, where a listening lookup isn't allowed.
    final requiredMsg = context.t('common.required');
    return AuthScaffold(
      title: context.t('login.welcome_back'),
      subtitle: context.t('login.subtitle'),
      footer: AuthSwitchLink(
        prompt: context.t('login.no_account'),
        action: context.t('login.sign_up_link'),
        onPressed: () => Navigator.of(context)
            .pushReplacement(subtleRoute(const RegisterScreen())),
      ),
      form: ShakeWidget(
        trigger: _shake,
        child: Form(
          key: _form,
          child: AutofillGroup(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                AuthField(
                  label: context.t('login.identifier_label'),
                  child: PhoneField(
                    controller: _identifier,
                    hint: context.t('login.identifier_hint'),
                    validator: (v) => validateIdentifier(context, v),
                  ),
                ),
                AuthField(
                  label: context.t('login.password_label'),
                  child: PasswordField(
                    controller: _pass,
                    hint: context.t('login.password_hint'),
                    onSubmitted: _submit,
                    validator: (v) =>
                        (v == null || v.isEmpty) ? requiredMsg : null,
                  ),
                ),
                AuthErrorBanner(message: _error),
                const SizedBox(height: 28),
                AuthSubmitButton(
                  label: context.t('login.sign_in'),
                  loading: loading,
                  onPressed: _submit,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
