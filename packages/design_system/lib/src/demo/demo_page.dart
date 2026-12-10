import 'package:flutter/material.dart';
import 'package:material_symbols_icons/symbols.dart';

import '../ds_tokens.dart';
import '../icons.dart';
import '../widgets/block/live_dot.dart';
import '../widgets/block/status_badge.dart';
import '../widgets/button/custom_text_button.dart';
import '../widgets/button/link.dart';
import '../widgets/button/quantity_stepper.dart';
import '../widgets/button/rectangular_button.dart';
import '../widgets/dialog/confirmation.dart';
import '../widgets/form/input/affix.dart';
import '../widgets/form/input/input_wrapper.dart';
import '../widgets/layout/fluid_grid.dart';
import '../widgets/toast/feedback.dart';

/// Demo of the design system with the active theme: colors, text roles,
/// spaces, radii and a section per component.
///
/// Handy to check a theme by eye. Labels are pt-BR literals on purpose: this
/// page is a package tool, not app UI.
class DsDemoPage extends StatelessWidget {
  const DsDemoPage({super.key});

  @override
  Widget build(BuildContext context) {
    return const Scaffold(body: SingleChildScrollView(child: DsDemoSheet()));
  }
}

/// The content of [DsDemoPage], without scrolling.
class DsDemoSheet extends StatelessWidget {
  const DsDemoSheet({super.key});

  @override
  Widget build(BuildContext context) {
    final ds = context.ds;
    return ColoredBox(
      color: ds.colors.ground,
      child: Padding(
        padding: EdgeInsets.all(ds.space.s5),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text('TRIAL', style: ds.text.brandName),
            SizedBox(height: ds.space.s5),
            const _Section(title: 'Cores', child: _Colors()),
            const _Section(title: 'Tipografia', child: _Typography()),
            const _Section(title: 'Espaços e cantos', child: _Spaces()),
            const _Section(title: 'Botões', child: _Buttons()),
            const _Section(title: 'Campos', child: _Fields()),
            const _Section(title: 'Estados e avisos', child: _States()),
            const _Section(title: 'Quantidade', child: _Stepper()),
            const _Section(title: 'Confirmação', child: _Confirm()),
            const _Section(title: 'Grade fluida', child: _Grid()),
          ],
        ),
      ),
    );
  }
}

class _Section extends StatelessWidget {
  const _Section({required this.title, required this.child});

  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final ds = context.ds;
    return Padding(
      padding: EdgeInsets.only(bottom: ds.space.s5),
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: ds.colors.surface,
          borderRadius: BorderRadius.circular(ds.radius.lg),
        ),
        child: Padding(
          padding: EdgeInsets.all(ds.space.s5),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(title, style: ds.text.heading),
              SizedBox(height: ds.space.s4),
              child,
            ],
          ),
        ),
      ),
    );
  }
}

class _Colors extends StatelessWidget {
  const _Colors();

  @override
  Widget build(BuildContext context) {
    final ds = context.ds;
    return Wrap(
      spacing: ds.space.s3,
      runSpacing: ds.space.s3,
      children: [
        for (final MapEntry(key: name, value: color)
            in ds.colors.toMap().entries)
          SizedBox(
            width: 120,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  height: ds.size.touchMin,
                  decoration: BoxDecoration(
                    color: color,
                    borderRadius: BorderRadius.circular(ds.radius.sm),
                    border: Border.all(
                      color: ds.colors.border,
                      width: ds.stroke.hairline,
                    ),
                  ),
                ),
                SizedBox(height: ds.space.s1),
                Text(
                  name,
                  style: ds.text.small.copyWith(color: ds.colors.inkMuted),
                ),
              ],
            ),
          ),
      ],
    );
  }
}

class _Typography extends StatelessWidget {
  const _Typography();

