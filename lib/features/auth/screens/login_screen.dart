import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/constants/app_colors.dart';
import '../../../shared/widgets/app_scaffold.dart';
import '../providers/auth_provider.dart';

class LoginScreen extends ConsumerStatefulWidget {

  const LoginScreen({super.key});
  @override
  ConsumerState<LoginScreen>
      createState() => _LoginScreenState();
}

class _LoginScreenState
    extends ConsumerState<LoginScreen> {
  final _emailCtrl =
      TextEditingController();
  final _passwordCtrl =
      TextEditingController();
  bool _verPassword = false;
  Future<void> _login() async {
    final ok = await ref
        .read(authProvider.notifier)
        .login(
          _emailCtrl.text.trim(),
          _passwordCtrl.text,
        );

    if (ok && mounted) {
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(
          builder: (_) =>
              const AppScaffold(),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final auth =
        ref.watch(authProvider);
    return Scaffold(
      body: Container(
       decoration:
            const BoxDecoration(
          gradient:
              AppColors.headerGradient,
        ),
        child: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding:
                  const EdgeInsets.symmetric(
                horizontal: 32,
              ),
              child: Column(
                mainAxisAlignment:
                    MainAxisAlignment.center,
                children: [
                  // Logo
                  Container(
                    width: 72, height: 72,
                    decoration: BoxDecoration(
                     color:
                          Colors.white.withOpacity(0.1),
                      borderRadius:
                          BorderRadius.circular(20),
                      border: Border.all(
                        color:
                            Colors.white.withOpacity(0.2),
                      ),
                    ),
                    child: const Icon(
                      Icons.school_rounded,
                      color:
                          AppColors.primary300,
                      size: 36,
                    ),
                  ),
                  const SizedBox(height: 28),
                  const Text(
                    'AsistenciaMed',
                    style: TextStyle(
                      color: Colors.white,fontSize: 30,
                      fontWeight:
                          FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    'Control de asistencia hospitalaria',
                    style: TextStyle(
                   color:
                          Colors.white.withOpacity(0.7),
                     fontSize: 14,
                    ),
                  ),
                  const SizedBox(height: 42),
                  // Email
                  _buildField(
                    controller:
                        _emailCtrl,
                    label:
                        'Correo institucional',
                    icon:
                        Icons.email_outlined,
                    keyboardType:
                        TextInputType.emailAddress,
                  ),
                  const SizedBox(height: 16),
                  // Password
                  _buildField(
                   controller:  _passwordCtrl,
                    label:
                        'Contraseña',
                    icon:
                        Icons.lock_outline,
                    obscure:
                        !_verPassword,
                  suffix: IconButton(
                      icon: Icon(  _verPassword
                            ? Icons.visibility
                            : Icons.visibility_off,
                        color:
                            Colors.white70,
                      ),
                      onPressed: () {
                        setState(() {
                          _verPassword =
                              !_verPassword;
                        });
                      },
                    ),
                  ),
                  const SizedBox(height: 32),
                  // Error
                  if (auth.error != null) ...[
                  Container(
                      padding:
                          const EdgeInsets.symmetric(
                        horizontal: 14, vertical: 10,
                      ),
                      decoration: BoxDecoration(
                        color:
                            AppColors.errorBg,
                        borderRadius:
                            BorderRadius.circular(10),
                        border: Border.all(
                          color:
                              AppColors.errorBorder,
                        ),
                      ),
                      child: Row(
                        children: [
                        const Icon(
                            Icons.error_outline,
                            color:
                                AppColors.error,
                            size: 16,
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              auth.error!,
                              style:
                                  const TextStyle(
                                color:
                                    AppColors.error,
                                fontSize: 13,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),
                  ],
                // Botón login
                  SizedBox(
                    width: double.infinity,height: 54,
                    child: ElevatedButton(
                      onPressed:
                          auth.isLoading
                              ? null
                              : _login,
                      style:
                          ElevatedButton.styleFrom(
                        backgroundColor:
                            Colors.white,
                        foregroundColor:
                            AppColors.primary700,
                        elevation: 0,
                        shape:
                            RoundedRectangleBorder(
                          borderRadius:
                              BorderRadius.circular(16),
                        ),
                      ),
                      child:
                          auth.isLoading
                              ? const SizedBox(
                                  width: 24,height: 24,
                                  child:
                                      CircularProgressIndicator(
                                    strokeWidth: 2,
                                    color:
                                        AppColors.primary700,
                                  ),
                                )
                              : const Text(
                                  'INICIAR SESIÓN',
                                  style: TextStyle(
                                    fontWeight:
                                        FontWeight.w700,
                                    fontSize: 15,
                                  ),
                                ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildField({
    required TextEditingController
        controller,
    required String label,
    required IconData icon,
    TextInputType? keyboardType,
    bool obscure = false,
    Widget? suffix,
  }) {
    return Container(
      decoration: BoxDecoration(
        color:
            Colors.white.withOpacity(0.1),
        borderRadius:
            BorderRadius.circular(14),
        border: Border.all(
          color:
              Colors.white.withOpacity(0.15),
        ),
      ),
      child: TextField(
        controller:
            controller,
        keyboardType:
            keyboardType,
        obscureText:
            obscure,
        style: const TextStyle(
          color: Colors.white,
          fontSize: 15,
        ),
        decoration: InputDecoration(
          labelText:
              label,
          labelStyle: TextStyle(
            color:
                Colors.white.withOpacity(0.5),
            fontSize: 13,
          ),
          prefixIcon: Icon(
            icon,
            color:
                Colors.white70,
            size: 20,
          ),
          suffixIcon:
              suffix,
          border:
              InputBorder.none,
          contentPadding:
              const EdgeInsets.symmetric(
            horizontal: 16,
            vertical: 14,
          ),
        ),
      ),
    );
  }
}