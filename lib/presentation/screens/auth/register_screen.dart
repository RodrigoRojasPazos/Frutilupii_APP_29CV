
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:frutilupii/presentation/resources/colors/color.dart';
import 'package:frutilupii/presentation/resources/styles/app_styles.dart';
import 'package:frutilupii/presentation/widgets/app_label.dart';
import 'package:frutilupii/presentation/widgets/app_field.dart';
import 'package:frutilupii/presentation/widgets/button_widget.dart';
import 'package:frutilupii/presentation/widgets/google_button_widget.dart';
import 'package:frutilupii/services/auth_service.dart';

class RegisterScreen extends StatefulWidget {
  static const name = 'register-screen';
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  bool _obscurePassword        = true;
  bool _obscureConfirmPassword = true;
  bool _acceptTerms            = false;
  bool _isLoading              = false;

  final _nombreController          = TextEditingController();
  final _apellidoController        = TextEditingController();
  final _correoController          = TextEditingController();
  final _passwordController        = TextEditingController();
  final _confirmPasswordController = TextEditingController();

  @override
  void dispose() {
    _nombreController.dispose();
    _apellidoController.dispose();
    _correoController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  String? _validarNombre(String v) {
    if (v.trim().isEmpty) return 'El nombre es obligatorio';
    if (v.trim().length < 2) return 'El nombre debe tener al menos 2 caracteres';
    if (!RegExp(r'^[a-zA-ZáéíóúÁÉÍÓÚñÑ\s]+$').hasMatch(v.trim())) return 'El nombre solo puede contener letras';
    return null;
  }

  String? _validarApellido(String v) {
    if (v.trim().isEmpty) return 'El apellido es obligatorio';
    if (v.trim().length < 2) return 'El apellido debe tener al menos 2 caracteres';
    if (!RegExp(r'^[a-zA-ZáéíóúÁÉÍÓÚñÑ\s]+$').hasMatch(v.trim())) return 'El apellido solo puede contener letras';
    return null;
  }

  String? _validarCorreo(String v) {
    if (v.trim().isEmpty) return 'El correo es obligatorio';
    if (!RegExp(r'^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$').hasMatch(v.trim())) return 'Ingresa un correo válido';
    return null;
  }

  String? _validarPassword(String v) {
    if (v.isEmpty) return 'La contraseña es obligatoria';
    if (v.length < 6) return 'La contraseña debe tener al menos 6 caracteres';
    if (!RegExp(r'(?=.*[a-zA-Z])(?=.*[0-9])').hasMatch(v)) return 'La contraseña debe tener letras y números';
    return null;
  }

  Future<void> _onCrearCuenta() async {
    final nombreErr   = _validarNombre(_nombreController.text);
    final apellidoErr = _validarApellido(_apellidoController.text);
    final correoErr   = _validarCorreo(_correoController.text);
    final passErr     = _validarPassword(_passwordController.text);

    if (nombreErr != null) { _showSnack(nombreErr); return; }
    if (apellidoErr != null) { _showSnack(apellidoErr); return; }
    if (correoErr != null) { _showSnack(correoErr); return; }
    if (passErr != null) { _showSnack(passErr); return; }
    if (!_acceptTerms) { _showSnack('Acepta los Términos y Condiciones'); return; }
    if (_passwordController.text != _confirmPasswordController.text) {
      _showSnack('Las contraseñas no coinciden'); return;
    }

    setState(() => _isLoading = true);
    try {
      final messenger = ScaffoldMessenger.of(context);
      final router    = GoRouter.of(context);

      await AuthService().register(
        _correoController.text.trim(),
        _passwordController.text,
        '${_nombreController.text.trim()} ${_apellidoController.text.trim()}',
      );

      if (!mounted) return;
      messenger.showSnackBar(const SnackBar(content: Text('¡Cuenta creada exitosamente!')));
      router.goNamed('home_screen');
    } catch (e) {
      _showSnack(e.toString().replaceFirst('Exception: ', ''));
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  void _showSnack(String msg) =>
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;
    final isSmall = size.width < 360;
    final pad = isSmall ? 16.0 : 28.0;
    final sp = (size.height * 0.012).clamp(4.0, 12.0);
    final logoSize = isSmall ? 60.0 : 80.0;

    return Scaffold(
      backgroundColor: appBg,
      resizeToAvoidBottomInset: true,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: EdgeInsets.fromLTRB(pad, 4, pad, 16 + bottomInset),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [

              Align(
                alignment: Alignment.centerLeft,
                child: IconButton(
                  icon: const Icon(Icons.arrow_back, color: Colors.white),
                  onPressed: () => context.pop(),
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints(),
                ),
              ),

              SizedBox(height: size.height * 0.015),
              Image.asset('lib/presentation/resources/images/Logo.png',
                  width: logoSize, height: logoSize),
              SizedBox(height: size.height * 0.016),

              Text('Crear cuenta',
                  style: AppStyles.screenTitle.copyWith(fontSize: isSmall ? 20 : 24)),
              const SizedBox(height: 2),
              Text('Completa tus datos para registrarte', style: AppStyles.screenSubtitle),
              SizedBox(height: sp + 4),

              const AppLabel(text: 'Nombre'),
              AppField(controller: _nombreController, hint: 'Tu nombre', icon: Icons.person_outline),
              SizedBox(height: sp),
              const AppLabel(text: 'Apellido'),
              AppField(controller: _apellidoController, hint: 'Tu apellido', icon: Icons.person_outline),
              SizedBox(height: sp),
              const AppLabel(text: 'Correo electrónico'),
              AppField(controller: _correoController, hint: 'ejemplo@correo.com',
                  icon: Icons.mail_outline, keyboardType: TextInputType.emailAddress),
              SizedBox(height: sp),
              const AppLabel(text: 'Contraseña'),
              AppField(
                controller: _passwordController,
                hint: '••••••••••',
                icon: Icons.lock_outline,
                obscure: _obscurePassword,
                suffixIcon: IconButton(
                  icon: Icon(_obscurePassword ? Icons.visibility_off_outlined : Icons.visibility_outlined,
                      color: Colors.white, size: 20),
                  onPressed: () => setState(() => _obscurePassword = !_obscurePassword),
                ),
              ),
              SizedBox(height: sp),
              const AppLabel(text: 'Confirmar contraseña'),
              AppField(
                controller: _confirmPasswordController,
                hint: '••••••••••',
                icon: Icons.lock_outline,
                obscure: _obscureConfirmPassword,
                suffixIcon: IconButton(
                  icon: Icon(_obscureConfirmPassword ? Icons.visibility_off_outlined : Icons.visibility_outlined,
                      color: Colors.white, size: 20),
                  onPressed: () => setState(() => _obscureConfirmPassword = !_obscureConfirmPassword),
                ),
              ),
              SizedBox(height: sp),

              Row(
                children: [
                  Checkbox(
                    value: _acceptTerms,
                    onChanged: (v) => setState(() => _acceptTerms = v!),
                    activeColor: appPrimary,
                    side: const BorderSide(color: Colors.white),
                    materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    visualDensity: VisualDensity.compact,
                  ),
                  Flexible(
                    child: RichText(
                      text: TextSpan(
                        style: AppStyles.screenSubtitle,
                        children: [
                          const TextSpan(text: 'Acepto los '),
                          WidgetSpan(
                            alignment: PlaceholderAlignment.middle,
                            child: GestureDetector(
                              onTap: () => context.pushNamed('terms-screen'),
                              child: const Text('Términos y Condiciones',
                                  style: AppStyles.link),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
              SizedBox(height: sp),

              AppButton(
                label: 'Crear cuenta',
                icon: Icons.person_add_outlined,
                onPressed: _onCrearCuenta,
                isLoading: _isLoading,
              ),
              SizedBox(height: sp),

              Row(children: [
                Expanded(child: Divider(color: appTextMuted, thickness: 1)),
                Padding(
                  padding: EdgeInsets.symmetric(horizontal: pad * 0.4),
                  child: Text('o continúa con', style: AppStyles.smallMuted),
                ),
                Expanded(child: Divider(color: appTextMuted, thickness: 1)),
              ]),
              SizedBox(height: sp),

              GoogleButton(onPressed: _isLoading ? null : () async {
                setState(() => _isLoading = true);
                final messenger = ScaffoldMessenger.of(context);
                final router    = GoRouter.of(context);
                try {
                  final res = await AuthService().signInWithGoogle();
                  if (!mounted) return;
                  messenger.showSnackBar(
                    SnackBar(content: Text('Google sign-in: ${res['user']['email']}')),
                  );
                  router.goNamed('home_screen');
                } catch (e) {
                  if (!mounted) return;
                  messenger.showSnackBar(
                    SnackBar(content: Text('Error Google Sign-In: $e')),
                  );
                } finally {
                  if (mounted) setState(() => _isLoading = false);
                }
              }),
              const SizedBox(height: 8),

            ],
          ),
        ),
      ),
    );
  }
}