  @override
  Widget build(BuildContext context) {
    final ds = context.ds;
    final samples = {
      'hero': '1.280',
      'title': 'Configurações',
      'heading': 'Conta',
      'subtitle': 'Nome do item',
      'label': '12 itens',
      'button-lg': 'Continuar',
      'body': 'Texto corrido de uma descrição ou mensagem.',
      'small': 'Atualizado há 12 min',
    };
    final styles = ds.text.toMap();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (final MapEntry(key: role, value: sample) in samples.entries)
          Padding(
            padding: EdgeInsets.only(bottom: ds.space.s2),
            child: Text.rich(
              TextSpan(
                children: [
                  TextSpan(
                    text: '$role  ',
                    style: ds.text.small.copyWith(color: ds.colors.inkMuted),
                  ),
                  TextSpan(text: sample, style: styles[role]),
                ],
              ),
            ),
          ),
      ],
    );
  }
}

class _Spaces extends StatelessWidget {
  const _Spaces();

  @override
  Widget build(BuildContext context) {
    final ds = context.ds;
    final space = ds.space;
    final radius = ds.radius;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (final (name, value) in [
          ('s1', space.s1),
          ('s2', space.s2),
          ('s3', space.s3),
          ('s4', space.s4),
          ('s5', space.s5),
          ('s6', space.s6),
          ('s7', space.s7),
        ])
          Padding(
            padding: EdgeInsets.only(bottom: space.s1),
            child: Row(
              children: [
                SizedBox(width: 48, child: Text(name, style: ds.text.small)),
                Container(
                  width: value * 4,
                  height: space.s4,
                  color: ds.colors.brandSoft,
                ),
              ],
            ),
          ),
        SizedBox(height: space.s3),
        Wrap(
          spacing: space.s3,
          runSpacing: space.s3,
          children: [
            for (final (name, value) in [
              ('sm', radius.sm),
              ('md', radius.md),
              ('lg', radius.lg),
              ('xl', radius.xl),
              ('full', radius.full),
            ])
              Container(
                width: 96,
                height: ds.size.touchDefault,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: ds.colors.surfaceAlt,
                  borderRadius: BorderRadius.circular(value),
                  border: Border.all(
                    color: ds.colors.borderStrong,
                    width: ds.stroke.control,
                  ),
                ),
                child: Text(name, style: ds.text.small),
              ),
          ],
        ),
      ],
    );
  }
}

class _Buttons extends StatelessWidget {
  const _Buttons();

  @override
  Widget build(BuildContext context) {
    final ds = context.ds;
    return Wrap(
      spacing: ds.space.s3,
      runSpacing: ds.space.s3,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        DsButton(
          title: 'Salvar alterações',
          icon: Symbols.check_rounded,
          onTap: () {},
        ),
        DsButton(
          title: 'Voltar',
          variant: DsButtonVariant.secondary,
          onTap: () {},
        ),
        DsButton(
          title: 'Ver detalhes',
          variant: DsButtonVariant.quiet,
          onTap: () {},
        ),
        DsButton(
          title: 'Excluir',
          variant: DsButtonVariant.danger,
          onTap: () {},
        ),
        const DsButton(title: 'Indisponível', disabled: true),
        DsButton(
          title: 'Enviar',
          loading: true,
          loadingLabel: 'Enviando…',
          busyLabel: 'Em andamento',
          onTap: () {},
        ),
        DsIconButton(
          icon: Symbols.edit_rounded,
          label: 'Editar perfil',
          onPressed: () {},
        ),
        DsIconButton(
          icon: Symbols.delete_rounded,
          label: 'Excluir arquivo',
          variant: DsIconButtonVariant.danger,
          onPressed: () {},
        ),
        DsTextButton(title: 'Ver tudo', onTap: () {}),
        DsLink(link: 'https://trialent.com', onOpen: (_) {}),
      ],
    );
  }
}

class _Fields extends StatelessWidget {
  const _Fields();

