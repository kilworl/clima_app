import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../common/providers.dart';
import '../../data/models/weather_day.dart';
import '../../../../core/l10n/app_localizations.dart';

class CurrentWeatherCard extends ConsumerWidget {
  final WeatherDay day;

  const CurrentWeatherCard({super.key, required this.day});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final tempRatio = (day.temp / day.tempMax).clamp(0.0, 1.0);
    final mode = ref.watch(themeModeProvider);
    final isDay = mode == 'day';
    final isNight = mode == 'night';
    final topColor = isDay ? Colors.white : (isNight ? Colors.black : const Color(0xFF1E3C72));
    final bottomColor = isDay ? Colors.white : (isNight ? Colors.black : const Color(0xFF2A5298));
    final textColor = isDay ? Colors.black : Colors.white;

    return SizedBox(
      height: 420, // <= Altura fija para evitar colapso
      child: Container(
        margin: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [topColor, bottomColor],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
          borderRadius: BorderRadius.circular(28),
          boxShadow: const [
            BoxShadow(
              color: Colors.black26,
              blurRadius: 20,
              offset: Offset(0, 12),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(28),
          child: Stack(
            children: [
              // Lluvia animada si aplica
              if (_isRainy()) const _RainOverlay(),

              Padding(
                padding: const EdgeInsets.all(22),

                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      context.today,
                      style: theme.textTheme.titleLarge!.copyWith(
                        color: textColor,
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                      ),
                    ),

                    const SizedBox(height: 22),

                    // Círculo animado tipo AccuWeather
                    LayoutBuilder(
                      builder: (context, constraints) {
                        final double size = (constraints.maxWidth * 0.35)
                            .clamp(80.0, 120.0)
                            .toDouble();
                        return SizedBox(
                          height: size,
                          width: size,
                          child: Stack(
                            alignment: Alignment.center,
                            children: [
                              // Halo suave
                              Container(
                                width: size,
                                height: size,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  boxShadow: [
                                    BoxShadow(
                                      color: Colors.white.withOpacity(0.15),
                                      blurRadius: 55,
                                      spreadRadius: 5,
                                    ),
                                  ],
                                ),
                              ),

                              // Anillo multicolor animado
                              TweenAnimationBuilder<double>(
                                tween: Tween(begin: 0, end: tempRatio),
                                duration: const Duration(milliseconds: 1600),
                                curve: Curves.easeOutCubic,
                                builder: (_, value, __) {
                                  return CustomPaint(
                                    size: Size(size * 0.92, size * 0.92),
                                    painter: _RadialArcPainter(progress: value),
                                  );
                                },
                              ),

                              // Icono + Temperatura
                              FittedBox(
                                fit: BoxFit.scaleDown,
                                child: Column(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Icon(
                                      _weatherIcon(),
                                      size: size * 0.42,
                                      color: textColor,
                                    ),
                                    const SizedBox(height: 6),
                                    AnimatedDefaultTextStyle(
                                      duration: const Duration(milliseconds: 300),
                                      style: theme.textTheme.displayLarge!.copyWith(
                                        color: textColor,
                                        fontWeight: FontWeight.bold,
                                        fontSize: size * 0.33,
                                      ),
                                      child: Text(
                                        '${day.temp.toStringAsFixed(0)}°C',
                                        key: ValueKey(day.temp.toStringAsFixed(0)),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        );
                      },
                    ),

                    const SizedBox(height: 12),
                    Align(
                      alignment: Alignment.center,
                      child: Text(
                        '${context.feelsLike} ${day.feelsLike?.toStringAsFixed(0) ?? "-"}°C',
                        style: TextStyle(
                          color: isDay ? Colors.black54 : Colors.white70,
                          fontSize: 16,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        textAlign: TextAlign.center,
                        softWrap: false,
                      ),
                    ),
                    const SizedBox(height: 16),

                    // Indicadores inferiores
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceAround,
                      children: [
                        _miniInfo(Icons.water_drop, '${day.humidity}%', textColor),
                        _miniInfo(
                          Icons.air,
                          '${day.windSpeed?.toStringAsFixed(1)} km/h',
                          textColor,
                        ),
                        _miniInfo(
                          Icons.thermostat,
                          'Max ${day.tempMax}° / Min ${day.tempMin}°',
                          textColor,
                        ),
                      ],
                    ),

                    const SizedBox(height: 12),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ---------------------------
  //  ICONO SEGÚN CLIMA
  // ---------------------------
  IconData _weatherIcon() {
    final d = (day.icon ?? day.description).toLowerCase();
    if (d.contains("storm") || d.contains("thunder")) return Icons.thunderstorm;
    if (d.contains("rain")) return Icons.water_drop;
    if (d.contains("snow")) return Icons.ac_unit;
    if (d.contains("cloud")) return Icons.cloud;
    return Icons.wb_sunny;
  }

  bool _isRainy() {
    final d = (day.icon ?? day.description).toLowerCase();
    return d.contains('rain') || d.contains('storm');
  }

  Widget _miniInfo(IconData icon, String text, Color textColor) {
    return Column(
      children: [
        Icon(icon, color: textColor, size: 22),
        const SizedBox(height: 4),
        Text(
          text,
          style: TextStyle(
            color: textColor,
            fontSize: 13,
            fontWeight: FontWeight.w300,
          ),
        ),
      ],
    );
  }
}

//
// -------------------------------------------------------------------------
// PINTOR DEL ARCO RADIAL MULTICOLOR (ANILLO TIPO ACCUWEATHER)
// -------------------------------------------------------------------------
class _RadialArcPainter extends CustomPainter {
  final double progress;

  _RadialArcPainter({required this.progress});

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;

    final gradient = SweepGradient(
      colors: const [
        Colors.blueAccent,
        Colors.cyanAccent,
        Colors.yellowAccent,
        Colors.orangeAccent,
        Colors.redAccent,
      ],
      stops: const [0.0, 0.25, 0.50, 0.75, 1.0],
    );

    final paint = Paint()
      ..shader = gradient.createShader(rect)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 14
      ..strokeCap = StrokeCap.round;

    // Ángulo del arco según temperatura
    final sweep = 2 * pi * progress;

    canvas.drawArc(
      Rect.fromLTWH(0, 0, size.width, size.height),
      -pi / 2,
      sweep,
      false,
      paint,
    );
  }

  @override
  bool shouldRepaint(_RadialArcPainter oldDelegate) =>
      oldDelegate.progress != progress;
}

//
// -------------------------------------------------------------------------
// LLUVIA ANIMADA SIN PAQUETES
// -------------------------------------------------------------------------
class _RainOverlay extends StatefulWidget {
  const _RainOverlay();

  @override
  State<_RainOverlay> createState() => _RainOverlayState();
}

class _RainOverlayState extends State<_RainOverlay>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  final List<_Drop> drops = List.generate(40, (_) => _Drop());

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (_, __) {
        return CustomPaint(
          painter: _RainPainter(drops, _controller.value),
          size: Size.infinite,
        );
      },
    );
  }
}

class _Drop {
  double x = Random().nextDouble();
  double y = Random().nextDouble();
  double length = 0.08 + Random().nextDouble() * 0.1;
  double speed = 0.5 + Random().nextDouble() * 1.5;
}

class _RainPainter extends CustomPainter {
  final List<_Drop> drops;
  final double progress;

  _RainPainter(this.drops, this.progress);

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.white.withOpacity(0.25)
      ..strokeWidth = 2
      ..strokeCap = StrokeCap.round;

    for (var drop in drops) {
      final startY = (drop.y + progress * drop.speed) % 1;
      final endY = startY + drop.length;

      canvas.drawLine(
        Offset(drop.x * size.width, startY * size.height),
        Offset(drop.x * size.width, endY * size.height),
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(_) => true;
}
