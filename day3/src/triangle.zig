const std = @import("std");
const expectEqual = std.testing.expectEqual;

pub fn parse_numbers(text: []const u8) ![3]u16 {
    var part_iter = std.mem.tokenizeScalar(u8, text, ' ');
    var side_numbers = [_]u16{ 0, 0, 0 };

    for (0..side_numbers.len) |i| {
        const num_str = part_iter.next().?;
        const part_num = try std.fmt.parseInt(u16, num_str, 10);
        side_numbers[i] = part_num;
    }

    return side_numbers;
}

pub const Triangle = struct {
    a: u16,
    b: u16,
    c: u16,

    pub fn init(a: u16, b: u16, c: u16) Triangle {
        return Triangle{
            .a = a,
            .b = b,
            .c = c,
        };
    }

    pub fn parse_str(text: []const u8) !Triangle {
        const numbers = try parse_numbers(text);

        return Triangle{
            .a = numbers[0],
            .b = numbers[1],
            .c = numbers[2],
        };
    }

    pub fn is_valid(self: Triangle) bool {
        return (self.a + self.b > self.c) and (self.b + self.c > self.a) and (self.a + self.c > self.b);
    }
};

test "returns correct triangle from parsed str" {
    const TestCase = struct {
        input_str: []const u8,
        expected: Triangle,
    };

    const cases = [_]TestCase{
        .{ .input_str = "541  588  421", .expected = Triangle{ .a = 541, .b = 588, .c = 421 } },
        .{ .input_str = "5    5    10 ", .expected = Triangle{ .a = 5, .b = 5, .c = 10 } },
    };

    for (cases) |case| {
        const actual_triangle = try Triangle.parse_str(case.input_str);
        try expectEqual(case.expected, actual_triangle);
    }
}

test "returns correct validity for triangle sides" {
    const TestCase = struct {
        triangle: Triangle,
        expected: bool,
    };

    const cases = [_]TestCase{
        .{ .triangle = Triangle{ .a = 5, .b = 10, .c = 25 }, .expected = false },
        .{ .triangle = Triangle{ .a = 5, .b = 5, .c = 10 }, .expected = false },
        .{ .triangle = Triangle{ .a = 5, .b = 5, .c = 8 }, .expected = true },
        .{ .triangle = Triangle{ .a = 5, .b = 5, .c = 5 }, .expected = true },
    };

    for (cases) |case| {
        const actual_valid = case.triangle.is_valid();
        try expectEqual(case.expected, actual_valid);
    }
}
