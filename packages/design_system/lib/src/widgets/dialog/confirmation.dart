import 'package:flutter/material.dart';

import '../../ds_tokens.dart';
import '../../focus_ring.dart';
import '../button/rectangular_button.dart';

/// The confirmation of an action that cannot be undone (`ConfirmDialog` of
/// the design system): the [title] as a question ("Excluir o projeto
/// Alfa?"), the consequence in [content], and two buttons that say what
/// they do: [cancelLabel] ("Manter projeto", a secondary that keeps things as
/// they are, with the initial focus) and [confirmLabel] ("Excluir projeto",
/// the primary, or the danger when [destructive]).
///
/// [sheet] draws it as a bottom sheet (top corners only, full width), else
/// as a centered panel of at most 480px. [showDsConfirmDialog] picks one by
/// the width class. A pure visual composer: the app gives the texts and the
/// actions; [body] is a slot under the [content] (a password field, when
/// the action asks for it).
class DsConfirmDialog extends StatelessWidget {
  const DsConfirmDialog({
    super.key,
    required this.title,
    required this.confirmLabel,
    required this.cancelLabel,
    this.content,
    this.body,
    this.confirmIcon,
    this.destructive = false,
    this.onConfirm,
    this.onCancel,
    this.sheet = false,
  });

  final String title;

  /// The consequence ("Os 12 arquivos do projeto também serão excluídos").
  final String? content;

  /// Extra content under [content], before the buttons.
  final Widget? body;

  /// A verb and an object; never "OK" or "Sim".
  final String confirmLabel;

  /// What keeps things as they are; never "Cancelar" or "Não".
  final String cancelLabel;
  final IconData? confirmIcon;
  final bool destructive;
  final VoidCallback? onConfirm;
  final VoidCallback? onCancel;
  final bool sheet;

  /// Smallest width of each button in a row, at text 1.0 (it grows with the
  /// text); below two of them, they stack.
  static const double buttonMinWidth = 160;

  @override
  Widget build(BuildContext context) {
    final ds = dsTokensOf(context);
    final variant = destructive
        ? DsButtonVariant.danger
        : DsButtonVariant.primary;
    // Both buttons with the same height.
    final size = DsButton.defaultSizeOf(ds, variant);
    final radius = Radius.circular(ds.radius.xl);

    final cancel = DsButton(
      title: cancelLabel,
      variant: DsButtonVariant.secondary,
      size: size,
      autofocus: true,
      onTap: onCancel,
    );
    final confirm = DsButton(
      title: confirmLabel,
      variant: variant,
      size: size,
      icon: confirmIcon,
      onTap: onConfirm,
    );

    return ConstrainedBox(
      constraints: BoxConstraints(maxWidth: sheet ? double.infinity : 480),
      child: Material(
        color: ds.colors.surface,
        elevation: 0,
        shadowColor: Colors.transparent,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: sheet
              ? BorderRadius.vertical(top: radius)
              : BorderRadius.all(radius),
          side: sheet
              ? BorderSide.none
              : BorderSide(color: ds.colors.border, width: ds.stroke.hairline),
        ),
        child: Semantics(
          scopesRoute: true,
          namesRoute: true,
          explicitChildNodes: true,
          label: title,
          child: Padding(
            padding: EdgeInsets.all(ds.space.s5),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Semantics(
                  header: true,
                  child: Text(
                    title,
                    style: ds.text.heading.copyWith(color: ds.colors.ink),
                  ),
                ),
                if (content != null) ...[
                  SizedBox(height: ds.space.s4),
                  Text(
                    content!,
                    style: ds.text.body.copyWith(color: ds.colors.ink),
                  ),
                ],
                if (body != null) ...[SizedBox(height: ds.space.s4), body!],
                SizedBox(height: ds.space.s4),
                LayoutBuilder(
                  builder: (context, constraints) {
                    // the minimum grows with the text, so a label never
                    // breaks inside a word
                    final min = MediaQuery.textScalerOf(
                      context,
                    ).scale(buttonMinWidth);
                    final row = constraints.maxWidth >= 2 * min + ds.space.s3;
                    if (!row) {
                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          cancel,
                          SizedBox(height: ds.space.s3),
                          confirm,
                        ],
                      );
                    }
                    return IntrinsicHeight(
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Expanded(child: cancel),
                          SizedBox(width: ds.space.s3),
                          Expanded(child: confirm),
                        ],
                      ),
                    );
                  },
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// The veil behind a [DsConfirmDialog]: the darker of `ink` and `ground`
/// (the dark of each theme) at 55%, as the `.tp-scrim` of the design system.
Color dsScrimColor(DsTokens tokens) {
  final c = tokens.colors;
  final dark = c.ink.computeLuminance() < c.ground.computeLuminance()
      ? c.ink
      : c.ground;
  return dark.withValues(alpha: 0.55);
}

/// Shows a [DsConfirmDialog] and completes with true only on confirm: a
/// bottom sheet in `bp-compact`, a centered panel in the other width classes.
/// Esc, the back button and a tap outside close it without confirming.
/// [wrap] lets the app put its own widgets around the dialog.
Future<bool> showDsConfirmDialog({
  required BuildContext context,
  required String title,
  required String confirmLabel,
  required String cancelLabel,
  String? content,
  Widget? body,
  IconData? confirmIcon,
  bool destructive = false,
  Widget Function(BuildContext context, Widget dialog)? wrap,
}) async {
  final tokens = dsTokensOf(context);
  final compact = DsBreakpoint.of(context) == DsBreakpoint.compact;

  Widget dialog(BuildContext context, {required bool sheet}) {
    final child = DsConfirmDialog(
      title: title,
      content: content,
      body: body,
      confirmLabel: confirmLabel,
      cancelLabel: cancelLabel,
      confirmIcon: confirmIcon,
      destructive: destructive,
      sheet: sheet,
      onConfirm: () => Navigator.of(context).pop(true),
      onCancel: () => Navigator.of(context).pop(false),
    );
    return wrap == null ? child : wrap(context, child);
  }

  final bool? result;
  if (compact) {
    result = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: Colors.transparent,
      elevation: 0,
      barrierColor: dsScrimColor(tokens),
      builder: (context) => dialog(context, sheet: true),
    );
  } else {
    result = await showDialog<bool>(
      context: context,
      barrierColor: dsScrimColor(tokens),
      builder: (context) => Center(
        child: Padding(
          padding: EdgeInsets.all(tokens.space.s5),
          child: dialog(context, sheet: false),
        ),
      ),
    );
  }
  return result == true;
}
