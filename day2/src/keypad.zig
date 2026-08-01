const std = @import("std");
const expectEqual = std.testing.expectEqual;
const Direction = @import("direction.zig").Direction;

pub const KeyPad = struct {
    x: u8 = 1,
    y: u8 = 1,

    pub fn get_num(self: KeyPad) u8 {
        const idx: u8 = self.x + 1 + self.y * 3;
        return idx;
    }

    pub fn move(self: *KeyPad, dir: Direction) void {
        switch (dir) {
            .Up => self.y = self.y -| 1,
            .Down => self.y = @min(2, self.y + 1),
            .Left => self.x = self.x -| 1,
            .Right => self.x = @min(2, self.x + 1),
        }
    }
};

test "keypad can't move lower than 0" {
    var keypad = KeyPad{ .x = 1, .y = 1 };
    keypad.move(.Left);
    keypad.move(.Left);
    keypad.move(.Up);
    keypad.move(.Up);

    try expectEqual(keypad.x, 0);
    try expectEqual(keypad.y, 0);
}

test "keypad can't move higher than 2" {
    var keypad = KeyPad{ .x = 1, .y = 1 };
    keypad.move(.Right);
    keypad.move(.Right);
    keypad.move(.Down);
    keypad.move(.Down);

    try expectEqual(keypad.x, 2);
    try expectEqual(keypad.y, 2);
}

test "keypad returns correct value" {
    const TestCase = struct {
        x: u8,
        y: u8,
        expected: u8,
    };

    const cases = [_]TestCase{
        .{ .x = 0, .y = 0, .expected = 1 },
        .{ .x = 1, .y = 0, .expected = 2 },
        .{ .x = 2, .y = 0, .expected = 3 },
        .{ .x = 0, .y = 1, .expected = 4 },
        .{ .x = 1, .y = 1, .expected = 5 },
        .{ .x = 2, .y = 1, .expected = 6 },
        .{ .x = 0, .y = 2, .expected = 7 },
        .{ .x = 1, .y = 2, .expected = 8 },
        .{ .x = 2, .y = 2, .expected = 9 },
    };

    for (cases) |case| {
        const keypad = KeyPad{ .x = case.x, .y = case.y };
        const actualVal = keypad.get_num();
        try expectEqual(case.expected, actualVal);
    }
}
