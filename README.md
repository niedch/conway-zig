# Conway's Game of Life - Bitmap Version

A visual implementation of Conway's Game of Life in Zig using raylib for graphics.

![demo]( ./assets/demo.gif)

## Requirements

- [Zig](https://ziglang.org/) (latest stable)
- [raylib](https://www.raylib.com/) development libraries

## Build & Run

```bash
just run
```

Or build and run separately:

```bash
just build   # Compile the project
just run     # Run the executable
just test    # Run tests
```

## Controls

- **SPACE** - Pause/Play
- **R** - Reset with random pattern
- **ESC** - Exit

## Features

- 256x256 grid
- Multiple glider guns for continuous activity
- Configurable cell size (5x5 pixels default)
- 10 FPS target framerate
