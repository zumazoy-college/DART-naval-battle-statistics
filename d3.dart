import 'dart:io';
import 'dart:math';
import 'dart:async';

class Ship {
  int size;
  List<List<int>> positions;
  List<bool> hits;

  Ship(this.size) : positions = [], hits = List.filled(size, false);

  bool isSunk() {
    return hits.every((hit) => hit);
  }
}

class Board {
  List<List<String>> area;
  List<Ship> ships;

  Board() : area = List.generate(10, (_) => List.filled(10, ' ')), ships = [];

  void placeShip(Ship ship, List<List<int>> positions) {
    for (var pos in positions) {
      area[pos[0]][pos[1]] = 'S';
    }
    ship.positions = positions;
    ships.add(ship);
  }

  bool isHit(int x, int y) {
    return area[x][y] == 'S';
  }

  void markHit(int x, int y) {
    area[x][y] = '#';
  }

  void markMiss(int x, int y) {
    area[x][y] = 'X';
  }

  bool allShipsSunk() {
    return ships.every((ship) => ship.isSunk());
  }

  int get remainingShips {
    return ships.where((ship) => !ship.isSunk()).length;
  }

  int get totalShips {
    return ships.length;
  }

  void display({bool hideShips = false}) {
    print('   1 2 3 4 5 6 7 8 9 10');
    for (int i = 0; i < 10; i++) {
      String row = '${i + 1} '.padLeft(3);
      for (int j = 0; j < 10; j++) {
        if (hideShips && area[j][i] == 'S') {
          row += '  ';
        } else {
          row += area[j][i] + ' ';
        }
      }
      print(row);
    }
  }

  void markAreaAroundShip(Ship ship) {
    for (var pos in ship.positions) {
      int x = pos[0];
      int y = pos[1];

      for (int dx = -1; dx <= 1; dx++) {
        for (int dy = -1; dy <= 1; dy++) {
          int newX = x + dx;
          int newY = y + dy;

          if (newX >= 0 && newX < 10 && newY >= 0 && newY < 10) {
            if (area[newX][newY] == ' ') {
              area[newX][newY] = 'O';
            }
          }
        }
      }
    }
  }
}

class Game {
  Board playerBoard;
  Board computerBoard;
  Random random;

  int playerHits = 0;
  int playerMisses = 0;
  int computerHits = 0;
  int computerMisses = 0;

  bool gameWon = false;

  Game() : playerBoard = Board(), computerBoard = Board(), random = Random();

  void placeShipsRandom(Board board) {
    List<int> shipSizes = [4, 3, 3, 2, 2, 2, 1, 1, 1, 1];
    for (int size in shipSizes) {
      bool placed = false;
      while (!placed) {
        int x = random.nextInt(10);
        int y = random.nextInt(10);
        bool horizontal = random.nextBool();
        if (canPlaceShip(board, x, y, size, horizontal)) {
          placeShip(board, x, y, size, horizontal);
          placed = true;
        }
      }
    }
  }

  bool canPlaceShip(Board board, int x, int y, int size, bool horizontal) {
    for (int i = 0; i < size; i++) {
      int newX = x + (horizontal ? 0 : i);
      int newY = y + (horizontal ? i : 0);

      if (newX >= 10 || newY >= 10) {
        return false;
      }

      if (board.area[newX][newY] != ' ') {
        return false;
      }

      for (int dx = -1; dx <= 1; dx++) {
        for (int dy = -1; dy <= 1; dy++) {
          int neighborX = newX + dx;
          int neighborY = newY + dy;

          if (neighborX >= 0 &&
              neighborX < 10 &&
              neighborY >= 0 &&
              neighborY < 10) {
            if (board.area[neighborX][neighborY] == 'S') {
              return false;
            }
          }
        }
      }
    }
    return true;
  }

  void placeShip(Board board, int x, int y, int size, bool horizontal) {
    List<List<int>> positions = [];
    for (int i = 0; i < size; i++) {
      int newX = x + (horizontal ? 0 : i);
      int newY = y + (horizontal ? i : 0);
      positions.add([newX, newY]);
    }
    Ship ship = Ship(size);
    board.placeShip(ship, positions);
  }

