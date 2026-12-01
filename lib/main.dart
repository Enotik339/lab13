
import 'package:flutter/material.dart';
import 'package:dio/dio.dart';

void main() {
  runApp(const MyApp());
}


const String catcherUrl = 'https://enotik339-lab13.requestcatcher.com';

// Dio
final dio = Dio();

// повідомлення
void showMessage(BuildContext context, String message) {
  showDialog(
    context: context,
    builder: (context) => AlertDialog(
      content: Text(message),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('OK'),
        ),
      ],
    ),
  );
}

// Відправлення на RequestCatcher
Future<void> sendData(
    BuildContext context,
    String path,
    Map<String, dynamic> data,
    ) async {
  try {
    final response = await dio.post(
      '$catcherUrl/$path',
      data: data,
      options: Options(
        contentType: Headers.jsonContentType,
      ),
    );

    if (!context.mounted) return;

    showMessage(
      context,
      'Дані успішно відправлено!\nКод відповіді: ${response.statusCode}',
    );
  } on DioException catch (e) {
    if (!context.mounted) return;

    showMessage(
      context,
      'Помилка відправлення: ${e.message}',
    );
  }
}

// Перевірка gmail
String? emailCheck(String? value) {
  if (value == null || value.trim().isEmpty) {
    return 'Введіть Email';
  }

  if (!RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$')
      .hasMatch(value.trim())) {
    return 'Неправильний Email';
  }

  return null;
}

// перевірка пароля
String? passwordCheck(String? value) {
  if (value == null || value.trim().isEmpty) {
    return 'Введіть пароль';
  }

  if (value.length < 7) {
    return 'Мінімум 7 символів';
  }

  return null;
}


class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'AuthApp',
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF6258C5),
        ),
        scaffoldBackgroundColor: const Color(0xFFF5F5FA),
        appBarTheme: const AppBarTheme(
          backgroundColor: Color(0xFF6258C5),
          foregroundColor: Colors.white,
        ),
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: Colors.white,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(10),
          ),
        ),
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xFF6258C5),
            foregroundColor: Colors.white,
            minimumSize: const Size.fromHeight(48),
          ),
        ),
      ),
      home: const LoginPage(),
    );
  }
}

// екран входу
class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final formKey = GlobalKey<FormState>();

  final emailController = TextEditingController();
  final passwordController = TextEditingController();

  // відправлення даних входу
  Future<void> login() async {
    if (formKey.currentState!.validate()) {
      await sendData(context, 'login', {
        'email': emailController.text.trim(),
        'password': passwordController.text,
      });
    }
  }

  @override
  void dispose() {
    emailController.dispose();
    passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Авторизація'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            const SizedBox(height: 25),

            Image.network(
              'https://images.unsplash.com/photo-1557682250-33bd709cbe85?w=200',
              width: 100,
              height: 100,
              errorBuilder: (context, error, stackTrace) {
                return const Icon(Icons.lock, size: 80);
              },
            ),

            const SizedBox(height: 20),

            const Text(
              'Вітаємо!',
              style: TextStyle(
                fontSize: 28,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 25),

            Form(
              key: formKey,
              child: Column(
                children: [
                  TextFormField(
                    controller: emailController,
                    keyboardType: TextInputType.emailAddress,
                    decoration: const InputDecoration(
                      labelText: 'Email (логін)',
                      prefixIcon: Icon(Icons.person),
                    ),
                    validator: emailCheck,
                  ),

                  const SizedBox(height: 18),

                  TextFormField(
                    controller: passwordController,
                    obscureText: true,
                    decoration: const InputDecoration(
                      labelText: 'Пароль',
                      prefixIcon: Icon(Icons.lock),
                    ),
                    validator: passwordCheck,
                  ),
                ],
              ),
            ),

            Align(
              alignment: Alignment.centerRight,
              child: TextButton(
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => const ForgotPage(),
                    ),
                  );
                },
                child: const Text('Забули пароль?'),
              ),
            ),

            const SizedBox(height: 10),

            ElevatedButton(
              onPressed: login,
              child: const Text('Login'),
            ),

            const SizedBox(height: 10),

            OutlinedButton(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const RegisterPage(),
                  ),
                );
              },
              child: const Text('Sign up'),
            ),
          ],
        ),
      ),
    );
  }
}

