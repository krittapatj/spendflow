import 'package:material_ui/material_ui.dart';
import 'package:spendflow/core/utils/money_formatter.dart';
import 'package:spendflow/shared/domain/value_objects/money.dart';

const flowGap = SizedBox(height: 12);
bool flowWide(BuildContext context, double width) =>
    width >= 660 && MediaQuery.textScalerOf(context).scale(14) <= 18;

class FlowColumns extends StatelessWidget {
  const FlowColumns(this.left, this.right, {super.key});
  final Widget left, right;
  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, c) => flowWide(context, c.maxWidth)
        ? Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(child: left),
              const SizedBox(width: 16),
              Expanded(child: right),
            ],
          )
        : Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [left, flowGap, right],
          ),
  );
}

class FlowPanel extends StatelessWidget {
  const FlowPanel(this.title, this.children, {super.key});
  final String title;
  final List<Widget> children;
  @override
  Widget build(BuildContext context) => Card(
    child: Padding(
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (title.isNotEmpty) ...[
            Text(
              title,
              style: Theme.of(context).textTheme.titleMedium
                  ?.copyWith(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
          ],
          ...children,
        ],
      ),
    ),
  );
}

class FlowLink extends StatelessWidget {
  const FlowLink(
    this.icon,
    this.title,
    this.caption,
    this.open, {
    super.key,
    this.warm = false,
  });
  final IconData icon;
  final String title, caption;
  final VoidCallback open;
  final bool warm;
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return InkWell(
      onTap: open,
      borderRadius: BorderRadius.circular(12),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 12),
        child: Row(
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: warm
                    ? const Color(0xffffefdb)
                    : theme.colorScheme.primaryContainer,
                borderRadius: BorderRadius.circular(13),
              ),
              child: Icon(
                icon,
                color: warm
                    ? const Color(0xff99530b)
                    : theme.colorScheme.primary,
                size: 21,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(fontWeight: FontWeight.w600),
                  ),
                  Text(caption, style: theme.textTheme.bodySmall),
                ],
              ),
            ),
            Icon(Icons.chevron_right, color: theme.colorScheme.primary),
          ],
        ),
      ),
    );
  }
}

class FlowMetric extends StatelessWidget {
  const FlowMetric(this.label, this.amount, {super.key, this.valueKey});
  final String label;
  final Money amount;
  final Key? valueKey;
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 6),
    child: Wrap(
      alignment: WrapAlignment.spaceBetween,
      spacing: 10,
      children: [
        Text(label),
        Text(
          MoneyFormatter.format(amount),
          key: valueKey,
          style: const TextStyle(fontWeight: FontWeight.w600),
        ),
      ],
    ),
  );
}

class FlowBanner extends StatelessWidget {
  const FlowBanner(
    this.title,
    this.amount, {
    super.key,
    this.caption,
    this.valueKey,
  });
  final String title;
  final Money amount;
  final String? caption;
  final Key? valueKey;
  @override
  Widget build(BuildContext context) => Container(
    width: double.infinity,
    clipBehavior: Clip.antiAlias,
    decoration: BoxDecoration(
      borderRadius: BorderRadius.circular(18),
      gradient: const LinearGradient(
        colors: [Color(0xff064b4b), Color(0xff037968)],
      ),
    ),
    child: Stack(
      children: [
        const Positioned.fill(child: CustomPaint(painter: RiverPainter())),
        Padding(
          padding: const EdgeInsets.all(17),
          child: FractionallySizedBox(
            widthFactor: .74,
            child: DefaultTextStyle(
              style: Theme.of(context).textTheme.bodyMedium!
                  .copyWith(color: Colors.white),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title),
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      MoneyFormatter.format(amount),
                      key: valueKey,
                      style: TextStyle(
                        fontSize: MediaQuery.sizeOf(context).width >= 700
                            ? 40
                            : 29,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  if (caption != null) Text(caption!),
                ],
              ),
            ),
          ),
        ),
      ],
    ),
  );
}

class RiverPainter extends CustomPainter {
  const RiverPainter();
  @override
  void paint(Canvas canvas, Size size) {
    final scale = (size.width * .5 / 200).clamp(0.0, size.height / 150);
    canvas.translate(size.width - 200 * scale, size.height - 150 * scale);
    canvas.scale(scale);
    final paint = Paint();
    canvas.drawCircle(
      const Offset(145, 62),
      36,
      paint..color = const Color(0xffffd486),
    );
    canvas.drawPath(
      Path()
        ..moveTo(0, 150)
        ..quadraticBezierTo(64, 118, 105, 77)
        ..quadraticBezierTo(149, 36, 200, 50)
        ..lineTo(200, 150)
        ..close(),
      paint..color = const Color(0xff52bf9c),
    );
    canvas.drawPath(
      Path()
        ..moveTo(0, 150)
        ..quadraticBezierTo(40, 60, 120, 100)
        ..quadraticBezierTo(160, 110, 200, 72)
        ..lineTo(200, 150)
        ..close(),
      paint..color = const Color(0xff219481),
    );
    canvas.drawPath(
      Path()
        ..moveTo(0, 150)
        ..quadraticBezierTo(52, 109, 138, 104)
        ..quadraticBezierTo(173, 99, 200, 77)
        ..lineTo(200, 150)
        ..close(),
      paint..color = const Color(0xff0b615c),
    );
    canvas.drawPath(
      Path()
        ..moveTo(25, 150)
        ..quadraticBezierTo(51, 129, 95, 124)
        ..quadraticBezierTo(133, 119, 108, 115)
        ..quadraticBezierTo(76, 107, 151, 101)
        ..quadraticBezierTo(99, 110, 131, 113)
        ..quadraticBezierTo(158, 119, 126, 126)
        ..quadraticBezierTo(74, 140, 65, 150)
        ..close(),
      paint..color = const Color(0xffa1e3cf),
    );
  }

  @override
  bool shouldRepaint(RiverPainter oldDelegate) => false;
}

// Editors share one scrolling area and keep actions above the keyboard.
class FlowEditor extends StatelessWidget {
  const FlowEditor({
    super.key,
    required this.title,
    required this.content,
    required this.actions,
  });
  final Widget title, content;
  final List<Widget> actions;
  @override
  Widget build(BuildContext context) => Scaffold(
    body: SafeArea(
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 960),
          child: LayoutBuilder(
            builder: (context, c) {
              final compact = c.maxHeight < 360;
              final buttons = Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 6,
                ),
                child: OverflowBar(
                  alignment: MainAxisAlignment.end,
                  spacing: 8,
                  children: actions,
                ),
              );
              final form = SingleChildScrollView(
                padding: const EdgeInsets.all(12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    DefaultTextStyle(
                      style: Theme.of(context).textTheme.titleLarge!,
                      child: title,
                    ),
                    flowGap,
                    content,
                    if (compact) buttons,
                  ],
                ),
              );
              return Column(
                children: [
                  Expanded(child: form),
                  if (!compact) buttons,
                ],
              );
            },
          ),
        ),
      ),
    ),
  );
}