  void placePlayerShips() {
    print('Хотите расставить корабли вручную (1) или случайно (2)?');
    var choice = stdin.readLineSync();
    if (choice == '2') {
      placeShipsRandom(playerBoard);
      print('Корабли расставлены случайным образом.');
      return;
    }

    playerBoard.display();
    List<int> shipSizes = [4, 3, 3, 2, 2, 2, 1, 1, 1, 1];
    for (int size in shipSizes) {
      bool placed = false;
      while (!placed) {
        print('Расставьте корабль размером $size.');
        if (size > 1) {
          print(
            'Введите начальные координаты (столбец строка) и направление (h - горизонтально, v - вертикально):',
          );
        } else {
          print('Введите координаты (столбец строка):');
        }

        try {
          var input = stdin.readLineSync()!.trim().split(' ');
          if (size > 1 && input.length != 3) {
            throw FormatException('Некорректный ввод. Введите 3 значения.');
          } else if (size == 1 && input.length != 2) {
            throw FormatException('Некорректный ввод. Введите 2 значения.');
          }

          int x = int.parse(input[0]) - 1;
          int y = int.parse(input[1]) - 1;
          bool horizontal = true;

          if (size > 1) {
            String direction = input[2].toLowerCase();
            if (direction != 'h' && direction != 'v') {
              throw FormatException(
                'Направление должно быть "h" (горизонтально) или "v" (вертикально).',
              );
            }
            horizontal = direction == 'h';
          }

          if (x < 0 || x >= 10 || y < 0 || y >= 10) {
            throw FormatException('Координаты должны быть от 1 до 10.');
          }

          if (canPlaceShip(playerBoard, x, y, size, horizontal)) {
            placeShip(playerBoard, x, y, size, horizontal);
            placed = true;
            playerBoard.display();
          } else {
            print('Невозможно разместить корабль здесь. Попробуйте снова.');
          }
        } on FormatException catch (e) {
          print('Ошибка: ${e.message}');
        } on Exception catch (e) {
          print('Произошла ошибка: $e');
        }
      }
    }
  }

  bool playerTurn() {
    bool validInput = false;
    while (!validInput) {
      print('Поле компьютера:');
      computerBoard.display(hideShips: true);
      print('Ваш ход! Введите координаты (столбец строка):');

      try {
        var input = stdin.readLineSync()!.split(' ');
        if (input.length != 2) {
          throw FormatException('Некорректный ввод. Введите 2 значения.');
        }

        int x = int.parse(input[0]) - 1;
        int y = int.parse(input[1]) - 1;

        if (x < 0 || x >= 10 || y < 0 || y >= 10) {
          throw FormatException('Координаты должны быть от 1 до 10.');
        }

        if (computerBoard.area[x][y] == '#' ||
            computerBoard.area[x][y] == 'X' ||
            computerBoard.area[x][y] == 'O') {
          throw FormatException('Вы уже стреляли в эту клетку.');
        }

        validInput = true;

        if (computerBoard.isHit(x, y)) {
          print('Попадание!');
          computerBoard.markHit(x, y);
          playerHits++;

          for (var ship in computerBoard.ships) {
            if (ship.positions.any((pos) => pos[0] == x && pos[1] == y)) {
              ship.hits[ship.positions.indexWhere(
                    (pos) => pos[0] == x && pos[1] == y,
                  )] =
                  true;
              if (ship.isSunk()) {
                print('Корабль размером ${ship.size} уничтожен!');
                computerBoard.markAreaAroundShip(ship);
              }
              break;
            }
          }

          if (computerBoard.allShipsSunk()) {
            print('Вы уничтожили все корабли компьютера! Вы выиграли!');
            displayFinalStats();
            gameWon = true;
            return false;
          }
          return true;
        } else {
          print('Промах!');
          computerBoard.markMiss(x, y);
          playerMisses++;
          return false;
        }
      } on FormatException catch (e) {
        print('Ошибка: ${e.message}');
      } on Exception catch (e) {
        print('Произошла ошибка: $e');
      }
    }
    return false;
  }

