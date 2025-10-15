# Dio Client Clean Architecture Example

Contoh implementasi Dio Client yang mengikuti prinsip **Clean Architecture** untuk Flutter.

## 🎯 Keunggulan Implementasi Ini

### ✅ Clean Architecture Principles
- **Separation of Concerns**: Network layer terpisah dari business logic dan UI
- **Dependency Inversion**: Menggunakan abstraksi (interface) bukan implementasi konkret
- **Single Responsibility**: Setiap class punya tanggung jawab yang jelas
- **Testability**: Mudah di-mock dan di-test

### ✅ Proper Dependency Injection
- Menggunakan `injectable` + `get_it`
- Semua dependencies di-inject, tidak hardcoded
- Constructor injection untuk better testability

### ✅ Efficient Interceptor Setup
- Interceptor di-setup **SEKALI** saat initialization, bukan setiap request
- Modular interceptors (Auth, Error, Logging terpisah)
- Callback pattern untuk handling unauthorized, tidak ada UI logic di data layer

### ✅ Proper Error Handling
- Custom `NetworkException` untuk domain-specific errors
- Error mapping dari Dio ke domain exceptions
- Type-safe error handling dengan `Either` dari dartz

### ✅ Flexible & Maintainable
- Mudah di-test (semua dependencies bisa di-mock)
- Mudah di-extend (tambah interceptor baru tanpa ubah class lain)
- Configuration dari luar (baseUrl, token getter, unauthorized callback)

## 📁 Struktur Folder

```
lib/
├── core/
│   ├── network/
│   │   ├── dio_client.dart              # Abstract interface
│   │   ├── dio_client_impl.dart         # Implementation
│   │   ├── interceptors/
│   │   │   ├── auth_interceptor.dart    # Handle auth token
│   │   │   ├── error_interceptor.dart   # Convert errors
│   │   │   └── logging_interceptor.dart # Debug logging
│   │   └── exceptions/
│   │       └── network_exception.dart   # Custom exceptions
│   └── injection/
│       ├── injection.dart               # DI configuration
│       └── network_module.dart          # Network dependencies
└── features/
    ├── auth/
    │   └── data/
    │       └── datasources/
    │           └── auth_local_datasource.dart
    └── user/
        └── data/
            ├── datasources/
            │   └── user_remote_datasource.dart  # Example usage
            └── models/
                └── user_model.dart
```

## 🚀 Cara Penggunaan

### 1. Setup di `main.dart`

```dart
void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Configure dependency injection
  await configureDependencies(
    baseUrl: 'https://api.example.com/v1',
    
    // Function to get auth token
    getToken: () async {
      final authDataSource = getIt<AuthLocalDataSource>();
      return await authDataSource.getToken();
    },
    
    // Function to handle unauthorized (401)
    onUnauthorized: () async {
      final authDataSource = getIt<AuthLocalDataSource>();
      await authDataSource.removeToken();
      // Navigate to login screen
    },
  );

  runApp(const MyApp());
}
```

### 2. Generate Code

```bash
flutter pub run build_runner build --delete-conflicting-outputs
```

### 3. Gunakan di Datasource

```dart
@injectable
class UserRemoteDataSource {
  final DioClient _client;

  UserRemoteDataSource(this._client);

  Future<Either<NetworkException, UserModel>> getUserById(String id) async {
    try {
      final response = await _client.get<Map<String, dynamic>>('/users/$id');
      
      if (response.statusCode == 200 && response.data != null) {
        return Right(UserModel.fromJson(response.data!));
      }
      
      return Left(NetworkException.unknownError('Failed to get user'));
    } on DioException catch (e) {
      if (e.error is NetworkException) {
        return Left(e.error as NetworkException);
      }
      return Left(NetworkException.unknownError(e.message));
    }
  }
}
```

## 📊 Perbandingan dengan Options

| Aspek | Option 1 | Option 2 | Option 3 | **Recommended** |
|-------|----------|----------|----------|-----------------|
| Dependency Injection | ❌ Hardcoded | ✅ Good | ❌ Static | ✅ Excellent |
| Interceptor Efficiency | ⚠️ Every request | ❌ Cleared every request | ✅ Once | ✅ Once |
| Separation of Concerns | ❌ UI logic mixed | ❌ BlocProvider in network | ⚠️ Helper class | ✅ Pure data layer |
| Testability | ❌ Hard to mock | ⚠️ Better | ❌ Static methods | ✅ Easily mockable |
| Error Handling | ⚠️ Basic | ✅ Custom exceptions | ⚠️ Basic | ✅ Domain exceptions |
| Modularity | ⚠️ Monolithic | ⚠️ Interface-based | ❌ Global | ✅ Highly modular |

## 🎨 Features

- ✅ Abstract interface untuk easy mocking
- ✅ Interceptor yang efficient (setup once)
- ✅ Proper error handling dengan custom exceptions
- ✅ Logging untuk debugging
- ✅ Auth token management dengan callback pattern
- ✅ Retry mechanism
- ✅ No UI logic di data layer
- ✅ Type-safe dengan generics
- ✅ Easy to test and maintain

## 📝 Notes

1. **Interceptor Setup**: Dilakukan SEKALI saat initialization, bukan di setiap request
2. **Auth Token**: Di-fetch secara dinamis via callback, tidak stored di class
3. **Unauthorized Handling**: Via callback ke luar, network layer tidak tahu tentang UI/routing
4. **Error Mapping**: DioException di-convert ke NetworkException untuk domain layer
5. **Logging**: Hanya aktif di debug mode (bisa dikonfigurasi)

## 🧪 Testing

Mudah untuk di-test karena semua dependencies di-inject:

```dart
// Mock DioClient
class MockDioClient extends Mock implements DioClient {}

void main() {
  late UserRemoteDataSource dataSource;
  late MockDioClient mockClient;

  setUp(() {
    mockClient = MockDioClient();
    dataSource = UserRemoteDataSource(mockClient);
  });

  test('getUserById returns user when successful', () async {
    // Arrange
    when(() => mockClient.get<Map<String, dynamic>>(any()))
        .thenAnswer((_) async => Response(
          data: {'id': '1', 'name': 'John', 'email': 'john@example.com'},
          statusCode: 200,
          requestOptions: RequestOptions(),
        ));

    // Act
    final result = await dataSource.getUserById('1');

    // Assert
    expect(result.isRight(), true);
  });
}
```

## 🎯 Kesimpulan

Implementasi ini adalah **pilihan terbaik untuk Clean Architecture** karena:
- ✅ Mengikuti SOLID principles
- ✅ Dependency Injection yang proper
- ✅ Separation of concerns yang jelas
- ✅ Mudah di-test dan di-maintain
- ✅ Efficient dan performant
- ✅ Type-safe dan robust error handling
