import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';
import '../config/app_theme.dart';
import 'home_screen.dart';

class LoginScreen extends StatefulWidget {
  static const routeName = '/login';

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _form = GlobalKey<FormState>();
  final _usernameController = TextEditingController();
  final _passwordController = TextEditingController();

  bool _submitting = false;
  bool _obscurePassword = true;

  @override
  void dispose() {
    _usernameController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final auth = Provider.of<AuthProvider>(context);

    return Scaffold(
      backgroundColor: AppTheme.primaryBlue,
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                // ================= LOGO =================
                Container(
                  width: 100,
                  height: 100,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.1),
                        blurRadius: 20,
                        offset: const Offset(0, 10),
                      ),
                    ],
                  ),
                  child: const Icon(
                    Icons.medical_services,
                    size: 50,
                    color: AppTheme.primaryBlue,
                  ),
                ),

                const SizedBox(height: 24),

                const Text(
                  'ClinChain',
                  style: TextStyle(
                    fontSize: 32,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),

                const SizedBox(height: 8),

                const Text(
                  'Gestion des lots de médicaments',
                  style: TextStyle(
                    fontSize: 16,
                    color: Colors.white70,
                  ),
                ),

                const SizedBox(height: 48),

                // ================= CARD =================
                Card(
                  elevation: 8,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Form(
                      key: _form,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Text(
                            'Connexion',
                            style: Theme.of(context).textTheme.headlineMedium,
                            textAlign: TextAlign.center,
                          ),

                          const SizedBox(height: 24),

                          // ================= USERNAME =================
                          TextFormField(
                            key: const ValueKey('username'),
                            controller: _usernameController,
                            textInputAction: TextInputAction.next,
                            decoration: const InputDecoration(
                              labelText: 'Nom d\'utilisateur',
                              prefixIcon: Icon(Icons.person_outline),
                            ),
                            validator: (v) =>
                                v == null || v.isEmpty
                                    ? 'Nom d\'utilisateur requis'
                                    : null,
                          ),

                          const SizedBox(height: 20),

                          // ================= PASSWORD =================
                          TextFormField(
                            key: const ValueKey('password'),
                            controller: _passwordController,
                            obscureText: _obscurePassword,

                            // ✅ CRUCIAL POUR SELENIUM
                            textInputAction: TextInputAction.done,
                            onFieldSubmitted: (_) {
                              if (!_submitting) {
                                _handleLogin(auth);
                              }
                            },

                            decoration: InputDecoration(
                              labelText: 'Mot de passe',
                              prefixIcon:
                                  const Icon(Icons.lock_outline),
                              suffixIcon: IconButton(
                                icon: Icon(
                                  _obscurePassword
                                      ? Icons.visibility_outlined
                                      : Icons.visibility_off_outlined,
                                ),
                                onPressed: () {
                                  setState(() {
                                    _obscurePassword = !_obscurePassword;
                                  });
                                },
                              ),
                            ),
                            validator: (v) =>
                                v == null || v.isEmpty
                                    ? 'Mot de passe requis'
                                    : null,
                          ),

                          const SizedBox(height: 16),

                          if (auth.error != null)
                            Text(
                              auth.error!,
                              style: const TextStyle(color: Colors.red),
                            ),

                          const SizedBox(height: 24),

                          // ================= LOGIN BUTTON =================
                          ElevatedButton(
                            key: const ValueKey('loginButton'),
                            onPressed:
                                _submitting ? null : () => _handleLogin(auth),
                            child: _submitting
                                ? const SizedBox(
                                    width: 20,
                                    height: 20,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                      color: Colors.white,
                                    ),
                                  )
                                : const Text('Se connecter'),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // ================= LOGIN LOGIC =================
  Future<void> _handleLogin(AuthProvider auth) async {
    if (!_form.currentState!.validate()) return;

    setState(() => _submitting = true);

    final ok = await auth.login(
      _usernameController.text.trim(),
      _passwordController.text.trim(),
    );

    if (!mounted) return;

    setState(() => _submitting = false);

    if (ok) {
      Navigator.of(context)
          .pushReplacementNamed(HomeScreen.routeName);
    }
  }
}
