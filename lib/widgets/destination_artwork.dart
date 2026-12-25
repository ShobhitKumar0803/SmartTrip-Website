import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';

import '../models/destination.dart';

class DestinationArtwork extends StatefulWidget {
  final ArtworkScene scene;
  final String? imageUrl;
  final double? width;
  final double? height;
  final BorderRadius? borderRadius;
  final bool showUnavailableIndicator;

  const DestinationArtwork({
    super.key,
    required this.scene,
    this.imageUrl,
    this.width,
    this.height,
    this.borderRadius,
    this.showUnavailableIndicator = false,
  });

  @override
  State<DestinationArtwork> createState() => _DestinationArtworkState();
}

class _DestinationArtworkState extends State<DestinationArtwork> {
  bool _networkFailed = false;
  String? _loggedFailureUrl;

  @override
  void didUpdateWidget(covariant DestinationArtwork oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.imageUrl != widget.imageUrl) {
      _networkFailed = false;
      _loggedFailureUrl = null;
    }
  }

  void _recordNetworkFailure(String url, Object error) {
    if (_loggedFailureUrl == url) {
      return;
    }
    _loggedFailureUrl = url;
    debugPrint('DestinationArtwork CachedNetworkImage error for $url: $error');
    if (mounted) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted && !_networkFailed) {
          setState(() {
            _networkFailed = true;
          });
        }
      });
    }
  }

  int? _resolveMemCacheDimension(double? logicalSize, int fallbackMax) {
    if (logicalSize == null || !logicalSize.isFinite || logicalSize <= 0) {
      return fallbackMax;
    }
    return (logicalSize * 2.5).round().clamp(110, 900);
  }

  @override
  Widget build(BuildContext context) {
    final fallback = CustomPaint(
      size: Size(
        widget.width ?? double.infinity,
        widget.height ?? double.infinity,
      ),
      painter: _ScenePainter(scene: widget.scene),
    );

    final url = widget.imageUrl?.trim();
    Widget content = fallback;
    if (url != null && url.isNotEmpty) {
      final memW = _resolveMemCacheDimension(widget.width, 900);
      final memH = _resolveMemCacheDimension(widget.height, 600);
      content = CachedNetworkImage(
        imageUrl: url,
        cacheKey: url,
        width: widget.width ?? double.infinity,
        height: widget.height ?? double.infinity,
        fit: BoxFit.cover,
        memCacheWidth: memW,
        memCacheHeight: memH,
        maxWidthDiskCache: 900,
        maxHeightDiskCache: 700,
        fadeInDuration: const Duration(milliseconds: 220),
        fadeOutDuration: const Duration(milliseconds: 120),
        httpHeaders: const {
          'User-Agent': 'SmartTripIndiaApp/1.0 (https://smarttrip.in)',
        },
        placeholder: (context, _) => fallback,
        errorWidget: (context, failedUrl, error) {
          _recordNetworkFailure(failedUrl, error);
          return fallback;
        },
        errorListener: (error) => _recordNetworkFailure(url, error),
      );
    }

    final showIndicator = _networkFailed ||
        ((url == null || url.isEmpty) && widget.showUnavailableIndicator);

    if (showIndicator) {
      final isCompact = (widget.width != null && widget.width! < 90) ||
          (widget.height != null && widget.height! < 90);
      content = Stack(
        fit: StackFit.passthrough,
        children: [
          content,
          Positioned(
            right: isCompact ? 4 : 8,
            bottom: isCompact ? 4 : 8,
            child: Tooltip(
              message: _networkFailed
                  ? 'Photo load failed; showing offline artwork'
                  : 'Photo API unavailable; showing offline artwork',
              child: Container(
                padding: EdgeInsets.symmetric(
                  horizontal: isCompact ? 4 : 7,
                  vertical: isCompact ? 3 : 4,
                ),
                decoration: BoxDecoration(
                  color: Colors.black.withValues(alpha: 0.45),
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      _networkFailed
                          ? Icons.broken_image_outlined
                          : Icons.cloud_off_outlined,
                      size: isCompact ? 10 : 12,
                      color: Colors.white.withValues(alpha: 0.92),
                    ),
                    if (!isCompact) ...[
                      const SizedBox(width: 4),
                      Text(
                        _networkFailed ? 'Img err' : 'Offline art',
                        style: TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.w700,
                          color: Colors.white.withValues(alpha: 0.92),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ),
        ],
      );
    }

    if (widget.width != null || widget.height != null) {
      content = SizedBox(
        width: widget.width,
        height: widget.height,
        child: content,
      );
    }

    if (widget.borderRadius != null) {
      return ClipRRect(
        borderRadius: widget.borderRadius!,
        child: content,
      );
    }
    return content;
  }
}

class _ScenePainter extends CustomPainter {
  final ArtworkScene scene;

  const _ScenePainter({required this.scene});

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    final palette = _paletteFor(scene);

    final skyPaint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [palette.skyTop, palette.skyBottom],
      ).createShader(rect);
    canvas.drawRect(rect, skyPaint);

    final sunCenter = Offset(size.width * 0.74, size.height * 0.28);
    canvas.drawCircle(
      sunCenter,
      size.shortestSide * 0.14,
      Paint()..color = palette.sun.withValues(alpha: 0.9),
    );
    canvas.drawCircle(
      sunCenter,
      size.shortestSide * 0.22,
      Paint()..color = palette.sun.withValues(alpha: 0.22),
    );

    switch (scene) {
      case ArtworkScene.himalaya:
      case ArtworkScene.ladakhPass:
      case ArtworkScene.toyTrainHills:
        _paintMountains(canvas, size, palette, snowy: true);
      case ArtworkScene.teaHills:
      case ArtworkScene.coffeeMist:
        _paintRollingHills(canvas, size, palette);
      case ArtworkScene.lakePalace:
      case ArtworkScene.pinkFort:
        _paintPalaceLake(canvas, size, palette);
      case ArtworkScene.beachPalms:
      case ArtworkScene.islandLagoon:
        _paintCoast(canvas, size, palette);
      case ArtworkScene.riverBridge:
        _paintRiverValley(canvas, size, palette);
      case ArtworkScene.backwaters:
        _paintBackwaters(canvas, size, palette);
    }
  }

  void _paintMountains(
    Canvas canvas,
    Size size,
    _ScenePalette palette, {
    required bool snowy,
  }) {
    final farPath = Path()
      ..moveTo(0, size.height * 0.64)
      ..lineTo(size.width * 0.22, size.height * 0.34)
      ..lineTo(size.width * 0.45, size.height * 0.56)
      ..lineTo(size.width * 0.70, size.height * 0.26)
      ..lineTo(size.width, size.height * 0.55)
      ..lineTo(size.width, size.height)
      ..lineTo(0, size.height)
      ..close();
    canvas.drawPath(farPath, Paint()..color = palette.farLayer);

    if (snowy) {
      final snowCap = Path()
        ..moveTo(size.width * 0.70, size.height * 0.26)
        ..lineTo(size.width * 0.61, size.height * 0.37)
        ..lineTo(size.width * 0.67, size.height * 0.35)
        ..lineTo(size.width * 0.72, size.height * 0.39)
        ..lineTo(size.width * 0.79, size.height * 0.35)
        ..close();
      canvas.drawPath(
        snowCap,
        Paint()..color = Colors.white.withValues(alpha: 0.78),
      );
    }

    final nearPath = Path()
      ..moveTo(0, size.height * 0.76)
      ..lineTo(size.width * 0.28, size.height * 0.48)
      ..lineTo(size.width * 0.58, size.height * 0.72)
      ..lineTo(size.width * 0.86, size.height * 0.52)
      ..lineTo(size.width, size.height * 0.68)
      ..lineTo(size.width, size.height)
      ..lineTo(0, size.height)
      ..close();
    canvas.drawPath(nearPath, Paint()..color = palette.nearLayer);
  }

  void _paintRollingHills(
    Canvas canvas,
    Size size,
    _ScenePalette palette,
  ) {
    final back = Path()
      ..moveTo(0, size.height * 0.58)
      ..quadraticBezierTo(
        size.width * 0.28,
        size.height * 0.40,
        size.width * 0.60,
        size.height * 0.56,
      )
      ..quadraticBezierTo(
        size.width * 0.82,
        size.height * 0.66,
        size.width,
        size.height * 0.48,
      )
      ..lineTo(size.width, size.height)
      ..lineTo(0, size.height)
      ..close();
    canvas.drawPath(back, Paint()..color = palette.farLayer);

    final front = Path()
      ..moveTo(0, size.height * 0.74)
      ..quadraticBezierTo(
        size.width * 0.36,
        size.height * 0.56,
        size.width * 0.74,
        size.height * 0.74,
      )
      ..quadraticBezierTo(
        size.width * 0.90,
        size.height * 0.82,
        size.width,
        size.height * 0.68,
      )
      ..lineTo(size.width, size.height)
      ..lineTo(0, size.height)
      ..close();
    canvas.drawPath(front, Paint()..color = palette.nearLayer);

    canvas.drawRect(
      Rect.fromLTWH(0, size.height * 0.60, size.width, size.height * 0.08),
      Paint()..color = Colors.white.withValues(alpha: 0.14),
    );
  }

  void _paintPalaceLake(
    Canvas canvas,
    Size size,
    _ScenePalette palette,
  ) {
    final ridge = Path()
      ..moveTo(0, size.height * 0.56)
      ..lineTo(size.width * 0.30, size.height * 0.44)
      ..lineTo(size.width * 0.68, size.height * 0.52)
      ..lineTo(size.width, size.height * 0.42)
      ..lineTo(size.width, size.height)
      ..lineTo(0, size.height)
      ..close();
    canvas.drawPath(ridge, Paint()..color = palette.farLayer);

    final baseY = size.height * 0.66;
    final palacePaint = Paint()..color = palette.nearLayer;
    canvas.drawRect(
      Rect.fromLTWH(
        size.width * 0.16,
        baseY - size.height * 0.15,
        size.width * 0.42,
        size.height * 0.15,
      ),
      palacePaint,
    );
    canvas.drawCircle(
      Offset(size.width * 0.28, baseY - size.height * 0.16),
      size.shortestSide * 0.08,
      palacePaint,
    );
    canvas.drawCircle(
      Offset(size.width * 0.44, baseY - size.height * 0.18),
      size.shortestSide * 0.09,
      palacePaint,
    );

    final waterRect = Rect.fromLTWH(0, baseY, size.width, size.height - baseY);
    canvas.drawRect(
      waterRect,
      Paint()
        ..shader = LinearGradient(
          colors: [
            palette.water.withValues(alpha: 0.9),
            palette.nearLayer.withValues(alpha: 0.95),
          ],
        ).createShader(waterRect),
    );
  }

  void _paintCoast(
    Canvas canvas,
    Size size,
    _ScenePalette palette,
  ) {
    final seaRect = Rect.fromLTWH(
      0,
      size.height * 0.54,
      size.width,
      size.height * 0.46,
    );
    canvas.drawRect(seaRect, Paint()..color = palette.water);

    final beach = Path()
      ..moveTo(0, size.height * 0.72)
      ..quadraticBezierTo(
        size.width * 0.45,
        size.height * 0.66,
        size.width,
        size.height * 0.84,
      )
      ..lineTo(size.width, size.height)
      ..lineTo(0, size.height)
      ..close();
    canvas.drawPath(beach, Paint()..color = palette.nearLayer);

    final trunkPaint = Paint()
      ..color = const Color(0xFF143C47)
      ..strokeWidth = (size.shortestSide * 0.032).clamp(2.0, 5.0)
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;
    final palmBase = Offset(size.width * 0.22, size.height * 0.82);
    final palmTop = Offset(size.width * 0.29, size.height * 0.46);
    final trunk = Path()
      ..moveTo(palmBase.dx, palmBase.dy)
      ..quadraticBezierTo(
        size.width * 0.23,
        size.height * 0.62,
        palmTop.dx,
        palmTop.dy,
      );
    canvas.drawPath(trunk, trunkPaint);

    final frondPaint = Paint()
      ..color = const Color(0xFF155B47)
      ..strokeWidth = (size.shortestSide * 0.025).clamp(1.6, 4.0)
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;
    for (final delta in const [
      Offset(-0.14, -0.04),
      Offset(-0.10, 0.07),
      Offset(0.14, -0.03),
      Offset(0.12, 0.08),
    ]) {
      canvas.drawLine(
        palmTop,
        Offset(
          palmTop.dx + size.width * delta.dx,
          palmTop.dy + size.height * delta.dy,
        ),
        frondPaint,
      );
    }
  }

  void _paintRiverValley(
    Canvas canvas,
    Size size,
    _ScenePalette palette,
  ) {
    _paintMountains(canvas, size, palette, snowy: false);
    final river = Path()
      ..moveTo(size.width * 0.44, size.height * 0.54)
      ..quadraticBezierTo(
        size.width * 0.56,
        size.height * 0.72,
        size.width * 0.34,
        size.height,
      )
      ..lineTo(size.width * 0.72, size.height)
      ..quadraticBezierTo(
        size.width * 0.64,
        size.height * 0.72,
        size.width * 0.54,
        size.height * 0.54,
      )
      ..close();
    canvas.drawPath(river, Paint()..color = palette.water);
  }

  void _paintBackwaters(
    Canvas canvas,
    Size size,
    _ScenePalette palette,
  ) {
    final water = Rect.fromLTWH(
      0,
      size.height * 0.52,
      size.width,
      size.height * 0.48,
    );
    canvas.drawRect(water, Paint()..color = palette.water);

    final bank = Path()
      ..moveTo(0, size.height * 0.44)
      ..quadraticBezierTo(
        size.width * 0.5,
        size.height * 0.54,
        size.width,
        size.height * 0.46,
      )
      ..lineTo(size.width, size.height * 0.58)
      ..lineTo(0, size.height * 0.58)
      ..close();
    canvas.drawPath(bank, Paint()..color = palette.farLayer);

    final boat = Path()
      ..moveTo(size.width * 0.28, size.height * 0.76)
      ..lineTo(size.width * 0.68, size.height * 0.76)
      ..lineTo(size.width * 0.62, size.height * 0.84)
      ..lineTo(size.width * 0.33, size.height * 0.84)
      ..close();
    canvas.drawPath(boat, Paint()..color = palette.nearLayer);

    final cabin = RRect.fromRectAndRadius(
      Rect.fromLTWH(
        size.width * 0.38,
        size.height * 0.66,
        size.width * 0.20,
        size.height * 0.11,
      ),
      const Radius.circular(6),
    );
    canvas.drawRRect(cabin, Paint()..color = palette.sun.withValues(alpha: 0.9));
  }

  _ScenePalette _paletteFor(ArtworkScene scene) {
    switch (scene) {
      case ArtworkScene.himalaya:
        return const _ScenePalette(
          skyTop: Color(0xFF0F4C5C),
          skyBottom: Color(0xFF5FA8A5),
          sun: Color(0xFFF4A261),
          farLayer: Color(0xFF286675),
          nearLayer: Color(0xFF0B3540),
          water: Color(0xFF3A8A94),
        );
      case ArtworkScene.lakePalace:
        return const _ScenePalette(
          skyTop: Color(0xFF1F5869),
          skyBottom: Color(0xFFE7A977),
          sun: Color(0xFFFFD394),
          farLayer: Color(0xFF396D7A),
          nearLayer: Color(0xFF173D4A),
          water: Color(0xFF428492),
        );
      case ArtworkScene.beachPalms:
        return const _ScenePalette(
          skyTop: Color(0xFF176174),
          skyBottom: Color(0xFFF4A261),
          sun: Color(0xFFFFDF9B),
          farLayer: Color(0xFF1E7E8C),
          nearLayer: Color(0xFFE8C89B),
          water: Color(0xFF207E8C),
        );
      case ArtworkScene.teaHills:
        return const _ScenePalette(
          skyTop: Color(0xFF16525E),
          skyBottom: Color(0xFF8CC4B6),
          sun: Color(0xFFF7D59C),
          farLayer: Color(0xFF2B7A67),
          nearLayer: Color(0xFF155B47),
          water: Color(0xFF2F8A7B),
        );
      case ArtworkScene.pinkFort:
        return const _ScenePalette(
          skyTop: Color(0xFF275063),
          skyBottom: Color(0xFFEC9B6E),
          sun: Color(0xFFFFDDA1),
          farLayer: Color(0xFF7B5754),
          nearLayer: Color(0xFF51383D),
          water: Color(0xFF3D6F7D),
        );
      case ArtworkScene.ladakhPass:
        return const _ScenePalette(
          skyTop: Color(0xFF0C3C52),
          skyBottom: Color(0xFF7AC5D6),
          sun: Color(0xFFFFE5A3),
          farLayer: Color(0xFF4F7785),
          nearLayer: Color(0xFF1C4352),
          water: Color(0xFF26829B),
        );
      case ArtworkScene.riverBridge:
        return const _ScenePalette(
          skyTop: Color(0xFF104A56),
          skyBottom: Color(0xFF89C5B9),
          sun: Color(0xFFF4B678),
          farLayer: Color(0xFF2B6F6C),
          nearLayer: Color(0xFF134442),
          water: Color(0xFF4FB3AE),
        );
      case ArtworkScene.coffeeMist:
        return const _ScenePalette(
          skyTop: Color(0xFF184D53),
          skyBottom: Color(0xFFA7D2C5),
          sun: Color(0xFFF6C687),
          farLayer: Color(0xFF2D6D62),
          nearLayer: Color(0xFF14423C),
          water: Color(0xFF3A8479),
        );
      case ArtworkScene.toyTrainHills:
        return const _ScenePalette(
          skyTop: Color(0xFF174F60),
          skyBottom: Color(0xFF9AC9C2),
          sun: Color(0xFFF5B77E),
          farLayer: Color(0xFF346F76),
          nearLayer: Color(0xFF144048),
          water: Color(0xFF47888E),
        );
      case ArtworkScene.islandLagoon:
        return const _ScenePalette(
          skyTop: Color(0xFF0E5A6C),
          skyBottom: Color(0xFF8AE0D6),
          sun: Color(0xFFFFE39C),
          farLayer: Color(0xFF178994),
          nearLayer: Color(0xFFF1DAB0),
          water: Color(0xFF1CA2AA),
        );
      case ArtworkScene.backwaters:
        return const _ScenePalette(
          skyTop: Color(0xFF154E5A),
          skyBottom: Color(0xFFEAB282),
          sun: Color(0xFFFFD898),
          farLayer: Color(0xFF1E6655),
          nearLayer: Color(0xFF1A3A40),
          water: Color(0xFF2D767D),
        );
    }
  }

  @override
  bool shouldRepaint(covariant _ScenePainter oldDelegate) {
    return oldDelegate.scene != scene;
  }
}

class _ScenePalette {
  final Color skyTop;
  final Color skyBottom;
  final Color sun;
  final Color farLayer;
  final Color nearLayer;
  final Color water;

  const _ScenePalette({
    required this.skyTop,
    required this.skyBottom,
    required this.sun,
    required this.farLayer,
    required this.nearLayer,
    required this.water,
  });
}
