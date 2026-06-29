import 'package:flutter/material.dart';
import 'package:frutilupii/presentation/resources/colors/color.dart';

class TermsScreen extends StatelessWidget {
  static const name = 'terms-screen';
  const TermsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: appBg,
      appBar: AppBar(
        backgroundColor: appBg,
        title: const Text('Términos y Condiciones',
            style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Navigator.of(context).pop(),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('1. Aceptación de los Términos',
                style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            const Text(
              'Al crear una cuenta en Frutilupii, aceptas cumplir con estos términos y condiciones. '
              'Si no estás de acuerdo con alguna parte, no debes usar nuestros servicios.',
              style: TextStyle(color: appTextMuted, fontSize: 14, height: 1.5),
            ),
            const SizedBox(height: 24),
            const Text('2. Descripción del Servicio',
                style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            const Text(
              'Frutilupii es una aplicación de calificación y descubrimiento de películas. '
              'Los usuarios pueden explorar películas, leer reseñas, crear listas de favoritos y compartir sus opiniones.',
              style: TextStyle(color: appTextMuted, fontSize: 14, height: 1.5),
            ),
            const SizedBox(height: 24),
            const Text('3. Registro y Cuenta',
                style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            const Text(
              'Para acceder a ciertas funciones debes crear una cuenta. Eres responsable de mantener la confidencialidad '
              'de tu contraseña y de todas las actividades que ocurran bajo tu cuenta.',
              style: TextStyle(color: appTextMuted, fontSize: 14, height: 1.5),
            ),
            const SizedBox(height: 24),
            const Text('4. Privacidad',
                style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            const Text(
              'Tu privacidad es importante. Recopilamos información básica como nombre y correo electrónico para '
              'personalizar tu experiencia. No compartimos tus datos personales con terceros sin tu consentimiento.',
              style: TextStyle(color: appTextMuted, fontSize: 14, height: 1.5),
            ),
            const SizedBox(height: 24),
            const Text('5. Uso Aceptable',
                style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            const Text(
              'Aceptas no utilizar la aplicación para actividades ilegales, acosar a otros usuarios, '
              'o publicar contenido ofensivo. Nos reservamos el derecho de suspender cuentas que violen estas reglas.',
              style: TextStyle(color: appTextMuted, fontSize: 14, height: 1.5),
            ),
            const SizedBox(height: 24),
            const Text('6. Propiedad Intelectual',
                style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            const Text(
              'Los datos de películas son proporcionados por The Movie Database (TMDB). '
              'Las marcas y nombres comerciales pertenecen a sus respectivos dueños.',
              style: TextStyle(color: appTextMuted, fontSize: 14, height: 1.5),
            ),
            const SizedBox(height: 24),
            const Text('7. Modificaciones',
                style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            const Text(
              'Podemos actualizar estos términos en cualquier momento. Te notificaremos sobre cambios importantes '
              'a través de la aplicación o por correo electrónico.',
              style: TextStyle(color: appTextMuted, fontSize: 14, height: 1.5),
            ),
            const SizedBox(height: 24),
            const Text('8. Contacto',
                style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            const Text(
              'Si tienes preguntas sobre estos términos, contáctanos a través de los medios proporcionados en la aplicación.',
              style: TextStyle(color: appTextMuted, fontSize: 14, height: 1.5),
            ),
            const SizedBox(height: 32),
          ],
        ),
      ),
    );
  }
}
