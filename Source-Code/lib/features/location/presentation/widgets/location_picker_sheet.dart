import 'package:material_ui/material_ui.dart';

import '../../../../core/responsive/breakpoints.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/widgets/app_button.dart';
import '../../application/location_service.dart';
import '../../domain/neighbourhood_location.dart';
import 'interactive_location_map.dart';

/// Opens a mobile-first map picker sheet with address search, draggable marker,
/// current location snap, and privacy-zone toggle.
Future<NeighbourhoodLocation?> showLocationPickerSheet(
  BuildContext context, {
  required NeighbourhoodLocation initialLocation,
}) {
  return showModalBottomSheet<NeighbourhoodLocation>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (_) => _LocationPickerSheet(initialLocation: initialLocation),
  );
}

class _LocationPickerSheet extends StatefulWidget {
  const _LocationPickerSheet({required this.initialLocation});

  final NeighbourhoodLocation initialLocation;

  @override
  State<_LocationPickerSheet> createState() => _LocationPickerSheetState();
}

class _LocationPickerSheetState extends State<_LocationPickerSheet> {
  final TextEditingController _searchController = TextEditingController();
  late NeighbourhoodLocation _selectedLocation;
  late List<NeighbourhoodLocation> _suggestions;
  bool _locating = false;

  @override
  void initState() {
    super.initState();
    _selectedLocation = widget.initialLocation;
    _suggestions = LocationService.knownPlaces;
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = AppColors.of(context);

    return SafeArea(
      child: Padding(
        padding: EdgeInsets.only(
          left: AppSpacing.md,
          right: AppSpacing.md,
          bottom: MediaQuery.viewInsetsOf(context).bottom + AppSpacing.md,
        ),
        child: ConstrainedBox(
          constraints: const BoxConstraints(
            maxWidth: AppBreakpoints.formMaxWidth,
            maxHeight: 680,
          ),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        'Select location on map',
                        style: theme.textTheme.titleLarge,
                      ),
                    ),
                    IconButton(
                      onPressed: () => Navigator.of(context).pop(),
                      tooltip: 'Close map picker',
                      icon: const Icon(Icons.close),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.xs),
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _searchController,
                        onChanged: (value) {
                          setState(() {
                            _suggestions = LocationService.searchAddresses(
                              value,
                            );
                          });
                        },
                        decoration: InputDecoration(
                          hintText: 'Search address or landmark...',
                          prefixIcon: const Icon(Icons.search),
                          suffixIcon: _searchController.text.isNotEmpty
                              ? IconButton(
                                  onPressed: () {
                                    _searchController.clear();
                                    setState(() {
                                      _suggestions =
                                          LocationService.knownPlaces;
                                    });
                                  },
                                  icon: const Icon(Icons.close),
                                )
                              : null,
                        ),
                      ),
                    ),
                    const SizedBox(width: AppSpacing.xs),
                    OutlinedButton.icon(
                      onPressed: _locating ? null : _useCurrentLocation,
                      icon: _locating
                          ? const SizedBox(
                              width: 16,
                              height: 16,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : const Icon(Icons.my_location, size: 18),
                      label: const Text('Current'),
                    ),
                  ],
                ),
                if (_suggestions.isNotEmpty) ...[
                  const SizedBox(height: AppSpacing.xs),
                  SizedBox(
                    height: 40,
                    child: ListView.separated(
                      scrollDirection: Axis.horizontal,
                      itemCount: _suggestions.length,
                      separatorBuilder: (_, _) =>
                          const SizedBox(width: AppSpacing.xs),
                      itemBuilder: (context, index) {
                        final place = _suggestions[index];
                        final selected =
                            _selectedLocation.addressLabel == place.addressLabel;
                        return ActionChip(
                          avatar: Icon(
                            Icons.place_outlined,
                            size: 16,
                            color: theme.colorScheme.primary,
                          ),
                          backgroundColor: selected
                              ? theme.colorScheme.primaryContainer
                              : null,
                          label: Text(place.addressLabel),
                          onPressed: () {
                            setState(() {
                              _selectedLocation = place.copyWith(
                                privacyMode: _selectedLocation.privacyMode,
                              );
                            });
                          },
                        );
                      },
                    ),
                  ),
                ],
                const SizedBox(height: AppSpacing.sm),
                InteractiveLocationMap(
                  location: _selectedLocation,
                  height: 210,
                  onCoordinatesChanged: (lat, lng) {
                    setState(() {
                      _selectedLocation = LocationService.reverseGeocode(
                        lat,
                        lng,
                        privacyMode: _selectedLocation.privacyMode,
                      );
                    });
                  },
                  onCurrentLocationTap: _useCurrentLocation,
                ),
                const SizedBox(height: AppSpacing.xs),
                Text(
                  'Drag the marker or tap the map to adjust the spot.',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: colors.textMuted,
                  ),
                ),
                const SizedBox(height: AppSpacing.sm),
                Card(
                  child: SwitchListTile(
                    value: _selectedLocation.isApproximate,
                    onChanged: (approximate) {
                      setState(() {
                        _selectedLocation = _selectedLocation.copyWith(
                          privacyMode: approximate
                              ? LocationPrivacyMode.approximateZone
                              : LocationPrivacyMode.exactLandmark,
                        );
                      });
                    },
                    title: const Text('Privacy-friendly zone (~250 m)'),
                    subtitle: Text(
                      'Publicly shown as: ${_selectedLocation.publicSummaryLabel}',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: colors.textMuted,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
                FindoraButton(
                  label: 'Confirm Location',
                  icon: Icons.check_circle_outline,
                  fullWidth: true,
                  onPressed: () =>
                      Navigator.of(context).pop(_selectedLocation),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _useCurrentLocation() async {
    setState(() => _locating = true);
    final current = await LocationService.fetchCurrentLocation(
      privacyMode: _selectedLocation.privacyMode,
    );
    if (!mounted) return;
    setState(() {
      _selectedLocation = current;
      _locating = false;
    });
  }
}