  void computerTurn() {
    if (gameWon) return;

    bool hit = true;
    while (hit) {
      int x = random.nextInt(10);
      int y = random.nextInt(10);

      if (playerBoard.area[x][y] == '#' ||
          playerBoard.area[x][y] == 'X' ||
          playerBoard.area[x][y] == 'O') {
        continue;
      }

      if (playerBoard.isHit(x, y)) {
        print('Компьютер попал в (${x + 1}, ${y + 1})!');
        playerBoard.markHit(x, y);
        computerHits++;

        for (var ship in playerBoard.ships) {
          if (ship.positions.any((pos) => pos[0] == x && pos[1] == y)) {
            ship.hits[ship.positions.indexWhere(
                  (pos) => pos[0] == x && pos[1] == y,
                )] =
                true;
            if (ship.isSunk()) {
              print('Корабль игрока размером ${ship.size} уничтожен!');
              playerBoard.markAreaAroundShip(ship);
            }
            break;
          }
        }

        if (playerBoard.allShipsSunk()) {
          print('Компьютер уничтожил все ваши корабли! Компьютер выиграл!');
          displayFinalStats();
          gameWon = true;
          return;
        }
        hit = true;
      } else {
        print('Компьютер промахнулся в (${x + 1}, ${y + 1})!');
        playerBoard.markMiss(x, y);
        computerMisses++;
        hit = false;
      }
    }
  }

  Future<void> exportStats() async {
    String stats =
        '''
Статистика матча.
  Игрок:
  - Уничтожено кораблей компьютера: ${computerBoard.ships.where((ship) => ship.isSunk()).length}
  - Осталось кораблей: ${playerBoard.remainingShips}/${playerBoard.totalShips}
  - Попадания: $playerHits
  - Промахи: $playerMisses

  Компьютер:
  - Уничтожено кораблей игрока: ${playerBoard.ships.where((ship) => ship.isSunk()).length}
  - Осталось кораблей: ${computerBoard.remainingShips}/${computerBoard.totalShips}
  - Попадания: $computerHits
  - Промахи: $computerMisses
\n
''';

    try {
      String pathFile = "stats/stats.txt";
      File file = File(pathFile);

      await file.writeAsString(stats, mode: FileMode.append);
      print('Статистика успешно экспортирована в файл: $pathFile');
    } catch (e) {
      print('Ошибка при экспорте статистики: $e');
    }
  }

  void displayFinalStats() {
    print('\nИтоговые результаты:');
    print('Игрок:');
    print(
      '- Уничтожено кораблей компьютера: ${computerBoard.ships.where((ship) => ship.isSunk()).length}',
    );
    print(
      '- Потеряно кораблей: ${playerBoard.ships.where((ship) => ship.isSunk()).length}',
    );
    print(
      '- Осталось кораблей: ${playerBoard.remainingShips}/${playerBoard.totalShips}',
    );
    print('- Попадания: $playerHits');
    print('- Промахи: $playerMisses');

    print('\nКомпьютер:');
    print(
      '- Уничтожено кораблей игрока: ${playerBoard.ships.where((ship) => ship.isSunk()).length}',
    );
    print(
      '- Потеряно кораблей: ${computerBoard.ships.where((ship) => ship.isSunk()).length}',
    );
    print(
      '- Осталось кораблей: ${computerBoard.remainingShips}/${computerBoard.totalShips}',
    );
    print('- Попадания: $computerHits');
    print('- Промахи: $computerMisses');

    exportStats();
  }

  Future<void> start() async {
    print('Расставьте свои корабли:');
    placePlayerShips();
    print('Корабли компьютера расставлены случайным образом.');
    placeShipsRandom(computerBoard);

    while (!gameWon) {
      print('Ваше поле:');
      playerBoard.display();

      bool playerHit = true;
      while (playerHit && !gameWon) {
        playerHit = playerTurn();
        if (playerHit) {
          print('Вы попали! Ходите снова.');
        }
      }

      computerTurn();
    }
  }
}

Future<void> main() async {
  Game game = Game();
  await game.start();
}
