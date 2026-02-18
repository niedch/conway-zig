const std = @import("std");
const patterns = @import("patterns");

pub const width: u32 = 256;
pub const height: u32 = 256;
pub const grid_size = width * height;

fn countNeighbors(grid: []const bool, x: u32, y: u32) u32 {
    var count: u32 = 0;
    const dx = [_]i32{ -1, 0, 1, -1, 1, -1, 0, 1 };
    const dy = [_]i32{ -1, -1, -1, 0, 0, 1, 1, 1 };

    for (0..8) |i| {
        const nx = @as(i32, @intCast(x)) + dx[i];
        const ny = @as(i32, @intCast(y)) + dy[i];

        if (nx >= 0 and nx < width and ny >= 0 and ny < height) {
            const idx = @as(usize, @intCast(ny)) * width + @as(usize, @intCast(nx));
            if (grid[idx]) count += 1;
        }
    }
    return count;
}

pub fn nextGeneration(current: []const bool, next: []bool) void {
    for (0..height) |y| {
        for (0..width) |x| {
            const idx = y * width + x;
            const neighbors = countNeighbors(current, @intCast(x), @intCast(y));
            const alive = current[idx];

            if (alive) {
                next[idx] = neighbors == 2 or neighbors == 3;
            } else {
                next[idx] = neighbors == 3;
            }
        }
    }
}

pub fn initRandomGrid(grid: []bool, seed_val: u64) void {
    var seed: u64 = seed_val;
    for (grid) |*cell| {
        seed = seed *% 1103515245 + 12345;
        cell.* = (seed % 2) == 0;
    }
}

pub fn parsePattern(grid: []bool, pattern: []const u8, start_x: u32, start_y: u32) void {
    var x: u32 = 0;
    var y: u32 = 0;
    var pattern_width: u32 = 0;
    var first_line = true;

    for (pattern) |char| {
        switch (char) {
            '0', 'O' => {
                const grid_x = start_x + x;
                const grid_y = start_y + y;
                if (grid_x < width and grid_y < height) {
                    grid[grid_y * width + grid_x] = true;
                }
                x += 1;
                if (first_line) pattern_width += 1;
            },
            '.', ' ' => {
                x += 1;
                if (first_line) pattern_width += 1;
            },
            '\n' => {
                y += 1;
                x = 0;
                first_line = false;
            },
            else => {},
        }
    }
}

pub fn loadPatternFromFile(grid: []bool, allocator: std.mem.Allocator, filepath: []const u8, start_x: u32, start_y: u32) !void {
    const file = try std.fs.cwd().openFile(filepath, .{});
    defer file.close();

    const content = try file.readToEndAlloc(allocator, 1024 * 1024);
    defer allocator.free(content);

    parsePattern(grid, content, start_x, start_y);
}

pub fn initGlider(grid: []bool, start_x: u32, start_y: u32) void {
    parsePattern(grid, patterns.Glider.pattern, start_x, start_y);
}

pub fn initLWSS(grid: []bool, start_x: u32, start_y: u32) void {
    parsePattern(grid, patterns.LWSS.pattern, start_x, start_y);
}

pub fn initMWSS(grid: []bool, start_x: u32, start_y: u32) void {
    parsePattern(grid, patterns.MWSS.pattern, start_x, start_y);
}

pub fn initHWSS(grid: []bool, start_x: u32, start_y: u32) void {
    parsePattern(grid, patterns.HWSS.pattern, start_x, start_y);
}

pub fn initGliderGun(grid: []bool, start_x: u32, start_y: u32) void {
    parsePattern(grid, patterns.GliderGun.pattern, start_x, start_y);
}
