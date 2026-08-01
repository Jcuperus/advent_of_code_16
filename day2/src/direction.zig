const std = @import("std");

pub const Direction = enum {
    Up,
    Down,
    Left,
    Right,

    pub fn init(char: u8) !Direction {
        return switch (char) {
            'L' => .Left,
            'R' => .Right,
            'U' => .Up,
            'D' => .Down,
            else => unreachable,
        };
    }
};

test "char returns correct direction" {
    const cases = .{
        .{ .char = 'L', .expected = Direction.Left },
        .{ .char = 'R', .expected = Direction.Right },
        .{ .char = 'U', .expected = Direction.Up },
        .{ .char = 'D', .expected = Direction.Down },
    };

    inline for (cases) |case| {
        const actualDir = Direction.init(case.char);
        try std.testing.expectEqual(case.expected, actualDir);
    }
}
