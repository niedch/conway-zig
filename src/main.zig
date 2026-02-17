const std = @import("std");
const Io = std.Io;
const conway = @import("conway");

pub fn main(init: std.process.Init) !void {
    const arena: std.mem.Allocator = init.arena.allocator();
    const io = init.io;

    // Setup stdout writer
    var stdout_buffer: [1024]u8 = undefined;
    var stdout_file_writer: Io.File.Writer = .init(.stdout(), io, &stdout_buffer);
    const stdout_writer = &stdout_file_writer.interface;

    // Setup stdin reader
    var stdin_buffer: [1024]u8 = undefined;
    var stdin_file_reader: Io.File.Reader = .init(.stdin(), io, &stdin_buffer);
    const stdin_reader = &stdin_file_reader.interface;

    // Initialize grids
    const grid_a = try arena.alloc(bool, conway.grid_size);
    const grid_b = try arena.alloc(bool, conway.grid_size);

    // Random initialization
    conway.initRandomGrid(grid_a, 42);

    var current: []bool = grid_a;
    var next: []bool = grid_b;
    var generation: u32 = 0;

    try conway.writeBitmap(current, io, "output.bmp");
    try stdout_writer.print("Initial generation 0 written to output.bmp\n", .{});
    try stdout_writer.print("Press Enter to advance to next generation (or type 'quit' to exit):\n", .{});
    try stdout_writer.flush();

    while (true) {
        // Read line from stdin using takeDelimiter
        const line = (try stdin_reader.takeDelimiter('\n')) orelse break;

        // Trim whitespace
        const trimmed = std.mem.trim(u8, line, " \t\r\n");

        if (std.mem.eql(u8, trimmed, "quit") or std.mem.eql(u8, trimmed, "q")) {
            try stdout_writer.print("Exiting.\n", .{});
            break;
        }

        // Generate next generation
        conway.nextGeneration(current, next);

        // Swap buffers
        const temp = current;
        current = next;
        next = temp;

        generation += 1;

        try conway.writeBitmap(current, io, "output.bmp");
        try stdout_writer.print("Generation {} written to output.bmp\n", .{generation});
        try stdout_writer.flush();
    }

    try stdout_writer.flush();
}
