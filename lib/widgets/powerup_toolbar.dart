import 'package:flutter/material.dart';

class PowerupToolbar extends StatelessWidget {
  final bool isHammerLocked;
  final VoidCallback onWatchAd;

  const PowerupToolbar({
    super.key,
    required this.isHammerLocked,
    required this.onWatchAd,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.05),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.white24, width: 1),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          _buildDraggableTool(icon: '↻', action: 'rotate_right', color: Colors.blueAccent),
          _buildDraggableTool(icon: '↺', action: 'rotate_left', color: Colors.blueAccent),
          _buildHammer(),
        ],
      ),
    );
  }

  Widget _buildDraggableTool({required String icon, required String action, required Color color}) {
    return Draggable<String>(
      data: action,
      feedback: Material(
        color: Colors.transparent,
        child: Text(icon, style: TextStyle(fontSize: 50, color: color, shadows: [Shadow(color: color, blurRadius: 15)])),
      ),
      childWhenDragging: Opacity(opacity: 0.3, child: _ToolIcon(icon: icon, color: color)),
      child: _ToolIcon(icon: icon, color: color),
    );
  }

  Widget _buildHammer() {
    if (isHammerLocked) {
      return GestureDetector(
        onTap: onWatchAd,
        child: Stack(
          alignment: Alignment.bottomRight,
          children: [
            const _ToolIcon(icon: '🔨', color: Colors.grey),
            Container(
              decoration: const BoxDecoration(color: Colors.black, shape: BoxShape.circle),
              child: const Icon(Icons.lock, color: Colors.white, size: 18),
            )
          ],
        ),
      );
    }
    return _buildDraggableTool(icon: '🔨', action: 'hammer', color: Colors.redAccent);
  }
}

class _ToolIcon extends StatelessWidget {
  final String icon;
  final Color color;
  const _ToolIcon({required this.icon, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 60, height: 60,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(color: color, width: 2),
        gradient: RadialGradient(colors: [color.withOpacity(0.3), Colors.black26]),
      ),
      child: Center(child: Text(icon, style: const TextStyle(fontSize: 28, color: Colors.white))),
    );
  }
}