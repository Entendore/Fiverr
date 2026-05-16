package main

import (
	"fmt"
	"image"
	"image/color"
	"math/rand"
	"os/exec"
	"time"
)

const (
	width    = 40
	height   = 20
	cellSize = 2
)

type point struct {
	x, y int
}

var (
	snake     []point
	direction point
	food      point
	gameOver  bool
	score     int
)

func initGame() {
	snake = []point{{width / 2, height / 2}} // Snake starts in the middle
	direction = point{1, 0}                  // Snake moves right initially
	food = point{rand.Intn(width), rand.Intn(height)}
	gameOver = false
	score = 0
}

func randomPosition() point {
	return point{rand.Intn(width), rand.Intn(height)}
}

func updateSnake() {
	// Move the snake
	head := snake[0]
	newHead := point{head.x + direction.x, head.y + direction.y}

	// Check for collisions
	if newHead.x < 0 || newHead.x >= width || newHead.y < 0 || newHead.y >= height || collision(newHead) {
		gameOver = true
		return
	}

	// Add new head to snake
	snake = append([]point{newHead}, snake...)

	// Check if food is eaten
	if newHead == food {
		score++
		food = randomPosition()
	} else {
		// Remove tail
		snake = snake[:len(snake)-1]
	}
}

func collision(head point) bool {
	for _, segment := range snake[1:] {
		if segment == head {
			return true
		}
	}
	return false
}

func clearScreen() {
	cmd := exec.Command("clear") // For Linux and macOS
	if err := cmd.Run(); err != nil {
		fmt.Println("Error clearing screen:", err)
	}
}

func draw(screen *image.RGBA) {
	// Draw snake
	for _, segment := range snake {
		for dx := 0; dx < cellSize; dx++ {
			for dy := 0; dy < cellSize; dy++ {
				screen.Set(segment.x*cellSize+dx, segment.y*cellSize+dy, color.RGBA{0, 255, 0, 255})
			}
		}
	}

	// Draw food
	for dx := 0; dx < cellSize; dx++ {
		for dy := 0; dy < cellSize; dy++ {
			screen.Set(food.x*cellSize+dx, food.y*cellSize+dy, color.RGBA{255, 0, 0, 255})
		}
	}

	// Draw the score
	fmt.Printf("\nScore: %d\n", score)
}

func input() {
	var key string
	_, err := fmt.Scan(&key)
	if err != nil {
		fmt.Println("Error reading input:", err)
	}
	switch key {
	case "w":
		if direction.y == 0 {
			direction = point{0, -1}
		}
	case "s":
		if direction.y == 0 {
			direction = point{0, 1}
		}
	case "a":
		if direction.x == 0 {
			direction = point{-1, 0}
		}
	case "d":
		if direction.x == 0 {
			direction = point{1, 0}
		}
	case "q":
		gameOver = true
	}
}

func main() {
	rand.Seed(time.Now().UnixNano())
	initGame()

	// Create an RGBA image for drawing
	screen := image.NewRGBA(image.Rect(0, 0, width*cellSize, height*cellSize))

	for !gameOver {
		clearScreen()
		draw(screen)
		input()
		updateSnake()

		// Delay to control the game speed
		time.Sleep(100 * time.Millisecond)
	}

	// Game over message
	fmt.Println("Game Over! Final Score:", score)
}
