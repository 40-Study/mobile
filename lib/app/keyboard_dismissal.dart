import 'package:flutter/material.dart';

/// Keyboard dismissal cho touch iOS, giữ nguyên các TextFieldTapRegion.
class AppKeyboardDismissal extends StatelessWidget {
  const AppKeyboardDismissal({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => Actions(
    actions: {
      EditableTextTapOutsideIntent:
          CallbackAction<EditableTextTapOutsideIntent>(
            onInvoke: (intent) {
              intent.focusNode.unfocus();
              return null;
            },
          ),
    },
    child: ScrollConfiguration(
      behavior: ScrollConfiguration.of(context).copyWith(
        keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
      ),
      child: child,
    ),
  );
}
