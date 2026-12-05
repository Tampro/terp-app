/// One field error of the backend envelope.
class FieldError {
  final String? field;
  final String? message;
  const FieldError({this.field, this.message});

  factory FieldError.fromJson(Map<String, dynamic> json) => FieldError(
    field: json['field']?.toString(),
    message: json['message']?.toString(),
  );
}

/// The unwrapped `ApiMessage<T>` envelope (`{result, code, data, message, traceId, errors}`) plus the HTTP status.
/// [statusCode] is 0 when the server could not be reached.
class ApiResult<T> {
  final int statusCode;
  final bool result;
  final String? code;
  final String? message;
  final T? data;
  final List<FieldError> errors;

  const ApiResult({
    required this.statusCode,
    this.result = true,
    this.code,
    this.message,
    this.data,
    this.errors = const [],
  });

  /// Network failure (offline, timeout, host unreachable).
  const ApiResult.network()
    : statusCode = 0,
      result = false,
      code = 'NETWORK',
      message = null,
      data = null,
      errors = const [];

  bool get isSuccess => statusCode >= 200 && statusCode < 300 && result;
  bool get isNetworkError => statusCode == 0;
}
