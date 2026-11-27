/// Typed failures surfaced to the presentation layer instead of raw exceptions.
///
/// Every layer below presentation converts exceptions into one of these so the
/// UI can show a meaningful, localized message without knowing transport details.
sealed class Failure {
  const Failure(this.message);
  final String message;

  @override
  String toString() => '$runtimeType: $message';
}

class NetworkFailure extends Failure {
  const NetworkFailure([super.message = 'No internet connection']);
}

class TimeoutFailure extends Failure {
  const TimeoutFailure([super.message = 'The server took too long to respond']);
}

class HttpFailure extends Failure {
  const HttpFailure(this.statusCode)
      : super('The server refused the request ($statusCode)');
  final int statusCode;

  /// 5xx and 429 are worth retrying; 4xx (except 408/429) are not.
  bool get isTransient =>
      statusCode >= 500 || statusCode == 429 || statusCode == 408;
}

class ParseFailure extends Failure {
  const ParseFailure([super.message = 'Could not read the news feed']);
}

class StorageFailure extends Failure {
  const StorageFailure([super.message = 'Device storage problem']);
}

class UnknownFailure extends Failure {
  const UnknownFailure([super.message = 'Something went wrong']);
}
