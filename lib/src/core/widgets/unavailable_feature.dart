import 'package:flutter/material.dart';
import 'package:clone_whatsapp_round34/generated/l10n.dart';

/// Live builds never simulate a successful call, upload or device pairing.
class UnavailableFeature extends StatelessWidget {
  const UnavailableFeature({super.key});
  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: Text(S.of(context).feature_unavailable_title)),
        body: Center(
            child: Padding(
                padding: const EdgeInsets.all(24),
                child: Text(S.of(context).feature_unavailable_body,
                    textAlign: TextAlign.center))),
      );
}
