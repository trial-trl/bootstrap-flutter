import 'package:flutter/material.dart';

import '../../ds_tokens.dart';
import '../../focus_ring.dart';

import 'rectangular_button.dart';

/// A text action of low emphasis inside lines and cards ("Ver detalhes"):
/// the `quiet` [DsButton] in its compact form, `brand-strong` text, a
/// `touch-min` (48) target, `brand-soft` on hover and the focus ring.
class DsTextButton extends StatelessWidget {
  final String? title;

  /// Text color; only a token of `context.ds` (default `brand-strong`).
  final Color? color;

  /// Null disables it.
  final Function()? onTap;

  const DsTextButton({super.key, this.title, this.color, this.onTap});

  /// The [ButtonStyle] of the text action with the [tokens].
  static ButtonStyle styleOf(DsTokens tokens, {Color? color}) {
    final style =
        DsButton.styleOf(
          tokens,
          variant: DsButtonVariant.quiet,
          padding: EdgeInsets.symmetric(horizontal: tokens.space.s3),
        ).copyWith(
          minimumSize: WidgetStatePropertyAll(
            Size.square(tokens.size.touchMin),
          ),
          textStyle: WidgetStatePropertyAll(tokens.text.label),
        );
    if (color == null) return style;
    return style.copyWith(foregroundColor: WidgetStatePropertyAll(color));
  }

  @override
  Widget build(BuildContext context) {
    return DsFocusRing(
      child: TextButton(
        onPressed: onTap,
        style: styleOf(dsTokensOf(context), color: color),
        child: Text(title ?? ''),
      ),
    );
  }
}
