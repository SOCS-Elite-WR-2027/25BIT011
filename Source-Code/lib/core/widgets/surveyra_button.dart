import 'package:material_ui/material_ui.dart';

enum SurveyraButtonStyle { filled, outlined, text }

class SurveyraButton extends StatelessWidget {
  const SurveyraButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.style = SurveyraButtonStyle.filled,
    this.semanticLabel,
    this.isLoading = false,
  });

  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;
  final SurveyraButtonStyle style;
  final String? semanticLabel;
  final bool isLoading;

  @override
  Widget build(BuildContext context) {
    final isEnabled = onPressed != null && !isLoading;
    final content = Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (isLoading) ...[
          const SizedBox(
            width: 18,
            height: 18,
            child: CircularProgressIndicator(strokeWidth: 2),
          ),
          const SizedBox(width: 10),
        ] else if (icon != null) ...[
          Icon(icon, size: 18),
          const SizedBox(width: 8),
        ],
        Text(label),
      ],
    );

    final button = switch (style) {
      SurveyraButtonStyle.filled => FilledButton(
        onPressed: isEnabled ? onPressed : null,
        child: content,
      ),
      SurveyraButtonStyle.outlined => OutlinedButton(
        onPressed: isEnabled ? onPressed : null,
        child: content,
      ),
      SurveyraButtonStyle.text => TextButton(
        onPressed: isEnabled ? onPressed : null,
        child: content,
      ),
    };

    return Semantics(
      button: true,
      enabled: isEnabled,
      label: semanticLabel ?? label,
      child: button,
    );
  }
}
