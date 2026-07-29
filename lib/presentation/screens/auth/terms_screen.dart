import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:frutilupii/presentation/resources/colors/color.dart';
import 'package:frutilupii/presentation/resources/styles/app_styles.dart';

class TermsScreen extends StatelessWidget {
  static const name = 'terms-screen';
  const TermsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: appBg,
      appBar: AppBar(
        backgroundColor: appBg,


        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => context.go('/profile'),
        ),
        title: const Text(
          'Términos y Condiciones',
          style: AppStyles.screenTitle,
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                '1. Aceptación de los Términos',
                style: TextStyle(
                  color: appPrimary,
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
              const Text(
                'Al crear una cuenta en Cine Rank, aceptas cumplir con estos términos y condiciones. '
                'Si no estás de acuerdo, no debes usar la aplicación.',
                style: AppStyles.screenSubtitle,
              ),
              const SizedBox(height: 24),
              const Text(
                '2. Uso de la Cuenta',
                style: TextStyle(
                  color: appPrimary,
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
              const Text(
                'Eres responsable de mantener la confidencialidad de tu contraseña y de todas las actividades '
                'que ocurran bajo tu cuenta. Debes notificarnos inmediatamente sobre cualquier uso no autorizado.',
                style: AppStyles.screenSubtitle,
              ),
              const SizedBox(height: 24),
              const Text(
                '3. Privacidad',
                style: TextStyle(
                  color: appPrimary,
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
              const Text(
                'Respetamos tu privacidad. Los datos que proporciones serán utilizados únicamente para '
                'mejorar tu experiencia en la plataforma y no serán compartidos con terceros sin tu consentimiento.',
                style: AppStyles.screenSubtitle,
              ),
              const SizedBox(height: 24),
              const Text(
                '4. Responsabilidad',
                style: TextStyle(
                  color: appPrimary,
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
              const Text(
                'Cine Rank no se hace responsable por daños directos o indirectos derivados del uso '
                'de la aplicación. El servicio se proporciona "tal cual" sin garantías de ningún tipo.',
                style: AppStyles.screenSubtitle,
              ),
              const SizedBox(height: 24),
              const Text(
                '5. Modificaciones',
                style: TextStyle(
                  color: appPrimary,
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
              const Text(
                'Nos reservamos el derecho de modificar estos términos en cualquier momento. '
                'Los cambios serán notificados a través de la aplicación.',
                style: AppStyles.screenSubtitle,
              ),
              const SizedBox(height: 32),
              const Center(
                child: Text(
                  'Este es un proyecto escolar con fines educativos',
                  style: TextStyle(color: Color.fromARGB(255, 249, 249, 249), fontSize: 14, fontStyle: FontStyle.italic),
                ),
              ),
              const SizedBox(height: 32),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () => context.go('/profile'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: appPrimary,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: const Text(
                    'Aceptar Términos y Condiciones',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                child: OutlinedButton(
                  onPressed: () => context.go('/profile'),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: Colors.white,
                    side: const BorderSide(color: Colors.white38),
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: const Text(
                    'Rechazar',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
                  ),
                ),
              ),
              const SizedBox(height: 16),
            ],
          ),
        ),
      ),
    );
  }
}