// life.dart
// Demonstração em Dart: Encapsulamento, Herança, Polimorfismo e Abstração

import 'dart:math';

// Classe que encapsula o estado da grade.
class Grid {
  final int _rows;
  final int _cols;
  final List<List<int>> _cells;

  Grid(this._rows, this._cols)
      : assert(_rows > 0 && _cols > 0),
        _cells = List.generate(_rows, (_) => List.filled(_cols, 0));

  // Propriedades somente-leitura
  int get rows => _rows;
  int get cols => _cols;

  // Acesso controlado aos dados privados
  int getCell(int r, int c) {
    _validateIndex(r, c);
    return _cells[r][c];
  }

  void setCell(int r, int c, int value) {
    _validateIndex(r, c);
    if (value != 0 && value != 1) {
      throw ArgumentError('cell value must be 0 or 1');
    }
    _cells[r][c] = value;
  }

  void _validateIndex(int r, int c) {
    if (r < 0 || r >= _rows || c < 0 || c >= _cols) {
      throw RangeError('cell index out of range: ($r, $c)');
    }
  }

  void randomize([double probAlive = 0.3]) {
    final rnd = Random();
    for (var r = 0; r < _rows; r++) {
      for (var c = 0; c < _cols; c++) {
        _cells[r][c] = rnd.nextDouble() < probAlive ? 1 : 0;
      }
    }
  }

  // Retorna uma cópia profunda do estado interno (método protegido pela convenção de underscore)
  List<List<int>> _getInternalCopy() => _cells.map((row) => List<int>.from(row)).toList();

  @override
  String toString() {
    final buffer = StringBuffer();
    for (var r = 0; r < _rows; r++) {
      for (var c = 0; c < _cols; c++) {
        buffer.write(_cells[r][c] == 1 ? '█' : ' ');
      }
      if (r < _rows - 1) buffer.writeln();
    }
    return buffer.toString();
  }
}

// Classe abstrata que define a interface do simulador de vida
abstract class LifeSimulator extends Grid {
  LifeSimulator(int rows, int cols) : super(rows, cols);

  // Método abstrato que deve ser implementado pelas subclasses
  void step();
}

// Implementação das regras clássicas de Conway (B3/S23)
class GameOfLife extends LifeSimulator {
  GameOfLife(int rows, int cols) : super(rows, cols);

  int _countNeighbors(int r, int c, List<List<int>> cellsCopy) {
    var cnt = 0;
    for (var dr = -1; dr <= 1; dr++) {
      for (var dc = -1; dc <= 1; dc++) {
        if (dr == 0 && dc == 0) continue;
        final rr = r + dr;
        final cc = c + dc;
        if (rr >= 0 && rr < rows && cc >= 0 && cc < cols) {
          cnt += cellsCopy[rr][cc];
        }
      }
    }
    return cnt;
  }

  @override
  void step() {
    final old = _getInternalCopy();
    final nextState = List.generate(rows, (_) => List.filled(cols, 0));

    for (var r = 0; r < rows; r++) {
      for (var c = 0; c < cols; c++) {
        final neighbors = _countNeighbors(r, c, old);
        if (old[r][c] == 1) {
          nextState[r][c] = (neighbors == 2 || neighbors == 3) ? 1 : 0;
        } else {
          nextState[r][c] = (neighbors == 3) ? 1 : 0;
        }
      }
    }

    // Escreve de volta usando os setters para preservar encapsulamento
    for (var r = 0; r < rows; r++) {
      for (var c = 0; c < cols; c++) {
        setCell(r, c, nextState[r][c]);
      }
    }
  }
}

// Variante HighLife (B36/S23) — demonstra polimorfismo sobrescrevendo `step`
class HighLife extends GameOfLife {
  HighLife(int rows, int cols) : super(rows, cols);

  @override
  void step() {
    final old = _getInternalCopy();
    final nextState = List.generate(rows, (_) => List.filled(cols, 0));

    for (var r = 0; r < rows; r++) {
      for (var c = 0; c < cols; c++) {
        final neighbors = _countNeighbors(r, c, old);
        if (old[r][c] == 1) {
          nextState[r][c] = (neighbors == 2 || neighbors == 3) ? 1 : 0;
        } else {
          // diferença: nascimento em 3 OU 6
          nextState[r][c] = (neighbors == 3 || neighbors == 6) ? 1 : 0;
        }
      }
    }

    for (var r = 0; r < rows; r++) {
      for (var c = 0; c < cols; c++) {
        setCell(r, c, nextState[r][c]);
      }
    }
  }
}

// Demonstração de uso
void main() {
  print('Demo Dart: Encapsulamento, Herança, Polimorfismo e Abstração');

  final gol = GameOfLife(6, 10);
  final high = HighLife(6, 10);

  // Padrão "glider"
  final glider = [
    [1, 2],
    [2, 3],
    [3, 1],
    [3, 2],
    [3, 3]
  ];

  for (var pos in glider) {
    gol.setCell(pos[0], pos[1], 1);
  }

  // copia o mesmo padrão para a variante HighLife deslocada
  for (var pos in glider) {
    high.setCell(pos[0], pos[1] + 4, 1);
  }

  print('\nInitial GameOfLife:\n');
  print(gol);
  gol.step();
  print('\nAfter one step (GameOfLife):\n');
  print(gol);

  print('\nInitial HighLife:\n');
  print(high);
  high.step();
  print('\nAfter one step (HighLife):\n');
  print(high);

  // Exemplo do encapsulamento: acesso direto a _cells não é possível fora da classe
  // (o compilador Dart impede acessos a identificadores que começam com underscore de outros arquivos/escopos).
}
