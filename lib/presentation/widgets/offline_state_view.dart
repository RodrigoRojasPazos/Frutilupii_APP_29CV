import 'package:flutter/material.dart';
import 'package:frutilupii/presentation/resources/colors/color.dart';
import 'package:frutilupii/presentation/resources/styles/app_styles.dart';
import 'package:frutilupii/presentation/widgets/button_widget.dart';

class OfflineStateView extends StatelessWidget {
  final String title;
  final String message;
  final int? statusCode;
  final VoidCallback onRetry;
  final VoidCallback onSavedReviews;

  const OfflineStateView({
    super.key,
    required this.onRetry,
    required this.onSavedReviews,
    this.statusCode,
    this.title = '¡Oh no! Parece que no hay conexión.',
    this.message = 'No podemos cargar las últimas reseñas de películas sin internet. ¡Lo sentimos mucho!',
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      height: double.infinity,
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFF050820), appBg],
        ),
      ),
      child: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 420),
              child: Container(
                padding: const EdgeInsets.fromLTRB(24, 28, 24, 20),
                decoration: BoxDecoration(
                  color: const Color(0xFF171B36).withOpacity(0.96),
                  borderRadius: BorderRadius.circular(28),
                  border: Border.all(color: Colors.white.withOpacity(0.14), width: 1.2),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.35),
                      blurRadius: 28,
                      offset: const Offset(0, 18),
                    ),
                  ],
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: const [
                        Icon(Icons.movie_filter_outlined, color: appPrimary, size: 20),
                        SizedBox(width: 6),
                        Text(
                          'CineRank',
                          style: TextStyle(
                            color: appPrimary,
                            fontWeight: FontWeight.w700,
                            letterSpacing: 0.2,
                            fontSize: 16,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 18),
                    Text(
                      title,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 24,
                        height: 1.05,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      message,
                      textAlign: TextAlign.center,
                      style: AppStyles.screenSubtitle.copyWith(height: 1.35),
                    ),
                    const SizedBox(height: 22),
                    SizedBox(
                      height: 180,
                      child: Stack(
                        alignment: Alignment.center,
                        children: [
                          if (statusCode == 404)
                            _ErrorIllustration404()
                          else if (statusCode == 500)
                            _ErrorIllustration500()
                          else
                            _ErrorIllustrationOffline(),
                        ],
                      ),
                    ),
                    const SizedBox(height: 6),
                    AppButton(
                      label: 'Intentar de nuevo',
                      icon: Icons.refresh_rounded,
                      onPressed: onRetry,
                    ),
                    const SizedBox(height: 10),
                    TextButton(
                      onPressed: onSavedReviews,
                      child: const Text(
                        'Ir a Mis Reseñas Guardadas',
                        style: TextStyle(color: Colors.white, decoration: TextDecoration.underline),
                      ),
                    ),
                    TextButton(
                      onPressed: () {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('Revisa tu Wi-Fi o datos móviles y vuelve a intentarlo.')),
                        );
                      },
                      child: const Text(
                        'Ajustes de Conexión',
                        style: TextStyle(color: appTextLight, decoration: TextDecoration.underline),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _DecorDot extends StatelessWidget {
  final Color color;
  final double size;

  const _DecorDot({required this.color, required this.size});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: color,
        shape: BoxShape.circle,
        boxShadow: [
          BoxShadow(
            color: color.withOpacity(0.4),
            blurRadius: 8,
            spreadRadius: 1,
          ),
        ],
      ),
    );
  }
}

class _ErrorIllustrationOffline extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return _BaseIllustration(
      accent: appPrimary,
      child: const Icon(Icons.wifi_off_rounded, color: appPrimary, size: 42),
      extraCardIcon: Icons.movie_outlined,
      extraCardColor: const Color(0xFF3B4268),
    );
  }
}

