const std = @import("std");
const Direction = @import("direction.zig").Direction;

pub const PuzzleContent = struct {
    allocator: std.mem.Allocator,
    raw_data: []u8,
    lines: [][]const u8,

    pub fn deinit(self: PuzzleContent) void {
        self.allocator.free(self.raw_data);
        self.allocator.free(self.lines);
    }
};

pub fn read_input(io: std.Io, allocator: std.mem.Allocator, path: []const u8) !PuzzleContent {
    const cwd = std.Io.Dir.cwd();
    const file = try cwd.openFile(io, path, .{ .mode = .read_only });
    defer file.close(io);

    var read_buffer: [1024]u8 = undefined;
    var fr = file.reader(io, &read_buffer);
    var reader = &fr.interface;

    const size = (try file.stat(io)).size;
    const buffer = try reader.readAlloc(allocator, size);

    var list = try std.ArrayList([]const u8).initCapacity(allocator, 4);
    var iter = std.mem.splitScalar(u8, buffer, '\n');

    while (iter.next()) |line| {
        if (line.len == 0) continue;
        try list.append(allocator, line);
    }

    return PuzzleContent{
        .allocator = allocator,
        .raw_data = buffer,
        .lines = try list.toOwnedSlice(allocator),
    };
}
