import 'package:equatable/equatable.dart';

/// Text for an error, kept as a translation key and resolved at build time.
final class AppMessage extends Equatable {
  const AppMessage(this.key);

  final String key;

  @override
  List<Object?> get props => [key];
}
