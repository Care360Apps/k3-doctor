import 'package:doctro/localization/language_localization.dart';
import 'package:flutter/widgets.dart';

/// Resolves app-owned navigation copy; the fallback also works in isolated widgets.
String plusNavigationLabel(BuildContext context, String key, String fallback) =>
    LanguageLocalization.of(context)?.getTranslateValue(key) ?? fallback;
