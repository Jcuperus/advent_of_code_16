const std = @import("std");
const Io = std.Io;
const puzzle = @import("puzzle.zig");
const Triangle = @import("triangle.zig").Triangle;

pub fn main(init: std.process.Init) !void {
    const allocator = init.gpa;
    const io = init.io;

    var stdout_buffer: [1024]u8 = undefined;
    var stdout_file_writer: Io.File.Writer = .init(.stdout(), io, &stdout_buffer);
    const stdout_writer = &stdout_file_writer.interface;

    const puzzle_input = try puzzle.read_input(io, allocator, "input.txt");
    defer puzzle_input.deinit();
    var valid_triangles: u16 = 0;

    for (puzzle_input.lines) |line| {
        const triangle = try Triangle.parse_str(line);
        if (triangle.is_valid()) {
            valid_triangles += 1;
        }
    }

    try stdout_writer.print("Found {d} valid lines\n", .{valid_triangles});
    try stdout_writer.flush(); // Don't forget to flush!
}
