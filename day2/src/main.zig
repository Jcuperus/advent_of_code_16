const std = @import("std");
const Io = std.Io;

const puzzle = @import("puzzle.zig");
const KeyPad = @import("keypad.zig").KeyPad;
const Direction = @import("direction.zig").Direction;

pub fn main(init: std.process.Init) !void {
    const allocator = init.gpa;
    const io = init.io;

    var stdout_buffer: [1024]u8 = undefined;
    var stdout_file_writer: Io.File.Writer = .init(.stdout(), io, &stdout_buffer);
    const stdout_writer = &stdout_file_writer.interface;

    const puzzle_content = try puzzle.read_input(io, allocator, "input.txt");
    defer puzzle_content.deinit();

    const line_count = puzzle_content.lines.len;
    var key_codes = try std.ArrayList(u8).initCapacity(allocator, line_count);
    defer key_codes.deinit(allocator);
    var keypad = KeyPad{};

    for (puzzle_content.lines, 0..line_count) |line, i| {
        for (line) |char| {
            const dir = try Direction.init(char);
            keypad.move(dir);
        }
        try key_codes.insert(allocator, i, keypad.get_num());
    }

    try stdout_writer.print("Keycode is: ", .{});

    for (key_codes.items) |code_num| {
        try stdout_writer.print("{d}", .{code_num});
    }

    try stdout_writer.print("\n", .{});
    try stdout_writer.flush(); // Don't forget to flush!
}
