import 'package:flutter/material.dart';
import 'package:material_symbols_icons/symbols.dart';

import '../../ds_tokens.dart';
import '../../focus_ring.dart';
import '../../icons.dart';
import 'confirmation.dart' show dsScrimColor;

/// The frame of the dialogs of the app: a `surface` panel with `radius-xl`,
/// a 1px `border` and no shadow, the [title] in `heading` with the close
/// button next to it, and the [child] below.
///
/// [minWidth], [minHeight], [maxWidth] and [maxHeight] bound the panel. The
/// close button shows when [onTapCloseButton] is given; its accessible name
/// is [closeLabel] (the Material "Fechar" when null). [actions] go in a
/// footer under the [child], the primary last: side by side at the end, or
/// stacked when they do not fit (a narrow window, text at 200%). With
/// [fillActions] they share the width in equal parts instead, for actions
/// of the same weight ("Imprimir" and "Compartilhar"), stacked at full width
/// when a part would be under [minActionWidth] (scaled by the text size).
///
/// [sheet] draws it as a bottom sheet (`bp-compact`):
/// the whole width, `radius-xl` on the top corners only, up to 90% of the
/// height, and lifted above the keyboard of the system. [showDsDialog] picks
/// one by the width class. A pure visual composer: the app gives the texts,
/// the content and the actions.
class DsDialog extends StatelessWidget {
  final String title;
  final Widget child;
  final double minWidth;
  final double minHeight;
  final double maxWidth;
  final double maxHeight;
  final void Function()? onTapCloseButton;
  final String? closeLabel;

  /// The buttons of the footer, the primary last.
  final List<Widget> actions;

  /// Drawn as a bottom sheet instead of a centered panel.
  final bool sheet;

  /// The [actions] share the width of the footer in equal parts.
  final bool fillActions;

  /// The narrowest an action of [fillActions] gets before they stack.
  final double minActionWidth;

  const DsDialog({
    super.key,
    required this.title,
    required this.child,
    this.minWidth = 0.0,
    this.minHeight = 0.0,
    this.maxWidth = 500,
    this.maxHeight = 500,
    this.onTapCloseButton,
    this.closeLabel,
    this.actions = const [],
    this.sheet = false,
    this.fillActions = false,
    this.minActionWidth = 160,
  });

  @override
  Widget build(BuildContext context) {
    final ds = dsTokensOf(context);
    final close = onTapCloseButton;
    final radius = Radius.circular(ds.radius.xl);

    final panel = Material(
      type: MaterialType.card,
      color: ds.colors.surface,
      elevation: 0,
      shadowColor: Colors.transparent,
      surfaceTintColor: Colors.transparent,
      shape: RoundedRectangleBorder(
        borderRadius: sheet
            ? BorderRadius.vertical(top: radius)
            : BorderRadius.all(radius),
        side: BorderSide(color: ds.colors.border, width: ds.stroke.hairline),
      ),
      clipBehavior: Clip.antiAlias,
      child: Semantics(
        scopesRoute: true,
        namesRoute: true,
        explicitChildNodes: true,
        label: title,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            Padding(
              padding: EdgeInsetsDirectional.only(
                start: ds.space.s5,
                end: close != null ? ds.space.s3 : ds.space.s5,
                top: ds.space.s3,
                bottom: ds.space.s3,
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Semantics(
                      header: true,
                      child: Text(
                        title,
                        style: ds.text.heading.copyWith(color: ds.colors.ink),
                      ),
                    ),
                  ),
                  if (close != null) ...[
                    SizedBox(width: ds.space.s2),
                    DsIconButton(
                      icon: Symbols.close_rounded,
                      label:
                          closeLabel ??
                          MaterialLocalizations.of(context).closeButtonTooltip,
                      variant: DsIconButtonVariant.quiet,
                      onPressed: close,
                    ),
                  ],
                ],
              ),
            ),
            Divider(
              height: ds.stroke.hairline,
              thickness: ds.stroke.hairline,
              color: ds.colors.border,
            ),
            Flexible(child: child),
            if (actions.isNotEmpty) ...[
              Divider(
                height: ds.stroke.hairline,
                thickness: ds.stroke.hairline,
                color: ds.colors.border,
              ),
              Padding(
                padding: EdgeInsets.all(ds.space.s4),
                child: fillActions
                    ? _FilledActions(
                        spacing: ds.space.s3,
                        minWidth: MediaQuery.textScalerOf(
                          context,
                        ).scale(minActionWidth),
                        children: actions,
                      )
                    : OverflowBar(
                        alignment: MainAxisAlignment.end,
                        overflowAlignment: OverflowBarAlignment.end,
                        overflowDirection: VerticalDirection.up,
                        spacing: ds.space.s3,
                        overflowSpacing: ds.space.s3,
                        children: actions,
                      ),
              ),
            ],
          ],
        ),
      ),
    );

    if (sheet) {
      final height = MediaQuery.sizeOf(context).height;
      return Padding(
        // the keyboard of the system pushes the sheet up
        padding: EdgeInsets.only(
          bottom: MediaQuery.viewInsetsOf(context).bottom,
        ),
        child: ConstrainedBox(
          constraints: BoxConstraints(
            minHeight: minHeight,
            maxHeight: height * 0.9,
          ),
          child: panel,
        ),
      );
    }

    return Center(
      child: Container(
        constraints: BoxConstraints(
          maxWidth: maxWidth,
          maxHeight: maxHeight,
          minWidth: minWidth,
          minHeight: minHeight,
        ),
        child: panel,
      ),
    );
  }
}

/// The actions side by side in equal parts, or stacked at full width (the
/// primary on top, as the [OverflowBar] of the footer) when a part would be
/// narrower than [minWidth].
class _FilledActions extends StatelessWidget {
  final double spacing;
  final double minWidth;
  final List<Widget> children;

  const _FilledActions({
    required this.spacing,
    required this.minWidth,
    required this.children,
  });

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      final count = children.length;
      final part = (constraints.maxWidth - spacing * (count - 1)) / count;

      if (part < minWidth) {
        return Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (final (index, child) in children.reversed.indexed) ...[
              if (index > 0) SizedBox(height: spacing),
              child,
            ],
          ],
        );
      }

      return Row(
        children: [
          for (final (index, child) in children.indexed) ...[
            if (index > 0) SizedBox(width: spacing),
            Expanded(child: child),
          ],
        ],
      );
    },
  );
}

/// Shows the dialog that [builder] gives: a bottom sheet in `bp-compact`
/// (`sheet` true, for [DsDialog.sheet]), a centered dialog in the other
/// width classes, both over the veil of the design system. Esc, the back
/// button and a tap outside close it with null (unless not [dismissible]).
Future<T?> showDsDialog<T>({
  required BuildContext context,
  required Widget Function(BuildContext context, bool sheet) builder,
  bool dismissible = true,
}) {
  final tokens = dsTokensOf(context);

  if (DsBreakpoint.of(context) == DsBreakpoint.compact) {
    return showModalBottomSheet<T>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      isDismissible: dismissible,
      enableDrag: dismissible,
      backgroundColor: Colors.transparent,
      elevation: 0,
      barrierColor: dsScrimColor(tokens),
      builder: (context) => builder(context, true),
    );
  }

  return showDialog<T>(
    context: context,
    barrierDismissible: dismissible,
    barrierColor: dsScrimColor(tokens),
    builder: (context) => Padding(
      padding: EdgeInsets.all(tokens.space.s5),
      child: builder(context, false),
    ),
  );
}
