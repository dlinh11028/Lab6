class ApiResponse<T> {
  final bool succeeded;
  final String? message;
  final List<String>? errors;
  final T? data;

  ApiResponse({
    required this.succeeded,
    this.message,
    this.errors,
    this.data,
  });

  factory ApiResponse.fromJson(
    Map<String, dynamic> json,
    T Function(dynamic json)? fromJsonT,
  ) {
    return ApiResponse(
      succeeded: json['succeeded'] ?? false,
      message: json['message'],
      errors: json['errors'] != null
          ? List<String>.from(json['errors'])
          : null,
      data: json['data'] != null && fromJsonT != null
          ? fromJsonT(json['data'])
          : json['data'],
    );
  }
}
