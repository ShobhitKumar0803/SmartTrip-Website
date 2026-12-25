import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../models/destination.dart';
import '../state/app_state.dart';
import '../theme/app_theme.dart';
import 'brand_mark.dart';

class HistoricalWeatherChart extends StatefulWidget {
  final List<MonthlyWeatherPoint> history;
  final String highlightMonth;

  const HistoricalWeatherChart({
    super.key,
    required this.history,
    required this.highlightMonth,
  });

  @override
  State<HistoricalWeatherChart> createState() => _HistoricalWeatherChartState();
}

class _HistoricalWeatherChartState extends State<HistoricalWeatherChart> {
  int? _selectedIndex;

  int get _activeIndex {
    if (_selectedIndex != null) {
      return _selectedIndex!;
    }
    final found = widget.history.indexWhere(
      (p) => p.month == widget.highlightMonth,
    );
    return found >= 0 ? found : 0;
  }

  void _selectAtOffset(double localX, double chartWidth) {
    if (widget.history.isEmpty || chartWidth <= 0) {
      return;
    }
    final step = chartWidth / widget.history.length;
    final index = (localX / step).floor().clamp(0, widget.history.length - 1);
    setState(() {
      _selectedIndex = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    final appState = AppScope.of(context);
    final activePoint = widget.history[_activeIndex];

    return SurfacePanel(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Historical weather',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w800,
                        color: AppColors.ink,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '8-year averages · Tap a month',
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                            fontSize: 12,
                          ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                decoration: BoxDecoration(
                  color: AppColors.mint,
                  borderRadius: BorderRadius.circular(AppRadii.pill),
                ),
                child: Text(
                  '${activePoint.month}: ${appState.formatTemp(activePoint.avgTempC)} · ${activePoint.rainfallMm} mm',
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: AppColors.teal,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          LayoutBuilder(
            builder: (context, constraints) {
              const chartHeight = 132.0;
              return GestureDetector(
                onTapDown: (details) => _selectAtOffset(
                  details.localPosition.dx,
                  constraints.maxWidth,
                ),
                onHorizontalDragUpdate: (details) => _selectAtOffset(
                  details.localPosition.dx,
                  constraints.maxWidth,
                ),
                child: Column(
                  children: [
                    SizedBox(
                      width: constraints.maxWidth,
                      height: chartHeight,
                      child: CustomPaint(
                        painter: _WeatherChartPainter(
                          history: widget.history,
                          activeIndex: _activeIndex,
                        ),
                      ),
                    ),
                    const SizedBox(height: 6),
                    Row(
                      children: List.generate(widget.history.length, (i) {
                        final isSelected = i == _activeIndex;
                        return Expanded(
                          child: InkWell(
                            onTap: () {
                              setState(() {
                                _selectedIndex = i;
                              });
                            },
                            child: Text(
                              widget.history[i].month.substring(0, 1),
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: isSelected
                                    ? FontWeight.w800
                                    : FontWeight.w600,
                                color: isSelected
                                    ? AppColors.teal
                                    : AppColors.muted,
                              ),
                            ),
                          ),
                        );
                      }),
                    ),
                  ],
                ),
              );
            },
          ),
          const SizedBox(height: 12),
          const Row(
            children: [
              _LegendDot(color: AppColors.teal, label: 'Avg temperature', isLine: true),
              SizedBox(width: 16),
              _LegendDot(color: AppColors.chartRain, label: 'Rainfall (mm)', isLine: false),
            ],
          ),
        ],
      ),
    );
  }
}

class _LegendDot extends StatelessWidget {
  final Color color;
  final String label;
  final bool isLine;

  const _LegendDot({
    required this.color,
    required this.label,
    required this.isLine,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 12,
          height: isLine ? 3 : 10,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(3),
          ),
        ),
        const SizedBox(width: 6),
        Text(
          label,
          style: const TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w600,
            color: AppColors.muted,
          ),
        ),
      ],
    );
  }
}

class _WeatherChartPainter extends CustomPainter {
  final List<MonthlyWeatherPoint> history;
  final int activeIndex;

  const _WeatherChartPainter({
    required this.history,
    required this.activeIndex,
  });

  @override
  void paint(Canvas canvas, Size size) {
    if (history.isEmpty) {
      return;
    }

    const topPad = 14.0;
    const bottomPad = 6.0;
    final plotHeight = size.height - topPad - bottomPad;

    final gridPaint = Paint()
      ..color = AppColors.chartGrid
      ..strokeWidth = 1;
    for (var i = 0; i <= 3; i++) {
      final y = topPad + (plotHeight / 3) * i;
      canvas.drawLine(Offset(0, y), Offset(size.width, y), gridPaint);
    }

    final maxRain = math.max(
      100,
      history.map((e) => e.rainfallMm).reduce(math.max),
    );
    final minTemp = history.map((e) => e.avgTempC).reduce(math.min) - 3;
    final maxTemp = history.map((e) => e.avgTempC).reduce(math.max) + 3;
    final tempSpan = math.max(1, maxTemp - minTemp);

    final slotWidth = size.width / history.length;
    final barWidth = (slotWidth * 0.48).clamp(8.0, 18.0);

    for (var i = 0; i < history.length; i++) {
      final point = history[i];
      final centerX = slotWidth * i + slotWidth / 2;
      final rainRatio = (point.rainfallMm / maxRain).clamp(0.0, 1.0);
      final barHeight = math.max(4.0, rainRatio * (plotHeight * 0.85));

      final barRect = RRect.fromRectAndCorners(
        Rect.fromLTWH(
          centerX - barWidth / 2,
          topPad + plotHeight - barHeight,
          barWidth,
          barHeight,
        ),
        topLeft: const Radius.circular(4),
        topRight: const Radius.circular(4),
      );
      canvas.drawRRect(
        barRect,
        Paint()
          ..color = i == activeIndex
              ? AppColors.teal.withValues(alpha: 0.35)
              : AppColors.chartRain,
      );
    }

    final linePath = Path();
    final points = <Offset>[];
    for (var i = 0; i < history.length; i++) {
      final centerX = slotWidth * i + slotWidth / 2;
      final tempNorm = (history[i].avgTempC - minTemp) / tempSpan;
      final y = topPad + plotHeight - (tempNorm * plotHeight * 0.88) - 4;
      final offset = Offset(centerX, y);
      points.add(offset);
      if (i == 0) {
        linePath.moveTo(offset.dx, offset.dy);
      } else {
        linePath.lineTo(offset.dx, offset.dy);
      }
    }

    canvas.drawPath(
      linePath,
      Paint()
        ..color = AppColors.teal
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.4
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round,
    );

    for (var i = 0; i < points.length; i++) {
      final pt = points[i];
      final isActive = i == activeIndex;
      if (isActive) {
        canvas.drawCircle(
          pt,
          7,
          Paint()..color = AppColors.amber.withValues(alpha: 0.3),
        );
      }
      canvas.drawCircle(
        pt,
        isActive ? 4.5 : 3.2,
        Paint()..color = isActive ? AppColors.amber : AppColors.teal,
      );
      canvas.drawCircle(
        pt,
        1.6,
        Paint()..color = Colors.white,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _WeatherChartPainter oldDelegate) {
    return oldDelegate.activeIndex != activeIndex ||
        oldDelegate.history != history;
  }
}
