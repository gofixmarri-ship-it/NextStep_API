class ApiResponse<T> {
  ApiResponse({required this.success, required this.message, required this.data});

  final bool success;
  final String message;
  final T data;

  factory ApiResponse.fromJson(Map<String, dynamic> json, T Function(dynamic value) parser) {
    return ApiResponse<T>(
      success: json['success'] == true,
      message: (json['message'] ?? '').toString(),
      data: parser(json['data']),
    );
  }
}
