class LoginResponse {
  final String accessToken;
  final String refreshToken;
  final int expiresIn;
  final String userType;
  final String userId;

  const LoginResponse({
    required this.accessToken,
    required this.refreshToken,
    required this.expiresIn,
    required this.userType,
    required this.userId,
  });

  factory LoginResponse.fromJson(Map<String, dynamic> json) => LoginResponse(
        accessToken: json['accessToken'] as String,
        refreshToken: json['refreshToken'] as String,
        expiresIn: json['expiresIn'] as int,
        userType: json['userType'] as String,
        userId: json['userId'] as String,
      );
}
