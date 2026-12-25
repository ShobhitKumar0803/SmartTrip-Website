import 'package:flutter/material.dart';

import '../models/trip_plan.dart';
import '../state/app_state.dart';
import '../theme/app_theme.dart';
import '../widgets/brand_mark.dart';
import '../widgets/destination_artwork.dart';
import '../widgets/destination_card.dart';
import 'destination_detail_screen.dart';

class SavedScreen extends StatefulWidget {
  const SavedScreen({super.key});

  @override
  State<SavedScreen> createState() => _SavedScreenState();
}

class _SavedScreenState extends State<SavedScreen> {
  int _tabIndex = 0;

  void _editTripNote(BuildContext context, TripPlan trip) {
    final controller = TextEditingController(text: trip.note);
    showDialog<void>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: Text('Note for ${trip.destinationName}'),
          content: TextField(
            controller: controller,
            maxLines: 3,
            decoration: const InputDecoration(
              hintText: 'Add packing reminders, stays, or timings...',
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () {
                AppScope.of(context).updateTripNote(trip.id, controller.text);
                Navigator.of(dialogContext).pop();
              },
              child: const Text('Save note'),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final appState = AppScope.of(context);
    final saved = appState.savedDestinations;
    final trips = appState.plannedTrips;

    return Scaffold(
      backgroundColor: AppColors.paper,
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 28),
          children: [
            Text(
              'Saved & trips',
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            const SizedBox(height: 4),
            Text(
              'Keep your next Indian getaway close.',
              style: Theme.of(context).textTheme.bodyMedium,
            ),
            const SizedBox(height: 14),
            SegmentedTabs(
              labels: const ['Saved Places', 'Planned Trips'],
              selectedIndex: _tabIndex,
              onChanged: (index) {
                setState(() {
                  _tabIndex = index;
                });
              },
            ),
            const SizedBox(height: 16),
            if (_tabIndex == 0) ...[
              if (saved.isEmpty)
                SurfacePanel(
                  child: Column(
                    children: [
                      const Icon(
                        Icons.favorite_border,
                        size: 36,
                        color: AppColors.muted,
                      ),
                      const SizedBox(height: 10),
                      const Text(
                        'No saved places yet',
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w800,
                          color: AppColors.ink,
                        ),
                      ),
                      const SizedBox(height: 4),
                      const Text(
                        'Tap the heart icon on any destination to shortlist it here.',
                        textAlign: TextAlign.center,
                        style: TextStyle(fontSize: 13, color: AppColors.muted),
                      ),
                      const SizedBox(height: 12),
                      ElevatedButton(
                        onPressed: () => appState.setTabIndex(0),
                        child: const Text('Explore destinations'),
                      ),
                    ],
                  ),
                )
              else
                ...saved.map(
                  (destination) => Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: DestinationRowCard(
                      destination: destination,
                      onTap: () {
                        Navigator.of(context).push(
                          MaterialPageRoute<void>(
                            builder: (_) => DestinationDetailScreen(
                              destinationId: destination.id,
                            ),
                          ),
                        );
                      },
                      trailing: IconButton(
                        key: Key('remove_saved_${destination.id}'),
                        onPressed: () => appState.toggleSaved(destination.id),
                        style: IconButton.styleFrom(
                          backgroundColor: AppColors.paper,
                          foregroundColor: AppColors.muted,
                        ),
                        icon: const Icon(Icons.close, size: 18),
                      ),
                    ),
                  ),
                ),
            ] else ...[
              if (trips.isEmpty)
                SurfacePanel(
                  child: Column(
                    children: [
                      const Icon(
                        Icons.luggage_outlined,
                        size: 36,
                        color: AppColors.muted,
                      ),
                      const SizedBox(height: 10),
                      const Text(
                        'No planned trips yet',
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w800,
                          color: AppColors.ink,
                        ),
                      ),
                      const SizedBox(height: 4),
                      const Text(
                        'Add a trip from any destination page or generate one in AI Planner.',
                        textAlign: TextAlign.center,
                        style: TextStyle(fontSize: 13, color: AppColors.muted),
                      ),
                      const SizedBox(height: 12),
                      ElevatedButton(
                        onPressed: () => appState.setTabIndex(2),
                        child: const Text('Open AI Planner'),
                      ),
                    ],
                  ),
                )
              else
                ...trips.map((trip) {
                  final dest = appState.destinationById(trip.destinationId);
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: SurfacePanel(
                      padding: const EdgeInsets.all(14),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          InkWell(
                            onTap: () {
                              Navigator.of(context).push(
                                MaterialPageRoute<void>(
                                  builder: (_) => DestinationDetailScreen(
                                    destinationId: dest.id,
                                  ),
                                ),
                              );
                            },
                            child: Row(
                              children: [
                                DestinationArtwork(
                                  scene: dest.scene,
                                  imageUrl: dest.imageUrlForMonth(trip.month),
                                  width: 56,
                                  height: 56,
                                  borderRadius: BorderRadius.circular(
                                    AppRadii.control,
                                  ),
                                  showUnavailableIndicator:
                                      appState.hasPhotoLoadError,
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        '${trip.destinationName} (${trip.daysCount}d)',
                                        style: const TextStyle(
                                          fontSize: 15,
                                          fontWeight: FontWeight.w800,
                                          color: AppColors.ink,
                                        ),
                                      ),
                                      const SizedBox(height: 3),
                                      Text(
                                        '${trip.dateRangeLabel} · ${trip.travelStyle} · ${appState.formatBudget(trip.budgetInr)}',
                                        style: const TextStyle(
                                          fontSize: 12,
                                          color: AppColors.muted,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 10,
                                    vertical: 4,
                                  ),
                                  decoration: BoxDecoration(
                                    color: AppColors.goodBg,
                                    borderRadius:
                                        BorderRadius.circular(AppRadii.pill),
                                  ),
                                  child: const Text(
                                    'Planned',
                                    style: TextStyle(
                                      fontSize: 11,
                                      fontWeight: FontWeight.w800,
                                      color: AppColors.goodText,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          if (trip.note.isNotEmpty) ...[
                            const SizedBox(height: 10),
                            Container(
                              width: double.infinity,
                              padding: const EdgeInsets.all(10),
                              decoration: BoxDecoration(
                                color: AppColors.paper,
                                borderRadius: BorderRadius.circular(10),
                                border: Border.all(color: AppColors.line),
                              ),
                              child: Text(
                                trip.note,
                                style: const TextStyle(
                                  fontSize: 12,
                                  color: AppColors.ink,
                                ),
                              ),
                            ),
                          ],
                          const SizedBox(height: 8),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.end,
                            children: [
                              TextButton.icon(
                                onPressed: () => _editTripNote(context, trip),
                                icon: const Icon(Icons.edit_note, size: 18),
                                label: Text(
                                  trip.note.isEmpty ? 'Add note' : 'Edit note',
                                ),
                              ),
                              TextButton.icon(
                                onPressed: () => appState.removeTrip(trip.id),
                                style: TextButton.styleFrom(
                                  foregroundColor: AppColors.avoidText,
                                ),
                                icon: const Icon(Icons.delete_outline, size: 17),
                                label: const Text('Remove'),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  );
                }),
            ],
          ],
        ),
      ),
    );
  }
}
