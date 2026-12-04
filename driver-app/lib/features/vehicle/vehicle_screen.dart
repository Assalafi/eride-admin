import 'package:flutter/material.dart';

import '../../core/api_client.dart';
import '../../core/theme/app_colors.dart';
import '../../core/utils/formatters.dart';
import '../../core/utils/parsers.dart';
import '../../shared/widgets/app_page.dart';
import '../../shared/widgets/card_surface.dart';
import '../../shared/widgets/empty_state.dart';
import '../../shared/widgets/error_card.dart';
import '../../shared/widgets/loading_cards.dart';
import '../../shared/widgets/page_header.dart';
import 'widgets/vehicle_detail.dart';
import 'widgets/vehicle_hero.dart';

/// Vehicle tab: current assignment, details and assignment history.
class VehicleScreen extends StatefulWidget {
  const VehicleScreen({super.key});

  @override
  State<VehicleScreen> createState() => _VehicleScreenState();
}

class _VehicleScreenState extends State<VehicleScreen> {
  late Future<Map<String, dynamic>> _future;

  @override
  void initState() {
    super.initState();
    _future = _load();
  }

  Future<Map<String, dynamic>> _load() => ApiClient.instance
      .get('driver/vehicle/current')
      .then((value) => asMap(value['data']));

  Future<void> _refresh() async {
    final future = _load();
    setState(() => _future = future);
    await future;
  }

  @override
  Widget build(BuildContext context) {
    final content = FutureBuilder<Map<String, dynamic>>(
      future: _future,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const LoadingCards();
        }
        if (snapshot.hasError) {
          return ErrorCard(
            message: 'Please try again in a moment.',
            onRetry: _refresh,
          );
        }

        final assignment = snapshot.data ?? {};
        final vehicle = asMap(assignment['vehicle']);
        if (assignment.isEmpty || vehicle.isEmpty) {
          return CardSurface(
            padding: const EdgeInsets.fromLTRB(22, 28, 22, 22),
            child: Column(children: [
              Container(
                width: 78,
                height: 78,
                decoration: BoxDecoration(
                  gradient: AppColors.brandGradient,
                  borderRadius: BorderRadius.circular(26),
                  boxShadow: const [
                    BoxShadow(
                      color: Color(0x22007855),
                      blurRadius: 20,
                      offset: Offset(0, 8),
                    ),
                  ],
                ),
                child: const Icon(
                  Icons.directions_car_filled_rounded,
                  color: Colors.white,
                  size: 39,
                ),
              ),
              const SizedBox(height: 18),
              const Text(
                'No vehicle assigned yet',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: AppColors.navyDark,
                  fontSize: 18,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 7),
              const Text(
                'When eRide gives you a vehicle, its details will appear here.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: AppColors.muted,
                  fontSize: 13,
                  height: 1.45,
                ),
              ),
              const SizedBox(height: 14),
              const Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.refresh_rounded, color: AppColors.teal, size: 16),
                  SizedBox(width: 6),
                  Text(
                    'Pull down to check again',
                    style: TextStyle(
                      color: AppColors.teal,
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            ]),
          );
        }

        final displayVehicle = <String, dynamic>{
          ...vehicle,
          'assigned_at': assignment['assigned_at'],
          'assigned_by': assignment['assigned_by'],
        };

        return Column(children: [
          VehicleHero(vehicle: displayVehicle),
          const SizedBox(height: 18),
          LayoutBuilder(
            builder: (context, constraints) {
              final width = constraints.maxWidth < 480
                  ? constraints.maxWidth
                  : (constraints.maxWidth - 12) / 2;
              return Wrap(
                spacing: 12,
                runSpacing: 12,
                children: [
                  SizedBox(
                    width: width,
                    child: VehicleDetail(
                      icon: Icons.calendar_today_outlined,
                      label: 'Year',
                      value: vehicle['year']?.toString() ?? 'Not provided',
                    ),
                  ),
                  SizedBox(
                    width: width,
                    child: VehicleDetail(
                      icon: Icons.palette_outlined,
                      label: 'Colour',
                      value: vehicle['color']?.toString() ?? 'Not provided',
                    ),
                  ),
                  SizedBox(
                    width: width,
                    child: VehicleDetail(
                      icon: Icons.pin_outlined,
                      label: 'Vehicle number',
                      value: vehicle['vin']?.toString() ?? 'Not provided',
                    ),
                  ),
                  SizedBox(
                    width: width,
                    child: VehicleDetail(
                      icon: Icons.person_outline_rounded,
                      label: 'Provided by',
                      value:
                          assignment['assigned_by']?.toString() ?? 'eRide team',
                    ),
                  ),
                ],
              );
            },
          ),
          const SizedBox(height: 18),
          CardSurface(
            padding: const EdgeInsets.all(16),
            child: ListTile(
              contentPadding: EdgeInsets.zero,
              leading: Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: AppColors.mint,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: const Icon(
                  Icons.history_rounded,
                  color: AppColors.navy,
                ),
              ),
              title: const Text(
                'Previous vehicles',
                style: TextStyle(
                  color: AppColors.navy,
                  fontWeight: FontWeight.w800,
                ),
              ),
              subtitle: const Text(
                'See vehicles you had before',
                style: TextStyle(color: AppColors.muted, fontSize: 12),
              ),
              trailing: const Icon(
                Icons.chevron_right_rounded,
                color: AppColors.muted,
              ),
              onTap: () => _showHistory(context),
            ),
          ),
        ]);
      },
    );

    return AppPage(
      title: 'Vehicle',
      subtitle: 'Your assigned vehicle and its details.',
      actions: [
        HeaderAction(
          icon: Icons.refresh_rounded,
          tooltip: 'Refresh vehicle',
          onPressed: _refresh,
        ),
      ],
      onRefresh: _refresh,
      child: content,
    );
  }

  Future<void> _showHistory(BuildContext context) async {
    try {
      final response = await ApiClient.instance.get('driver/vehicle/history');
      final list = asList(response['data']);
      if (!context.mounted) return;
      showModalBottomSheet(
        context: context,
        showDragHandle: true,
        backgroundColor: Colors.white,
        builder: (_) => SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(22, 4, 22, 22),
            child: list.isEmpty
                ? const EmptyState(
                    icon: Icons.history,
                    title: 'No previous vehicles',
                    message: 'Vehicles you had before will appear here.',
                  )
                : ListView.separated(
                    itemCount: list.length,
                    separatorBuilder: (_, __) => const Divider(height: 22),
                    itemBuilder: (_, index) {
                      final assignment = asMap(list[index]);
                      final item = asMap(assignment['vehicle']);
                      return ListTile(
                        contentPadding: EdgeInsets.zero,
                        leading: Container(
                          width: 42,
                          height: 42,
                          decoration: BoxDecoration(
                            color: AppColors.mint,
                            borderRadius: BorderRadius.circular(13),
                          ),
                          child: const Icon(
                            Icons.directions_car_outlined,
                            color: AppColors.navy,
                          ),
                        ),
                        title: Text(
                          '${item['make'] ?? ''} ${item['model'] ?? ''}',
                          style: const TextStyle(
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        subtitle: Text(
                          displayDate(assignment['assigned_at']),
                          style: const TextStyle(color: AppColors.muted),
                        ),
                        trailing: Text(
                          item['plate_number']?.toString() ?? '',
                          style: const TextStyle(
                            color: AppColors.navy,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      );
                    },
                  ),
          ),
        ),
      );
    } on ApiException catch (exception) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
                'Could not load your previous vehicles. Please try again.'),
          ),
        );
      }
    }
  }
}