class _ErrorIllustration404 extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return _BaseIllustration(
      accent: const Color(0xFF7C8CFF),
      child: Stack(
        alignment: Alignment.center,
        children: const [
          Icon(Icons.link_off_rounded, color: Color(0xFF7C8CFF), size: 38),
          Positioned(
            bottom: 16,
            child: Text(
              '404',
              style: TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w900,
                fontSize: 22,
                letterSpacing: 1.8,
              ),
            ),
          ),
        ],
      ),
      extraCardIcon: Icons.search_off_rounded,
      extraCardColor: const Color(0xFF6670B7),
      badgeText: 'NO ENCONTRADO',
      badgeColor: const Color(0xFF7C8CFF),
      showWarningBadge: true,
    );
  }
}

class _ErrorIllustration500 extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return _BaseIllustration(
      accent: const Color(0xFFFF7A59),
      child: const Icon(Icons.warning_amber_rounded, color: Color(0xFFFF7A59), size: 44),
      extraCardIcon: Icons.bolt_rounded,
      extraCardColor: const Color(0xFFB14C3A),
      badgeText: 'ERROR DEL SERVIDOR',
      badgeColor: const Color(0xFFFF7A59),
      showWarningBadge: true,
    );
  }
}

class _BaseIllustration extends StatelessWidget {
  final Color accent;
  final Widget child;
  final IconData extraCardIcon;
  final Color extraCardColor;
  final String? badgeText;
  final Color? badgeColor;
  final bool showWarningBadge;

  const _BaseIllustration({
    required this.accent,
    required this.child,
    required this.extraCardIcon,
    required this.extraCardColor,
    this.badgeText,
    this.badgeColor,
    this.showWarningBadge = false,
  });

  @override
  Widget build(BuildContext context) {
    return Stack(
      alignment: Alignment.center,
      children: [
        Container(
          width: 140,
          height: 140,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            gradient: RadialGradient(
              colors: [accent.withOpacity(0.3), accent.withOpacity(0.08), Colors.transparent],
              stops: const [0.0, 0.6, 1.0],
            ),
          ),
        ),
        Positioned(
          top: 8,
          left: 50,
          child: _DecorDot(color: accent.withOpacity(0.92), size: 10),
        ),
        Positioned(
          top: 30,
          right: 52,
          child: _DecorDot(color: Colors.white.withOpacity(0.7), size: 6),
        ),
        Positioned(
          bottom: 24,
          left: 60,
          child: _DecorDot(color: const Color(0xFFFF6B6B).withOpacity(0.92), size: 8),
        ),
        Container(
          width: 126,
          height: 126,
          decoration: BoxDecoration(
            color: const Color(0xFF22274A),
            shape: BoxShape.circle,
            border: Border.all(color: Colors.white.withOpacity(0.1)),
          ),
        ),
        Container(
          width: 94,
          height: 94,
          decoration: BoxDecoration(
            color: const Color(0xFF10152D),
            shape: BoxShape.circle,
            border: Border.all(color: accent.withOpacity(0.28), width: 1.2),
          ),
          child: child,
        ),
        Positioned(
          right: 10,
          bottom: 22,
          child: Transform.rotate(
            angle: -0.16,
            child: Container(
              width: 74,
              height: 54,
              decoration: BoxDecoration(
                color: const Color(0xFFF0F1F6),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: appTextDim.withOpacity(0.3)),
              ),
              child: Icon(extraCardIcon, color: extraCardColor, size: 24),
            ),
          ),
        ),
        if (showWarningBadge && badgeText != null)
          Positioned(
            top: 8,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
              decoration: BoxDecoration(
                color: (badgeColor ?? accent).withOpacity(0.18),
                borderRadius: BorderRadius.circular(999),
                border: Border.all(color: (badgeColor ?? accent).withOpacity(0.5)),
              ),
              child: Text(
                badgeText!,
                style: TextStyle(
                  color: badgeColor ?? accent,
                  fontSize: 10,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 1.1,
                ),
              ),
            ),
          ),
      ],
    );
  }
}