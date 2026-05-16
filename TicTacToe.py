import pygame
import sys

class GameConfig:
    WIDTH = 300
    HEIGHT = 360
    LINE_WIDTH = 5
    BOARD_ROWS = 3
    BOARD_COLS = 3
    SQUARE_SIZE = WIDTH // BOARD_COLS
    SCORE_AREA_HEIGHT = HEIGHT - WIDTH
    CIRCLE_RADIUS = SQUARE_SIZE // 3
    CIRCLE_WIDTH = 10
    CROSS_WIDTH = 15
    SPACE = SQUARE_SIZE // 4

    # Colors
    BG_COLOR = (28, 170, 156)
    LINE_COLOR = (23, 145, 135)
    CIRCLE_COLOR = (239, 231, 200)
    CROSS_COLOR = (66, 66, 66)
    TEXT_COLOR = (255, 255, 255)

    FONT_NAME = None
    FONT_SIZE = 30


class TicTacToe:
    def __init__(self, config=GameConfig):
        pygame.init()
        self.config = config
        self.screen = pygame.display.set_mode((config.WIDTH, config.HEIGHT))
        pygame.display.set_caption("Tic Tac Toe with AI Bot")
        self.font = pygame.font.SysFont(config.FONT_NAME, config.FONT_SIZE)
        self.board = [[0] * config.BOARD_COLS for _ in range(config.BOARD_ROWS)]
        self.current_player = 1
        self.game_over = False
        self.scores = {1: 0, 2: 0}
        self.screen.fill(config.BG_COLOR)
        self.draw_lines()
        self.draw_score()

    def draw_lines(self):
        pygame.draw.rect(self.screen, self.config.BG_COLOR, (0, 0, self.config.WIDTH, self.config.SCORE_AREA_HEIGHT))
        for i in range(1, self.config.BOARD_ROWS):
            pygame.draw.line(self.screen, self.config.LINE_COLOR,
                             (0, i * self.config.SQUARE_SIZE +self.config.SCORE_AREA_HEIGHT),
                             (self.config.WIDTH, i * self.config.SQUARE_SIZE + self.config.SCORE_AREA_HEIGHT), self.config.LINE_WIDTH)
            pygame.draw.line(self.screen, self.config.LINE_COLOR,
                             (i * self.config.SQUARE_SIZE, self.config.SCORE_AREA_HEIGHT),
                             (i * self.config.SQUARE_SIZE,self.config.HEIGHT),self.config.LINE_WIDTH)

    def draw_figures(self):
        for row in range(self.config.BOARD_ROWS):
            for col in range(self.config.BOARD_COLS):
                x = col * self.config.SQUARE_SIZE
                y = row * self.config.SQUARE_SIZE + self.config.SCORE_AREA_HEIGHT
                if self.board[row][col] == 1:
                    self.draw_x(x, y)
                elif self.board[row][col] == 2:
                    self.draw_o(x, y)

    def draw_x(self, x, y):
        pygame.draw.line(self.screen, self.config.CROSS_COLOR, (x + self.config.SPACE, y + self.config.SPACE),
                         (x + self.config.SQUARE_SIZE - self.config.SPACE, y + self.config.SQUARE_SIZE - self.config.SPACE), self.config.CROSS_WIDTH)
        pygame.draw.line(self.screen, self.config.CROSS_COLOR, (x + self.config.SPACE, y + self.config.SQUARE_SIZE - self.config.SPACE),
                         (x + self.config.SQUARE_SIZE - self.config.SPACE, y + self.config.SPACE), self.config.CROSS_WIDTH)

    def draw_o(self, x, y):
        center = (x + self.config.SQUARE_SIZE // 2, y + self.config.SQUARE_SIZE // 2)
        pygame.draw.circle(self.screen, self.config.CIRCLE_COLOR, center, self.config.CIRCLE_RADIUS, self.config.CIRCLE_WIDTH)

    def mark_square(self, row, col):
        self.board[row][col] = self.current_player

    def available_square(self, row, col):
        return self.board[row][col] == 0

    def is_board_full(self):
        return all(cell != 0 for row in self.board for cell in row)

    def check_win(self):
        b = self.board
        p = self.current_player
        for i in range(self.config.BOARD_ROWS):
            if all(b[i][j] == p for j in range(self.config.BOARD_COLS)) or all(b[j][i] == p for j in range(self.config.BOARD_ROWS)):
                return True
        if all(b[i][i] == p for i in range(self.config.BOARD_ROWS)) or all(b[i][self.config.BOARD_COLS - 1 - i] == p for i in range(self.config.BOARD_ROWS)):
            return True
        return False

    def restart(self):
        self.board = [[0] * self.config.BOARD_COLS for _ in range(self.config.BOARD_ROWS)]
        self.current_player = 1
        self.game_over = False
        self.screen.fill(self.config.BG_COLOR)
        self.draw_lines()
        self.draw_score()

    def draw_score(self):
        pygame.draw.rect(self.screen, self.config.BG_COLOR, (0, 0, self.config.WIDTH, self.config.SCORE_AREA_HEIGHT))
        score_text = f"Player 1: {self.scores[1]}   AI Bot: {self.scores[2]}"
        text_surface = self.font.render(score_text, True, self.config.TEXT_COLOR)
        self.screen.blit(text_surface, (self.config.WIDTH // 2 - text_surface.get_width() // 2, 10))

    def handle_click(self, pos):
        if self.game_over or self.current_player != 1:
            return

        x, y = pos
        if y < self.config.SCORE_AREA_HEIGHT:
            return

        row = (y - self.config.SCORE_AREA_HEIGHT) // self.config.SQUARE_SIZE
        col = x // self.config.SQUARE_SIZE

        if self.available_square(row, col):
            self.play_turn(row, col)

            if not self.game_over:
                pygame.time.set_timer(pygame.USEREVENT, 500)  # Delay bot move by 500ms

    def ai_move(self):
        if self.game_over or self.current_player != 2:
            return

        for row in range(self.config.BOARD_ROWS):
            for col in range(self.config.BOARD_COLS):
                if self.available_square(row, col):
                    self.play_turn(row, col)
                    return

    def play_turn(self, row, col):
        self.mark_square(row, col)
        if self.check_win():
            self.scores[self.current_player] += 1
            self.game_over = True
            print(f"Player {self.current_player} wins!")
            self.draw_score()
        elif self.is_board_full():
            self.game_over = True
            print("It's a draw!")
        else:
            self.current_player = 2 if self.current_player == 1 else 1
        self.draw_figures()

def main():
    game = TicTacToe()
    clock = pygame.time.Clock()

    while True:
        for event in pygame.event.get():
            if event.type == pygame.QUIT:
                pygame.quit()
                sys.exit()

            if event.type == pygame.MOUSEBUTTONDOWN:
                game.handle_click(event.pos)

            if event.type == pygame.KEYDOWN and event.key == pygame.K_r:
                game.restart()

            if event.type == pygame.USEREVENT:
                game.ai_move()
                pygame.time.set_timer(pygame.USEREVENT, 0)

        pygame.display.update()
        clock.tick(60)



if __name__ == "__main__":
    main()