  @override
  Widget build(BuildContext context) {
    final ds = context.ds;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const DsFieldBox(
          label: 'Nome',
          helper: 'Como aparece para os outros usuários',
          child: TextField(decoration: InputDecoration(hintText: 'Ana')),
        ),
        SizedBox(height: ds.space.s4),
        const DsFieldBox(
          label: 'Peso',
          suffix: DsFieldAffix('kg', trailing: true),
          child: TextField(),
        ),
        SizedBox(height: ds.space.s4),
        const DsFieldBox(
          label: 'Senha',
          error: 'Informe 8 caracteres ou mais.',
          child: TextField(obscureText: true),
        ),
        SizedBox(height: ds.space.s4),
        const DsFieldBox(
          label: 'Código',
          enabled: false,
          child: TextField(enabled: false),
        ),
      ],
    );
  }
}

class _States extends StatelessWidget {
  const _States();

  @override
  Widget build(BuildContext context) {
    final ds = context.ds;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Wrap(
          spacing: ds.space.s2,
          runSpacing: ds.space.s2,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: const [
            DsStatusBadge(
              tone: DsTone.success,
              icon: Symbols.check_rounded,
              label: 'Concluído',
            ),
            DsStatusBadge(
              tone: DsTone.warning,
              icon: Symbols.cloud_off_rounded,
              label: 'Sem conexão',
            ),
            DsStatusBadge(
              tone: DsTone.danger,
              icon: Symbols.block_rounded,
              label: 'Recusado',
            ),
            DsStatusBadge(
              tone: DsTone.info,
              icon: Symbols.schedule_rounded,
              label: 'Aguardando',
            ),
            DsStatusBadge(
              tone: DsTone.neutral,
              icon: Symbols.draft_rounded,
              label: 'Rascunho',
            ),
            DsStatusBadge(
              tone: DsTone.brand,
              icon: Symbols.star_rounded,
              label: 'Novo',
            ),
            DsLiveDot(live: true, label: 'Ao vivo'),
            DsLiveDot(live: false, label: 'Sem conexão'),
          ],
        ),
        SizedBox(height: ds.space.s4),
        const DsFeedback(
          tone: DsFeedbackTone.success,
          title: 'Alterações salvas',
        ),
        SizedBox(height: ds.space.s3),
        DsFeedback(
          tone: DsFeedbackTone.danger,
          title: 'Não foi possível salvar',
          message: 'Confira a conexão e tente de novo.',
          actionLabel: 'Tentar de novo',
          onAction: () {},
        ),
        SizedBox(height: ds.space.s3),
        const DsFeedback(title: 'Uma nova versão está disponível'),
      ],
    );
  }
}

class _Stepper extends StatefulWidget {
  const _Stepper();

  @override
  State<_Stepper> createState() => _StepperState();
}

class _StepperState extends State<_Stepper> {
  int _value = 2;

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: AlignmentDirectional.centerStart,
      child: DsQuantityStepper(
        value: _value,
        onChanged: (value) => setState(() => _value = value),
        valueLabel: 'Quantidade de ingressos',
        decreaseLabel: 'Diminuir ingressos',
        increaseLabel: 'Aumentar ingressos',
      ),
    );
  }
}

class _Confirm extends StatelessWidget {
  const _Confirm();

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: AlignmentDirectional.centerStart,
      child: DsConfirmDialog(
        title: 'Excluir o projeto Alfa?',
        content: 'Os arquivos do projeto também serão excluídos.',
        confirmLabel: 'Excluir projeto',
        cancelLabel: 'Manter projeto',
        destructive: true,
        onConfirm: () {},
        onCancel: () {},
      ),
    );
  }
}

class _Grid extends StatelessWidget {
  const _Grid();

  @override
  Widget build(BuildContext context) {
    final ds = context.ds;
    return DsFluidGrid(
      minItemWidth: 160,
      children: [
        for (var i = 1; i <= 5; i++)
          Container(
            padding: EdgeInsets.all(ds.space.s4),
            decoration: BoxDecoration(
              color: ds.colors.surfaceAlt,
              borderRadius: BorderRadius.circular(ds.radius.md),
            ),
            child: Text('Cartão $i', style: ds.text.subtitle),
          ),
      ],
    );
  }
}
