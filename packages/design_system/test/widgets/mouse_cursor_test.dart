import 'package:design_system/design_system.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';

Widget _app(Widget child) => MaterialApp(
  theme: buildDsTheme(DsThemes.trial),
  home: Scaffold(body: Center(child: child)),
);

/// The cursor the mouse shows over the center of [finder].
Future<MouseCursor?> _cursorOver(WidgetTester tester, Finder finder) async {
  final gesture = await tester.createGesture(kind: PointerDeviceKind.mouse);
  addTearDown(gesture.removePointer);
  await gesture.addPointer(location: Offset.zero);
  await gesture.moveTo(tester.getCenter(finder));
  await tester.pump();

  return RendererBinding.instance.mouseTracker.debugDeviceActiveCursor(1);
}

void _noop() {}

/// Every control that takes a click shows the hand ("link") under the mouse
/// and the disabled one the arrow: the buttons and fields of the design system and the Material controls of its
/// theme.
void main() {
  final clickable = <String, Widget>{
    'DsButton': const DsButton(title: 'Salvar', onTap: _noop),
    'DsTextButton': const DsTextButton(title: 'Ver', onTap: _noop),
    'DsIconButton': const DsIconButton(
      icon: Symbols.close_rounded,
      label: 'Fechar',
      onPressed: _noop,
    ),
    'FilledButton': const FilledButton(onPressed: _noop, child: Text('A')),
    'OutlinedButton': const OutlinedButton(onPressed: _noop, child: Text('A')),
    'TextButton': const TextButton(onPressed: _noop, child: Text('A')),
    'IconButton': const IconButton(
      onPressed: _noop,
      icon: DsIcon(Symbols.close_rounded),
    ),
    'ListTile': const SizedBox(
      width: 300,
      child: ListTile(title: Text('Linha'), onTap: _noop),
    ),
    'Switch': Switch(value: true, onChanged: (_) {}),
    'Checkbox': Checkbox(value: true, onChanged: (_) {}),
    'DsFieldBox': const SizedBox(
      width: 280,
      child: DsFieldBox(onTap: _noop, child: SizedBox(height: 24)),
    ),
    'Tab': const DefaultTabController(
      length: 2,
      child: TabBar(
        tabs: [
          Tab(text: 'Um'),
          Tab(text: 'Dois'),
        ],
      ),
    ),
  };

  for (final MapEntry(key: name, value: widget) in clickable.entries) {
    testWidgets('$name shows the hand under the mouse', (tester) async {
      await tester.pumpWidget(_app(widget));
      final target = name == 'Tab' ? find.text('Dois') : find.byWidget(widget);

      expect(await _cursorOver(tester, target), SystemMouseCursors.click);
    });
  }

  final disabled = <String, Widget>{
    'DsButton': const DsButton(title: 'Salvar', onTap: _noop, disabled: true),
    'DsIconButton': const DsIconButton(
      icon: Symbols.close_rounded,
      label: 'Fechar',
      onPressed: null,
    ),
    'FilledButton': const FilledButton(onPressed: null, child: Text('A')),
    'ListTile': const SizedBox(
      width: 300,
      child: ListTile(title: Text('Linha'), onTap: _noop, enabled: false),
    ),
    'DsFieldBox': const SizedBox(
      width: 280,
      child: DsFieldBox(child: SizedBox(height: 24)),
    ),
  };

  for (final MapEntry(key: name, value: widget) in disabled.entries) {
    testWidgets('$name disabled shows the arrow', (tester) async {
      await tester.pumpWidget(_app(widget));

      expect(
        await _cursorOver(tester, find.byWidget(widget)),
        SystemMouseCursors.basic,
      );
    });
  }

  test('the theme asks for the hand on every Material control', () {
    final theme = buildDsTheme(DsThemes.trial);

    for (final style in [
      theme.filledButtonTheme.style,
      theme.elevatedButtonTheme.style,
      theme.outlinedButtonTheme.style,
      theme.textButtonTheme.style,
      theme.iconButtonTheme.style,
      theme.segmentedButtonTheme.style,
    ]) {
      expect(style?.mouseCursor, dsClickCursor);
    }
    expect(theme.listTileTheme.mouseCursor, dsClickCursor);
    expect(theme.tabBarTheme.mouseCursor, dsClickCursor);
    expect(theme.checkboxTheme.mouseCursor, dsClickCursor);
    expect(theme.switchTheme.mouseCursor, dsClickCursor);
    expect(theme.radioTheme.mouseCursor, dsClickCursor);
    expect(theme.popupMenuTheme.mouseCursor, dsClickCursor);
  });
}
