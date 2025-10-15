# Comparison: Dio Client Options for Clean Architecture

## 📊 Analisis Mendalam

### Option 1: ApiClient (Simple Wrapper)

**Kode Inti:**
```dart
class ApiClient {
  final Dio _dio = Dio(); // ❌ Hardcoded dependency
  
  Future<void> setupHostHeader() async {
    // ❌ Dipanggil di SETIAP request
    final accessToken = await inject<AuthLocalDataSource>().getAuth();
    _dio.options.baseUrl = flavor.current.api.baseURL;
    setBearerToken(accessToken);
  }
  
  void unAuthorized() async {
    // ❌ UI logic di data layer
    inject<AppRouter>().pushAndPopUntil(...);
  }
}
```

**Problems:**
1. ❌ **No Dependency Injection**: `Dio()` di-create langsung di class
2. ❌ **Inefficient**: `setupHostHeader()` dipanggil di setiap request (overhead)
3. ❌ **Tight Coupling**: Langsung inject dependencies via `inject<>()`
4. ❌ **Mixed Concerns**: Ada routing logic di network layer
5. ⚠️ **Not Testable**: Hard to mock Dio instance

---

### Option 2: NetworkImplement (Interface-based)

**Kode Inti:**
```dart
@lazySingleton
class NetworkImplement implements NetworkInterfaces {
  final Dio _dio;
  final LocalData _localData;
  
  NetworkImplement(this._dio, this._localData); // ✅ Constructor injection
  
  appInterceptor() {
    _dio.interceptors.clear(); // ❌❌ CRITICAL: Clear di setiap request!
    _dio.interceptors.add(...);
  }
  
  Future<Response> get(String url, {...}) async {
    appInterceptor(); // ❌ Dipanggil di SETIAP request
    return await _dio.get(url, ...);
  }
  
  onError: (DioException e, handler) {
    // ❌ UI logic di interceptor
    BlocProvider.of<AuthBloc>(
      appRoute.navigatorKey.currentContext!,
    ).add(UnauthenticatedEvent());
  }
}
```

**Problems:**
1. ❌❌ **VERY INEFFICIENT**: Clear dan re-add interceptors di SETIAP request
2. ❌ **UI Dependencies**: BlocProvider dan navigatorKey di network layer
3. ❌ **Breaking Separation**: Akses global state (`appRoute.navigatorKey`)
4. ❌ **Error Handling**: Throw string instead of custom exceptions
5. ✅ **Good**: Menggunakan dependency injection
6. ✅ **Good**: Ada interface

**Performance Impact:**
```
Request 1: Clear + Add 3 interceptors + Execute
Request 2: Clear + Add 3 interceptors + Execute
Request 3: Clear + Add 3 interceptors + Execute
...
```
Overhead yang tidak perlu!

---

### Option 3: DioNetwork (Static Approach)

**Kode Inti:**
```dart
class DioNetwork {
  static late Dio appAPI;
  static late Dio retryAPI;
  
  static void initDio() {
    appAPI = Dio(baseOptions(apiUrl));
    // ...
  }
  
  static BaseOptions baseOptions(String url) {
    Map<String, dynamic> headers = Helper.getHeaders(); // ❌ Global helper
    return BaseOptions(baseUrl: url, headers: headers);
  }
}
```

**Problems:**
1. ❌ **Static Methods**: Tidak bisa di-mock untuk testing
2. ❌ **No Dependency Injection**: Global state
3. ❌ **Helper Class**: Suggests global state management
4. ❌ **Hard to Test**: Cannot inject mock implementations
5. ⚠️ **Not Flexible**: Sulit untuk override configuration

---

## 🏆 Recommended Solution

### Key Features:

```dart
// 1. Abstract Interface (Easy to mock)
abstract class DioClient {
  Future<Response<T>> get<T>(...);
  Future<Response<T>> post<T>(...);
  // ...
}

// 2. Implementation dengan Proper DI
@LazySingleton(as: DioClient)
class DioClientImpl implements DioClient {
  final Dio _dio;
  
  DioClientImpl(
    this._dio,
    AuthInterceptor authInterceptor,
    ErrorInterceptor errorInterceptor,
    LoggingInterceptor loggingInterceptor,
  ) {
    _setupDioClient(...); // ✅ Setup ONCE
  }
}

// 3. Modular Interceptors
@injectable
class AuthInterceptor extends Interceptor {
  final Future<String?> Function() _getToken; // ✅ Callback pattern
  final OnUnauthorizedCallback? _onUnauthorized;
  
  AuthInterceptor({
    required Future<String?> Function() getToken,
    OnUnauthorizedCallback? onUnauthorized,
  }) : _getToken = getToken,
       _onUnauthorized = onUnauthorized;
}

// 4. Usage di main.dart
await configureDependencies(
  baseUrl: 'https://api.example.com/v1',
  getToken: () async {
    return await getIt<AuthLocalDataSource>().getToken();
  },
  onUnauthorized: () async {
    // Handle logout, navigation, etc.
  },
);
```

### Advantages:

✅ **Setup Once**: Interceptors di-setup sekali saat initialization
✅ **No UI Logic**: Pure data layer, UI concerns handled via callbacks
✅ **Proper DI**: All dependencies injected, easy to mock
✅ **Testable**: Interface-based, can inject mocks
✅ **Type-safe**: Custom exceptions for domain layer
✅ **Modular**: Each interceptor has single responsibility
✅ **Efficient**: No overhead on each request
✅ **Flexible**: Easy to extend and modify

---

## 📈 Performance Comparison

| Operation | Option 1 | Option 2 | Option 3 | Recommended |
|-----------|----------|----------|----------|-------------|
| Interceptor Setup | Every request | **Every request (with clear!)** | Once | **Once** |
| Token Fetch | Every request | Every request | N/A | **On-demand** |
| Memory Usage | Medium | **High** (re-create) | Low | **Low** |
| CPU Overhead | Medium | **Very High** | Low | **Very Low** |

---

## 🎯 Best Practices for Clean Architecture

### ✅ DO:
1. Use **abstract interfaces** for network clients
2. **Inject all dependencies** via constructor
3. Setup interceptors **once** during initialization
4. Use **callback patterns** for cross-layer communication
5. Keep **UI logic out** of data layer
6. Use **domain-specific exceptions**
7. Make everything **testable and mockable**

### ❌ DON'T:
1. Don't hardcode dependencies (`new Dio()`)
2. Don't setup/clear interceptors on every request
3. Don't mix UI logic (BlocProvider, Navigator) in data layer
4. Don't use static methods for core functionality
5. Don't use global state (Helper classes)
6. Don't throw strings, use custom exceptions

---

## 🧪 Testing Example

```dart
// Easy to test with recommended approach
class MockDioClient extends Mock implements DioClient {}
class MockAuthInterceptor extends Mock implements AuthInterceptor {}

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
        .thenAnswer((_) async => Response(...));

    // Act
    final result = await dataSource.getUserById('1');

    // Assert
    expect(result.isRight(), true);
    verify(() => mockClient.get<Map<String, dynamic>>('/users/1')).called(1);
  });
}
```

---

## 📝 Kesimpulan

**Tidak ada dari ketiga option yang ideal untuk Clean Architecture.**

Recommended solution yang saya berikan memiliki:
- ✅ Proper separation of concerns
- ✅ Efficient implementation (setup once)
- ✅ Clean dependency injection
- ✅ Testability dan mockability
- ✅ Type-safe error handling
- ✅ Modular dan maintainable
- ✅ No UI logic di data layer

**Pilih recommended solution untuk project Clean Architecture yang proper dan scalable!**
