import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../../core/auth_state.dart';
import '../../core/theme/app_colors.dart';
import 'widgets/login_brand_panel.dart';
import 'widgets/login_card.dart';
import 'widgets/login_scene.dart';

/// Driver sign-in screen with an adaptive desktop/mobile layout.
class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _email = TextEditingController();
  final _password = TextEditingController();
  bool _obscure = true;

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    final auth = context.read<AuthState>();
    if (auth.busy) return;
    FocusScope.of(context).unfocus();
    final success = await auth.login(_email.text, _password.text);
    if (!success && mounted) _toast(auth.error ?? 'Sign in failed');
  }

  Future<void> _biometric() async {
    final auth = context.read<AuthState>();
    final success = await auth.biometricLogin();
    if (!success && mounted) {
      _toast(auth.error ?? 'Fingerprint or face sign-in is not available yet.');
    }
  }

  void _toast(String message) => ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(message)),
      );

  LoginCard _card({required bool showBrand, bool showHeading = true}) =>
      LoginCard(
        formKey: _formKey,
        email: _email,
        password: _password,
        obscure: _obscure,
        busy: context.watch<AuthState>().busy,
        hasSavedSession: context.watch<AuthState>().hasSavedSession,
        showBrand: showBrand,
        showHeading: showHeading,
        onToggleObscure: () => setState(() => _obscure = !_obscure),
        onSubmit: _submit,
        onBiometric: _biometric,
        onForgotPassword: _forgotPassword,
      );

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: const SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.dark,
        systemNavigationBarColor: Colors.transparent,
        systemNavigationBarIconBrightness: Brightness.light,
        systemNavigationBarContrastEnforced: false,
      ),
      child: Scaffold(
        backgroundColor: const Color(0xFF005943),
        body: LayoutBuilder(
          builder: (context, constraints) {
            if (constraints.maxWidth < 920) {
              return _buildMobile(_card(showBrand: false, showHeading: false));
            }
            return _buildWide(_card(showBrand: false));
          },
        ),
      ),
    );
  }

  void _forgotPassword() => showDialog<void>(
        context: context,
        builder: (context) => AlertDialog(
          icon: const Icon(Icons.support_agent_rounded),
          title: const Text('Reset your password'),
          content: const Text(
              'Please contact your eRide administrator to reset your driver account password.'),
          actions: [
            FilledButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('Understood'))
          ],
        ),
      );

  Widget _buildMobile(Widget card) => Stack(
        fit: StackFit.expand,
        children: [
          const Positioned.fill(child: LoginFooter()),
          SafeArea(
              child: LayoutBuilder(
                  builder: (context, constraints) => SingleChildScrollView(
                        keyboardDismissBehavior:
                            ScrollViewKeyboardDismissBehavior.onDrag,
                        padding: const EdgeInsets.fromLTRB(20, 28, 20, 92),
                        child: Center(
                            child: ConstrainedBox(
                          constraints: const BoxConstraints(maxWidth: 520),
                          child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                SizedBox(
                                    height: 250,
                                    child: Stack(
                                        clipBehavior: Clip.none,
                                        children: [
                                          const Positioned(
                                              right: -26,
                                              top: 0,
                                              width: 240,
                                              height: 250,
                                              child: LoginScene()),
                                          const Positioned(
                                              top: 10,
                                              left: 0,
                                              child: _LoginWordmark()),
                                          Positioned(
                                              left: 0,
                                              top: 110,
                                              child: SizedBox(
                                                  width: 300,
                                                  child: RichText(
                                                      text: const TextSpan(
                                                    style: TextStyle(
                                                        color:
                                                            AppColors.navyDark,
                                                        fontSize: 34,
                                                        height: 1.06,
                                                        letterSpacing: -1.2,
                                                        fontWeight:
                                                            FontWeight.w800),
                                                    children: [
                                                      TextSpan(
                                                          text:
                                                              'Welcome back,\n'),
                                                      TextSpan(
                                                          text: 'Driver',
                                                          style: TextStyle(
                                                              color: Color(
                                                                  0xFF078C62)))
                                                    ],
                                                  )))),
                                          Positioned(
                                              left: 0,
                                              top: 190,
                                              child: SizedBox(
                                                  width:
                                                      constraints.maxWidth - 12,
                                                  child: const Text(
                                                      'Your payments and vehicle details, all in one place.',
                                                      style: TextStyle(
                                                          color:
                                                              AppColors.muted,
                                                          fontSize: 15,
                                                          height: 1.45)))),
                                        ])),
                                card,
                                const SizedBox(height: 24),
                                Center(
                                    child: Wrap(
                                        alignment: WrapAlignment.center,
                                        crossAxisAlignment:
                                            WrapCrossAlignment.center,
                                        spacing: 7,
                                        children: [
                                      const Icon(Icons.headset_mic_outlined,
                                          color: AppColors.muted, size: 19),
                                      const Text('Need help signing in?',
                                          style: TextStyle(
                                              color: AppColors.muted,
                                              fontSize: 13)),
                                      InkWell(
                                          onTap: _forgotPassword,
                                          child: const Text(
                                              'Contact your eRide administrator.',
                                              style: TextStyle(
                                                  color: Color(0xFF00694D),
                                                  fontSize: 13,
                                                  fontWeight:
                                                      FontWeight.w700))),
                                    ])),
                              ]),
                        )),
                      ))),
        ],
      );

  Widget _buildWide(Widget card) => Row(children: [
        const Expanded(flex: 11, child: LoginBrandPanel()),
        Expanded(
          flex: 9,
          child: Container(
            color: AppColors.pageBackground,
            child: Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(48),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 450),
                  child: Container(
                    padding: const EdgeInsets.all(34),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(28),
                      border: Border.all(color: AppColors.stroke),
                      boxShadow: [
                        BoxShadow(
                          color: AppColors.navy.withValues(alpha: .07),
                          blurRadius: 36,
                          offset: const Offset(0, 18),
                        ),
                      ],
                    ),
                    child: card,
                  ),
                ),
              ),
            ),
          ),
        ),
      ]);
}

class _LoginWordmark extends StatelessWidget {
  const _LoginWordmark();

  @override
  Widget build(BuildContext context) => Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Image.asset(
            'assets/images/logo.png',
            width: 66,
            height: 66,
            fit: BoxFit.contain,
            // Tint only the image; preserve transparent pixels so the logo
            // cannot cover the scene or footer when its image finishes loading.
            color: const Color(0xFFF8FAFB),
            colorBlendMode: BlendMode.modulate,
          ),
          const SizedBox(width: 12),
          const Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text('eRide',
                  style: TextStyle(
                    color: AppColors.navyDark,
                    fontSize: 24,
                    fontWeight: FontWeight.w800,
                    letterSpacing: -.7,
                  )),
              SizedBox(height: 2),
              Text('DRIVER',
                  style: TextStyle(
                    color: AppColors.muted,
                    fontSize: 9,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 2.3,
                  )),
            ],
          ),
        ],
      );
}
