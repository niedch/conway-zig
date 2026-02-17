const std = @import("std");
const Io = std.Io;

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

pub fn writeBitmap(grid: []const bool, io_ctx: Io, filename: []const u8) !void {
    const rowSize = ((24 * width + 31) / 32) * 4;
    const pixelArraySize = rowSize * height;
    const fileSize: u32 = 54 + pixelArraySize;

    const cwd = Io.Dir.cwd();
    const file = try cwd.createFile(io_ctx, filename, .{});
    defer file.close(io_ctx);

    var buffer: [4096]u8 = undefined;
    var writer = file.writer(io_ctx, &buffer);

    // BMP File Header (14 bytes)
    try writer.interface.writeAll(&[_]u8{ 'B', 'M' });
    try writer.interface.writeAll(std.mem.asBytes(&fileSize));
    try writer.interface.writeAll(&[_]u8{ 0, 0 });
    try writer.interface.writeAll(&[_]u8{ 0, 0 });
    const offset: u32 = 54;
    try writer.interface.writeAll(std.mem.asBytes(&offset));

    // DIB Header
    const headerSize: u32 = 40;
    try writer.interface.writeAll(std.mem.asBytes(&headerSize));
    const w: i32 = @intCast(width);
    const h: i32 = @intCast(height);
    try writer.interface.writeAll(std.mem.asBytes(&w));
    try writer.interface.writeAll(std.mem.asBytes(&h));
    const planes: u16 = 1;
    try writer.interface.writeAll(std.mem.asBytes(&planes));
    const bpp: u16 = 24;
    try writer.interface.writeAll(std.mem.asBytes(&bpp));
    const compression: u32 = 0;
    try writer.interface.writeAll(std.mem.asBytes(&compression));
    try writer.interface.writeAll(std.mem.asBytes(&pixelArraySize));
    const ppm: i32 = 0;
    try writer.interface.writeAll(std.mem.asBytes(&ppm));
    try writer.interface.writeAll(std.mem.asBytes(&ppm));
    const colorsUsed: u32 = 0;
    try writer.interface.writeAll(std.mem.asBytes(&colorsUsed));
    const colorsImportant: u32 = 0;
    try writer.interface.writeAll(std.mem.asBytes(&colorsImportant));

    // Pixel data
    var row: usize = height;
    while (row > 0) {
        row -= 1;
        var col: usize = 0;
        while (col < width) : (col += 1) {
            const idx = row * width + col;
            const alive = grid[idx];
            const color: u8 = if (alive) 255 else 0;
            try writer.interface.writeAll(&[_]u8{ color, color, color });
        }

        const padding = rowSize - (width * 3);
        var p: usize = 0;
        while (p < padding) : (p += 1) {
            try writer.interface.writeAll(&[_]u8{0});
        }
    }

    try writer.flush();
}

pub fn initRandomGrid(grid: []bool, seed_val: u64) void {
    var seed: u64 = seed_val;
    for (grid) |*cell| {
        seed = seed *% 1103515245 + 12345;
        cell.* = (seed % 2) == 0;
    }
}
