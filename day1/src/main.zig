const std = @import("std");
const Io = std.Io;

const day1 = @import("day1");
const puzzle = @import("puzzle.zig");

const RotDir = enum { Left, Right };

const CompassDir = enum {
    North,
    East,
    South,
    West,

    pub fn rotate(self: CompassDir, rot: RotDir) CompassDir {
        if (rot == .Left) {
            return switch (self) {
                .North => .West,
                .East => .North,
                .South => .East,
                .West => .South,
            };
        } else {
            return switch (self) {
                .North => .East,
                .East => .South,
                .South => .West,
                .West => .North,
            };
        }
    }
};

const MoveInstr = struct {
    rotation: RotDir,
    length: i32,

    pub fn init(instr_str: []const u8) !MoveInstr {
        const dir = switch (instr_str[0]) {
            'L' => RotDir.Left,
            'R' => RotDir.Right,
            else => unreachable,
        };

        const len = try std.fmt.parseInt(i32, instr_str[1..], 10);

        return MoveInstr{
            .rotation = dir,
            .length = len,
        };
    }
};

const Position = struct {
    x: i32,
    y: i32,

    pub fn move(self: *Position, direction: CompassDir, length: i32) void {
        switch (direction) {
            .North => self.y += length,
            .East => self.x += length,
            .South => self.y -= length,
            .West => self.x -= length,
        }
    }
};

pub fn main(init: std.process.Init) !void {
    var stdout_buf: [1024]u8 = undefined;
    var stdout_writer = std.Io.File.stdout().writer(init.io, &stdout_buf);
    const stdout = &stdout_writer.interface;

    const allocator = init.gpa;
    const puzzle_contents = try puzzle.read_input(init.io, allocator, "input.txt");
    defer allocator.free(puzzle_contents);
    const trimmed = std.mem.trim(u8, puzzle_contents, "\r\n");

    var current_dir = CompassDir.North;
    var pos = Position{
        .x = 0,
        .y = 0,
    };
    var first_twice_pos: ?Position = null;

    var visits_log = std.AutoHashMap(Position, u32).init(allocator);
    defer visits_log.deinit();

    var iter = std.mem.splitSequence(u8, trimmed, ", ");
    while (iter.next()) |part| {
        if (MoveInstr.init(part)) |instr| {
            current_dir = current_dir.rotate(instr.rotation);

            const step_count: usize = @intCast(instr.length);
            for (0..step_count) |_| {
                pos.move(current_dir, 1);
                if (visits_log.contains(pos)) {
                    const current_visits = visits_log.get(pos).? + 1;
                    try visits_log.put(pos, current_visits);

                    if (current_visits > 1 and first_twice_pos == null) {
                        first_twice_pos = pos;
                    }
                } else {
                    try visits_log.put(pos, 1);
                }
            }
        } else |_| {
            continue;
        }
    }

    const final_dist = @abs(pos.x) + @abs(pos.y);

    try stdout.print("Final pos: {any}\n", .{pos});
    try stdout.print("distance: {d}\n", .{final_dist});

    if (first_twice_pos) |first_pos| {
        const final_double_dist = @abs(first_pos.x) + @abs(first_pos.y);
        try stdout.print("First pos visited twice: {any}\n", .{first_pos});
        try stdout.print("distance: {d}\n", .{final_double_dist});
    } else {
        try stdout.print("No position was visited twice", .{});
    }

    try stdout.flush();
}
