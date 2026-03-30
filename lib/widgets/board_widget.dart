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
          // 1. IZGARA VE UÇURUM (Level 11 Gap) ÇİZİMİ
          ...List.generate(levelData.rows, (r) {
            return List.generate(levelData.cols, (c) {
              // Eğer bu sütun bir uçurumsa (splitBoard) farklı çiz
              bool isGap = levelData.splitBoard && c == levelData.gapCol;
              return Positioned(
                top: r * cellSize,
                left: c * cellSize,
                child: Container(
                  width: cellSize,
                  height: cellSize,
                  decoration: BoxDecoration(
                    color: isGap ? Colors.black : Colors.transparent,
                    border: Border.all(
                      color: isGap ? Colors.blueGrey.withOpacity(0.5) : Colors.white10,
                      width: 0.5,
                    ),
                  ),
                  child: isGap 
                    ? Icon(Icons.blur_on, color: Colors.blueGrey.withOpacity(0.3), size: 16) 
                    : null,
                ),
              );
            });
          }).expand((e) => e),

          // 2. IŞINLANMA KAPILARI (Teleport Gates)
          if (levelData.teleportGates != null)
            ...levelData.teleportGates!.map((gate) => Positioned(
              top: gate['r'] * cellSize,
              left: gate['c'] * cellSize,
              child: Container(
                width: cellSize,
                height: cellSize,
                decoration: BoxDecoration(
                  border: Border.all(color: Colors.cyanAccent, width: 2),
                  boxShadow: [
                    BoxShadow(color: Colors.cyan.withOpacity(0.5), blurRadius: 10, spreadRadius: 2)
                  ],
                  borderRadius: BorderRadius.circular(4),
                ),
                child: const Icon(Icons.auto_awesome, color: Colors.cyanAccent, size: 18),
              ),
            )),

          // 3. DIŞ PORTALLAR
          ...levelData.portals.map((p) => _buildPortal(p)),

          // 4. BLOKLAR (Hareketli ve Sabit)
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
    
    if (portal.edge == 'top') { 
      top = -12; left = (portal.c ?? 0) * cellSize; width = portal.size * cellSize; height = 20; 
    } else if (portal.edge == 'bottom') { 
      top = (levelData.rows * cellSize) - 8; left = (portal.c ?? 0) * cellSize; width = portal.size * cellSize; height = 20; 
    } else if (portal.edge == 'left') { 
      top = (portal.r ?? 0) * cellSize; left = -12; width = 20; height = portal.size * cellSize; 
    } else if (portal.edge == 'right') { 
      top = (portal.r ?? 0) * cellSize; left = (levelData.cols * cellSize) - 8; width = 20; height = portal.size * cellSize; 
    }

    return Positioned(
      top: top, left: left, width: width, height: height,
      child: Container(
        decoration: BoxDecoration(
          color: pColor.withOpacity(0.3),
          borderRadius: BorderRadius.circular(4),
          border: Border.all(color: pColor, width: 3),
          boxShadow: [
            BoxShadow(color: pColor.withOpacity(0.8), blurRadius: 20, spreadRadius: 2)
          ],
        ),
        child: Center(
          child: Container(
            width: width > height ? width * 0.8 : 4,
            height: height > width ? height * 0.8 : 4,
            color: Colors.white24,
          ),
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
    // Bloğun tipine göre gri engelleri veya boşlukları hareket ettirilemez yap
    bool isStatic = widget.block.type.startsWith('gray') || widget.block.type.startsWith('void');

    double blockWidth = 0, blockHeight = 0;
    for (var cell in widget.block.cells) {
      if ((cell[1] + 1) * widget.cellSize > blockWidth) blockWidth = (cell[1] + 1) * widget.cellSize;
      if ((cell[0] + 1) * widget.cellSize > blockHeight) blockHeight = (cell[0] + 1) * widget.cellSize;
    }

    return AnimatedPositioned(
      duration: const Duration(milliseconds: 150),
      curve: Curves.easeOutCubic,
      top: widget.block.r * widget.cellSize,
      left: widget.block.c * widget.cellSize,
      child: GestureDetector(
        behavior: HitTestBehavior.translucent,
        onPanStart: (details) {
          if (isStatic) return;
          _accumulatedDx = 0; _accumulatedDy = 0; _dragAxis = null;
        },
        onPanUpdate: (details) {
          if (isStatic) return;
          if (_dragAxis == null) {
            if (details.delta.dx.abs() > details.delta.dy.abs()) _dragAxis = Axis.horizontal;
            else if (details.delta.dy.abs() > details.delta.dx.abs()) _dragAxis = Axis.vertical;
          }
          
          double triggerThreshold = widget.cellSize * 0.5; // Hassasiyet artırıldı
          if (_dragAxis == Axis.horizontal) {
            _accumulatedDx += details.delta.dx;
            if (_accumulatedDx > triggerThreshold) { widget.onMoveAttempt(widget.block, 0, 1); _accumulatedDx = 0; } 
            else if (_accumulatedDx < -triggerThreshold) { widget.onMoveAttempt(widget.block, 0, -1); _accumulatedDx = 0; }
          } else if (_dragAxis == Axis.vertical) {
            _accumulatedDy += details.delta.dy;
            if (_accumulatedDy > triggerThreshold) { widget.onMoveAttempt(widget.block, 1, 0); _accumulatedDy = 0; } 
            else if (_accumulatedDy < -triggerThreshold) { widget.onMoveAttempt(widget.block, -1, 0); _accumulatedDy = 0; }
          }
        },
        child: DragTarget<String>(
          onAcceptWithDetails: (details) {
            if (details.data == 'hammer') widget.onBreakAttempt(widget.block);
            if (isStatic) return;
            if (details.data == 'rotate_right') widget.onRotateAttempt(widget.block, 90);
            else if (details.data == 'rotate_left') widget.onRotateAttempt(widget.block, -90);
          },
          builder: (context, candidateData, rejectedData) {
            return SizedBox(
              width: blockWidth, height: blockHeight,
              child: Stack(
                clipBehavior: Clip.none,
                children: widget.block.cells.map((cell) {
                  Color baseColor = AppColors.getColorByType(widget.block.type);
                  return Positioned(
                    top: (cell[0] * widget.cellSize) + 2.0,
                    left: (cell[1] * widget.cellSize) + 2.0,
                    child: Container(
                      width: widget.cellSize - 4.0,
                      height: widget.cellSize - 4.0,
                      decoration: BoxDecoration(
                        gradient: RadialGradient(
                          colors: [baseColor.withOpacity(0.8), baseColor],
                          center: Alignment.topLeft,
                          radius: 1.0,
                        ),
                        borderRadius: BorderRadius.circular(6),
                        border: Border.all(
                          color: isStatic ? Colors.white24 : Colors.white54,
                          width: isStatic ? 1 : 2,
                        ),
                        boxShadow: [
                          BoxShadow(color: Colors.black.withOpacity(0.3), offset: const Offset(2, 2), blurRadius: 4),
                          if (!isStatic) BoxShadow(color: baseColor.withOpacity(0.5), blurRadius: 10),
                        ],
                      ),
                      child: isStatic ? const Icon(Icons.lock_outline, color: Colors.white24, size: 14) : null,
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