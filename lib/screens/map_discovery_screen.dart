import 'package:flutter/material.dart';

import '../state/app_state.dart';
import '../theme/app_theme.dart';
import '../widgets/destination_card.dart';
import '../widgets/score_badge.dart';
import 'destination_detail_screen.dart';

class MapDiscoveryScreen extends StatefulWidget {
  final String? initialSelectedId;

  const MapDiscoveryScreen({
    super.key,
    this.initialSelectedId,
  });

  @override
  State<MapDiscoveryScreen> createState() => _MapDiscoveryScreenState();
}

class _MapDiscoveryScreenState extends State<MapDiscoveryScreen> {
  final TextEditingController _searchController = TextEditingController();
  String _mapQuery = '';
  late String _selectedId;

  @override
  void initState() {
    super.initState();
    _selectedId = widget.initialSelectedId ?? 'manali';
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final appState = AppScope.of(context);
    final visible = appState.allDestinations.where((d) {
      if (_mapQuery.trim().isEmpty) {
        return true;
      }
      final q = _mapQuery.trim().toLowerCase();
      return d.name.toLowerCase().contains(q) ||
          d.state.toLowerCase().contains(q);
    }).toList();

    final selectedDestination = visible.isEmpty
        ? appState.destinationById(_selectedId)
        : visible.firstWhere(
            (d) => d.id == _selectedId,
            orElse: () => visible.first,
          );

    final orderedPins = [
      ...visible.where((d) => d.id != selectedDestination.id),
      ...visible.where((d) => d.id == selectedDestination.id),
    ];

    return Scaffold(
      backgroundColor: AppColors.mapCanvas,
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 10, 16, 10),
              child: Row(
                children: [
                  IconButton(
                    onPressed: () => Navigator.of(context).pop(),
                    style: IconButton.styleFrom(
                      backgroundColor: AppColors.surface,
                      foregroundColor: AppColors.teal,
                      side: const BorderSide(color: AppColors.line),
                    ),
                    icon: const Icon(Icons.arrow_back, size: 20),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: TextField(
                      controller: _searchController,
                      onChanged: (value) {
                        setState(() {
                          _mapQuery = value;
                        });
                      },
                      decoration: InputDecoration(
                        hintText: 'Search destinations on map...',
                        prefixIcon: const Icon(
                          Icons.search,
                          size: 20,
                          color: AppColors.muted,
                        ),
                        suffixIcon: _mapQuery.isNotEmpty
                            ? IconButton(
                                onPressed: () {
                                  _searchController.clear();
                                  setState(() {
                                    _mapQuery = '';
                                  });
                                },
                                icon: const Icon(Icons.close, size: 18),
                              )
                            : null,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: LayoutBuilder(
                builder: (context, constraints) {
                  return Stack(
                    children: [
                      Positioned.fill(
                        child: CustomPaint(
                          painter: _IndiaMapPainter(),
                        ),
                      ),
                      ...orderedPins.map((destination) {
                        final score =
                            destination.scoreForMonth(appState.selectedMonth);
                        final style = ScoreStyle.fromScore(score);
                        final isSelected =
                            destination.id == selectedDestination.id;
                        final left =
                            (constraints.maxWidth * destination.mapX) - 20;
                        final top =
                            (constraints.maxHeight * destination.mapY) - 20;

                        return Positioned(
                          left: left.clamp(6.0, constraints.maxWidth - 54),
                          top: top.clamp(6.0, constraints.maxHeight - 58),
                          child: GestureDetector(
                            onTap: () {
                              setState(() {
                                _selectedId = destination.id;
                              });
                            },
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                AnimatedContainer(
                                  duration: const Duration(milliseconds: 160),
                                  width: isSelected ? 42 : 36,
                                  height: isSelected ? 42 : 36,
                                  decoration: BoxDecoration(
                                    color: style.ring,
                                    shape: BoxShape.circle,
                                    border: Border.all(
                                      color: isSelected
                                          ? AppColors.teal
                                          : Colors.white,
                                      width: isSelected ? 3 : 2,
                                    ),
                                    boxShadow: const [
                                      BoxShadow(
                                        color: Color(0x330F4C5C),
                                        blurRadius: 8,
                                        offset: Offset(0, 3),
                                      ),
                                    ],
                                  ),
                                  alignment: Alignment.center,
                                  child: Text(
                                    '$score',
                                    style: TextStyle(
                                      fontSize: isSelected ? 12 : 11,
                                      fontWeight: FontWeight.w800,
                                      color: Colors.white,
                                    ),
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 6,
                                    vertical: 2,
                                  ),
                                  decoration: BoxDecoration(
                                    color: isSelected
                                        ? AppColors.teal
                                        : Colors.white.withValues(alpha: 0.94),
                                    borderRadius: BorderRadius.circular(
                                      AppRadii.pill,
                                    ),
                                  ),
                                  child: Text(
                                    destination.name,
                                    style: TextStyle(
                                      fontSize: 10,
                                      fontWeight: FontWeight.w700,
                                      color: isSelected
                                          ? Colors.white
                                          : AppColors.ink,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        );
                      }),
                    ],
                  );
                },
              ),
            ),
            Container(
              padding: const EdgeInsets.fromLTRB(16, 10, 16, 14),
              decoration: const BoxDecoration(
                color: AppColors.paper,
                border: Border(top: BorderSide(color: AppColors.line)),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      _LegendPill(
                        color: AppColors.goodRing,
                        label: 'Good (80+)',
                      ),
                      SizedBox(width: 12),
                      _LegendPill(
                        color: AppColors.moderateRing,
                        label: 'Moderate (72–79)',
                      ),
                      SizedBox(width: 12),
                      _LegendPill(
                        color: AppColors.avoidRing,
                        label: 'Avoid (<72)',
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  DestinationRowCard(
                    destination: selectedDestination,
                    onTap: () {
                      Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (_) => DestinationDetailScreen(
                            destinationId: selectedDestination.id,
                          ),
                        ),
                      );
                    },
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _LegendPill extends StatelessWidget {
  final Color color;
  final String label;

  const _LegendPill({
    required this.color,
    required this.label,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 10,
          height: 10,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 5),
        Text(
          label,
          style: const TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.w700,
            color: AppColors.muted,
          ),
        ),
      ],
    );
  }
}

class _IndiaMapPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final gridPaint = Paint()
      ..color = AppColors.mapGrid
      ..strokeWidth = 1;

    const spacing = 32.0;
    for (var x = 0.0; x < size.width; x += spacing) {
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), gridPaint);
    }
    for (var y = 0.0; y < size.height; y += spacing) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), gridPaint);
    }

    final w = size.width;
    final h = size.height;
    final india = Path()
      ..moveTo(w * 0.42, h * 0.07)
      ..lineTo(w * 0.50, h * 0.11)
      ..lineTo(w * 0.52, h * 0.19)
      ..lineTo(w * 0.60, h * 0.25)
      ..lineTo(w * 0.72, h * 0.27)
      ..lineTo(w * 0.84, h * 0.23)
      ..lineTo(w * 0.90, h * 0.30)
      ..lineTo(w * 0.84, h * 0.39)
      ..lineTo(w * 0.72, h * 0.37)
      ..lineTo(w * 0.66, h * 0.48)
      ..lineTo(w * 0.56, h * 0.60)
      ..lineTo(w * 0.49, h * 0.75)
      ..lineTo(w * 0.43, h * 0.91)
      ..lineTo(w * 0.36, h * 0.82)
      ..lineTo(w * 0.32, h * 0.66)
      ..lineTo(w * 0.26, h * 0.52)
      ..lineTo(w * 0.18, h * 0.49)
      ..lineTo(w * 0.24, h * 0.41)
      ..lineTo(w * 0.22, h * 0.34)
      ..lineTo(w * 0.32, h * 0.26)
      ..lineTo(w * 0.36, h * 0.15)
      ..close();

    canvas.drawPath(india, Paint()..color = AppColors.mapLand);
    canvas.drawPath(
      india,
      Paint()
        ..color = AppColors.mapStroke
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2,
    );

    final islands = Path()
      ..addOval(Rect.fromCircle(center: Offset(w * 0.87, h * 0.80), radius: 7))
      ..addOval(Rect.fromCircle(center: Offset(w * 0.88, h * 0.86), radius: 8));
    canvas.drawPath(islands, Paint()..color = AppColors.mapLand);
    canvas.drawPath(
      islands,
      Paint()
        ..color = AppColors.mapStroke
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.6,
    );

    final dividerPaint = Paint()
      ..color = AppColors.mapDash
      ..strokeWidth = 1.2
      ..style = PaintingStyle.stroke;
    canvas.drawLine(
      Offset(w * 0.28, h * 0.47),
      Offset(w * 0.63, h * 0.45),
      dividerPaint,
    );
    canvas.drawLine(
      Offset(w * 0.46, h * 0.22),
      Offset(w * 0.44, h * 0.72),
      dividerPaint,
    );

    final textPainter = TextPainter(
      text: const TextSpan(
        text: 'INDIA',
        style: TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.w800,
          letterSpacing: 6,
          color: AppColors.mapLabel,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    textPainter.paint(
      canvas,
      Offset(w * 0.48 - textPainter.width / 2, h * 0.50),
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
