import 'package:equatable/equatable.dart';

/// Base failure class representing a domain-level failure.
abstract class Failure extends Equatable {
  final String message;
  final int? code;

  const Failure({required this.message, this.code});

  @override
  List<Object?> get props => [message, code];
}

/// Represents remote API server failures.
class ServerFailure extends Failure {
  const ServerFailure({required super.message, super.code});
}

/// Represents local SQLite database failures.
class LocalDatabaseFailure extends Failure {
  const LocalDatabaseFailure({required super.message});
}

/// Represents network connectivity failures.
class NetworkFailure extends Failure {
  const NetworkFailure({
    super.message =
        'Network connection failed. Please check your internet connection.',
  });
}

/// Represents an unknown or unexpected failure.
class UnexpectedFailure extends Failure {
  const UnexpectedFailure({
    super.message = 'An unexpected error occurred. Please try again.',
  });
}
