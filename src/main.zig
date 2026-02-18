const std = @import("std");
const conway = @import("conway");
const rl = @import("raylib");

pub fn main() !void {
    var gpa = std.heap.GeneralPurposeAllocator(.{}){};
    defer _ = gpa.deinit();
    const arena = gpa.allocator();

    // Initialize grids
    const grid_a = try arena.alloc(bool, conway.grid_size);
    defer arena.free(grid_a);

    const grid_b = try arena.alloc(bool, conway.grid_size);
    defer arena.free(grid_b);

    // Clear grid and initialize with multiple patterns
    @memset(grid_a, false);
    conway.initGliderGun(grid_a, 20, 20);
    conway.initGliderGun(grid_a, 20, 50);
    conway.initGliderGun(grid_a, 20, 80);
    conway.initGliderGun(grid_a, 20, 110);

    var current: []bool = grid_a;
    var next: []bool = grid_b;
    var paused = false;

    // Window settings - make cells 10x10 pixels for visibility
    const cell_size: i32 = 5;
    const screen_width: i32 = @intCast(conway.width * @as(u32, @intCast(cell_size)));
    const screen_height: i32 = @intCast(conway.height * @as(u32, @intCast(cell_size)));

    rl.initWindow(screen_width, screen_height, "Conway's Game of Life - SPACE to pause/play, ESC to exit");
    defer rl.closeWindow();
    rl.setTargetFPS(10);

    while (!rl.windowShouldClose()) {
        // Handle input
        if (rl.isKeyPressed(rl.KeyboardKey.space)) {
            paused = !paused;
        }

        if (rl.isKeyPressed(rl.KeyboardKey.r)) {
            // Reset with new random seed
            conway.initRandomGrid(current, @intCast(std.time.milliTimestamp()));
            paused = true;
        }

        // Update generation if not paused
        if (!paused) {
            conway.nextGeneration(current, next);

            // Swap buffers
            const temp = current;
            current = next;
            next = temp;
        }

        // Draw
        rl.beginDrawing();
        defer rl.endDrawing();

        rl.clearBackground(rl.Color.black);

        // Draw grid
        var y: u32 = 0;
        while (y < conway.height) : (y += 1) {
            var x: u32 = 0;
            while (x < conway.width) : (x += 1) {
                const idx = y * conway.width + x;
                if (current[idx]) {
                    const px: i32 = @intCast(x * @as(u32, @intCast(cell_size)));
                    const py: i32 = @intCast(y * @as(u32, @intCast(cell_size)));
                    rl.drawRectangle(px, py, cell_size, cell_size, rl.Color.white);
                }
            }
        }

        // Draw pause indicator
        if (paused) {
            rl.drawText("PAUSED", 10, 10, 20, rl.Color.green);
            rl.drawText("SPACE: play/pause, R: reset", 10, 35, 15, rl.Color.light_gray);
        }
    }
}
