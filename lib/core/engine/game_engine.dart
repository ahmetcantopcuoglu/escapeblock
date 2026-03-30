import '../../models/block_model.dart';
import '../../models/level_data.dart';

class GameEngine {
  final LevelData levelData;
  final Function(BlockModel) onBlockEscaped;
  final Function() onWrongPortal;

  GameEngine({
    required this.levelData,
    required this.onBlockEscaped,
    required this.onWrongPortal,
  });

  bool attemptMove(BlockModel block, int dR, int dC) {
    int nextR = block.r + dR;
    int nextC = block.c + dC;

    // 1. TEMEL ÇARPIŞMA VE SINIR KONTROLÜ
    MoveResult result = _checkCollision(block, nextR, nextC);

    if (result == MoveResult.wrongPortal) {
      onWrongPortal();
      return false;
    }

    if (result == MoveResult.blocked) {
      return false;
    }

    // 2. IŞINLANMA (TELEPORT) KONTROLÜ
    if (levelData.teleportGates != null) {
      for (var gate in levelData.teleportGates!) {
        // Bloğun herhangi bir hücresi kapı koordinatına denk geliyor mu?
        bool isOnGate = block.cells.any((cell) => 
          (nextR + cell[0]) == gate['r'] && (nextC + cell[1]) == gate['c']
        );

        if (isOnGate) {
          int tR = gate['targetR'];
          int tC = gate['targetC'];

          // KRİTİK: Işınlanacağı hedef yer başka bir blokla dolu mu?
          if (_isAreaOccupied(block, tR, tC)) {
            return false; // Hedef dolu, hareket etme!
          }

          // Hedef boş, ışınla ve bitir
          block.r = tR;
          block.c = tC;
          return true;
        }
      }
    }

    // 3. HAREKETİ UYGULA
    block.r = nextR;
    block.c = nextC;

    if (result == MoveResult.escape) {
      onBlockEscaped(block);
    }

    return true;
  }

  // Belirli bir koordinat setinin başka bloklarca işgal edilip edilmediğini kontrol eder
  bool _isAreaOccupied(BlockModel movingBlock, int targetR, int targetC) {
    for (var other in levelData.blocks) {
      if (other.id == movingBlock.id) continue;

      for (var mCell in movingBlock.cells) {
        int mR = targetR + mCell[0];
        int mC = targetC + mCell[1];

        for (var oCell in other.cells) {
          if (other.r + oCell[0] == mR && other.c + oCell[1] == mC) {
            return true; // Çakışma bulundu!
          }
        }
      }
    }
    return false;
  }

  MoveResult _checkCollision(BlockModel block, int nR, int nC) {
    bool hitWrongPortal = false;

    for (var cell in block.cells) {
      int r = nR + cell[0];
      int c = nC + cell[1];

      // Uçurum (Gap) Kontrolü
      if (levelData.splitBoard && c == levelData.gapCol) return MoveResult.blocked;

      // Sınır Dışı Kontrolü (Portal Kontrolü)
      if (r < 0 || r >= levelData.rows || c < 0 || c >= levelData.cols) {
        bool canEscape = false;
        bool inPortalZone = false;

        for (var p in levelData.portals) {
          bool match = false;
          if (p.edge == 'top' && r < 0 && c >= (p.c ?? 0) && c < (p.c ?? 0) + p.size) match = true;
          if (p.edge == 'bottom' && r >= levelData.rows && c >= (p.c ?? 0) && c < (p.c ?? 0) + p.size) match = true;
          if (p.edge == 'left' && c < 0 && r >= (p.r ?? 0) && r < (p.r ?? 0) + p.size) match = true;
          if (p.edge == 'right' && c >= levelData.cols && r >= (p.r ?? 0) && r < (p.r ?? 0) + p.size) match = true;

          if (match) {
            inPortalZone = true;
            if (!block.type.startsWith('gray') && p.color == block.type) canEscape = true;
          }
        }

        if (canEscape) return MoveResult.escape;
        if (inPortalZone) hitWrongPortal = true;
        return hitWrongPortal ? MoveResult.wrongPortal : MoveResult.blocked;
      }

      // Diğer Bloklarla Çarpışma
      for (var other in levelData.blocks) {
        if (other.id == block.id) continue;
        for (var oCell in other.cells) {
          if (other.r + oCell[0] == r && other.c + oCell[1] == c) return MoveResult.blocked;
        }
      }
    }
    return MoveResult.canMove;
  }
}

enum MoveResult { canMove, blocked, escape, wrongPortal }