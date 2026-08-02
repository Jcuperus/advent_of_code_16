const std = @import("std");
const Io = std.Io;
const puzzle = @import("puzzle.zig");
const Triangle = @import("triangle.zig").Triangle;
const parse_numbers = @import("triangle.zig").parse_numbers;

pub fn main(init: std.process.Init) !void {
    const allocator = init.gpa;
    const io = init.io;

    var stdout_buffer: [1024]u8 = undefined;
    var stdout_file_writer: Io.File.Writer = .init(.stdout(), io, &stdout_buffer);
    const stdout_writer = &stdout_file_writer.interface;

    const puzzle_input = try puzzle.read_input(io, allocator, "input.txt");
    defer puzzle_input.deinit();
    var valid_triangles: u16 = 0;

    // Part 1
    // for (puzzle_input.lines) |line| {
    //     const triangle = try Triangle.parse_str(line);
    //     if (triangle.is_valid()) {
    //         valid_triangles += 1;
    //     }
    // }

    // Part 2
    var row: usize = 0;
    while (row < puzzle_input.lines.len) : (row += 3) {
        const numbers1 = try parse_numbers(puzzle_input.lines[row]);
        const numbers2 = try parse_numbers(puzzle_input.lines[row + 1]);
        const numbers3 = try parse_numbers(puzzle_input.lines[row + 2]);

        for (0..3) |i| {
            const triangle = Triangle.init(numbers1[i], numbers2[i], numbers3[i]);
            if (triangle.is_valid()) {
                valid_triangles += 1;
            }
        }
    }

    try stdout_writer.print("Found {d} valid lines\n", .{valid_triangles});
    try stdout_writer.flush();
}
