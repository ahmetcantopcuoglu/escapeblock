class GameShapes {
  static const Map<String, List<List<int>>> defs = {
    'yellow': [[0,0],[0,1],[1,0],[1,1]],
    'blue': [[0,0],[1,0],[2,0],[2,1]],
    'red': [[0,0],[0,1],[0,2],[1,1]],
    'purple': [[0,0],[1,0],[2,0],[3,0]],
    'green': [[0,1],[0,2],[1,0],[1,1]],
    'cyan': [[0,0],[0,1],[0,2],[0,3]],
    'orange': [[0,0],[0,1],[1,1],[2,1]],
    'graySq': [[0,0],[0,1],[1,0],[1,1]],
    'grayL': [[0,0],[1,0],[2,0],[2,1]],
    'grayLineV3': [[0,0],[1,0],[2,0]],
    'grayLineH3': [[0,0],[0,1],[0,2]],
    'voidSq': [[0,0],[0,1],[1,0],[1,1]],
    'voidL': [[0,0],[1,0],[2,0],[2,1]]
  };

  static List<List<int>> getShape(String type) {
    return defs[type] ?? [[0,0]];
  }
}