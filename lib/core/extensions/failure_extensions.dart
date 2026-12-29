import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/widgets.dart';

import '../errors/failures.dart';

extension FailureExtensions on Failure {
  /// The message in the current language. Call it inside `build`, and never
  /// keep the result.
  String localize(BuildContext context) => message.key.tr(context: context);
}
