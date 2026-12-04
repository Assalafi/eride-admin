import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../../shared/widgets/brand.dart';

/// Credentials form used by the login screen.
class LoginCard extends StatelessWidget {
  const LoginCard({
    super.key,
    required this.formKey,
    required this.email,
    required this.password,
    required this.obscure,
    required this.busy,
    required this.hasSavedSession,
    required this.showBrand,
    this.showHeading = true,
    required this.onToggleObscure,
    required this.onSubmit,
    required this.onBiometric,
    required this.onForgotPassword,
  });

  final GlobalKey<FormState> formKey;
  final TextEditingController email;
  final TextEditingController password;
  final bool obscure;
  final bool busy;
  final bool hasSavedSession;
  final bool showBrand;
  final bool showHeading;
  final VoidCallback onToggleObscure;
  final VoidCallback onSubmit;
  final VoidCallback onBiometric;
  final VoidCallback onForgotPassword;

  @override
  Widget build(BuildContext context) =>
      Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        if (showBrand) ...[
          const Wordmark(width: 180),
          const SizedBox(height: 34),
        ],
        if (showHeading) ...[
          const Text(
            'Welcome back',
            style: TextStyle(
              color: AppColors.navy,
              fontSize: 32,
              fontWeight: FontWeight.w800,
              letterSpacing: -.8,
              height: 1.1,
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'Your payments and vehicle details, all in one place.',
            style: TextStyle(color: AppColors.muted, height: 1.5, fontSize: 14),
          ),
          const SizedBox(height: 26),
        ],
        AutofillGroup(
            child: Form(
          key: formKey,
          child: Column(children: [
            _LoginField(
                label: 'Email address',
                icon: Icons.mail_outline_rounded,
                child: TextFormField(
                  controller: email,
                  enabled: !busy,
                  autocorrect: false,
                  keyboardType: TextInputType.emailAddress,
                  textInputAction: TextInputAction.next,
                  autofillHints: const [AutofillHints.email],
                  decoration: const InputDecoration(
                      isDense: true,
                      contentPadding: EdgeInsets.symmetric(vertical: 6),
                      border: InputBorder.none,
                      enabledBorder: InputBorder.none,
                      focusedBorder: InputBorder.none,
                      errorBorder: InputBorder.none,
                      focusedErrorBorder: InputBorder.none,
                      hintText: 'Enter your email',
                      hintStyle: TextStyle(
                        color: Color(0xFF9AA0A6),
                        fontSize: 14,
                      )),
                  validator: (value) => value == null || !value.contains('@')
                      ? 'Enter a valid email address'
                      : null,
                )),
            const SizedBox(height: 11),
            _LoginField(
                label: 'Password',
                icon: Icons.lock_outline_rounded,
                child: TextFormField(
                  controller: password,
                  enabled: !busy,
                  autocorrect: false,
                  enableSuggestions: false,
                  obscureText: obscure,
                  textInputAction: TextInputAction.done,
                  autofillHints: const [AutofillHints.password],
                  decoration: InputDecoration(
                    border: InputBorder.none,
                    enabledBorder: InputBorder.none,
                    focusedBorder: InputBorder.none,
                    errorBorder: InputBorder.none,
                    focusedErrorBorder: InputBorder.none,
                    hintText: 'Enter your password',
                    isDense: true,
                    hintStyle: const TextStyle(
                      color: Color(0xFF9AA0A6),
                      fontSize: 14,
                    ),
                    contentPadding: const EdgeInsets.symmetric(vertical: 6),
                    suffixIconConstraints: const BoxConstraints(
                      minWidth: 36,
                      minHeight: 36,
                    ),
                    suffixIcon: IconButton(
                      tooltip: obscure ? 'Show password' : 'Hide password',
                      onPressed: onToggleObscure,
                      padding: EdgeInsets.zero,
                      visualDensity: VisualDensity.compact,
                      constraints: const BoxConstraints.tightFor(
                        width: 36,
                        height: 36,
                      ),
                      icon: Icon(obscure
                          ? Icons.visibility_outlined
                          : Icons.visibility_off_outlined),
                    ),
                  ),
                  validator: (value) => value == null || value.length < 6
                      ? 'Enter your password'
                      : null,
                  onFieldSubmitted: (_) => onSubmit(),
                )),
            Align(
                alignment: Alignment.centerRight,
                child: TextButton(
                  onPressed: busy ? null : onForgotPassword,
                  child: const Text('Forgot password?'),
                )),
            const SizedBox(height: 10),
            SizedBox(
              width: double.infinity,
              child: DecoratedBox(
                  decoration: const BoxDecoration(
                    gradient: LinearGradient(
                        colors: [Color(0xFF078C62), Color(0xFF005943)]),
                    borderRadius: BorderRadius.all(Radius.circular(18)),
                    boxShadow: [
                      BoxShadow(
                          color: Color(0x22005B42),
                          blurRadius: 16,
                          offset: Offset(0, 7))
                    ],
                  ),
                  child: FilledButton(
                    style: FilledButton.styleFrom(
                        backgroundColor: Colors.transparent,
                        shadowColor: Colors.transparent),
                    onPressed: busy ? null : onSubmit,
                    child: busy
                        ? const SizedBox.square(
                            dimension: 21,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: Colors.white,
                            ),
                          )
                        : const Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text('Sign in'),
                              SizedBox(width: 8),
                              Icon(Icons.arrow_forward_rounded, size: 18),
                            ],
                          ),
                  )),
            ),
            if (hasSavedSession && !kIsWeb) ...[
              const SizedBox(height: 18),
              const Row(children: [
                Expanded(child: Divider(height: 1)),
                Padding(
                  padding: EdgeInsets.symmetric(horizontal: 12),
                  child: Text(
                    'or',
                    style: TextStyle(color: AppColors.muted, fontSize: 11),
                  ),
                ),
                Expanded(child: Divider(height: 1)),
              ]),
              const SizedBox(height: 18),
              SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(
                  onPressed: busy ? null : onBiometric,
                  icon: const Icon(Icons.fingerprint_rounded),
                  label: const Text('Unlock with fingerprint or face'),
                ),
              ),
            ],
          ]),
        )),
        const SizedBox(height: 22),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: AppColors.mint.withValues(alpha: .65),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: AppColors.mint),
          ),
          child: const Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(
                Icons.verified_user_outlined,
                color: AppColors.navy,
                size: 18,
              ),
              SizedBox(width: 10),
              Expanded(
                child: Text(
                  'Protected by eRide secure sign-in.\nYour account and data are always safe with us.',
                  style: TextStyle(
                    color: AppColors.navy,
                    fontSize: 12,
                    height: 1.3,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
        ),
      ]);
}

class _LoginField extends StatelessWidget {
  const _LoginField(
      {required this.label, required this.icon, required this.child});
  final String label;
  final IconData icon;
  final Widget child;

  @override
  Widget build(BuildContext context) => Container(
        margin: EdgeInsets.zero,
        padding: const EdgeInsets.fromLTRB(12, 8, 10, 6),
        decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: const Color(0xFFF0F2F4)),
            boxShadow: const [
              BoxShadow(
                  color: Color(0x0B15283B),
                  blurRadius: 14,
                  offset: Offset(0, 4))
            ]),
        child: Row(children: [
          Container(
              width: 42,
              height: 42,
              decoration: BoxDecoration(
                  color: AppColors.mint,
                  borderRadius: BorderRadius.circular(16)),
              child: Icon(icon, color: const Color(0xFF00694D), size: 25)),
          const SizedBox(width: 13),
          Expanded(
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                Text(label,
                    style: const TextStyle(
                        color: AppColors.ink,
                        fontWeight: FontWeight.w700,
                        fontSize: 13)),
                const SizedBox(height: 2),
                child,
              ])),
        ]),
      );
}
