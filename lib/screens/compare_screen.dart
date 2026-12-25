import 'package:flutter/material.dart';

import '../data/mock_data.dart';
import '../models/destination.dart';
import '../state/app_state.dart';
import '../theme/app_theme.dart';
import '../widgets/brand_mark.dart';
import '../widgets/destination_artwork.dart';
import '../widgets/score_badge.dart';
import 'destination_detail_screen.dart';

class CompareScreen extends StatelessWidget {
  const CompareScreen({super.key});

  void _openPickerModal(BuildContext context, int slotIndex) {
    final appState = AppScope.of(context);
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (sheetContext) {
        return Container(
          constraints: BoxConstraints(
            maxHeight: MediaQuery.of(context).size.height * 0.72,
          ),
          decoration: const BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.vertical(
              top: Radius.circular(AppRadii.hero),
            ),
          ),
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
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
                'Choose destination ${slotIndex + 1}',
                style: Theme.of(context).textTheme.headlineSmall,
              ),
              const SizedBox(height: 12),
              Expanded(
                child: ListView.separated(
                  itemCount: appState.pickerDestinations.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 8),
                  itemBuilder: (context, index) {
                    final dest = appState.pickerDestinations[index];
                    final selected =
                        appState.compareIds[slotIndex] == dest.id;
                    return ListTile(
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(AppRadii.control),
                        side: BorderSide(
                          color: selected ? AppColors.teal : AppColors.line,
                        ),
                      ),
                      tileColor: selected ? AppColors.mint : AppColors.paper,
                      leading: DestinationArtwork(
                        scene: dest.scene,
                        imageUrl: dest.imageUrlForMonth(appState.compareMonth),
                        width: 44,
                        height: 44,
                        borderRadius: BorderRadius.circular(10),
                        showUnavailableIndicator: appState.hasPhotoLoadError,
                      ),
                      title: Text(
                        dest.name,
                        style: const TextStyle(
                          fontWeight: FontWeight.w800,
                          color: AppColors.ink,
                        ),
                      ),
                      subtitle: Text(
                        '${dest.state} · Best ${dest.bestMonth}',
                        style: const TextStyle(fontSize: 12),
                      ),
                      trailing: ScoreBadge(
                        score: dest.scoreForMonth(appState.compareMonth),
                        showIcon: false,
                      ),
                      onTap: () {
                        appState.setCompareSlot(slotIndex, dest.id);
                        Navigator.of(sheetContext).pop();
                      },
                    );
                  },
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final appState = AppScope.of(context);
    final selected = appState.compareDestinations;
    final recommended = appState.recommendedCompareDestination;
    final month = appState.compareMonth;

    return Scaffold(
      backgroundColor: AppColors.paper,
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 28),
          children: [
            Text(
              'Compare destinations',
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            const SizedBox(height: 4),
            Text(
              'See the weather & budget trade-offs before you book.',
              style: Theme.of(context).textTheme.bodyMedium,
            ),
            const SizedBox(height: 16),
            Row(
              children: List.generate(selected.length, (index) {
                final dest = selected[index];
                return Expanded(
                  child: Padding(
                    padding: EdgeInsets.only(
                      right: index == selected.length - 1 ? 0 : 10,
                    ),
                    child: _CompareSlotCard(
                      key: Key('compare_slot_$index'),
                      destination: dest,
                      score: dest.scoreForMonth(month),
                      month: month,
                      showUnavailableIndicator: appState.hasPhotoLoadError,
                      onPick: () => _openPickerModal(context, index),
                      onOpenDetail: () {
                        Navigator.of(context).push(
                          MaterialPageRoute<void>(
                            builder: (_) => DestinationDetailScreen(
                              destinationId: dest.id,
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                );
              }),
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                OutlinedButton.icon(
                  onPressed: appState.swapCompareSlots,
                  style: OutlinedButton.styleFrom(
                    minimumSize: const Size(0, 40),
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                  ),
                  icon: const Icon(Icons.swap_horiz, size: 18),
                  label: const Text('Swap'),
                ),
                if (selected.length < 3)
                  OutlinedButton.icon(
                    key: const Key('compare_add_place_button'),
                    onPressed: appState.addCompareSlot,
                    style: OutlinedButton.styleFrom(
                      minimumSize: const Size(0, 40),
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                    ),
                    icon: const Icon(Icons.add, size: 18),
                    label: const Text('Add 3rd'),
                  )
                else
                  OutlinedButton.icon(
                    onPressed: appState.removeThirdCompareSlot,
                    style: OutlinedButton.styleFrom(
                      minimumSize: const Size(0, 40),
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                    ),
                    icon: const Icon(Icons.remove, size: 18),
                    label: const Text('Remove 3rd'),
                  ),
                Container(
                  height: 40,
                  padding: const EdgeInsets.symmetric(horizontal: 10),
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    borderRadius: BorderRadius.circular(AppRadii.control),
                    border: Border.all(color: AppColors.line),
                  ),
                  alignment: Alignment.center,
                  child: DropdownButtonHideUnderline(
                    child: DropdownButton<String>(
                      value: month,
                      isDense: true,
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: AppColors.teal,
                      ),
                      items: MockData.months
                          .map(
                            (m) => DropdownMenuItem(
                              value: m,
                              child: Text('For $m'),
                            ),
                          )
                          .toList(),
                      onChanged: (value) {
                        if (value != null) {
                          appState.setCompareMonth(value);
                        }
                      },
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            SurfacePanel(
              padding: EdgeInsets.zero,
              child: ClipRRect(
                borderRadius: BorderRadius.circular(AppRadii.card),
                child: Column(
                  children: [
                    Container(
                      color: AppColors.mint,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 12,
                      ),
                      child: Row(
                        children: [
                          const SizedBox(
                            width: 96,
                            child: Text(
                              'Metric',
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w800,
                                color: AppColors.teal,
                              ),
                            ),
                          ),
                          ...selected.map(
                            (d) => Expanded(
                              child: Text(
                                d.name,
                                textAlign: TextAlign.center,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w800,
                                  color: AppColors.teal,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    _CompareRow(
                      label: 'Suitability',
                      values: selected
                          .map((d) => '${d.scoreForMonth(month)}/100')
                          .toList(),
                      highlightBestIndex: _maxScoreIndex(selected, month),
                    ),
                    const Divider(),
                    _CompareRow(
                      label: 'Avg temp',
                      values: selected
                          .map((d) => appState.formatTemp(d.tempForMonth(month)))
                          .toList(),
                    ),
                    const Divider(),
                    _CompareRow(
                      label: 'Rain risk',
                      values: selected.map((d) => d.rainRisk).toList(),
                    ),
                    const Divider(),
                    _CompareRow(
                      label: 'Ideal budget',
                      values: selected
                          .map((d) => appState.formatBudget(d.idealBudgetInr))
                          .toList(),
                    ),
                    const Divider(),
                    _CompareRow(
                      label: 'Crowd level',
                      values: selected.map((d) => d.crowdLevel).toList(),
                    ),
                    const Divider(),
                    _CompareRow(
                      label: 'Top event',
                      values: selected.map((d) => d.topEvent).toList(),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppColors.mint,
                borderRadius: BorderRadius.circular(AppRadii.card),
                border: Border.all(
                  color: AppColors.teal.withValues(alpha: 0.22),
                ),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: AppColors.teal,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: const Icon(
                      Icons.auto_awesome,
                      color: Colors.white,
                      size: 18,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Recommended Pick',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w800,
                            color: AppColors.teal,
                          ),
                        ),
                        const SizedBox(height: 3),
                        Text(
                          '${recommended.name} leads for $month (${recommended.scoreForMonth(month)}/100)',
                          style: const TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w800,
                            color: AppColors.ink,
                          ),
                        ),
                        const SizedBox(height: 3),
                        Text(
                          '${recommended.rainRisk} rain risk, ${recommended.crowdLevel.toLowerCase()} crowds, and ${recommended.topEvent}.',
                          style: const TextStyle(
                            fontSize: 13,
                            color: AppColors.muted,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  int _maxScoreIndex(List<Destination> list, String month) {
    var bestIdx = 0;
    var bestScore = -1;
    for (var i = 0; i < list.length; i++) {
      final score = list[i].scoreForMonth(month);
      if (score > bestScore) {
        bestScore = score;
        bestIdx = i;
      }
    }
    return bestIdx;
  }
}

class _CompareSlotCard extends StatelessWidget {
  final Destination destination;
  final int score;
  final String month;
  final bool showUnavailableIndicator;
  final VoidCallback onPick;
  final VoidCallback onOpenDetail;

  const _CompareSlotCard({
    super.key,
    required this.destination,
    required this.score,
    required this.month,
    this.showUnavailableIndicator = false,
    required this.onPick,
    required this.onOpenDetail,
  });

  @override
  Widget build(BuildContext context) {
    return SurfacePanel(
      padding: const EdgeInsets.all(10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          GestureDetector(
            onTap: onOpenDetail,
            child: ClipRRect(
              borderRadius: BorderRadius.circular(10),
              child: SizedBox(
                height: 76,
                width: double.infinity,
                child: DestinationArtwork(
                  scene: destination.scene,
                  imageUrl: destination.imageUrlForMonth(month),
                  showUnavailableIndicator: showUnavailableIndicator,
                ),
              ),
            ),
          ),
          const SizedBox(height: 8),
          InkWell(
            onTap: onPick,
            borderRadius: BorderRadius.circular(8),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    destination.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w800,
                      color: AppColors.ink,
                    ),
                  ),
                ),
                const Icon(
                  Icons.keyboard_arrow_down,
                  size: 18,
                  color: AppColors.teal,
                ),
              ],
            ),
          ),
          const SizedBox(height: 4),
          ScoreBadge(score: score, showIcon: false),
        ],
      ),
    );
  }
}

class _CompareRow extends StatelessWidget {
  final String label;
  final List<String> values;
  final int? highlightBestIndex;

  const _CompareRow({
    required this.label,
    required this.values,
    this.highlightBestIndex,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
      child: Row(
        children: [
          SizedBox(
            width: 96,
            child: Text(
              label,
              style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w700,
                color: AppColors.muted,
              ),
            ),
          ),
          ...List.generate(values.length, (i) {
            final isBest = highlightBestIndex == i;
            return Expanded(
              child: Text(
                values[i],
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: isBest ? FontWeight.w800 : FontWeight.w600,
                  color: isBest ? AppColors.goodText : AppColors.ink,
                ),
              ),
            );
          }),
        ],
      ),
    );
  }
}
