import 'package:equatable/equatable.dart';

/// Value returned by the token entry modal bottom sheet.
class TokenFormResult extends Equatable {
  const TokenFormResult({required this.title, required this.token});

  final String title;
  final String token;

  @override
  List<Object?> get props => [title, token];
}
