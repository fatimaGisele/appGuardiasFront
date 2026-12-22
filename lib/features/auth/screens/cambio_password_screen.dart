import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../core/constants/app_theme.dart';
import '../../../core/services/storage_service.dart';
import '../../../core/services/usuario_service.dart';
import '../widgets/auth_text_field.dart';

class CambiarPasswordScreen extends StatefulWidget {
  const CambiarPasswordScreen({super.key});

  @override
  State<CambiarPasswordScreen> createState() => _CambiarPasswordScreenState();
}

class _CambiarPasswordScreenState extends State<CambiarPasswordScreen> {
  final _formKey = GlobalKey<FormState>();
  final _actualCtrl = TextEditingController();
  final _nuevaCtrl = TextEditingController();
  final _nueva2Ctrl = TextEditingController();
  bool _isLoading = false;
  bool _obligatorio = false;

  @override
  void initState() {
    super.initState();
    _leerSiEsObligatorio();
  }

  @override
  void dispose() {
    _actualCtrl.dispose();
    _nuevaCtrl.dispose();
    _nueva2Ctrl.dispose();
    super.dispose();
  }

  Future<void> _leerSiEsObligatorio() async {
    final raw = await StorageService.getUserData();
    if (raw == null || !mounted) return;
    final usuario = jsonDecode(raw);
    setState(() => _obligatorio = usuario['debe_cambiar_password'] == true);
  }

  Future<void> _guardar() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isLoading = true);

    final resultado = await UsuarioService.cambiarPassword(
      actual: _actualCtrl.text,
      nueva: _nuevaCtrl.text,
      nueva2: _nueva2Ctrl.text,
    );

    if (!mounted) return;
    setState(() => _isLoading = false);

    if (resultado['success'] == true) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Contraseña actualizada'),
          backgroundColor: AppColors.success,
          behavior: SnackBarBehavior.floating,
        ),
      );
      context.go('/home');
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(resultado['error'] ?? 'No se pudo cambiar la contraseña'),
          backgroundColor: AppColors.error,
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: !_obligatorio,
      child: Scaffold(
        backgroundColor: AppColors.background,
        appBar: AppBar(
          backgroundColor: AppColors.surface,
          automaticallyImplyLeading: false,
          title: Text('Cambiar contraseña', style: AppTextStyles.heading2),
          leading: _obligatorio
              ? null
              : IconButton(
                  icon: const Icon(Icons.arrow_back_ios,
                      color: AppColors.textPrimary),
                  onPressed: () => context.go('/home'),
                ),
        ),
        body: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Form(
            key: _formKey,
            child: Container(
              padding: const EdgeInsets.all(20),
              decoration: AppDecorations.card,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (_obligatorio) ...[
                    Text(
                      'Un responsable restableció tu contraseña. '
                      'Elegí una nueva para continuar.',
                      style: AppTextStyles.bodySecondary,
                    ),
                    const SizedBox(height: 16),
                  ],
                  AuthTextField(
                    label: _obligatorio ? 'Contraseña temporal' : 'Contraseña actual',
                    hint: '••••••••',
                    controller: _actualCtrl,
                    obscureText: true,
                    prefixIcon: Icons.lock_outline,
                    validator: (v) =>
                        (v == null || v.isEmpty) ? 'Ingresá la contraseña actual' : null,
                  ),
                  AuthTextField(
                    label: 'Contraseña nueva',
                    hint: '••••••••',
                    controller: _nuevaCtrl,
                    obscureText: true,
                    prefixIcon: Icons.lock_reset_rounded,
                    validator: (v) {
                      if (v == null || v.isEmpty) return 'Ingresá la contraseña nueva';
                      if (v.length < 8) return 'Mínimo 8 caracteres';
                      return null;
                    },
                  ),
                  AuthTextField(
                    label: 'Repetir contraseña nueva',
                    hint: '••••••••',
                    controller: _nueva2Ctrl,
                    obscureText: true,
                    prefixIcon: Icons.lock_reset_rounded,
                    validator: (v) {
                      if (v == null || v.isEmpty) return 'Repetí la contraseña nueva';
                      if (v != _nuevaCtrl.text) return 'Las contraseñas no coinciden';
                      return null;
                    },
                  ),
                  const SizedBox(height: 24),
                  SizedBox(
                    width: double.infinity,
                    height: 50,
                    child: ElevatedButton(
                      onPressed: _isLoading ? null : _guardar,
                      style: AppDecorations.primaryButton,
                      child: _isLoading
                          ? const SizedBox(
                              width: 20,
                              height: 20,
                              child: CircularProgressIndicator(
                                  color: Colors.white, strokeWidth: 2),
                            )
                          : Text('Cambiar contraseña', style: AppTextStyles.button),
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
}