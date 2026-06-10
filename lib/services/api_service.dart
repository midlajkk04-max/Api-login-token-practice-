import 'package:api_login_task_1/constant/api_constant.dart';
import 'package:api_login_task_1/model/user_model.dart';
import 'package:dio/dio.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ApiService {
  final Dio dio = Dio(
    BaseOptions(
      baseUrl: ApiUrls.baseUrl,
      headers: {
        'Content-Type': 'application/json',
        'Accept': 'application/json',
      },
    ),
  );

  // Login test:
  // email: murshidamalu@gmail.com
  // password: password123

  Future<bool> login({
    required String email,
    required String password,
  }) async {
    try {
      final response = await dio.post(
        ApiUrls.login,
        data: {
          'email': email,
          'password': password,
        },
      );

      final accessToken = response.data['access_token'];
      final refreshToken = response.data['refresh_token'];

      if (accessToken != null) {
        final prefs = await SharedPreferences.getInstance();

        await prefs.setString('access_token', accessToken);
        await prefs.setString('refresh_token', refreshToken ?? '');

        return true;
      }

      return false;
    } catch (e) {
      print('Login Error: $e');
      return false;
    }
  }

  Future<UserModel?> getUserMe() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString('access_token');

      if (token == null || token.isEmpty) {
        return null;
      }

      final response = await dio.get(
        ApiUrls.userMe,
        options: Options(
          headers: {
            'Authorization': 'Bearer $token',
          },
        ),
      );

      return UserModel.fromJson(response.data);
    } catch (e) {
      print('User Me Error: $e');
      return null;
    }
  }

  Future<bool> isLoggedIn() async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('access_token');

    return token != null && token.isNotEmpty;
  }

  Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();

    await prefs.remove('access_token');
    await prefs.remove('refresh_token');
  }
}