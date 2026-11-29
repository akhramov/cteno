/// Utilities to facilitate colorful output
const std = @import("std");

const Style = enum(u8) {
    bold = 1,
    dim = 2,
    green = 32,
    cyan = 36,
    reset = 0,
};

const TypedContent = union(enum) {
    string: []const u8,
    integer: u64,

    pub fn format(self: @This(), writer: *std.Io.Writer) std.Io.Writer.Error!void {
        switch (self) {
            .string => |string| try writer.print("{s}", .{string}),
            .integer => |integer| try writer.print("{d}", .{integer}),
        }
    }
};

content: TypedContent,
style: []const Style,

pub fn styled(content: anytype, style: []const Style) @This() {
    const typedContent = switch (@typeInfo(@TypeOf(content))) {
        .int => TypedContent{ .integer = @intCast(content) },
        .pointer => TypedContent{ .string = content },
        else => comptime unreachable,
    };
    return .{ .content = typedContent, .style = style };
}

pub fn format(self: @This(), writer: *std.Io.Writer) std.Io.Writer.Error!void {
    for (self.style) |style| {
        try writer.print("\x1b[{d}m", .{style});
    }
    try writer.print("{f}\x1b[{d}m", .{ self.content, Style.reset });
}
