import 'package:flutter/material.dart';

import 'core/injection/injection.dart';
import 'features/auth/data/datasources/auth_local_datasource.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Configure dependency injection
  await configureDependencies(
    baseUrl: 'https://api.example.com/v1',
    
    // Provide function to get token
    getToken: () async {
      final authDataSource = getIt<AuthLocalDataSource>();
      return await authDataSource.getToken();
    },
    
    // Provide function to handle unauthorized (401)
    onUnauthorized: () async {
      final authDataSource = getIt<AuthLocalDataSource>();
      await authDataSource.removeToken();
      
      // Navigate to login screen
      // Example: Get.offAllNamed(Routes.LOGIN);
      // Or use your router to navigate to login
      debugPrint('User unauthorized - redirect to login');
    },
  );

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Dio Clean Architecture Example',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
        useMaterial3: true,
      ),
      home: const MyHomePage(),
    );
  }
}

class MyHomePage extends StatelessWidget {
  const MyHomePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
        title: const Text('Dio Clean Architecture'),
      ),
      body: const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: <Widget>[
            Text(
              'Check the code structure for Clean Architecture example',
            ),
          ],
        ),
      ),
    );
  }
}
