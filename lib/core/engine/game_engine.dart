import '../../models/block_model.dart';
import '../../models/level_data.dart';

class GameEngine {
  final LevelData levelData;
  final Function(BlockModel) onBlockEscaped;
  final Function() onWrongPortal;

  GameEngine(this.levelData, {required this.onBlockEscaped, required this.onWrongPortal});

  bool attemptMove(BlockModel block, int dR, int dC) {
    bool canMove = true;
    bool isExiting = false;
    bool hitWrongPortal = false;

    for (var cell in block.cells) {
      int newR = block.r + cell[0] + dR;
      int newC = block.c + cell[1] + dC;
      bool inBounds = true;

      // Sınır Kontrolü
      if (newR < 0 || newR >= levelData.rows || newC < 0 || newC >= levelData.cols) {
        inBounds = false;
      }

      if (!inBounds) {
        bool isPortalArea = false;
        bool isColorMatch = false;

        // Portal Kontrolü
        for (var p in levelData.portals) {
          bool matches = false;
          if (p.edge == 'top' && newR < 0 && newC >= (p.c ?? 0) && newC < (p.c ?? 0) + p.size) matches = true;
          if (p.edge == 'bottom' && newR >= levelData.rows && newC >= (p.c ?? 0) && newC < (p.c ?? 0) + p.size) matches = true;
          if (p.edge == 'left' && newC < 0 && newR >= (p.r ?? 0) && newR < (p.r ?? 0) + p.size) matches = true;
          if (p.edge == 'right' && newC >= levelData.cols && newR >= (p.r ?? 0) && newR < (p.r ?? 0) + p.size) matches = true;

          if (matches) {
            isPortalArea = true;
            if (!block.type.startsWith('void') && p.color == block.type) isColorMatch = true;
          }
        }

        if (isColorMatch && isPortalArea) {
          isExiting = true;
        } else {
          canMove = false;
          if (isPortalArea && !isColorMatch) hitWrongPortal = true;
          break;
        }
      }

      // Başka bloğa çarpma kontrolü
      if (!isExiting && canMove) {
        for (var other in levelData.blocks) {
          if (other.id != block.id) {
            for (var oCell in other.cells) {
              if (other.r + oCell[0] == newR && other.c + oCell[1] == newC) {
                canMove = false;
              }
            }
          }
        }
      }
    }

    if (canMove) {
      block.r += dR;
      block.c += dC;
      if (isExiting) {
        onBlockEscaped(block);
      }
      return true;
    } else {
      if (hitWrongPortal) {
        onWrongPortal();
      }
      return false;
    }
  }
}