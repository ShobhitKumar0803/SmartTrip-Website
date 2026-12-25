import 'package:flutter/material.dart';

import '../data/mock_data.dart';
import '../models/destination.dart';
import '../state/app_state.dart';
import '../theme/app_theme.dart';
import '../widgets/advisories_sheet.dart';
import '../widgets/brand_mark.dart';
import '../widgets/destination_card.dart';
import 'destination_detail_screen.dart';
import 'map_discovery_screen.dart';

class ExploreScreen extends StatefulWidget {
  const ExploreScreen({super.key});

  @override
  State<ExploreScreen> createState() => _ExploreScreenState();
}

class _ExploreScreenState extends State<ExploreScreen> {
  final TextEditingController _searchController = TextEditingController();
  bool _showFilters = true;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _openDetail(Destination destination) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => DestinationDetailScreen(destinationId: destination.id),
      ),
    );
  }

  void _openMap() {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => const MapDiscoveryScreen(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final appState = AppScope.of(context);
    final firstName = appState.userName.split(' ').first;
    final bestList = appState.bestNowDestinations;
    final trendingList = appState.trendingDestinations;
    final selectedMonth = appState.selectedMonth;

    if (_searchController.text != appState.searchQuery) {
      _searchController.value = TextEditingValue(
        text: appState.searchQuery,
        selection: TextSelection.collapsed(offset: appState.searchQuery.length),
      );
    }

    return Scaffold(
      backgroundColor: AppColors.paper,
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(0, 12, 0, 28),
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const BrandMark(),
                      const Spacer(),
                      Stack(
                        clipBehavior: Clip.none,
                        children: [
                          IconButton(
                            key: const Key('explore_bell_button'),
                            onPressed: () => showAdvisoriesSheet(context),
                            style: IconButton.styleFrom(
                              backgroundColor: AppColors.surface,
                              foregroundColor: AppColors.teal,
                              side: const BorderSide(color: AppColors.line),
                            ),
                            icon: const Icon(
                              Icons.notifications_none_outlined,
                              size: 22,
                            ),
                          ),
                          if (appState.visibleAdvisories.isNotEmpty)
                            Positioned(
                              right: 9,
                              top: 9,
                              child: Container(
                                width: 9,
                                height: 9,
                                decoration: BoxDecoration(
                                  color: AppColors.amber,
                                  shape: BoxShape.circle,
                                  border: Border.all(
                                    color: Colors.white,
                                    width: 1.5,
                                  ),
                                ),
                              ),
                            ),
                        ],
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Hello, $firstName!',
                              style: const TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w700,
                                color: AppColors.muted,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              'Where to next?',
                              style: Theme.of(context).textTheme.headlineSmall,
                            ),
                          ],
                        ),
                      ),
                      InkWell(
                        onTap: _openMap,
                        borderRadius: BorderRadius.circular(AppRadii.pill),
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 8,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.mint,
                            borderRadius: BorderRadius.circular(AppRadii.pill),
                          ),
                          child: const Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                Icons.location_on_outlined,
                                size: 15,
                                color: AppColors.teal,
                              ),
                              SizedBox(width: 4),
                              Text(
                                'Bhopal, IN',
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w800,
                                  color: AppColors.teal,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                          key: const Key('explore_search_field'),
                          controller: _searchController,
                          onChanged: appState.setSearchQuery,
                          decoration: InputDecoration(
                            hintText: 'Search places, states, or months',
                            prefixIcon: const Icon(
                              Icons.search,
                              size: 20,
                              color: AppColors.muted,
                            ),
                            suffixIcon: appState.searchQuery.isNotEmpty
                                ? IconButton(
                                    onPressed: () {
                                      _searchController.clear();
                                      appState.setSearchQuery('');
                                    },
                                    icon: const Icon(Icons.close, size: 18),
                                  )
                                : null,
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      IconButton(
                        onPressed: () {
                          setState(() {
                            _showFilters = !_showFilters;
                          });
                        },
                        style: IconButton.styleFrom(
                          backgroundColor:
                              _showFilters ? AppColors.teal : AppColors.surface,
                          foregroundColor:
                              _showFilters ? Colors.white : AppColors.teal,
                          minimumSize: const Size(48, 48),
                          side: _showFilters
                              ? null
                              : const BorderSide(color: AppColors.line),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(
                              AppRadii.control,
                            ),
                          ),
                        ),
                        icon: const Icon(Icons.tune, size: 20),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            if (_showFilters) ...[
              const SizedBox(height: 12),
              SizedBox(
                height: 38,
                child: ListView.separated(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  scrollDirection: Axis.horizontal,
                  itemCount: MockData.filterCategories.length,
                  separatorBuilder: (_, _) => const SizedBox(width: 8),
                  itemBuilder: (context, index) {
                    final category = MockData.filterCategories[index];
                    final active = appState.selectedCategory == category;
                    return ChoiceChip(
                      label: Text(category),
                      selected: active,
                      showCheckmark: false,
                      onSelected: (_) => appState.setSelectedCategory(category),
                      backgroundColor: AppColors.surface,
                      selectedColor: AppColors.teal,
                      side: BorderSide(
                        color: active ? AppColors.teal : AppColors.line,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(AppRadii.pill),
                      ),
                      labelStyle: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: active ? Colors.white : AppColors.ink,
                      ),
                    );
                  },
                ),
              ),
            ],
            if (appState.photoLoadError != null) ...[
              const SizedBox(height: 12),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 8,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    borderRadius: BorderRadius.circular(AppRadii.control),
                    border: Border.all(color: AppColors.line),
                  ),
                  child: Row(
                    children: [
                      const Icon(
                        Icons.cloud_off_outlined,
                        size: 16,
                        color: AppColors.muted,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          appState.photoLoadError!,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                            color: AppColors.muted,
                          ),
                        ),
                      ),
                      TextButton(
                        onPressed: () => appState.retryLoadPhotos(),
                        style: TextButton.styleFrom(
                          foregroundColor: AppColors.teal,
                          minimumSize: const Size(0, 28),
                          padding: const EdgeInsets.symmetric(horizontal: 8),
                          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                        ),
                        child: const Text(
                          'Retry',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
            const SizedBox(height: 22),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: SectionHeader(
                title: selectedMonth == null
                    ? 'Best right now'
                    : 'Best for $selectedMonth',
                actionLabel: 'Map',
                onAction: _openMap,
              ),
            ),
            const SizedBox(height: 12),
            if (bestList.isEmpty)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: SurfacePanel(
                  child: Column(
                    children: [
                      const Icon(
                        Icons.travel_explore,
                        size: 36,
                        color: AppColors.muted,
                      ),
                      const SizedBox(height: 10),
                      const Text(
                        'No destinations match those filters',
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w800,
                          color: AppColors.ink,
                        ),
                      ),
                      const SizedBox(height: 4),
                      const Text(
                        'Try clearing your search or choosing another category.',
                        textAlign: TextAlign.center,
                        style: TextStyle(fontSize: 13, color: AppColors.muted),
                      ),
                      const SizedBox(height: 12),
                      OutlinedButton(
                        onPressed: () {
                          _searchController.clear();
                          appState.resetExploreFilters();
                        },
                        child: const Text('Reset filters'),
                      ),
                    ],
                  ),
                ),
              )
            else
              SizedBox(
                height: 206,
                child: ListView.separated(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  scrollDirection: Axis.horizontal,
                  itemCount: bestList.length,
                  separatorBuilder: (_, _) => const SizedBox(width: 14),
                  itemBuilder: (context, index) {
                    final destination = bestList[index];
                    return CarouselDestinationCard(
                      destination: destination,
                      onTap: () => _openDetail(destination),
                    );
                  },
                ),
              ),
            const SizedBox(height: 22),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: SectionHeader(
                title: 'Find by month',
                actionLabel: selectedMonth != null ? 'Clear' : null,
                onAction: selectedMonth != null
                    ? () => appState.setSelectedMonth(null)
                    : null,
              ),
            ),
            const SizedBox(height: 10),
            SizedBox(
              height: 36,
              child: ListView.separated(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                scrollDirection: Axis.horizontal,
                itemCount: MockData.months.length,
                separatorBuilder: (_, _) => const SizedBox(width: 8),
                itemBuilder: (context, index) {
                  final month = MockData.months[index];
                  final active = appState.selectedMonth == month;
                  return InkWell(
                    onTap: () => appState.setSelectedMonth(month),
                    borderRadius: BorderRadius.circular(AppRadii.pill),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 8,
                      ),
                      decoration: BoxDecoration(
                        color: active ? AppColors.mint : AppColors.surface,
                        borderRadius: BorderRadius.circular(AppRadii.pill),
                        border: Border.all(
                          color: active ? AppColors.teal : AppColors.line,
                        ),
                      ),
                      child: Text(
                        month,
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: active ? AppColors.teal : AppColors.muted,
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
            const SizedBox(height: 22),
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 20),
              child: SectionHeader(title: 'Trending upcoming'),
            ),
            const SizedBox(height: 12),
            ...trendingList.map(
              (destination) => Padding(
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 10),
                child: DestinationRowCard(
                  destination: destination,
                  onTap: () => _openDetail(destination),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
