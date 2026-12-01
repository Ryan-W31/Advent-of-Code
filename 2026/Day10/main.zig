const std = @import("std");

// Set to true to run both parts against sample.txt.
const use_sample = false;
const input1 = @embedFile(if (use_sample) "sample.txt" else "input1.txt");
const input2 = @embedFile(if (use_sample) "sample.txt" else "input2.txt");

pub fn main() !void {
    std.debug.print("Part 1: {d}\n", .{try part1(input1)});
    std.debug.print("Part 2: {d}\n", .{try part2(input2)});
}

fn part1(input: []const u8) !i64 {
    var lines = std.mem.tokenizeAny(u8, input, "\r\n");
    while (lines.next()) |line| {
        // TODO: Parse each non-empty line and solve part 1.
        _ = line;
    }
    return 0;
}

fn part2(input: []const u8) !i64 {
    var lines = std.mem.tokenizeAny(u8, input, "\r\n");
    while (lines.next()) |line| {
        // TODO: Parse each non-empty line and solve part 2.
        _ = line;
    }
    return 0;
}
