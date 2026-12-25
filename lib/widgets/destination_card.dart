import 'package:flutter/material.dart';

import '../models/destination.dart';
import '../state/app_state.dart';
import '../theme/app_theme.dart';
import 'destination_artwork.dart';
import 'score_badge.dart';

class CarouselDestinationCard extends StatelessWidget {
  final Destination destination;
  final VoidCallback onTap;

  const CarouselDestinationCard({
    super.key,
    required this.destination,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final appState = AppScope.of(context);
    final score = destination.scoreForMonth(appState.selectedMonth);
    final tempC = destination.tempForMonth(appState.selectedMonth);
    final saved = appState.isSaved(destination.id);

    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 252,
        height: 204,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(AppRadii.card),
          boxShadow: AppShadows.card,
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(AppRadii.card),
          child: Stack(
            fit: StackFit.expand,
            children: [
              DestinationArtwork(
                scene: destination.scene,
                imageUrl: destination.imageUrlForMonth(appState.selectedMonth),
                showUnavailableIndicator: appState.hasPhotoLoadError,
              ),
              DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      Colors.black.withValues(alpha: 0.22),
                      Colors.transparent,
                      const Color(0xFF061E27).withValues(alpha: 0.92),
                    ],
                    stops: const [0.0, 0.42, 1.0],
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        ScoreBadge(score: score),
                        Material(
                          color: const Color(0xE6173B45),
                          shape: const CircleBorder(),
                          child: InkWell(
                            customBorder: const CircleBorder(),
                            onTap: () => appState.toggleSaved(destination.id),
                            child: Padding(
                              padding: const EdgeInsets.all(8),
                              child: Icon(
                                saved ? Icons.favorite : Icons.favorite_border,
                                size: 18,
                                color: saved ? AppColors.amber : Colors.white,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const Spacer(),
                    Text(
                      destination.name,
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w800,
                        color: Colors.white,
                        letterSpacing: -0.3,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            '${destination.state} · ${appState.formatTemp(tempC)}',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w500,
                              color: Color(0xFFE3F1ED),
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 9,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(AppRadii.pill),
                          ),
                          child: Text(
                            'Best in ${destination.bestMonth}',
                            style: const TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w800,
                              color: AppColors.teal,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class DestinationRowCard extends StatelessWidget {
  final Destination destination;
  final VoidCallback onTap;
  final Widget? trailing;

  const DestinationRowCard({
    super.key,
    required this.destination,
    required this.onTap,
    this.trailing,
  });

  @override
  Widget build(BuildContext context) {
    final appState = AppScope.of(context);
    final score = destination.scoreForMonth(appState.selectedMonth);
    final tempC = destination.tempForMonth(appState.selectedMonth);

    return Material(
      color: AppColors.surface,
      borderRadius: BorderRadius.circular(AppRadii.card),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppRadii.card),
        child: Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(AppRadii.card),
            border: Border.all(color: AppColors.line),
            boxShadow: AppShadows.card,
          ),
          child: Row(
            children: [
              DestinationArtwork(
                scene: destination.scene,
                imageUrl: destination.imageUrlForMonth(appState.selectedMonth),
                width: 56,
                height: 56,
                borderRadius: BorderRadius.circular(AppRadii.control),
                showUnavailableIndicator: appState.hasPhotoLoadError,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      destination.name,
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w800,
                        color: AppColors.ink,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      '${destination.state} · Best ${destination.bestMonth} · ${appState.formatTemp(tempC)}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                        color: AppColors.muted,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 10),
              trailing ?? ScoreBadge(score: score, showIcon: false),
            ],
          ),
        ),
      ),
    );
  }
}
