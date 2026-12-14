import sys
import time

COLORS = [196, 202, 208, 214, 220, 190, 46, 51, 39, 27, 93, 201]

def main():
    sys.stdout.write("\033[2J\033[?25l")
    sys.stdout.flush()
    frame = 0
    try:
        while True:
            out = ["\033[H", f" StreamTarget {frame}\n"]
            for row in range(6):
                line = []
                for col in range(9):
                    c = COLORS[(row + col + frame) % len(COLORS)]
                    line.append(f"\033[48;5;{c}m  \033[0m")
                out.append("".join(line) + "\n")
            sys.stdout.write("".join(out))
            sys.stdout.flush()
            frame += 1
            time.sleep(0.25)
    except KeyboardInterrupt:
        sys.stdout.write("\033[?25h\033[0m\n")
        sys.stdout.flush()

if __name__ == "__main__":
    main()
