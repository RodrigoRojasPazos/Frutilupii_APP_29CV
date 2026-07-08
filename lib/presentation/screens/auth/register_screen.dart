
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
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
  final _passwordFocusNode         = FocusNode();

  String? _nombreError;
  String? _apellidoError;
  String? _correoError;
  String? _passwordError;
  String? _confirmPasswordError;

  bool _nombreTouched          = false;
  bool _apellidoTouched        = false;
  bool _correoTouched          = false;
  bool _passwordTouched        = false;
  bool _confirmPasswordTouched = false;
  bool _passwordFocused        = false;

  static final _nameFormatters = <TextInputFormatter>[
    _LetterOnlyFormatter(),
  ];

  @override
  void initState() {
    super.initState();
    _nombreController.addListener(_onNombreChanged);
    _apellidoController.addListener(_onApellidoChanged);
    _correoController.addListener(_onCorreoChanged);
    _passwordController.addListener(_onPasswordChanged);
    _confirmPasswordController.addListener(_onConfirmPasswordChanged);
    _passwordFocusNode.addListener(_onPasswordFocusChanged);
  }

  void _onNombreChanged() {
    final err = _validarNombre(_nombreController.text);
    if (_nombreTouched || _nombreController.text.isNotEmpty) {
      _nombreTouched = true;
      setState(() => _nombreError = err);
    }
  }

  void _onApellidoChanged() {
    final err = _validarApellido(_apellidoController.text);
    if (_apellidoTouched || _apellidoController.text.isNotEmpty) {
      _apellidoTouched = true;
      setState(() => _apellidoError = err);
    }
  }

  void _onCorreoChanged() {
    final err = _validarCorreo(_correoController.text);
    if (_correoTouched || _correoController.text.isNotEmpty) {
      _correoTouched = true;
      setState(() => _correoError = err);
    }
  }

  void _onPasswordChanged() {
    final err = _validarPassword(_passwordController.text);
    if (_passwordTouched || _passwordController.text.isNotEmpty) {
      _passwordTouched = true;
      setState(() {
        _passwordError = err;
        if (_confirmPasswordTouched && _confirmPasswordController.text.isNotEmpty) {
          _confirmPasswordError = _validarConfirmPassword(_confirmPasswordController.text);
        }
      });
    }
  }

  void _onConfirmPasswordChanged() {
    final err = _validarConfirmPassword(_confirmPasswordController.text);
    if (_confirmPasswordTouched || _confirmPasswordController.text.isNotEmpty) {
      _confirmPasswordTouched = true;
      setState(() => _confirmPasswordError = err);
    }
  }

  void _onPasswordFocusChanged() {
    setState(() => _passwordFocused = _passwordFocusNode.hasFocus);
  }

  @override
  void dispose() {
    _nombreController.dispose();
    _apellidoController.dispose();
    _correoController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    _passwordFocusNode.dispose();
    super.dispose();
  }

  String? _validarNombre(String v) {
    if (v.trim().isEmpty) return 'El nombre es obligatorio';
    if (!RegExp(r'^[a-zA-ZáéíóúÁÉÍÓÚñÑ\s]+$').hasMatch(v.trim())) return 'Solo puede contener letras';
    if (!RegExp(r'^[A-ZÁÉÍÓÚÑ]').hasMatch(v.trim())) return 'Debe empezar con mayúscula (ej: Rodrigo)';
    if (v.trim().length < 2) return 'Debe tener al menos 2 caracteres';
    return null;
  }

  String? _validarApellido(String v) {
    if (v.trim().isEmpty) return 'El apellido es obligatorio';
    if (!RegExp(r'^[a-zA-ZáéíóúÁÉÍÓÚñÑ\s]+$').hasMatch(v.trim())) return 'Solo puede contener letras';
    if (!RegExp(r'^[A-ZÁÉÍÓÚÑ]').hasMatch(v.trim())) return 'Debe empezar con mayúscula (ej: Pérez)';
    if (v.trim().length < 2) return 'Debe tener al menos 2 caracteres';
    return null;
  }

  String? _validarCorreo(String v) {
    final trimmed = v.trim();
    if (trimmed.isEmpty) return 'El correo es obligatorio';
    if (trimmed.contains(' ')) return 'El correo no debe contener espacios';
    if (trimmed.contains('..')) return 'El correo no debe contener puntos consecutivos';

    final parts = trimmed.split('@');
    if (parts.length != 2) return 'Ingresa un correo válido (ej: usuario@correo.com)';

    final local = parts[0];
    final domain = parts[1];

    if (local.isEmpty || domain.isEmpty) return 'Ingresa un correo válido';
    if (local.length > 64) return 'El correo es demasiado largo';

    final domainLabels = domain.split('.');
    if (domainLabels.length != 2) return 'Ingresa un correo válido (ej: usuario@correo.com)';

    for (final label in domainLabels) {
      if (label.isEmpty || label.startsWith('-') || label.endsWith('-')) {
        return 'El dominio del correo no es válido';
      }
    }

    final tld = domainLabels.last;
    if (tld.length < 2 || tld.length > 6) return 'Ingresa un correo válido (ej: usuario@correo.com)';
    if (!RegExp(r'^[a-zA-Z]+$').hasMatch(tld)) return 'Ingresa un correo válido (ej: usuario@correo.com)';

    if (!RegExp(r'^[a-zA-Z0-9._%+-]+$').hasMatch(local)) return 'El correo contiene caracteres no válidos';

    return null;
  }

  bool get _passHasMinLength => _passwordController.text.length >= 8;
  bool get _passHasUppercase => RegExp(r'(?=.*[A-ZÁÉÍÓÚÑ])').hasMatch(_passwordController.text);
  bool get _passHasDigit     => RegExp(r'(?=.*[0-9])').hasMatch(_passwordController.text);
  bool get _passNoSpaces    => !_passwordController.text.contains(' ');

  String? _validarPassword(String v) {
    if (v.isEmpty) return 'La contraseña es obligatoria';
    if (v.length < 8) return 'Debe tener al menos 8 caracteres';
    if (!RegExp(r'(?=.*[A-ZÁÉÍÓÚÑ])').hasMatch(v)) return 'Debe contener al menos una mayúscula';
    if (!RegExp(r'(?=.*[0-9])').hasMatch(v)) return 'Debe contener al menos un dígito';
    if (v.contains(' ')) return 'No debe contener espacios';
    return null;
  }

  String? _validarConfirmPassword(String v) {
    if (v.isEmpty) return 'Confirma tu contraseña';
    if (v != _passwordController.text) return 'Las contraseñas no coinciden';
    return null;
  }

  Widget _buildPasswordChecklist() {
    final hasText = _passwordController.text.isNotEmpty;
    return Padding(
      padding: const EdgeInsets.only(left: 4, top: 4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _checkItem('Mínimo 8 caracteres', hasText && _passHasMinLength),
          _checkItem('Al menos una mayúscula', hasText && _passHasUppercase),
          _checkItem('Al menos un número', hasText && _passHasDigit),
          _checkItem('Sin espacios', hasText && _passNoSpaces),
        ],
      ),
    );
  }

  Widget _checkItem(String text, bool met) {
    final color = met ? const Color(0xFF4CAF50) : appTextDim;
    return Padding(
      padding: const EdgeInsets.only(bottom: 2),
      child: Row(
        mainAxisSize: MainAxisSize.max,
        children: [
          Icon(
            met ? Icons.check_circle : Icons.radio_button_unchecked,
            size: 14,
            color: color,
          ),
          const SizedBox(width: 6),
          Text(text, style: TextStyle(color: color, fontSize: 11.5)),
        ],
      ),
    );
  }

  Future<void> _onCrearCuenta() async {
    setState(() {
      _nombreTouched = true;
      _apellidoTouched = true;
      _correoTouched = true;
      _passwordTouched = true;
      _confirmPasswordTouched = true;
    });

    final nombreErr   = _validarNombre(_nombreController.text);
    final apellidoErr = _validarApellido(_apellidoController.text);
    final correoErr   = _validarCorreo(_correoController.text);
    final passErr     = _validarPassword(_passwordController.text);
    final confirmErr  = _validarConfirmPassword(_confirmPasswordController.text);

    setState(() {
      _nombreError = nombreErr;
      _apellidoError = apellidoErr;
      _correoError = correoErr;
      _passwordError = passErr;
      _confirmPasswordError = confirmErr;
    });

    if (nombreErr != null || apellidoErr != null || correoErr != null ||
        passErr != null || confirmErr != null) {
      return;
    }
    if (!_acceptTerms) {
      _showSnack('Acepta los Términos y Condiciones');
      return;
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
              AppField(
                controller: _nombreController,
                hint: 'Tu nombre',
                icon: Icons.person_outline,
                errorText: _nombreTouched ? _nombreError : null,
                inputFormatters: _nameFormatters,
                textCapitalization: TextCapitalization.words,
              ),
              SizedBox(height: sp),
              const AppLabel(text: 'Apellido'),
              AppField(
                controller: _apellidoController,
                hint: 'Tu apellido',
                icon: Icons.person_outline,
                errorText: _apellidoTouched ? _apellidoError : null,
                inputFormatters: _nameFormatters,
                textCapitalization: TextCapitalization.words,
              ),
              SizedBox(height: sp),
              const AppLabel(text: 'Correo electrónico'),
              AppField(
                controller: _correoController,
                hint: 'ejemplo@correo.com',
                icon: Icons.mail_outline,
                keyboardType: TextInputType.emailAddress,
                errorText: _correoTouched ? _correoError : null,
              ),
              SizedBox(height: sp),
              const AppLabel(text: 'Contraseña'),
              AppField(
                controller: _passwordController,
                focusNode: _passwordFocusNode,
                hint: '••••••••••',
                icon: Icons.lock_outline,
                obscure: _obscurePassword,
                suffixIcon: IconButton(
                  icon: Icon(_obscurePassword ? Icons.visibility_off_outlined : Icons.visibility_outlined,
                      color: Colors.white, size: 20),
                  onPressed: () => setState(() => _obscurePassword = !_obscurePassword),
                ),
                errorText: _passwordTouched ? _passwordError : null,
              ),
              if (_passwordFocused) _buildPasswordChecklist(),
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
                errorText: _confirmPasswordTouched ? _confirmPasswordError : null,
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
                              onTap: () async {
                                final accepted = await context.pushNamed<bool>('terms-screen');
                                if (!mounted) return;
                                setState(() => _acceptTerms = accepted == true);
                              },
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

class _LetterOnlyFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    final filtered = newValue.text.replaceAll(RegExp(r'[^a-zA-ZáéíóúÁÉÍÓÚñÑ ]'), '');
    final words = filtered.split(' ');
    final capitalized = words.map((w) {
      if (w.isEmpty) return w;
      return w[0].toUpperCase() + w.substring(1).toLowerCase();
    }).join(' ');
    if (capitalized == newValue.text) return newValue;
    return newValue.copyWith(
      text: capitalized,
      selection: TextSelection.collapsed(offset: capitalized.length),
    );
  }
}
