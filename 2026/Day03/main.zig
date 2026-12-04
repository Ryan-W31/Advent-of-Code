const std = @import("std");

// Set to true to run both parts against sample.txt.
const use_sample = false;
const input1 = @embedFile(if (use_sample) "sample.txt" else "input1.txt");
const input2 = @embedFile(if (use_sample) "sample.txt" else "input2.txt");

pub fn main() !void {
    std.debug.print("Part 1: {d}\n", .{try part1(input1)});
    std.debug.print("Part 2: {d}\n", .{try part2(input2)});
}

fn isTree(graph: [][]const u8, x: usize, y: usize) bool {
    if (x >= graph[0].len or y >= graph.len) return false;
    return graph[y][x] == '#';
}

fn isTreeSigned(graph: [][]const u8, x: i64, y: i64) bool {
    const col = std.math.cast(usize, x) orelse return false;
    const row = std.math.cast(usize, y) orelse return false;
    return isTree(graph, col, row);
}

fn checkSquares(graph: [][]const u8, x: usize, y: usize) i64 {
    if (x >= graph[0].len or y >= graph.len) return 0;

    var total: i64 = 0;
    for ((x + 1)..graph[0].len) |topRight| {
        if (!isTree(graph, topRight, y)) continue;

        const dist = topRight - x;
        if (isTree(graph, x, y + dist) and isTree(graph, x + dist, y + dist)) {
            total += 1;
        }
    }
    return total;
}

fn checkSquaresRotated(graph: [][]const u8, x: usize, y: usize) i64 {
    if (x >= graph[0].len or y >= graph.len) return 0;

    const startX: i64 = @intCast(x);
    const startY: i64 = @intCast(y);

    var total: i64 = 0;
    for (0..graph.len) |newY| {
        for (0..graph[0].len) |newX| {
            if (x == newX and y == newY) continue;
            if (!isTree(graph, newX, newY)) continue;

            const endX: i64 = @intCast(newX);
            const endY: i64 = @intCast(newY);
            const dx = endX - startX;
            const dy = endY - startY;
            const offsetX = -dy;
            const offsetY = dx;

            if (isTreeSigned(graph, startX + offsetX, startY + offsetY) and
                isTreeSigned(graph, endX + offsetX, endY + offsetY))
            {
                total += 1;
            }
        }
    }
    return total;
}

fn part1(input: []const u8) !i64 {
    const allocator = std.heap.page_allocator;
    var rows: std.ArrayList([]const u8) = .empty;
    defer rows.deinit(allocator);

    var lines = std.mem.tokenizeAny(u8, input, "\r\n");
    while (lines.next()) |line| {
        try rows.append(allocator, line);
    }

    const graph = rows.items;

    var result: i64 = 0;
    for (0..graph.len) |posY| {
        for (0..graph[0].len) |posX| {
            if (isTree(graph, posX, posY)) result += checkSquares(graph, posX, posY);
        }
    }
    return result;
}

fn part2(input: []const u8) !i64 {
    const allocator = std.heap.page_allocator;
    var rows: std.ArrayList([]const u8) = .empty;
    defer rows.deinit(allocator);

    var lines = std.mem.tokenizeAny(u8, input, "\r\n");
    while (lines.next()) |line| {
        try rows.append(allocator, line);
    }

    const graph = rows.items;

    var result: i64 = 0;
    for (0..graph.len) |posY| {
        for (0..graph[0].len) |posX| {
            if (isTree(graph, posX, posY)) result += checkSquaresRotated(graph, posX, posY);
        }
    }

    return @divExact(result, 4);
}
