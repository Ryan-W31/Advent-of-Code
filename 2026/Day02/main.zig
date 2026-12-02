const std = @import("std");
const ColorMap = std.AutoHashMap(u8, u8);
const colorCount: u8 = 6;

// Set to true to run both parts against sample.txt.
const use_sample = false;
const input1 = @embedFile(if (use_sample) "sample.txt" else "input1.txt");
const input2 = @embedFile(if (use_sample) "sample.txt" else "input2.txt");

pub fn main() !void {
    var gpa = std.heap.DebugAllocator(.{}).init;
    defer _ = gpa.deinit();

    const allocator = gpa.allocator();
    var colorMap = ColorMap.init(allocator);
    defer colorMap.deinit();

    try colorMap.put('r', 0);
    try colorMap.put('o', 1);
    try colorMap.put('y', 2);
    try colorMap.put('g', 3);
    try colorMap.put('b', 4);
    try colorMap.put('v', 5);

    std.debug.print("Part 1: {d}\n", .{part1(&colorMap, input1)});
    std.debug.print("Part 2: {d}\n", .{try part2(allocator, &colorMap, input2)});
}

fn move(colorMap: *const ColorMap, from: u8, to: u8) u8 {
    const startIdx = colorMap.get(from).?;
    const endIdx = colorMap.get(to).?;

    if (startIdx < endIdx)
        return endIdx - startIdx;

    return colorCount - startIdx + endIdx;
}

fn part1(colorMap: *const ColorMap, input: []const u8) i64 {
    var before: u8 = 'r';
    var totalDistance: i64 = 0;

    const chars = std.mem.trimEnd(u8, input, "\r\n");

    for (chars) |char| {
        totalDistance += move(colorMap, before, char);
        before = char;
    }

    return totalDistance;
}

fn part2(allocator: std.mem.Allocator, colorMap: *const ColorMap, input: []const u8) !i64 {
    const original = std.mem.trimEnd(u8, input, "\r\n");
    const rearranged = try allocator.dupe(u8, original);
    defer allocator.free(rearranged);

    // put 'r' first
    for (rearranged, 0..) |char, idx| {
        if (char != 'r') continue;

        if (idx != 0) std.mem.swap(u8, &rearranged[0], &rearranged[idx]);

        break;
    }

    // find same occurence or farthest color
    for (rearranged, 0..) |curr, idx| {
        const next = idx + 1;

        var bestIdx = next;
        var bestDistance: u8 = 0;

        for (rearranged[next..], next..) |candidate, newIdx| {
            const distance = move(colorMap, curr, candidate);

            if (distance > bestDistance) {
                bestDistance = distance;
                bestIdx = newIdx;
            }

            if (distance == colorCount) break;
        }

        if (bestIdx != next) std.mem.swap(u8, &rearranged[next], &rearranged[bestIdx]);
    }

    return part1(colorMap, rearranged);
}
