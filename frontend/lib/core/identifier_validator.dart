import 'package:flutter/widgets.dart';
import 'package:provider/provider.dart';
import 'locale_state.dart';
import 'strings.dart';

final joPhoneRegex = RegExp(r'^07[789]\d{7}$');

// Validators run from Form.validate() inside tap handlers, outside build,
// where a listening lookup (context.t) is not allowed. Read the locale
// without subscribing instead.
String _message(BuildContext context, String key) =>
    AppStrings.ofLocaleState(context.read<LocaleState>(), key);

abstract class IdentifierValidator {
  bool matches(String value);
  String? validate(BuildContext context, String value);
}

class PhoneIdentifierValidator implements IdentifierValidator {
  const PhoneIdentifierValidator();

  @override
  bool matches(String value) => value.isNotEmpty;
  @override
  String? validate(BuildContext context, String value) =>
      joPhoneRegex.hasMatch(value)
          ? null
          : _message(context, 'login.invalid_phone');
}

const _strategies = <IdentifierValidator>[
  PhoneIdentifierValidator(),
];

String? validateIdentifier(BuildContext context, String? raw) {
  final value = raw?.trim() ?? '';
  if (value.isEmpty) return _message(context, 'login.enter_phone');
  for (final strategy in _strategies) {
    if (strategy.matches(value)) return strategy.validate(context, value);
  }
  return null;
}
