import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/api_client.dart';
import '../../core/auth_state.dart';
import '../../core/theme/app_colors.dart';
import '../../core/utils/formatters.dart';
import '../../core/utils/parsers.dart';
import '../../shared/widgets/app_page.dart';
import '../../shared/widgets/card_surface.dart';
import '../../shared/widgets/error_card.dart';
import '../../shared/widgets/loading_cards.dart';
import '../../shared/widgets/page_header.dart';
import '../../shared/widgets/section_heading.dart';
import 'change_password_sheet.dart';
import 'widgets/profile_detail_row.dart';
import 'widgets/profile_hero.dart';
import 'widgets/setting_icon.dart';

/// Profile tab: personal details and account security.
class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  late Future<Map<String, dynamic>> _future;

  @override
  void initState() {
    super.initState();
    _future = _load();
  }

  Future<Map<String, dynamic>> _load() => ApiClient.instance
      .get('driver/profile')
      .then((response) => asMap(response['data']));

  Future<void> _refresh() async {
    final future = _load();
    setState(() => _future = future);
    await future;
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthState>();

    return AppPage(
      title: 'Profile',
      subtitle: 'Your details and sign-in settings.',
      actions: [
        HeaderAction(
          icon: Icons.refresh_rounded,
          tooltip: 'Refresh profile',
          onPressed: _refresh,
        ),
      ],
      onRefresh: _refresh,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          FutureBuilder<Map<String, dynamic>>(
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

              final profile = snapshot.data ?? const <String, dynamic>{};
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  ProfileHero(profile: profile, fallbackName: auth.displayName),
                  const SizedBox(height: 20),
                  const SectionHeading(title: 'Your details'),
                  const SizedBox(height: 10),
                  CardSurface(
                    child: Column(children: [
                      ProfileDetailRow(
                        icon: Icons.phone_outlined,
                        label: 'Phone number',
                        value: profile['phone_number']?.toString(),
                      ),
                      const Divider(height: 1),
                      ProfileDetailRow(
                        icon: Icons.badge_outlined,
                        label: 'Driving licence number',
                        value: profile['license_number']?.toString(),
                      ),
                      const Divider(height: 1),
                      ProfileDetailRow(
                        icon: Icons.event_available_outlined,
                        label: 'Licence expiry date',
                        value: displayDate(profile['license_expiry']),
                      ),
                      const Divider(height: 1),
                      ProfileDetailRow(
                        icon: Icons.location_on_outlined,
                        label: 'Address',
                        value: profile['address']?.toString(),
                      ),
                    ]),
                  ),
                  const SizedBox(height: 20),
                  const SectionHeading(title: 'Sign-in security'),
                  const SizedBox(height: 10),
                  CardSurface(
                    child: Column(children: [
                      ListTile(
                        contentPadding: EdgeInsets.zero,
                        leading: const SettingIcon(
                          icon: Icons.fingerprint_rounded,
                        ),
                        title: const Text(
                          'Fingerprint or face unlock',
                          style: TextStyle(
                            color: AppColors.navy,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        subtitle: Text(
                          kIsWeb
                              ? 'Use this feature in the Android app'
                              : 'Unlock the app with your fingerprint or face',
                          style: const TextStyle(
                            color: AppColors.muted,
                            fontSize: 12,
                          ),
                        ),
                        trailing: Switch(
                          value: auth.biometricEnabled,
                          onChanged: kIsWeb
                              ? null
                              : (value) async {
                                  final enabled =
                                      await auth.toggleBiometric(value);
                                  if (!enabled && context.mounted) {
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      const SnackBar(
                                        content: Text(
                                          'Fingerprint or face unlock could not be turned on. Check your phone settings and try again.',
                                        ),
                                      ),
                                    );
                                  }
                                },
                        ),
                      ),
                      const Divider(height: 12),
                      ListTile(
                        contentPadding: EdgeInsets.zero,
                        leading:
                            const SettingIcon(icon: Icons.password_rounded),
                        title: const Text(
                          'Change password',
                          style: TextStyle(
                            color: AppColors.navy,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        subtitle: const Text(
                          'Choose a new password for your account',
                          style: TextStyle(
                            color: AppColors.muted,
                            fontSize: 12,
                          ),
                        ),
                        trailing: const Icon(
                          Icons.chevron_right_rounded,
                          color: AppColors.muted,
                        ),
                        onTap: () => showChangePasswordSheet(context),
                      ),
                    ]),
                  ),
                ],
              );
            },
          ),
          const SizedBox(height: 20),
          OutlinedButton.icon(
            onPressed: _confirmSignOut,
            style: OutlinedButton.styleFrom(
              foregroundColor: AppColors.danger,
              side: const BorderSide(color: Color(0xFFFFD7D7)),
            ),
            icon: const Icon(Icons.logout_rounded),
            label: const Text('Sign out'),
          ),
        ],
      ),
    );
  }

  Future<void> _confirmSignOut() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Sign out?'),
        content: const Text(
          'You will need your email and password to sign in again.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Sign out'),
          ),
        ],
      ),
    );
    if (confirmed == true && mounted) {
      await context.read<AuthState>().logout();
    }
  }
}
