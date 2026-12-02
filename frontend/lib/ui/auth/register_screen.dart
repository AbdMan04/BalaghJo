import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/api_errors.dart';
import '../../core/identifier_validator.dart';
import '../../core/strings.dart';
import '../../state/auth_state.dart';
import '../home/main_shell.dart';
import '../widgets/animations.dart';
import 'auth_widgets.dart';
import 'login_screen.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _form = GlobalKey<FormState>();
  final _phone = TextEditingController();
  final _first = TextEditingController();
  final _last = TextEditingController();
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
      await context.read<AuthState>().register(
            firstName: _first.text.trim(),
            lastName: _last.text.trim(),
            password: _pass.text,
            phone: _phone.text.trim(),
          );
      if (!mounted) return;
      Navigator.of(context)
          .pushAndRemoveUntil(pageRoute(const MainShell()), (_) => false);
    } catch (e) {
      setState(() => _error = cleanErrorMessage(e));
      _shake.value++;
    }
  }

  @override
  void dispose() {
    _phone.dispose();
    _first.dispose();
    _last.dispose();
    _pass.dispose();
    _shake.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final loading = context.watch<AuthState>().loading;
    // Looked up here, not inside the validators: validators run from the
    // tap handler, where a listening lookup isn't allowed.
    final requiredMsg = context.t('common.required');
    final phoneMsg = context.t('login.invalid_phone');
    final passwordMsg = context.t('register.password_min');
    String? requiredField(String? v) =>
        (v == null || v.trim().isEmpty) ? requiredMsg : null;

    return AuthScaffold(
      title: context.t('register.create_account'),
      subtitle: context.t('register.subtitle'),
      footer: AuthSwitchLink(
        prompt: context.t('register.have_account'),
        action: context.t('register.sign_in_link'),
        onPressed: () => Navigator.of(context)
            .pushReplacement(subtleRoute(const LoginScreen())),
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
                  label: context.t('register.phone_label'),
                  child: PhoneField(
                    controller: _phone,
                    hint: context.t('register.phone_hint'),
                    validator: (v) =>
                        (v == null || !joPhoneRegex.hasMatch(v.trim()))
                            ? phoneMsg
                            : null,
                  ),
                ),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: AuthField(
                        label: context.t('register.first_name'),
                        child: TextFormField(
                          controller: _first,
                          textInputAction: TextInputAction.next,
                          textCapitalization: TextCapitalization.words,
                          autofillHints: const [AutofillHints.givenName],
                          decoration: InputDecoration(
                              hintText: context.t('register.first_hint')),
                          validator: requiredField,
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: AuthField(
                        label: context.t('register.last_name'),
                        child: TextFormField(
                          controller: _last,
                          textInputAction: TextInputAction.next,
                          textCapitalization: TextCapitalization.words,
                          autofillHints: const [AutofillHints.familyName],
                          decoration: InputDecoration(
                              hintText: context.t('register.last_hint')),
                          validator: requiredField,
                        ),
                      ),
                    ),
                  ],
                ),
                AuthField(
                  label: context.t('register.password'),
                  child: PasswordField(
                    controller: _pass,
                    hint: context.t('register.password_hint'),
                    autofillHints: const [AutofillHints.newPassword],
                    onSubmitted: _submit,
                    validator: (v) =>
                        (v == null || v.length < 6) ? passwordMsg : null,
                  ),
                ),
                AuthErrorBanner(message: _error),
                const SizedBox(height: 28),
                AuthSubmitButton(
                  label: context.t('register.sign_up'),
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
