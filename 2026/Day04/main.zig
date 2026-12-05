const std = @import("std");

// Set to true to run both parts against sample.txt.
const use_sample = false;
const input1 = @embedFile(if (use_sample) "sample.txt" else "input1.txt");
const input2 = @embedFile(if (use_sample) "sample.txt" else "input2.txt");

pub fn main() !void {
    std.debug.print("Part 1: {d}\n", .{try part1(input1)});
    std.debug.print("Part 2: {d}\n", .{try part2(input2)});
}

fn getCost(input: []const u8) !i64 {
    var cost: usize = 1;

    const allocator = std.heap.page_allocator;
    const slots = try allocator.alloc(?u8, input.len);
    defer allocator.free(slots);

    while (true) {
        var hasConflict: bool = false;
        @memset(slots[0..cost], null);

        for (input, 0..) |color, idx| {
            if (color == '?') continue;

            const slotIdx = idx % cost;

            if (slots[slotIdx] != null and slots[slotIdx].? != color) {
                cost += 1;
                hasConflict = true;
                break;
            }

            slots[slotIdx] = color;
        }

        if (!hasConflict) break;
    }
    return @intCast(cost);
}

fn part1(input: []const u8) !i64 {
    var lines = std.mem.tokenizeAny(u8, input, "\r\n");

    var result: i64 = 0;
    while (lines.next()) |line| {
        result += try getCost(line);
    }

    return result;
}

fn part2(input: []const u8) !i64 {
    var lines = std.mem.tokenizeAny(u8, input, "\r\n");

    var largeInputIdx: usize = 0;

    const allocator = std.heap.page_allocator;
    const largeInput = try allocator.alloc(u8, input.len);
    defer allocator.free(largeInput);

    while (lines.next()) |line| {
        for (line) |char| {
            largeInput[largeInputIdx] = char;
            largeInputIdx += 1;
        }
    }

    return getCost(largeInput[0..largeInputIdx]);
}
