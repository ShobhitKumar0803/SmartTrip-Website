import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../data/mock_data.dart';
import '../models/destination.dart';
import '../state/app_state.dart';
import '../theme/app_theme.dart';
import '../widgets/advisories_sheet.dart';
import '../widgets/brand_mark.dart';
import '../widgets/destination_artwork.dart';
import '../widgets/score_badge.dart';
import '../widgets/weather_chart.dart';
import 'map_discovery_screen.dart';

class DestinationDetailScreen extends StatelessWidget {
  final String destinationId;

  const DestinationDetailScreen({
    super.key,
    required this.destinationId,
  });

  void _showAddToTripSheet(BuildContext context, Destination destination) {
    final appState = AppScope.of(context);
    var selectedMonth = appState.selectedMonth ?? destination.bestMonth;
    var days = 4;
    final noteController = TextEditingController();

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (sheetContext) {
        return StatefulBuilder(
          builder: (context, setSheetState) {
            return Padding(
              padding: EdgeInsets.only(
                bottom: MediaQuery.of(context).viewInsets.bottom,
              ),
              child: Container(
                decoration: const BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.vertical(
                    top: Radius.circular(AppRadii.hero),
                  ),
                ),
                padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
                child: SafeArea(
                  top: false,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Center(
                        child: Container(
                          width: 44,
                          height: 4,
                          decoration: BoxDecoration(
                            color: AppColors.dragHandle,
                            borderRadius: BorderRadius.circular(AppRadii.pill),
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),
                      Text(
                        'Plan trip to ${destination.name}',
                        style: Theme.of(context).textTheme.headlineSmall,
                      ),
                      const SizedBox(height: 14),
                      Row(
                        children: [
                          Expanded(
                            child: DropdownButtonFormField<String>(
                              initialValue: selectedMonth,
                              decoration: const InputDecoration(
                                labelText: 'Travel month',
                              ),
                              items: MockData.months
                                  .map(
                                    (m) => DropdownMenuItem(
                                      value: m,
                                      child: Text(m),
                                    ),
                                  )
                                  .toList(),
                              onChanged: (value) {
                                if (value != null) {
                                  setSheetState(() => selectedMonth = value);
                                }
                              },
                            ),
                          ),
                          const SizedBox(width: 12),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 6,
                            ),
                            decoration: BoxDecoration(
                              color: AppColors.paper,
                              borderRadius: BorderRadius.circular(
                                AppRadii.control,
                              ),
                              border: Border.all(color: AppColors.line),
                            ),
                            child: Row(
                              children: [
                                IconButton(
                                  onPressed: days > 1
                                      ? () => setSheetState(() => days--)
                                      : null,
                                  icon: const Icon(Icons.remove, size: 18),
                                ),
                                Text(
                                  '$days d',
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w800,
                                    color: AppColors.ink,
                                  ),
                                ),
                                IconButton(
                                  onPressed: days < 14
                                      ? () => setSheetState(() => days++)
                                      : null,
                                  icon: const Icon(Icons.add, size: 18),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      TextField(
                        controller: noteController,
                        decoration: const InputDecoration(
                          labelText: 'Trip note (optional)',
                          hintText: 'E.g. Book sunrise cab or lakeside stay',
                        ),
                      ),
                      const SizedBox(height: 16),
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton(
                          onPressed: () {
                            appState.addTrip(
                              destination: destination,
                              month: selectedMonth,
                              daysCount: days,
                              note: noteController.text,
                            );
                            Navigator.of(sheetContext).pop();
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text(
                                  '${destination.name} added to Planned Trips',
                                ),
                                behavior: SnackBarBehavior.floating,
                              ),
                            );
                          },
                          child: const Text('Save to Planned Trips'),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final appState = AppScope.of(context);
    final destination = appState.destinationById(destinationId);
    final score = destination.scoreForMonth(appState.selectedMonth);
    final tempC = destination.tempForMonth(appState.selectedMonth);
    final saved = appState.isSaved(destination.id);

    return Scaffold(
      backgroundColor: AppColors.paper,
      body: Column(
        children: [
          Expanded(
            child: CustomScrollView(
              slivers: [
                SliverAppBar(
                  expandedHeight: 232,
                  pinned: true,
                  automaticallyImplyLeading: false,
                  backgroundColor: AppColors.teal,
                  surfaceTintColor: Colors.transparent,
                  systemOverlayStyle: SystemUiOverlayStyle.light,
                  leadingWidth: 64,
                  leading: Padding(
                    padding: const EdgeInsets.only(left: 16, top: 6, bottom: 6),
                    child: _CircleOverlayButton(
                      key: const Key('detail_back_button'),
                      icon: Icons.arrow_back,
                      onTap: () => Navigator.of(context).pop(),
                    ),
                  ),
                  actions: [
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 6),
                      child: _CircleOverlayButton(
                        icon: Icons.map_outlined,
                        onTap: () {
                          Navigator.of(context).push(
                            MaterialPageRoute<void>(
                              builder: (_) => MapDiscoveryScreen(
                                initialSelectedId: destination.id,
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                    const SizedBox(width: 8),
                    Padding(
                      padding: const EdgeInsets.only(
                        right: 16,
                        top: 6,
                        bottom: 6,
                      ),
                      child: _CircleOverlayButton(
                        key: const Key('detail_save_button'),
                        icon: saved ? Icons.favorite : Icons.favorite_border,
                        iconColor: saved ? AppColors.amber : AppColors.teal,
                        onTap: () => appState.toggleSaved(destination.id),
                      ),
                    ),
                  ],
                  flexibleSpace: FlexibleSpaceBar(
                    background: Stack(
                      fit: StackFit.expand,
                      children: [
                        DestinationArtwork(
                          scene: destination.scene,
                          imageUrl: destination.imageUrlForMonth(
                            appState.selectedMonth,
                          ),
                          showUnavailableIndicator: appState.hasPhotoLoadError,
                        ),
                        DecoratedBox(
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              begin: Alignment.topCenter,
                              end: Alignment.bottomCenter,
                              colors: [
                                Colors.black.withValues(alpha: 0.32),
                                Colors.transparent,
                                const Color(0xFF082B36).withValues(alpha: 0.88),
                              ],
                            ),
                          ),
                        ),
                        Positioned(
                          left: 20,
                          right: 20,
                          bottom: 24,
                          child: Text(
                            '${destination.state.toUpperCase()}, INDIA',
                            style: const TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                              letterSpacing: 1.4,
                              color: AppColors.splashSubtitle,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                SliverToBoxAdapter(
                  child: Container(
                    decoration: const BoxDecoration(
                      color: AppColors.paper,
                    ),
                    padding: const EdgeInsets.fromLTRB(20, 20, 20, 20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    destination.name,
                                    style: Theme.of(context)
                                        .textTheme
                                        .displaySmall,
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    '${destination.categories.first} escape · Best ${destination.bestDatesWindow}',
                                    style: const TextStyle(
                                      fontSize: 13,
                                      fontWeight: FontWeight.w600,
                                      color: AppColors.muted,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: 12),
                            SuitabilityRing(score: score),
                          ],
                        ),
                        const SizedBox(height: 12),
                        Text(
                          destination.description,
                          style: Theme.of(context).textTheme.bodyMedium,
                        ),
                        const SizedBox(height: 16),
                        SurfacePanel(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 14,
                          ),
                          child: IntrinsicHeight(
                            child: Row(
                              children: [
                                _StatCell(
                                  label: 'Avg temp',
                                  value: appState.formatTemp(tempC),
                                ),
                                const VerticalDivider(),
                                _StatCell(
                                  label: 'Rain risk',
                                  value: destination.rainRisk,
                                ),
                                const VerticalDivider(),
                                _StatCell(
                                  label: 'Crowds',
                                  value: destination.crowdLevel,
                                ),
                                const VerticalDivider(),
                                _StatCell(
                                  label: 'Budget',
                                  value: appState.formatBudget(
                                    destination.idealBudgetInr,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(height: 16),
                        SurfacePanel(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'Suitability breakdown',
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w800,
                                  color: AppColors.ink,
                                ),
                              ),
                              const SizedBox(height: 12),
                              _BreakdownBar(
                                label: 'Weather Comfort',
                                score: destination.breakdown.weatherComfort,
                              ),
                              const SizedBox(height: 10),
                              _BreakdownBar(
                                label: 'Crowd Level',
                                score: destination.breakdown.crowdLevel,
                              ),
                              const SizedBox(height: 10),
                              _BreakdownBar(
                                label: 'Event Activity',
                                score: destination.breakdown.eventActivity,
                              ),
                              const SizedBox(height: 10),
                              _BreakdownBar(
                                label: 'Budget Fit',
                                score: destination.breakdown.budgetFit,
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 16),
                        HistoricalWeatherChart(
                          history: destination.monthlyHistory,
                          highlightMonth:
                              appState.selectedMonth ?? destination.bestMonth,
                        ),
                        const SizedBox(height: 16),
                        Row(
                          children: [
                            Text(
                              '7-day forecast',
                              style: Theme.of(context).textTheme.titleMedium,
                            ),
                            const SizedBox(width: 8),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 3,
                              ),
                              decoration: BoxDecoration(
                                color: AppColors.mint,
                                borderRadius:
                                    BorderRadius.circular(AppRadii.pill),
                              ),
                              child: const Text(
                                'Sample',
                                style: TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.teal,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        SizedBox(
                          height: 98,
                          child: ListView.separated(
                            scrollDirection: Axis.horizontal,
                            itemCount: destination.forecast.length,
                            separatorBuilder: (_, _) =>
                                const SizedBox(width: 8),
                            itemBuilder: (context, index) {
                              final day = destination.forecast[index];
                              final isToday = index == 0;
                              return Container(
                                width: 74,
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 8,
                                  vertical: 10,
                                ),
                                decoration: BoxDecoration(
                                  color: isToday
                                      ? AppColors.mint
                                      : AppColors.surface,
                                  borderRadius: BorderRadius.circular(
                                    AppRadii.control,
                                  ),
                                  border: Border.all(
                                    color: isToday
                                        ? AppColors.teal
                                        : AppColors.line,
                                  ),
                                ),
                                child: Column(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    Text(
                                      day.dayLabel,
                                      style: TextStyle(
                                        fontSize: 12,
                                        fontWeight: FontWeight.w700,
                                        color: isToday
                                            ? AppColors.teal
                                            : AppColors.muted,
                                      ),
                                    ),
                                    Icon(
                                      day.isSunny
                                          ? Icons.wb_sunny_outlined
                                          : Icons.cloud_outlined,
                                      size: 20,
                                      color: day.isSunny
                                          ? AppColors.amber
                                          : AppColors.teal,
                                    ),
                                    Text(
                                      appState.formatShortTemp(day.tempC),
                                      style: const TextStyle(
                                        fontSize: 14,
                                        fontWeight: FontWeight.w800,
                                        color: AppColors.ink,
                                      ),
                                    ),
                                  ],
                                ),
                              );
                            },
                          ),
                        ),
                        const SizedBox(height: 16),
                        SurfacePanel(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'Local festivals & events',
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w800,
                                  color: AppColors.ink,
                                ),
                              ),
                              const SizedBox(height: 10),
                              ...destination.festivals.map(
                                (event) => Padding(
                                  padding: const EdgeInsets.only(bottom: 8),
                                  child: Row(
                                    children: [
                                      const Icon(
                                        Icons.celebration_outlined,
                                        size: 16,
                                        color: AppColors.teal,
                                      ),
                                      const SizedBox(width: 8),
                                      Expanded(
                                        child: Text(
                                          event,
                                          style: const TextStyle(
                                            fontSize: 13,
                                            fontWeight: FontWeight.w600,
                                            color: AppColors.ink,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 12),
                        InkWell(
                          onTap: () => showAdvisoriesSheet(context),
                          borderRadius: BorderRadius.circular(AppRadii.card),
                          child: Container(
                            padding: const EdgeInsets.all(14),
                            decoration: BoxDecoration(
                              color: AppColors.moderateBg,
                              borderRadius: BorderRadius.circular(AppRadii.card),
                              border: Border.all(
                                color: AppColors.amber.withValues(alpha: 0.45),
                              ),
                            ),
                            child: Row(
                              children: [
                                const Icon(
                                  Icons.warning_amber_rounded,
                                  color: AppColors.moderateText,
                                  size: 22,
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        destination.advisoryText,
                                        style: const TextStyle(
                                          fontSize: 13,
                                          fontWeight: FontWeight.w700,
                                          color: AppColors.moderateText,
                                        ),
                                      ),
                                      const SizedBox(height: 2),
                                      const Text(
                                        'Check current travel advisories >',
                                        style: TextStyle(
                                          fontSize: 12,
                                          fontWeight: FontWeight.w800,
                                          color: AppColors.moderateText,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
            decoration: const BoxDecoration(
              color: AppColors.surface,
              border: Border(top: BorderSide(color: AppColors.line)),
            ),
            child: SafeArea(
              top: false,
              child: Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () {
                        appState.addToCompareAndOpen(destination.id);
                        Navigator.of(context).pop();
                      },
                      icon: const Icon(Icons.compare_arrows, size: 18),
                      label: const Text('Compare'),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: () =>
                          _showAddToTripSheet(context, destination),
                      icon: const Icon(Icons.add_circle_outline, size: 18),
                      label: const Text('Add to Trip'),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _CircleOverlayButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;
  final Color iconColor;

  const _CircleOverlayButton({
    super.key,
    required this.icon,
    required this.onTap,
    this.iconColor = AppColors.teal,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      shape: const CircleBorder(),
      elevation: 2,
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(10),
          child: Icon(icon, size: 20, color: iconColor),
        ),
      ),
    );
  }
}

class _StatCell extends StatelessWidget {
  final String label;
  final String value;

  const _StatCell({
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Column(
        children: [
          Text(
            label,
            style: const TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w600,
              color: AppColors.muted,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            value,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w800,
              color: AppColors.ink,
            ),
          ),
        ],
      ),
    );
  }
}

class _BreakdownBar extends StatelessWidget {
  final String label;
  final int score;

  const _BreakdownBar({
    required this.label,
    required this.score,
  });

  @override
  Widget build(BuildContext context) {
    final style = ScoreStyle.fromScore(score);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              label,
              style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: AppColors.ink,
              ),
            ),
            Text(
              '$score/100',
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w800,
                color: style.fg,
              ),
            ),
          ],
        ),
        const SizedBox(height: 5),
        ClipRRect(
          borderRadius: BorderRadius.circular(AppRadii.pill),
          child: LinearProgressIndicator(
            value: score / 100,
            minHeight: 7,
            backgroundColor: AppColors.ringTrack,
            valueColor: AlwaysStoppedAnimation<Color>(style.ring),
          ),
        ),
      ],
    );
  }
}
