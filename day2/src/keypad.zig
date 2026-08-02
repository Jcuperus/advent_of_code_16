const std = @import("std");
const expectEqual = std.testing.expectEqual;
const Direction = @import("direction.zig").Direction;

pub const default_layout = [_][]const u8{
    "123",
    "456",
    "789",
};

pub const fancy_layout = [_][]const u8{
    "  1  ",
    " 234 ",
    "56789",
    " ABC ",
    "  D  ",
};

pub const KeyPad = struct {
    layout: []const []const u8,
    x: u8,
    y: u8,

    pub fn init(layout: []const []const u8, x: u8, y: u8) KeyPad {
        return KeyPad{
            .layout = layout,
            .x = x,
            .y = y,
        };
    }

    pub fn get_num(self: KeyPad) u8 {
        return self.layout[self.y][self.x];
    }

    pub fn move(self: *KeyPad, dir: Direction) void {
        const max: u8 = @intCast(self.layout.len - 1);
        var next_x: u8 = self.x;
        var next_y: u8 = self.y;

        switch (dir) {
            .Up => next_y = next_y -| 1,
            .Down => next_y = @min(max, next_y + 1),
            .Left => next_x = next_x -| 1,
            .Right => next_x = @min(max, next_x + 1),
        }

        const peek_char = self.layout[next_y][next_x];
        if (peek_char != ' ') {
            self.x = next_x;
            self.y = next_y;
        }
    }
};

test "keypad can't move lower than 0" {
    var keypad = KeyPad.init(default_layout[0..], 1, 1);
    keypad.move(.Left);
    keypad.move(.Left);
    keypad.move(.Up);
    keypad.move(.Up);

    try expectEqual(0, keypad.x);
    try expectEqual(0, keypad.y);
}

test "keypad can't move higher than 2 on default layout" {
    var keypad = KeyPad.init(default_layout[0..], 1, 1);
    keypad.move(.Right);
    keypad.move(.Right);
    keypad.move(.Down);
    keypad.move(.Down);

    try expectEqual(2, keypad.x);
    try expectEqual(2, keypad.y);
}

test "keypad can't move higher than 5 on fancy layout" {
    var keypad = KeyPad.init(fancy_layout[0..], 2, 2);
    keypad.move(.Down);
    keypad.move(.Down);
    keypad.move(.Down);

    try expectEqual(4, keypad.y);

    keypad = KeyPad.init(fancy_layout[0..], 2, 2);
    keypad.move(.Right);
    keypad.move(.Right);
    keypad.move(.Right);

    try expectEqual(4, keypad.x);
}

test "fancy layout can't move into empty spaces" {
    var keypad = KeyPad.init(fancy_layout[0..], 2, 2);
    keypad.move(.Left);
    keypad.move(.Left);
    keypad.move(.Up);

    try expectEqual(0, keypad.x);
    try expectEqual(2, keypad.y);
}

test "keypad returns correct value" {
    const TestCase = struct {
        x: u8,
        y: u8,
        expected: u8,
    };

    const cases = [_]TestCase{
        .{ .x = 0, .y = 0, .expected = '1' },
        .{ .x = 1, .y = 0, .expected = '2' },
        .{ .x = 2, .y = 0, .expected = '3' },
        .{ .x = 0, .y = 1, .expected = '4' },
        .{ .x = 1, .y = 1, .expected = '5' },
        .{ .x = 2, .y = 1, .expected = '6' },
        .{ .x = 0, .y = 2, .expected = '7' },
        .{ .x = 1, .y = 2, .expected = '8' },
        .{ .x = 2, .y = 2, .expected = '9' },
    };

    for (cases) |case| {
        var keypad = KeyPad.init(default_layout[0..], 1, 1);
        keypad.x = case.x;
        keypad.y = case.y;
        const actualVal = keypad.get_num();
        try expectEqual(case.expected, actualVal);
    }
}
