sealed class Failure {
  const Failure(this.message);

  final String message;
}

final class ValidationFailure extends Failure {
  const ValidationFailure(super.message);
}

final class LocalStorageFailure extends Failure {
  const LocalStorageFailure(super.message);
}

final class SyncFailure extends Failure {
  const SyncFailure(super.message);
}
