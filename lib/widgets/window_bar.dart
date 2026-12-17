import 'package:flutter/material.dart';
import 'package:window_manager/legacy.dart';
import 'package:window_manager/window_manager.dart';

class WindowBar extends StatelessWidget {
  const WindowBar({super.key});

  @override
  Widget build(BuildContext context) {
    return DragToMoveArea(
      child: Container(
        height: 38,
        color: const Color(0xFF09090B),
        child: Row(
          children: [
            const SizedBox(width: 14),
            Container(
              width: 20,
              height: 20,
              decoration: BoxDecoration(
                color: const Color(0xFF10B981),
                borderRadius: BorderRadius.circular(6),
              ),
              child: const Icon(
                Icons.auto_awesome,
                size: 12,
                color: Color(0xFF09090B),
              ),
            ),
            const SizedBox(width: 10),
            const Text(
              'Forge AI',
              style: TextStyle(
                color: Color(0xFFFAFAFA),
                fontSize: 13,
                fontWeight: FontWeight.w600,
                fontFamily: 'Vazirmatn',
              ),
            ),
            const Spacer(),
            _WinBtn(
              icon: Icons.remove,
              onTap: () => windowManager.minimize(),
              hoverColor: const Color(0xFFFBBF24), // زرد
            ),
            _WinBtn(
              icon: Icons.crop_square,
              onTap: () async {
                final m = await windowManager.isMaximized();
                m ? windowManager.unmaximize() : windowManager.maximize();
              },
              hoverColor: const Color(0xFF34D399), // سبز
            ),
            _WinBtn(
              icon: Icons.close,
              onTap: () => windowManager.close(),
              hoverColor: const Color(0xFFEF4444), // قرمز
            ),
          ],
        ),
      ),
    );
  }
}

class _WinBtn extends StatefulWidget {
  final IconData icon;
  final VoidCallback onTap;
  final Color hoverColor;

  const _WinBtn({
    required this.icon,
    required this.onTap,
    required this.hoverColor,
  });

  @override
  State<_WinBtn> createState() => _WinBtnState();
}

class _WinBtnState extends State<_WinBtn> {
  bool _hovering = false;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 46,
      height: 38,
      child: InkWell(
        onTap: widget.onTap,
        onHover: (hovering) => setState(() => _hovering = hovering),
        child: Container(
          color: _hovering ? widget.hoverColor.withOpacity(0.2) : Colors.transparent,
          child: Icon(
            widget.icon,
            size: 12,
            color: _hovering ? widget.hoverColor : const Color(0xFF71717A),
          ),
        ),
      ),
    );
  }
}