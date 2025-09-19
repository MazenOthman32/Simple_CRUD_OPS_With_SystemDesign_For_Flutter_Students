import 'package:dio/dio.dart';

class UserService {
  final Dio _dio = Dio(
    BaseOptions(
      baseUrl: "https://68ccdbc7da4697a7f303c53a.mockapi.io/instant_flutter",
    ),
  );

  Future<List<dynamic>> getUsers() async {
    final response = await _dio.get("/users");
    return response.data;
  }

  Future<Map<String, dynamic>> createUser(Map<String, dynamic> data) async {
    final response = await _dio.post("/users", data: data);
    return response.data;
  }

  Future<Map<String, dynamic>> updateUser(
    String id,
    Map<String, dynamic> data,
  ) async {
    final response = await _dio.put("/users/$id", data: data);
    return response.data;
  }

  Future<void> deleteUser(String id) async {
    await _dio.delete("/users/$id");
  }
}
