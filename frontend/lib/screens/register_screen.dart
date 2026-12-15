import 'package:flutter/material.dart';
import '../services/auth_services.dart';
import 'package:go_router/go_router.dart';

/*
 * Registreringsskärmen
 * 
 * Hanterar skapandet av ett nytt konto genom att skicka användarnamn
 * samt lösenord till server via AuthService
 */
class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() =>
      _RegisterScreenState();
}

class _RegisterScreenState
    extends State<RegisterScreen> {

  final nicknameController =
      TextEditingController();

  final passwordController =
      TextEditingController();

  final authService = AuthService();

  bool isLoading = false;
  String? error;

  Future<void> register() async {
    setState(() {
      isLoading = true;
      error = null;
    });

    final success =
        await authService.register(
      nicknameController.text.trim(),
      passwordController.text.trim(),
    );

    if (!mounted) return;

    setState(() {
      isLoading = false;
    });

    if (success) {
      context.go('/login');
    } else {
      setState(() {
        error = 'Registration failed';
      });
    }
  }

  Widget buildRegisterForm() {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        TextField(
          controller: nicknameController,
          decoration: const InputDecoration(
            labelText: 'Nickname',
            border: OutlineInputBorder(),
          ),
        ),

        const SizedBox(height: 16),

        TextField(
          controller: passwordController,
          obscureText: true,
          decoration: const InputDecoration(
            labelText: 'Password',
            border: OutlineInputBorder(),
          ),
        ),

        const SizedBox(height: 16),

        if (error != null)
          Text(
            error!,
            style: const TextStyle(
              color: Colors.redAccent,
            ),
          ),

        const SizedBox(height: 16),

        FilledButton(
          onPressed:
              isLoading ? null : register,
          child: isLoading
              ? const SizedBox(
                  width: 20,
                  height: 20,
                  child:
                      CircularProgressIndicator(
                    strokeWidth: 2,
                  ),
                )
              : const Text('Register'),
        ),

        TextButton(
          onPressed: () {
            context.go('/login');
          },
          child: const Text(
            'Already have an account? Login',
          ),
        ),
      ],
    );
  }

  Widget buildPortraitLayout() {
    return Padding(
      padding: const EdgeInsets.all(24),
      child: Center(
        child: SingleChildScrollView(
          child: ConstrainedBox(
            constraints:
                const BoxConstraints(
              maxWidth: 450,
            ),
            child: Column(
              children: [
                const Text(
                  'Create account',
                  textAlign:
                      TextAlign.center,
                  style: TextStyle(
                    fontSize: 34,
                    fontWeight:
                        FontWeight.bold,
                  ),
                ),

                const SizedBox(height: 8),

                const Text(
                  'Join the League Social community',
                  textAlign:
                      TextAlign.center,
                ),

                const SizedBox(height: 32),

                buildRegisterForm(),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget buildLandscapeLayout() {
    return Padding(
      padding: const EdgeInsets.all(32),
      child: Row(
        children: [
          const Expanded(
            child: Center(
              child: Padding(
                padding:
                    EdgeInsets.all(
                        24),
                child: Column(
                  mainAxisSize:
                      MainAxisSize.min,
                  children:[
                    Text(
                      'Join League Social',
                      textAlign:
                          TextAlign.center,
                      style: TextStyle(
                        fontSize: 42,
                        fontWeight:
                            FontWeight.bold,
                      ),
                    ),

                    SizedBox(height: 12),

                    Text(
                      'Create an account and start connecting with other League players.',
                      textAlign:
                          TextAlign.center,
                      style: TextStyle(
                        fontSize: 18,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),

          const VerticalDivider(),

          Expanded(
            child: Center(
              child: SingleChildScrollView(
                child: ConstrainedBox(
                  constraints:
                      const BoxConstraints(
                    maxWidth: 450,
                  ),
                  child: Padding(
                    padding:
                        const EdgeInsets.all(
                            24),
                    child:
                        buildRegisterForm(),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isLandscape =
        MediaQuery.of(context)
                .orientation ==
            Orientation.landscape;

    return Scaffold(
      appBar: AppBar(
        title:
            const Text('Create account'),
      ),

      body: isLandscape
          ? buildLandscapeLayout()
          : buildPortraitLayout(),
    );
  }
}