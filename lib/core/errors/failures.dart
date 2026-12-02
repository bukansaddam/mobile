/// Representasi hasil operasi domain (Success atau Failure).
/// Menghindari penggunaan exceptions yang tidak terduga di layer domain.
abstract class Either<L, R> {
  const Either();
  bool get isLeft => this is Left<L, R>;
  bool get isRight => this is Right<L, R>;
  L get left => (this as Left<L, R>).value;
  R get right => (this as Right<L, R>).value;

  T fold<T>(T Function(L) onLeft, T Function(R) onRight) {
    if (this is Left<L, R>) return onLeft((this as Left<L, R>).value);
    return onRight((this as Right<L, R>).value);
  }
}

class Left<L, R> extends Either<L, R> {
  final L value;
  const Left(this.value);
}

class Right<L, R> extends Either<L, R> {
  final R value;
  const Right(this.value);
}

/// Representasi kegagalan di layer domain.
class Failure {
  final String message;
  final int? statusCode;
  const Failure(this.message, {this.statusCode});

  /// Layak dicoba ulang atau dimasukkan ke antrean offline.
  bool get isRetryable {
    if (this is NetworkFailure) return true;
    if (this is ValidationFailure || this is CacheFailure) return false;
    final code = statusCode;
    return code != null && (code == 408 || code == 409 || code == 429 || code >= 500);
  }

  /// Kredensial atau sesi ditolak secara eksplisit oleh server.
  bool get isAuthInvalid => statusCode == 401 || statusCode == 403;

  @override
  String toString() => 'Failure: $message';
}

class ServerFailure extends Failure {
  const ServerFailure(super.message, {super.statusCode});
}

/// Kegagalan akibat koneksi terputus, DNS gagal, atau timeout sebelum respons diterima.
class NetworkFailure extends Failure {
  const NetworkFailure(super.message, {super.statusCode});
}

class CacheFailure extends Failure {
  const CacheFailure(super.message, {super.statusCode});
}

/// Kegagalan yang tidak akan berubah bila diulang (mis. berkas tidak valid).
class ValidationFailure extends Failure {
  final Map<String, List<String>> fieldErrors;
  const ValidationFailure(
    super.message, {
    super.statusCode,
    this.fieldErrors = const {},
  });
}
