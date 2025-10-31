import 'package:flutter/material.dart';

typedef ModeSelectedCallback = void Function(int mode);

class ModeSwitcher extends StatelessWidget {
  final int currentMode;
  final ModeSelectedCallback onModeSelected;
  final bool listenEnabled;

  const ModeSwitcher({
    super.key,
    required this.currentMode,
    required this.onModeSelected,
    this.listenEnabled = true,
  });

  @override
  Widget build(BuildContext context) {
    // Determine text color based on brightness of the container's background
    // This is a common pattern, but you might want to pass it if it's more dynamic
    const Color buttonTextColor = Colors.white;

    return Container(
      padding: const EdgeInsets.symmetric(
          horizontal: 12, vertical: 8), // Adjusted padding
      decoration: BoxDecoration(
        color: Colors.black
            .withOpacity(0.75), // Consistent with AudioPlayerScreen's switcher
        borderRadius: BorderRadius.circular(24), // Consistent radius
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.3),
            blurRadius: 8,
            offset: const Offset(0, 2),
          )
        ],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          _ModeButton(
            icon: Icons.chrome_reader_mode_outlined,
            label: 'Read',
            selected: currentMode == 0,
            onTap: () => onModeSelected(0),
            textColor: buttonTextColor,
            disabled: false,
          ),
          const SizedBox(width: 12),
          _ModeButton(
            icon: Icons.headset_outlined,
            label: 'Listen',
            selected: currentMode == 1,
            onTap: () => onModeSelected(1),
            textColor: buttonTextColor,
            disabled: !listenEnabled,
          ),
        ],
      ),
    );
  }
}

// Copied and adapted from read_summary_screen.dart and audio_player_screen.dart
class _ModeButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool selected;
  final VoidCallback onTap;
  final Color textColor;
  final bool disabled;

  const _ModeButton({
    required this.icon,
    required this.label,
    required this.selected,
    required this.onTap,
    required this.textColor,
    this.disabled = false,
  });

  @override
  Widget build(BuildContext context) {
    // Using Material and InkWell for better tap feedback and theming consistency
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: disabled ? null : onTap,
        borderRadius:
            BorderRadius.circular(20), // Rounded corners for the tap area
        splashColor: disabled
            ? Colors.transparent
            : Colors.deepPurpleAccent.withOpacity(0.1),
        highlightColor: disabled
            ? Colors.transparent
            : Colors.deepPurpleAccent.withOpacity(0.05),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.symmetric(
              horizontal: 16, vertical: 8), // Adjusted padding
          decoration: BoxDecoration(
            color: (selected && !disabled)
                ? Colors.deepPurpleAccent.withOpacity(0.2)
                : Colors.transparent,
            borderRadius: BorderRadius.circular(20),
          ),
          child: Row(
            children: [
              Icon(
                icon,
                color: disabled
                    ? textColor.withOpacity(0.35)
                    : (selected
                        ? Colors.deepPurpleAccent
                        : textColor.withOpacity(0.9)),
                size: 20, // Slightly smaller icon
              ),
              const SizedBox(width: 8),
              Text(
                label,
                style: TextStyle(
                  fontWeight: (selected && !disabled)
                      ? FontWeight.bold
                      : FontWeight.normal,
                  color: disabled
                      ? textColor.withOpacity(0.35)
                      : (selected
                          ? Colors.deepPurpleAccent
                          : textColor.withOpacity(0.9)),
                  fontSize: 14, // Slightly smaller text
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
