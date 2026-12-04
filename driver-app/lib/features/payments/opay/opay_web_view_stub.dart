import 'package:flutter/material.dart';

/// Message shown when in-app OPay checkout is unavailable on a platform.
class OpayWebView extends StatelessWidget {
  const OpayWebView({super.key, required this.url});

  final String url;

  @override
  Widget build(BuildContext context) => const Center(
        child: Text('Open eRide on Android or the web to make this payment.'),
      );
}
