package life

import "core:fmt"
import "core:math"
import "core:math/rand"
import "core:time"

GRID_HEIGHT :: 30
GRID_WIDTH :: 100
LIFE_COUNT :: 500

TARGET_FPS :: 60

GameState :: struct {
	grid:          [][]bool,
	height, width: int,
	generation:    int,
	livingCells:   int,
}

game: GameState

main :: proc() {
	initGame()

	for {
		updateGame()
		render()

		time.sleep(100 * time.Millisecond)
	}
}

initGame :: proc() {
	rand.reset(u64(time.now()._nsec))

	game.height = GRID_HEIGHT
	game.width = GRID_WIDTH
	game.generation = 0
	game.livingCells = 0

	game.grid = makeEmptyGrid()
	for x in 0 ..< game.height {
		for y in 0 ..< game.width {
			game.grid[x][y] = rand.int31() % 2 == 0
		}
	}
}

updateGame :: proc() {
	nextGrid := makeEmptyGrid()
	livingCells := 0

	// проходимся по всем клеткам
	for x in 0 ..< game.height {
		for y in 0 ..< game.width {
			// для каждой клетки считаем соседей
			neighbours := countNeighbours(x, y)
			if game.grid[x][y] {
				// если клетка живая и соседей <2 или >3, то умирает
				nextGrid[x][y] = neighbours >= 2 && neighbours <= 3
			} else {
				// если клетка мертвая и соседей =3, то оживает
				nextGrid[x][y] = neighbours == 3
			}
			// считаем количество живых клеток для статистики
			if nextGrid[x][y] {
				livingCells += 1
			}
		}
	}

	game.livingCells = livingCells
	game.generation += 1
	game.grid = nextGrid
}

render :: proc() {
	clearScreen()
	printGrid()
}

printGrid :: proc() {
	// Верхняя рамка
	fmt.print("┌")
	for i in 0 ..< game.width {
		fmt.print("-")
	}
	fmt.print("┐\n")

	// Сетка
	for x in 0 ..< game.height {
		fmt.print("|")

		for y in 0 ..< game.width {
			fmt.print(game.grid[x][y] ? "●" : "·")
		}

		fmt.print("|\n")
	}

	// Нижняя рамка
	fmt.print("└")
	for i in 0 ..< game.width {
		fmt.print("-")
	}
	fmt.print("┘\n")

	fmt.printf("Generation: %d | Living cells: %d\n", game.generation, game.livingCells)
}

clearScreen :: proc() {
	fmt.print("\033[2J\033[H")
}

makeEmptyGrid :: proc() -> [][]bool {
	grid := make([][]bool, game.height)
	for i in 0 ..< game.height {
		grid[i] = make([]bool, game.width)
	}

	return grid
}

countNeighbours :: proc(x, y: int) -> int {
	count := 0

	for dx in -1 ..= 1 {
		for dy in -1 ..= 1 {
			if dx == 0 && dy == 0 {
				continue
			}

			nx := x + dx
			ny := y + dy

			if nx >= 0 && nx < game.height && ny >= 0 && ny < game.width && game.grid[nx][ny] {
				count += 1
			}
		}
	}

	return count
}
