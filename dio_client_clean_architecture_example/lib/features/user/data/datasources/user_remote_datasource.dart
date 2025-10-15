import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:injectable/injectable.dart';

import '../../../core/network/dio_client.dart';
import '../../../core/network/exceptions/network_exception.dart';
import '../models/user_model.dart';

/// Example of a remote datasource using DioClient
/// This follows Clean Architecture principles
@injectable
class UserRemoteDataSource {
  final DioClient _client;

  UserRemoteDataSource(this._client);

  /// Get user by ID
  /// Returns Either<NetworkException, UserModel>
  Future<Either<NetworkException, UserModel>> getUserById(String id) async {
    try {
      final response = await _client.get<Map<String, dynamic>>(
        '/users/$id',
      );

      if (response.statusCode == 200 && response.data != null) {
        final user = UserModel.fromJson(response.data!);
        return Right(user);
      }

      return Left(NetworkException.unknownError('Failed to get user'));
    } on DioException catch (e) {
      if (e.error is NetworkException) {
        return Left(e.error as NetworkException);
      }
      return Left(NetworkException.unknownError(e.message));
    } catch (e) {
      return Left(NetworkException.unknownError(e.toString()));
    }
  }

  /// Create new user
  Future<Either<NetworkException, UserModel>> createUser({
    required String name,
    required String email,
  }) async {
    try {
      final response = await _client.post<Map<String, dynamic>>(
        '/users',
        data: {
          'name': name,
          'email': email,
        },
      );

      if (response.statusCode == 201 && response.data != null) {
        final user = UserModel.fromJson(response.data!);
        return Right(user);
      }

      return Left(NetworkException.unknownError('Failed to create user'));
    } on DioException catch (e) {
      if (e.error is NetworkException) {
        return Left(e.error as NetworkException);
      }
      return Left(NetworkException.unknownError(e.message));
    } catch (e) {
      return Left(NetworkException.unknownError(e.toString()));
    }
  }

  /// Update user
  Future<Either<NetworkException, UserModel>> updateUser({
    required String id,
    String? name,
    String? email,
  }) async {
    try {
      final data = <String, dynamic>{};
      if (name != null) data['name'] = name;
      if (email != null) data['email'] = email;

      final response = await _client.put<Map<String, dynamic>>(
        '/users/$id',
        data: data,
      );

      if (response.statusCode == 200 && response.data != null) {
        final user = UserModel.fromJson(response.data!);
        return Right(user);
      }

      return Left(NetworkException.unknownError('Failed to update user'));
    } on DioException catch (e) {
      if (e.error is NetworkException) {
        return Left(e.error as NetworkException);
      }
      return Left(NetworkException.unknownError(e.message));
    } catch (e) {
      return Left(NetworkException.unknownError(e.toString()));
    }
  }

  /// Delete user
  Future<Either<NetworkException, void>> deleteUser(String id) async {
    try {
      final response = await _client.delete('/users/$id');

      if (response.statusCode == 204 || response.statusCode == 200) {
        return const Right(null);
      }

      return Left(NetworkException.unknownError('Failed to delete user'));
    } on DioException catch (e) {
      if (e.error is NetworkException) {
        return Left(e.error as NetworkException);
      }
      return Left(NetworkException.unknownError(e.message));
    } catch (e) {
      return Left(NetworkException.unknownError(e.toString()));
    }
  }

  /// Get list of users with pagination
  Future<Either<NetworkException, List<UserModel>>> getUsers({
    int page = 1,
    int limit = 10,
  }) async {
    try {
      final response = await _client.get<Map<String, dynamic>>(
        '/users',
        queryParameters: {
          'page': page,
          'limit': limit,
        },
      );

      if (response.statusCode == 200 && response.data != null) {
        final List<dynamic> data = response.data!['data'] ?? [];
        final users = data.map((json) => UserModel.fromJson(json)).toList();
        return Right(users);
      }

      return Left(NetworkException.unknownError('Failed to get users'));
    } on DioException catch (e) {
      if (e.error is NetworkException) {
        return Left(e.error as NetworkException);
      }
      return Left(NetworkException.unknownError(e.message));
    } catch (e) {
      return Left(NetworkException.unknownError(e.toString()));
    }
  }
}
