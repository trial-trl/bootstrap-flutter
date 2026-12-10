import 'package:flutter/widgets.dart';

/// The cursor of every control that takes a click: the hand over an enabled
/// control and the arrow over a disabled one. Set on the design system
/// buttons, on the theme of the Material controls and on clickable cards.
const WidgetStateMouseCursor dsClickCursor = WidgetStateMouseCursor.clickable;

/// The cursor of a clickable area that is not a button (an `InkWell` of a
/// card or a field): the hand when [enabled], the arrow when not.
MouseCursor dsCursorOf({required bool enabled}) =>
    enabled ? SystemMouseCursors.click : SystemMouseCursors.basic;
