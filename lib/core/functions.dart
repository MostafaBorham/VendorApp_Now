import 'package:nowdelivery_vendor_app/core/l10n/local.dart';

import 'constants/enums.dart';

Future<bool> changAppLanguage(
  AppLocalizationViewModel vm,
  AppLanguages lang,
) async {
  return await vm.changeLanguage(lang);
}
