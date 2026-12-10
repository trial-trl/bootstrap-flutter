import 'package:flutter/material.dart';

import '../../focus_ring.dart';
import 'custom_text_button.dart';

/// A web address: the text action of [DsTextButton] with the address
/// without the scheme, underlined (a link is not told by its color alone).
/// Opening it is the app's: [onOpen] gets the address.
class DsLink extends StatelessWidget {
  const DsLink({super.key, required this.link, required this.onOpen});

  final String link;

  /// Opens [link] (in the app: `url_launcher`).
  final ValueChanged<Uri>? onOpen;

  @override
  Widget build(BuildContext context) {
    final tokens = dsTokensOf(context);
    final open = onOpen;

    return DsFocusRing(
      child: TextButton(
        onPressed: open == null ? null : () => open(Uri.parse(link)),
        style: DsTextButton.styleOf(tokens).copyWith(
          textStyle: WidgetStatePropertyAll(
            tokens.text.body.copyWith(decoration: TextDecoration.underline),
          ),
        ),
        child: Text(
          link
              .replaceAll(RegExp(r'https://'), '')
              .replaceAll(RegExp(r'http://'), ''),
        ),
      ),
    );
  }
}
