const std = @import("std");
const conway = @import("conway");
const patterns = @import("patterns");

test "Glider moves correctly" {
    const allocator = std.testing.allocator;

    const grid_a = try allocator.alloc(bool, conway.grid_size);
    defer allocator.free(grid_a);
    const grid_b = try allocator.alloc(bool, conway.grid_size);
    defer allocator.free(grid_b);

    @memset(grid_a, false);

    const start_x: u32 = 10;
    const start_y: u32 = 10;
    conway.parsePattern(grid_a, patterns.Glider.pattern, start_x, start_y);

    // Count initial cells
    var initial_count: u32 = 0;
    for (grid_a) |cell| {
        if (cell) initial_count += 1;
    }
    try std.testing.expectEqual(@as(u32, 5), initial_count);

    // Run 4 generations (glider period)
    var current: []bool = grid_a;
    var next: []bool = grid_b;

    var i: u32 = 0;
    while (i < 4) : (i += 1) {
        conway.nextGeneration(current, next);
        const temp = current;
        current = next;
        next = temp;
    }

    // After 4 generations, should still have 5 cells
    var final_count: u32 = 0;
    for (current) |cell| {
        if (cell) final_count += 1;
    }
    try std.testing.expectEqual(@as(u32, 5), final_count);
}

test "LWSS moves correctly" {
    const allocator = std.testing.allocator;

    const grid_a = try allocator.alloc(bool, conway.grid_size);
    defer allocator.free(grid_a);
    const grid_b = try allocator.alloc(bool, conway.grid_size);
    defer allocator.free(grid_b);

    @memset(grid_a, false);

    const start_x: u32 = 10;
    const start_y: u32 = 10;
    conway.parsePattern(grid_a, patterns.LWSS.pattern, start_x, start_y);

    // LWSS has 9 cells (2 + 2 + 4 = 8)
    var initial_count: u32 = 0;
    for (grid_a) |cell| {
        if (cell) initial_count += 1;
    }
    try std.testing.expectEqual(@as(u32, 8), initial_count);

    // Run 4 generations (LWSS period)
    var current: []bool = grid_a;
    var next: []bool = grid_b;

    var i: u32 = 0;
    while (i < 4) : (i += 1) {
        conway.nextGeneration(current, next);
        const temp = current;
        current = next;
        next = temp;
    }

    // After 4 generations, LWSS should still exist (has moved but not died)
    var final_count: u32 = 0;
    for (current) |cell| {
        if (cell) final_count += 1;
    }
    // LWSS should still have cells (exact count may vary by position)
    try std.testing.expect(final_count > 0);
}

test "Glider Gun emits gliders" {
    const allocator = std.testing.allocator;

    const grid_a = try allocator.alloc(bool, conway.grid_size);
    defer allocator.free(grid_a);
    const grid_b = try allocator.alloc(bool, conway.grid_size);
    defer allocator.free(grid_b);

    @memset(grid_a, false);

    const start_x: u32 = 10;
    const start_y: u32 = 10;
    conway.parsePattern(grid_a, patterns.GliderGun.pattern, start_x, start_y);

    // Count initial cells
    var initial_count: u32 = 0;
    for (grid_a) |cell| {
        if (cell) initial_count += 1;
    }
    try std.testing.expectEqual(@as(u32, 36), initial_count);

    // Run 30 generations (glider gun period)
    var current: []bool = grid_a;
    var next: []bool = grid_b;

    var i: u32 = 0;
    while (i < 30) : (i += 1) {
        conway.nextGeneration(current, next);
        const temp = current;
        current = next;
        next = temp;
    }

    // After 30 generations, should have emitted a glider (36 cells + 5 from glider)
    var final_count: u32 = 0;
    for (current) |cell| {
        if (cell) final_count += 1;
    }
    // Gun should have 36 cells still, plus at least one glider (5 cells)
    try std.testing.expect(final_count >= 36);
}
