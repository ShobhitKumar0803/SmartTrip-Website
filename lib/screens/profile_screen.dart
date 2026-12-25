import 'package:flutter/material.dart';

import '../data/mock_data.dart';
import '../state/app_state.dart';
import '../theme/app_theme.dart';
import '../widgets/brand_mark.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  Future<void> _confirmLogout(BuildContext context, AppState appState) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: Text(
            appState.isGuest ? 'Switch to sign in?' : 'Log out of SmartTrip?',
          ),
          content: Text(
            appState.isGuest
                ? 'Return to the sign-in screen to log into an account or create a profile.'
                : 'You can sign back in anytime. Your local session preferences will reset on logout.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              key: const Key('confirm_logout_button'),
              onPressed: () => Navigator.of(dialogContext).pop(true),
              child: Text(appState.isGuest ? 'Continue' : 'Log out'),
            ),
          ],
        );
      },
    );
    if (confirmed == true) {
      appState.logout();
    }
  }

  @override
  Widget build(BuildContext context) {
    final appState = AppScope.of(context);
    final preferences = MockData.filterCategories.where((c) => c != 'All');

    return Scaffold(
      backgroundColor: AppColors.paper,
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 28),
          children: [
            Text(
              'Profile & settings',
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            const SizedBox(height: 4),
            Text(
              'Make SmartTrip India yours.',
              style: Theme.of(context).textTheme.bodyMedium,
            ),
            const SizedBox(height: 16),
            SurfacePanel(
              child: Row(
                children: [
                  Container(
                    width: 52,
                    height: 52,
                    decoration: BoxDecoration(
                      color: AppColors.mint,
                      borderRadius: BorderRadius.circular(AppRadii.pill),
                    ),
                    child: const Icon(
                      Icons.person_outline,
                      color: AppColors.teal,
                      size: 26,
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Flexible(
                              child: Text(
                                appState.userName,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w800,
                                  color: AppColors.ink,
                                ),
                              ),
                            ),
                            if (appState.isGuest) ...[
                              const SizedBox(width: 8),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 8,
                                  vertical: 2,
                                ),
                                decoration: BoxDecoration(
                                  color: AppColors.moderateBg,
                                  borderRadius:
                                      BorderRadius.circular(AppRadii.pill),
                                ),
                                child: const Text(
                                  'Guest',
                                  style: TextStyle(
                                    fontSize: 11,
                                    fontWeight: FontWeight.w800,
                                    color: AppColors.moderateText,
                                  ),
                                ),
                              ),
                            ],
                          ],
                        ),
                        const SizedBox(height: 3),
                        Text(
                          appState.userEmail,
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
            const SizedBox(height: 16),
            const SectionHeader(title: 'Travel preferences'),
            const SizedBox(height: 10),
            SurfacePanel(
              padding: const EdgeInsets.all(14),
              child: Wrap(
                spacing: 8,
                runSpacing: 8,
                children: preferences.map((tag) {
                  final active = appState.travelPreferences.contains(tag);
                  return FilterChip(
                    label: Text(tag),
                    selected: active,
                    showCheckmark: false,
                    onSelected: (_) => appState.togglePreference(tag),
                    backgroundColor: AppColors.paper,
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
                }).toList(),
              ),
            ),
            const SizedBox(height: 18),
            const SectionHeader(title: 'Settings'),
            const SizedBox(height: 10),
            SurfacePanel(
              padding: EdgeInsets.zero,
              child: Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 12,
                    ),
                    child: Row(
                      children: [
                        const Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Temperature unit',
                                style: TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.ink,
                                ),
                              ),
                              Text(
                                'Applies across Explore, Detail & Compare',
                                style: TextStyle(
                                  fontSize: 12,
                                  color: AppColors.muted,
                                ),
                              ),
                            ],
                          ),
                        ),
                        Row(
                          children: [
                            _UnitPill(
                              key: const Key('unit_celsius'),
                              label: '°C',
                              active: !appState.useFahrenheit,
                              onTap: () => appState.toggleTemperatureUnit(false),
                            ),
                            const SizedBox(width: 6),
                            _UnitPill(
                              key: const Key('unit_fahrenheit'),
                              label: '°F',
                              active: appState.useFahrenheit,
                              onTap: () => appState.toggleTemperatureUnit(true),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const Divider(),
                  const Padding(
                    padding: EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                    child: Row(
                      children: [
                        Expanded(
                          child: Text(
                            'Currency',
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w700,
                              color: AppColors.ink,
                            ),
                          ),
                        ),
                        Text(
                          'INR (₹)',
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w800,
                            color: AppColors.teal,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const Divider(),
                  SwitchListTile(
                    title: const Text(
                      'Weather alerts',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                        color: AppColors.ink,
                      ),
                    ),
                    subtitle: const Text(
                      'Sudden rain & chill shifts on saved trips',
                      style: TextStyle(fontSize: 12, color: AppColors.muted),
                    ),
                    value: appState.weatherAlertsEnabled,
                    activeThumbColor: Colors.white,
                    activeTrackColor: AppColors.teal,
                    inactiveTrackColor: AppColors.switchTrackOff,
                    onChanged: appState.setWeatherAlerts,
                  ),
                  const Divider(),
                  SwitchListTile(
                    title: const Text(
                      'Advisory notifications',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                        color: AppColors.ink,
                      ),
                    ),
                    subtitle: const Text(
                      'Highway updates & festival crowd warnings',
                      style: TextStyle(fontSize: 12, color: AppColors.muted),
                    ),
                    value: appState.advisoryNotificationsEnabled,
                    activeThumbColor: Colors.white,
                    activeTrackColor: AppColors.teal,
                    inactiveTrackColor: AppColors.switchTrackOff,
                    onChanged: appState.setAdvisoryNotifications,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 18),
            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                key: const Key('profile_logout_button'),
                onPressed: () => _confirmLogout(context, appState),
                style: OutlinedButton.styleFrom(
                  foregroundColor: AppColors.avoidText,
                  side: const BorderSide(color: AppColors.avoidBg),
                  backgroundColor: AppColors.surface,
                ),
                icon: const Icon(Icons.logout, size: 18),
                label: Text(appState.isGuest ? 'Sign in / Switch account' : 'Log out'),
              ),
            ),
            const SizedBox(height: 10),
            const Center(
              child: Text(
                'Settings apply immediately across this session.',
                style: TextStyle(fontSize: 12, color: AppColors.muted),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _UnitPill extends StatelessWidget {
  final String label;
  final bool active;
  final VoidCallback onTap;

  const _UnitPill({
    super.key,
    required this.label,
    required this.active,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(AppRadii.pill),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          color: active ? AppColors.teal : AppColors.paper,
          borderRadius: BorderRadius.circular(AppRadii.pill),
          border: Border.all(
            color: active ? AppColors.teal : AppColors.line,
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w800,
            color: active ? Colors.white : AppColors.ink,
          ),
        ),
      ),
    );
  }
}