// екран реєстрації
class RegisterPage extends StatefulWidget {
  const RegisterPage({super.key});

  @override
  State<RegisterPage> createState() => _RegisterPageState();
}

class _RegisterPageState extends State<RegisterPage> {
  final formKey = GlobalKey<FormState>();

  final nameController = TextEditingController();
  final emailController = TextEditingController();
  final passwordController = TextEditingController();

  // відправлення даних реєстрації
  Future<void> register() async {
    if (formKey.currentState!.validate()) {
      await sendData(context, 'signup', {
        'name': nameController.text.trim(),
        'email': emailController.text.trim(),
        'password': passwordController.text,
      });
    }
  }

  @override
  void dispose() {
    nameController.dispose();
    emailController.dispose();
    passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Реєстрація'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            const SizedBox(height: 25),

            const Icon(
              Icons.person_add,
              size: 80,
            ),

            const SizedBox(height: 20),

            const Text(
              'Створення акаунту',
              style: TextStyle(
                fontSize: 26,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 30),

            Form(
              key: formKey,
              child: Column(
                children: [
                  TextFormField(
                    controller: nameController,
                    decoration: const InputDecoration(
                      labelText: 'Ім’я користувача',
                      prefixIcon: Icon(Icons.person),
                    ),
                    validator: (value) {
                      if (value == null || value.trim().isEmpty) {
                        return 'Введіть ім’я';
                      }
                      return null;
                    },
                  ),

                  const SizedBox(height: 18),

                  TextFormField(
                    controller: emailController,
                    keyboardType: TextInputType.emailAddress,
                    decoration: const InputDecoration(
                      labelText: 'Email',
                      prefixIcon: Icon(Icons.email),
                    ),
                    validator: emailCheck,
                  ),

                  const SizedBox(height: 18),

                  TextFormField(
                    controller: passwordController,
                    obscureText: true,
                    decoration: const InputDecoration(
                      labelText: 'Пароль',
                      prefixIcon: Icon(Icons.lock),
                    ),
                    validator: passwordCheck,
                  ),
                ],
              ),
            ),

            const SizedBox(height: 25),

            ElevatedButton(
              onPressed: register,
              child: const Text('Sign up'),
            ),

            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Назад до входу'),
            ),
          ],
        ),
      ),
    );
  }
}

// екран відновлення пароля
class ForgotPage extends StatefulWidget {
  const ForgotPage({super.key});

  @override
  State<ForgotPage> createState() => _ForgotPageState();
}

class _ForgotPageState extends State<ForgotPage> {
  final formKey = GlobalKey<FormState>();

  final emailController = TextEditingController();

  // відправлення запиту на скидання пароля
  Future<void> resetPassword() async {
    if (formKey.currentState!.validate()) {
      await sendData(context, 'reset', {
        'email': emailController.text.trim(),
      });
    }
  }

  @override
  void dispose() {
    emailController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Відновлення пароля'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            const SizedBox(height: 40),

            const Icon(
              Icons.lock_reset,
              size: 90,
            ),

            const SizedBox(height: 20),

            const Text(
              'Забули пароль?',
              style: TextStyle(
                fontSize: 27,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 20),

            Form(
              key: formKey,
              child: TextFormField(
                controller: emailController,
                keyboardType: TextInputType.emailAddress,
                decoration: const InputDecoration(
                  labelText: 'Email',
                  prefixIcon: Icon(Icons.email),
                ),
                validator: emailCheck,
              ),
            ),

            const SizedBox(height: 25),

            ElevatedButton(
              onPressed: resetPassword,
              child: const Text('Reset'),
            ),

            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Назад до входу'),
            ),
          ],
        ),
      ),
    );
  }
}
