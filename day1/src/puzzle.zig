const std = @import("std");

pub fn read_input(io: std.Io, allocator: std.mem.Allocator, path: []const u8) ![]const u8 {
    const cwd = std.Io.Dir.cwd();
    const contents: []u8 = try cwd.readFileAlloc(io, path, allocator, .unlimited);
    return contents;
}
