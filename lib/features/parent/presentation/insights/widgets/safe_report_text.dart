import 'package:flutter/material.dart';
import 'package:study/theme/theme.dart';

/// Hiển thị text báo cáo dạng thuần: tách đoạn theo dòng, dòng "-", "•", "*"
/// thành bullet. Không parse HTML/markdown để tránh render nội dung lạ.
class SafeReportText extends StatelessWidget {
  const SafeReportText(this.text, {super.key, this.style});

  final String text;
  final TextStyle? style;

  static final _bullet = RegExp(r'^\s*[-•*]\s+');

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;
    final base =
        style ?? tt.bodyMedium?.copyWith(color: cs.slate800, height: 1.5);
    final lines = text
        .split(RegExp(r'\r?\n'))
        .map((l) => l.trimRight())
        .where((l) => l.trim().isNotEmpty)
        .toList();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (final line in lines)
          Padding(
            padding: const EdgeInsets.only(bottom: 6),
            child: _bullet.hasMatch(line)
                ? Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('•  ', style: base),
                      Expanded(
                        child: Text(
                          line.replaceFirst(_bullet, ''),
                          style: base,
                        ),
                      ),
                    ],
                  )
                : Text(line.trim(), style: base),
          ),
      ],
    );
  }
}
