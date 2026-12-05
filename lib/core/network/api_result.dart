/// 统一的请求结果，替代散落各处的 try/catch 与裸 Exception。
sealed class ApiResult<T> {
  const ApiResult();

  bool get isSuccess => this is ApiSuccess<T>;

  R when<R>({
    required R Function(T data) success,
    required R Function(int? statusCode, String message) failure,
  }) => switch (this) {
    ApiSuccess(:final data) => success(data),
    ApiFailure(:final statusCode, :final message) => failure(
      statusCode,
      message,
    ),
  };

  String get errorMessage => switch (this) {
    ApiSuccess() => '',
    ApiFailure(:final message) => message,
  };
}

class ApiSuccess<T> extends ApiResult<T> {
  final T data;

  const ApiSuccess(this.data);
}

class ApiFailure<T> extends ApiResult<T> {
  final int? statusCode;
  final String message;

  const ApiFailure(this.message, {this.statusCode});
}
