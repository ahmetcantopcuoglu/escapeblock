import 'package:flutter/material.dart';
import '../models/level_data.dart';
import '../models/block_model.dart';
import '../core/constants/colors.dart';

class BoardWidget extends StatelessWidget {
  final LevelData levelData;
  final double cellSize;
  final Function(BlockModel, int, int) onMoveAttempt;
  final Function(BlockModel, int) onRotateAttempt;
  final Function(BlockModel) onBreakAttempt;

  const BoardWidget({
    super.key,
    required this.levelData,
    required this.cellSize,
    required this.onMoveAttempt,
    required this.onRotateAttempt,
    required this.onBreakAttempt,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: levelData.cols * cellSize,
      height: levelData.rows * cellSize,
      decoration: BoxDecoration(
        color: AppColors.boardBackground,
        border: Border.all(color: AppColors.border, width: 2),
        borderRadius: BorderRadius.circular(8),
        boxShadow: const [BoxShadow(color: Colors.black54, blurRadius: 20)],
      ),
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          ...levelData.portals.map((p) => _buildPortal(p)),
          ...levelData.blocks.map((b) => DraggableBlock(
                key: ValueKey(b.id),
                block: b,
                cellSize: cellSize,
                onMoveAttempt: onMoveAttempt,
                onRotateAttempt: onRotateAttempt,
                onBreakAttempt: onBreakAttempt,
              )),
        ],
      ),
    );
  }

  Widget _buildPortal(portal) {
    Color pColor = AppColors.getColorByType(portal.color);
    double top = 0, left = 0, width = 0, height = 0;
    if (portal.edge == 'top') { top = -8; left = (portal.c ?? 0) * cellSize; width = portal.size * cellSize; height = 15; } 
    else if (portal.edge == 'bottom') { top = (levelData.rows * cellSize) - 7; left = (portal.c ?? 0) * cellSize; width = portal.size * cellSize; height = 15; } 
    else if (portal.edge == 'left') { top = (portal.r ?? 0) * cellSize; left = -8; width = 15; height = portal.size * cellSize; } 
    else if (portal.edge == 'right') { top = (portal.r ?? 0) * cellSize; left = (levelData.cols * cellSize) - 7; width = 15; height = portal.size * cellSize; }

    return Positioned(
      top: top, left: left, width: width, height: height,
      child: Container(
        decoration: BoxDecoration(
          color: pColor.withOpacity(0.4),
          border: Border.all(color: pColor, width: 2),
          boxShadow: [BoxShadow(color: pColor.withOpacity(0.8), blurRadius: 15)],
        ),
      ),
    );
  }
}

class DraggableBlock extends StatefulWidget {
  final BlockModel block;
  final double cellSize;
  final Function(BlockModel, int, int) onMoveAttempt;
  final Function(BlockModel, int) onRotateAttempt;
  final Function(BlockModel) onBreakAttempt;

  const DraggableBlock({super.key, required this.block, required this.cellSize, required this.onMoveAttempt, required this.onRotateAttempt, required this.onBreakAttempt});

  @override
  State<DraggableBlock> createState() => _DraggableBlockState();
}

class _DraggableBlockState extends State<DraggableBlock> {
  double _accumulatedDx = 0;
  double _accumulatedDy = 0;
  Axis? _dragAxis;

  @override
  Widget build(BuildContext context) {
    double blockWidth = 0, blockHeight = 0;
    for (var cell in widget.block.cells) {
      if ((cell[1] + 1) * widget.cellSize > blockWidth) blockWidth = (cell[1] + 1) * widget.cellSize;
      if ((cell[0] + 1) * widget.cellSize > blockHeight) blockHeight = (cell[0] + 1) * widget.cellSize;
    }

    return AnimatedPositioned(
      duration: const Duration(milliseconds: 120),
      curve: Curves.easeOutCubic,
      top: widget.block.r * widget.cellSize,
      left: widget.block.c * widget.cellSize,
      child: GestureDetector(
        behavior: HitTestBehavior.translucent,
        onPanStart: (details) {
          if (widget.block.type.startsWith('gray')) return; // YENİ: Gri engeller kilitli
          _accumulatedDx = 0; _accumulatedDy = 0; _dragAxis = null;
        },
        onPanUpdate: (details) {
          if (widget.block.type.startsWith('gray')) return; // YENİ: Gri engeller kilitli
          if (_dragAxis == null) {
            if (details.delta.dx.abs() > details.delta.dy.abs()) _dragAxis = Axis.horizontal;
            else if (details.delta.dy.abs() > details.delta.dx.abs()) _dragAxis = Axis.vertical;
          }
          double triggerThreshold = widget.cellSize * 0.7;
          if (_dragAxis == Axis.horizontal) {
            _accumulatedDx += details.delta.dx;
            if (_accumulatedDx > triggerThreshold) { widget.onMoveAttempt(widget.block, 0, 1); _accumulatedDx -= widget.cellSize; } 
            else if (_accumulatedDx < -triggerThreshold) { widget.onMoveAttempt(widget.block, 0, -1); _accumulatedDx += widget.cellSize; }
          } else if (_dragAxis == Axis.vertical) {
            _accumulatedDy += details.delta.dy;
            if (_accumulatedDy > triggerThreshold) { widget.onMoveAttempt(widget.block, 1, 0); _accumulatedDy -= widget.cellSize; } 
            else if (_accumulatedDy < -triggerThreshold) { widget.onMoveAttempt(widget.block, -1, 0); _accumulatedDy += widget.cellSize; }
          }
        },
        // YENİ: Sürüklenen araçları yakalayan Hedef (DragTarget)
        child: DragTarget<String>(
          onAcceptWithDetails: (details) {
            String action = details.data;
            if (action == 'rotate_right') widget.onRotateAttempt(widget.block, 90);
            else if (action == 'rotate_left') widget.onRotateAttempt(widget.block, -90);
            else if (action == 'hammer') widget.onBreakAttempt(widget.block);
          },
          builder: (context, candidateData, rejectedData) {
            return SizedBox(
              width: blockWidth, height: blockHeight,
              child: Stack(
                clipBehavior: Clip.none,
                children: widget.block.cells.map((cell) {
                  Color baseColor = AppColors.getColorByType(widget.block.type);
                  double visualCellSize = widget.cellSize - 4.0;
                  return Positioned(
                    top: (cell[0] * widget.cellSize) + 2.0, left: (cell[1] * widget.cellSize) + 2.0,
                    child: Container(
                      width: visualCellSize, height: visualCellSize,
                      decoration: BoxDecoration(
                        gradient: RadialGradient(colors: [baseColor.withOpacity(0.85), baseColor], radius: 0.7),
                        borderRadius: BorderRadius.circular(widget.cellSize * 0.15),
                        border: Border.all(color: candidateData.isNotEmpty ? Colors.white : Colors.white30, width: candidateData.isNotEmpty ? 2.0 : 1.0),
                        boxShadow: [
                          BoxShadow(color: Colors.black.withOpacity(0.4), offset: const Offset(3, 3), blurRadius: 5),
                          BoxShadow(color: baseColor.withOpacity(0.7), blurRadius: 15, spreadRadius: 2),
                        ],
                      ),
                    ),
                  );
                }).toList(),
              ),
            );
          },
        ),
      ),
    );
  }
}